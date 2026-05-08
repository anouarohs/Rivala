-- Migration 0053: paid chat message pins + pin analytics events
-- Version: 1.0.0
-- Date: 2026-05-08
-- Pass: S72.1 (Paid chat pins)
--
-- Scope:
--   * Adds append-only-ish chat_message_pins ledger rows for active/expired pins.
--   * Adds SECURITY DEFINER RPCs for pin purchase and early unpin.
--   * Adds a read view that joins active pins to message/author display data.
--   * Extends analytics_events CHECK with the S72.1 pin events.
--
-- Notes:
--   * Do not use a generated is_active column with now(); Postgres generated
--     columns require immutable expressions. Active state is derived by query:
--     unpinned_at IS NULL AND expires_at > now().
--   * Coin movement is atomic: profile row lock, balance debit, pin insert,
--     and coin_transactions ledger insert happen in one RPC transaction.

BEGIN;

CREATE TABLE IF NOT EXISTS chat_message_pins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  message_id uuid NOT NULL,
  message_created_at timestamptz NOT NULL,
  pinned_by uuid NOT NULL REFERENCES profiles(id),
  tier text NOT NULL CHECK (tier IN ('pin_15m','pin_1h','pin_24h')),
  coin_cost int NOT NULL CHECK (coin_cost > 0),
  pinned_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  unpinned_at timestamptz,
  FOREIGN KEY (message_id, message_created_at)
    REFERENCES chat_messages(id, created_at)
);

CREATE INDEX IF NOT EXISTS idx_pins_room_tier_live
  ON chat_message_pins(room_id, tier, expires_at)
  WHERE unpinned_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_pins_message_live
  ON chat_message_pins(message_id, message_created_at)
  WHERE unpinned_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_pins_user_created
  ON chat_message_pins(pinned_by, pinned_at DESC);

ALTER TABLE chat_message_pins ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "pins_select_active_public" ON chat_message_pins;
CREATE POLICY "pins_select_active_public" ON chat_message_pins
  FOR SELECT
  USING (unpinned_at IS NULL AND expires_at > now());

REVOKE INSERT, UPDATE, DELETE ON chat_message_pins FROM anon, authenticated;

CREATE OR REPLACE VIEW v_active_chat_message_pins
WITH (security_invoker = true) AS
SELECT
  p.id,
  p.room_id,
  p.message_id,
  p.message_created_at,
  p.pinned_by,
  p.tier,
  p.coin_cost,
  p.pinned_at,
  p.expires_at,
  m.content AS message_content,
  m.user_id AS message_user_id,
  pr.username AS author_username,
  pr.avatar_url AS author_avatar_url,
  pr.role AS author_role,
  pr.country_code AS author_country,
  pr.division AS author_division
FROM chat_message_pins p
JOIN chat_messages m
  ON m.id = p.message_id
 AND m.created_at = p.message_created_at
LEFT JOIN profiles pr
  ON pr.id = m.user_id
WHERE p.unpinned_at IS NULL
  AND p.expires_at > now()
  AND m.is_deleted = false
  AND m.is_flagged = false;

GRANT SELECT ON v_active_chat_message_pins TO anon, authenticated;

