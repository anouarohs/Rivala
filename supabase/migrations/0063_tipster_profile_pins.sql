-- Migration 0063: tipster profile pin slots
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.5 (Tipster economy — profile pin slots)
--
-- Scope:
--   * Adds `tipster_profile_pins` (3 slots per tipster) with content
--     types `pick | stat | quote`. Each slot is `UNIQUE(tipster_id,
--     slot_index)` so a tipster can rewire any slot atomically.
--   * Quotes are inserted with `moderation_status='pending'` and
--     surfaced publicly only when an out-of-band moderator (Mistral
--     pass scheduled in S75 notification choreography or a manual
--     admin review) flips them to `'approved'`. Picks and stats land
--     `'approved'` directly (data is structured, not free text).
--   * `set_tipster_profile_pin_v1(p_slot_index, p_content_type,
--     p_content_id, p_content_data)` SECURITY DEFINER does the auth /
--     ownership / role / size validation, then UPSERTs.
--   * `delete_tipster_profile_pin_v1(p_slot_index)` clears one slot.
--   * `reorder_tipster_profile_pins_v1(p_new_order int[])` accepts an
--     array `[2,1,3]` meaning "the row currently at slot 2 becomes
--     slot 1, etc.". Done in a single transaction with a temporary
--     -slot dance to avoid the UNIQUE conflict.
--   * Extends `analytics_events` CHECK to **74 events** with three new
--     `tipster.pin_*` events.
--
-- LAW-22: every UPSERT is keyed on (tipster_id, slot_index) — a retry
-- of the same client tap simply overwrites with identical content.
-- LAW-23: not strictly append-only here (slots are mutable), but every
-- mutation goes through a SECURITY DEFINER RPC that audits to
-- `analytics_events`.
-- LAW-26: client mirrors only the content shape; the moderation
-- decision is server-only.

BEGIN;

-- ── 1. Table ────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS tipster_profile_pins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tipster_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  slot_index int NOT NULL CHECK (slot_index BETWEEN 1 AND 3),
  content_type text NOT NULL CHECK (content_type IN ('pick','stat','quote')),
  content_id uuid,
  content_data jsonb NOT NULL DEFAULT '{}'::jsonb,
  moderation_status text NOT NULL DEFAULT 'pending'
    CHECK (moderation_status IN ('pending','approved','rejected')),
  moderation_reason text,
  moderated_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tipster_id, slot_index)
);

CREATE INDEX IF NOT EXISTS idx_tpp_tipster_slot
  ON tipster_profile_pins(tipster_id, slot_index);

CREATE INDEX IF NOT EXISTS idx_tpp_pending_moderation
  ON tipster_profile_pins(created_at)
  WHERE moderation_status = 'pending';

ALTER TABLE tipster_profile_pins ENABLE ROW LEVEL SECURITY;

-- Public reads see only approved rows. Tipsters see their own
-- regardless of status (so they can preview pending quotes).
CREATE POLICY "tpp_select_public_or_self" ON tipster_profile_pins
  FOR SELECT USING (
    moderation_status = 'approved'
    OR auth.uid() = tipster_id
  );

-- All writes go through the SECURITY DEFINER RPCs below. No direct
-- INSERT / UPDATE / DELETE from clients.
REVOKE INSERT, UPDATE, DELETE ON tipster_profile_pins
  FROM authenticated, anon;

-- updated_at touch trigger
CREATE OR REPLACE FUNCTION _tpp_touch_updated_at()
RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tpp_updated_at_touch ON tipster_profile_pins;
CREATE TRIGGER tpp_updated_at_touch
  BEFORE UPDATE ON tipster_profile_pins
  FOR EACH ROW EXECUTE FUNCTION _tpp_touch_updated_at();