CREATE OR REPLACE FUNCTION pin_message_v1(
  p_room_id uuid,
  p_message_id uuid,
  p_message_created_at timestamptz,
  p_tier text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_cost int;
  v_duration interval;
  v_max_slots int;
  v_balance bigint;
  v_balance_after bigint;
  v_active_count int;
  v_pin_id uuid;
  v_expires_at timestamptz;
  v_message record;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'UNAUTHORIZED' USING ERRCODE = 'P0001';
  END IF;

  CASE p_tier
    WHEN 'pin_15m' THEN
      v_cost := 50;
      v_duration := interval '15 minutes';
      v_max_slots := 3;
    WHEN 'pin_1h' THEN
      v_cost := 150;
      v_duration := interval '1 hour';
      v_max_slots := 2;
    WHEN 'pin_24h' THEN
      v_cost := 1000;
      v_duration := interval '24 hours';
      v_max_slots := 1;
    ELSE
      RAISE EXCEPTION 'INVALID_PIN_TIER' USING ERRCODE = 'P0002';
  END CASE;

  -- Serialize slot checks per room+tier to prevent concurrent overbooking.
  PERFORM pg_advisory_xact_lock(
    hashtext('chat_pin:' || p_room_id::text || ':' || p_tier)::bigint
  );

  SELECT id, room_id, is_deleted, is_flagged
    INTO v_message
    FROM chat_messages
   WHERE id = p_message_id
     AND created_at = p_message_created_at
     AND room_id = p_room_id
   FOR SHARE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'MESSAGE_NOT_FOUND' USING ERRCODE = 'P0003';
  END IF;

  IF v_message.is_deleted OR v_message.is_flagged THEN
    RAISE EXCEPTION 'PIN_MESSAGE_UNAVAILABLE' USING ERRCODE = 'P0004';
  END IF;

  IF EXISTS (
    SELECT 1
      FROM chat_message_pins
     WHERE message_id = p_message_id
       AND message_created_at = p_message_created_at
       AND unpinned_at IS NULL
       AND expires_at > now()
  ) THEN
    RAISE EXCEPTION 'PIN_RACE_LOST' USING ERRCODE = 'P0005';
  END IF;

  SELECT coins_balance
    INTO v_balance
    FROM profiles
   WHERE id = v_user_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PROFILE_NOT_FOUND' USING ERRCODE = 'P0006';
  END IF;

  IF v_balance < v_cost THEN
    RAISE EXCEPTION 'INSUFFICIENT_COINS' USING ERRCODE = 'P0007';
  END IF;

  SELECT count(*)
    INTO v_active_count
    FROM chat_message_pins
   WHERE room_id = p_room_id
     AND tier = p_tier
     AND unpinned_at IS NULL
     AND expires_at > now();

  IF v_active_count >= v_max_slots THEN
    RAISE EXCEPTION 'PIN_TIER_FULL' USING ERRCODE = 'P0008';
  END IF;

  v_expires_at := now() + v_duration;

  UPDATE profiles
     SET coins_balance = coins_balance - v_cost,
         updated_at = now()
   WHERE id = v_user_id
  RETURNING coins_balance INTO v_balance_after;

  INSERT INTO chat_message_pins (
    room_id,
    message_id,
    message_created_at,
    pinned_by,
    tier,
    coin_cost,
    expires_at
  ) VALUES (
    p_room_id,
    p_message_id,
    p_message_created_at,
    v_user_id,
    p_tier,
    v_cost,
    v_expires_at
  )
  RETURNING id INTO v_pin_id;

  INSERT INTO coin_transactions (
    user_id,
    amount,
    balance_after,
    reason,
    reference_id,
    metadata
  ) VALUES (
    v_user_id,
    -v_cost,
    v_balance_after,
    'pin_purchase',
    v_pin_id,
    jsonb_build_object(
      'room_id', p_room_id,
      'message_id', p_message_id,
      'tier', p_tier,
      'duration_seconds', extract(epoch FROM v_duration)::int
    )
  );

  RETURN jsonb_build_object(
    'pin_id', v_pin_id,
    'expires_at', v_expires_at,
    'balance_after', v_balance_after,
    'coin_cost', v_cost,
    'tier', p_tier
  );
END;
$$;

REVOKE ALL ON FUNCTION pin_message_v1(uuid, uuid, timestamptz, text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION pin_message_v1(uuid, uuid, timestamptz, text)
  TO authenticated;

CREATE OR REPLACE FUNCTION unpin_message_v1(p_pin_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_pin record;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'UNAUTHORIZED' USING ERRCODE = 'P0001';
  END IF;

  SELECT id, pinned_by, expires_at, unpinned_at
    INTO v_pin
    FROM chat_message_pins
   WHERE id = p_pin_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PIN_NOT_FOUND' USING ERRCODE = 'P0002';
  END IF;

  IF v_pin.pinned_by <> v_user_id THEN
    RAISE EXCEPTION 'PIN_FORBIDDEN' USING ERRCODE = 'P0003';
  END IF;

  IF v_pin.unpinned_at IS NULL AND v_pin.expires_at > now() THEN
    UPDATE chat_message_pins
       SET unpinned_at = now()
     WHERE id = p_pin_id;
  END IF;

  RETURN jsonb_build_object('pin_id', p_pin_id, 'unpinned', true);
END;
$$;

REVOKE ALL ON FUNCTION unpin_message_v1(uuid)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION unpin_message_v1(uuid)
  TO authenticated;

ALTER TABLE analytics_events
  DROP CONSTRAINT IF EXISTS analytics_events_event_name_check;

ALTER TABLE analytics_events
  ADD CONSTRAINT analytics_events_event_name_check CHECK (event_name IN (
    'auth.signup_started',
    'auth.otp_sent',
    'auth.otp_verified',
    'auth.signin_apple',
    'auth.signin_google',
    'auth.signout',
    'onboarding.language_selected',
    'onboarding.country_selected',
    'onboarding.club_selected',
    'onboarding.username_set',
    'onboarding.completed',
    'prediction.sheet_opened',
    'prediction.locked',
    'prediction.shared',
    'prediction.settled',
    'chat.room_opened',
    'chat.message_sent',
    'chat.message_reported',
    'chat.user_blocked',
    'chat.user_unblocked',
    'chat.pin.sheet_opened',
    'chat.pin.tier_selected',
    'chat.pin.purchased',
    'chat.pin.purchase_failed',
    'chat.pin.early_unpin',
    'chat.pin.notify_subscribed',
    'chat.pinned_message_tapped',
    'mission.shootout_kicked',
    'mission.wheel_spun',
    'mission.streak_continued',
    'mission.daily_claimed',
    'mission.quiz_answered',
    'iap.checkout_opened',
    'iap.purchase_succeeded',
    'iap.purchase_failed',
    'iap.purchase_cancelled',
    'iap.restore_attempted',
    'iap.restore_succeeded',
    'notif.permission_prompted',
    'notif.permission_denied',
    'notif.permission_granted',
    'notif.permission_provisional',
    'notif.tapped',
    'app.session_started',
    'app.foregrounded',
    'app.backgrounded'
  ));

COMMIT;