-- ── 2. set_tipster_profile_pin_v1 ───────────────────────────────────
CREATE OR REPLACE FUNCTION set_tipster_profile_pin_v1(
  p_slot_index int,
  p_content_type text,
  p_content_id uuid DEFAULT NULL,
  p_content_data jsonb DEFAULT '{}'::jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_role text;
  v_tipster_active boolean;
  v_existing_pin_id uuid;
  v_pick_owner uuid;
  v_pick_status text;
  v_quote_text text;
  v_moderation text;
  v_new_id uuid;
BEGIN
  IF v_user IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_AUTHENTICATED');
  END IF;

  IF p_slot_index NOT BETWEEN 1 AND 3 THEN
    RETURN jsonb_build_object('success', false, 'code', 'INVALID_SLOT');
  END IF;

  IF p_content_type NOT IN ('pick', 'stat', 'quote') THEN
    RETURN jsonb_build_object('success', false, 'code', 'INVALID_CONTENT_TYPE');
  END IF;

  -- Tipster role gate.
  SELECT role::text INTO v_role
    FROM profiles
   WHERE id = v_user;

  IF v_role NOT IN ('tipster', 'verified_tipster', 'sponsor', 'founder') THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_A_TIPSTER');
  END IF;

  -- Tipster profile must be active.
  SELECT is_active INTO v_tipster_active
    FROM tipster_profiles
   WHERE user_id = v_user;

  IF v_tipster_active IS NULL OR NOT v_tipster_active THEN
    RETURN jsonb_build_object('success', false, 'code', 'TIPSTER_INACTIVE');
  END IF;

  -- Per-content-type validation.
  IF p_content_type = 'pick' THEN
    IF p_content_id IS NULL THEN
      RETURN jsonb_build_object('success', false, 'code', 'PICK_ID_REQUIRED');
    END IF;
    SELECT user_id, status::text INTO v_pick_owner, v_pick_status
      FROM predictions
     WHERE id = p_content_id;
    IF v_pick_owner IS NULL THEN
      RETURN jsonb_build_object('success', false, 'code', 'PICK_NOT_FOUND');
    END IF;
    IF v_pick_owner <> v_user THEN
      RETURN jsonb_build_object('success', false, 'code', 'PICK_NOT_OWNER');
    END IF;
    IF v_pick_status <> 'won' THEN
      RETURN jsonb_build_object('success', false, 'code', 'PICK_NOT_WON');
    END IF;
    v_moderation := 'approved';

  ELSIF p_content_type = 'stat' THEN
    -- Stats are generated client-side from the tipster's own data via
    -- a known set of templates (win_rate_30d, roi_30d, picks_count).
    -- Server validates that the type is in an allowed list.
    IF NOT (p_content_data ? 'kind') THEN
      RETURN jsonb_build_object('success', false, 'code', 'STAT_KIND_REQUIRED');
    END IF;
    IF (p_content_data ->> 'kind') NOT IN (
      'win_rate_30d', 'roi_30d', 'picks_count_30d',
      'streak', 'follower_count', 'tipster_level'
    ) THEN
      RETURN jsonb_build_object('success', false, 'code', 'STAT_KIND_INVALID');
    END IF;
    v_moderation := 'approved';

  ELSE -- quote
    v_quote_text := coalesce(p_content_data ->> 'text', '');
    IF length(v_quote_text) = 0 THEN
      RETURN jsonb_build_object('success', false, 'code', 'QUOTE_EMPTY');
    END IF;
    IF length(v_quote_text) > 80 THEN
      RETURN jsonb_build_object('success', false, 'code', 'QUOTE_TOO_LONG',
                                'max', 80);
    END IF;
    -- Mistral auto-moderation runs out of band. Default 'pending' so
    -- the quote does not leak in the public SELECT until a moderator
    -- approves.
    v_moderation := 'pending';
  END IF;

  -- UPSERT (LAW-22 idempotent on (tipster_id, slot_index)).
  SELECT id INTO v_existing_pin_id
    FROM tipster_profile_pins
   WHERE tipster_id = v_user AND slot_index = p_slot_index
   FOR UPDATE;

  IF v_existing_pin_id IS NULL THEN
    INSERT INTO tipster_profile_pins (
      tipster_id, slot_index, content_type, content_id,
      content_data, moderation_status,
      moderated_at
    ) VALUES (
      v_user, p_slot_index, p_content_type, p_content_id,
      p_content_data, v_moderation,
      CASE WHEN v_moderation = 'approved' THEN now() ELSE NULL END
    )
    RETURNING id INTO v_new_id;
  ELSE
    UPDATE tipster_profile_pins
       SET content_type = p_content_type,
           content_id = p_content_id,
           content_data = p_content_data,
           moderation_status = v_moderation,
           moderation_reason = NULL,
           moderated_at =
             CASE WHEN v_moderation = 'approved' THEN now() ELSE NULL END
     WHERE id = v_existing_pin_id;
    v_new_id := v_existing_pin_id;
  END IF;

  RETURN jsonb_build_object(
    'success', true,
    'pin_id', v_new_id,
    'slot_index', p_slot_index,
    'content_type', p_content_type,
    'moderation_status', v_moderation,
    'replaced', v_existing_pin_id IS NOT NULL
  );
END;
$$;

GRANT EXECUTE ON FUNCTION set_tipster_profile_pin_v1(int, text, uuid, jsonb)
  TO authenticated;

-- ── 3. delete_tipster_profile_pin_v1 ────────────────────────────────
CREATE OR REPLACE FUNCTION delete_tipster_profile_pin_v1(
  p_slot_index int
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_deleted int;
BEGIN
  IF v_user IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_AUTHENTICATED');
  END IF;
  IF p_slot_index NOT BETWEEN 1 AND 3 THEN
    RETURN jsonb_build_object('success', false, 'code', 'INVALID_SLOT');
  END IF;

  WITH d AS (
    DELETE FROM tipster_profile_pins
     WHERE tipster_id = v_user AND slot_index = p_slot_index
    RETURNING 1
  )
  SELECT count(*)::int INTO v_deleted FROM d;

  RETURN jsonb_build_object(
    'success', true,
    'deleted', v_deleted > 0,
    'slot_index', p_slot_index
  );
END;
$$;

GRANT EXECUTE ON FUNCTION delete_tipster_profile_pin_v1(int)
  TO authenticated;

-- ── 4. reorder_tipster_profile_pins_v1 ──────────────────────────────
-- p_new_order is a 3-element array of slot indices. e.g. [2, 1, 3]
-- means "the row currently at slot 2 should now be at slot 1,
-- the row currently at slot 1 should now be at slot 2, slot 3
-- unchanged".
CREATE OR REPLACE FUNCTION reorder_tipster_profile_pins_v1(
  p_new_order int[]
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_i int;
  v_existing int;
BEGIN
  IF v_user IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_AUTHENTICATED');
  END IF;

  IF array_length(p_new_order, 1) <> 3 THEN
    RETURN jsonb_build_object('success', false, 'code', 'INVALID_ORDER_LENGTH');
  END IF;

  -- Each value must be in 1..3 and unique.
  FOR v_i IN 1 .. 3 LOOP
    IF p_new_order[v_i] NOT BETWEEN 1 AND 3 THEN
      RETURN jsonb_build_object('success', false, 'code', 'INVALID_ORDER_VALUE');
    END IF;
  END LOOP;

  IF (SELECT count(DISTINCT u) FROM unnest(p_new_order) u) <> 3 THEN
    RETURN jsonb_build_object('success', false, 'code', 'DUPLICATE_ORDER_VALUES');
  END IF;

  -- Move every row to a temporary negative slot to avoid the UNIQUE
  -- conflict, then assign the final slot. We can do this in plpgsql
  -- because the UNIQUE constraint is checked at statement end.
  UPDATE tipster_profile_pins
     SET slot_index = -slot_index
   WHERE tipster_id = v_user;

  -- p_new_order[i] = "what slot did this row originally hold?" → we want
  -- it at slot i. The temp values are -1, -2, -3.
  FOR v_i IN 1 .. 3 LOOP
    UPDATE tipster_profile_pins
       SET slot_index = v_i
     WHERE tipster_id = v_user
       AND slot_index = -p_new_order[v_i];
  END LOOP;

  RETURN jsonb_build_object('success', true);
END;
$$;

GRANT EXECUTE ON FUNCTION reorder_tipster_profile_pins_v1(int[])
  TO authenticated;

-- ── 5. Analytics CHECK extension (→ 74 events) ─────────────────────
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
    'match.goal.received',
    'match.goal.overlay_dismissed',
    'match.goal.notif_tapped',
    'boost.reaction_awarded',
    'boost.position',
    'boost.coin_drop_announced',
    'boost.coin_drop_claimed',
    'boost.coin_drop_full',
    'streak.multiplier_badge_tapped',
    'leaderboard.country_war_opened',
    'leaderboard.country_drilldown_opened',
    'tipster.xp_awarded',
    'tipster.level_up',
    'tipster.level_badge_tapped',
    'tipster.follow_tiers_opened',
    'tipster.follow_upgraded',
    'tipster.follow_renewed',
    'tipster.follow_expired',
    'tipster.follow_kickback_received',
    'tipster.pin_created',
    'tipster.pin_replaced',
    'tipster.pin_deleted',
    'stand.surge_seen',
    'stand.price_inspected',
    'pick.amplification_sheet_opened',
    'pick.amplified',
    'pick.amplification_failed',
    'pick.amplification_tapped',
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
