-- Migration 0058: Coin drop surprise events

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE 'coin_drop';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS coin_drops (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  match_id uuid REFERENCES matches(id) ON DELETE SET NULL,
  reaction text NOT NULL DEFAULT 'fire' CHECK (reaction IN (
    'but',
    'rouge',
    'masterclass',
    'fire',
    'scam',
    'hold',
    'wtf',
    'respect'
  )),
  reward_coins int NOT NULL DEFAULT 50 CHECK (reward_coins > 0),
  max_claims int NOT NULL DEFAULT 100 CHECK (max_claims > 0),
  claims_count int NOT NULL DEFAULT 0 CHECK (claims_count >= 0),
  starts_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  trigger_source text NOT NULL DEFAULT 'cron' CHECK (
    trigger_source IN ('cron','admin','manual','test')
  ),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at > starts_at),
  CHECK (claims_count <= max_claims)
);

CREATE INDEX IF NOT EXISTS idx_coin_drops_room_active
  ON coin_drops(room_id, starts_at, ends_at)
  WHERE is_active = true;

CREATE INDEX IF NOT EXISTS idx_coin_drops_created
  ON coin_drops(created_at DESC);

ALTER TABLE coin_drops ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "coin_drops_select_active" ON coin_drops;
CREATE POLICY "coin_drops_select_active" ON coin_drops
  FOR SELECT USING (is_active = true AND starts_at <= now() AND ends_at > now());

REVOKE INSERT, UPDATE, DELETE ON coin_drops FROM anon, authenticated;

CREATE TABLE IF NOT EXISTS coin_drop_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  drop_id uuid NOT NULL REFERENCES coin_drops(id) ON DELETE CASCADE,
  message_id uuid NOT NULL,
  message_created_at timestamptz NOT NULL,
  room_id uuid NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reaction text NOT NULL,
  position int NOT NULL CHECK (position > 0),
  coins_awarded int NOT NULL CHECK (coins_awarded > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(drop_id, user_id),
  UNIQUE(drop_id, position),
  FOREIGN KEY (message_id, message_created_at)
    REFERENCES chat_messages(id, created_at)
);

CREATE INDEX IF NOT EXISTS idx_coin_drop_claims_user
  ON coin_drop_claims(user_id, created_at DESC);

ALTER TABLE coin_drop_claims ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "coin_drop_claims_select_self" ON coin_drop_claims;
CREATE POLICY "coin_drop_claims_select_self" ON coin_drop_claims
  FOR SELECT USING (auth.uid() = user_id);

REVOKE INSERT, UPDATE, DELETE ON coin_drop_claims FROM anon, authenticated;

CREATE OR REPLACE VIEW v_active_coin_drops
WITH (security_invoker = true)
AS
SELECT
  id,
  room_id,
  match_id,
  reaction,
  reward_coins,
  max_claims,
  claims_count,
  starts_at,
  ends_at,
  created_at
FROM coin_drops
WHERE is_active = true
  AND starts_at <= now()
  AND ends_at > now()
  AND claims_count < max_claims;

GRANT SELECT ON v_active_coin_drops TO anon, authenticated;

CREATE OR REPLACE FUNCTION claim_coin_drop_v1(
  p_room_id uuid,
  p_message_id uuid,
  p_message_created_at timestamptz,
  p_reaction text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_drop coin_drops%ROWTYPE;
  v_claim_id uuid := gen_random_uuid();
  v_position int;
  v_balance_after bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'not_authenticated');
  END IF;

  SELECT *
    INTO v_drop
    FROM coin_drops
   WHERE room_id = p_room_id
     AND reaction = p_reaction
     AND is_active = true
     AND starts_at <= now()
     AND ends_at > now()
   ORDER BY created_at DESC
   LIMIT 1
   FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'no_active_drop');
  END IF;

  IF v_drop.claims_count >= v_drop.max_claims THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'drop_full');
  END IF;

  IF EXISTS (
    SELECT 1 FROM coin_drop_claims
     WHERE drop_id = v_drop.id
       AND user_id = v_user_id
  ) THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'already_claimed');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM chat_reactions
     WHERE room_id = p_room_id
       AND message_id = p_message_id
       AND user_id = v_user_id
       AND reaction = p_reaction
  ) THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'reaction_not_found');
  END IF;

  v_position := v_drop.claims_count + 1;

  UPDATE profiles
     SET coins_balance = coins_balance + v_drop.reward_coins,
         lifetime_coins_earned = lifetime_coins_earned + v_drop.reward_coins
   WHERE id = v_user_id
   RETURNING coins_balance INTO v_balance_after;

  IF v_balance_after IS NULL THEN
    RETURN jsonb_build_object('claimed', false, 'reason', 'profile_not_found');
  END IF;

  INSERT INTO coin_drop_claims (
    id,
    drop_id,
    message_id,
    message_created_at,
    room_id,
    user_id,
    reaction,
    position,
    coins_awarded
  ) VALUES (
    v_claim_id,
    v_drop.id,
    p_message_id,
    p_message_created_at,
    p_room_id,
    v_user_id,
    p_reaction,
    v_position,
    v_drop.reward_coins
  );

  UPDATE coin_drops
     SET claims_count = claims_count + 1
   WHERE id = v_drop.id;

  INSERT INTO coin_transactions (
    user_id,
    amount,
    balance_after,
    reason,
    reference_id,
    metadata
  ) VALUES (
    v_user_id,
    v_drop.reward_coins,
    v_balance_after,
    'coin_drop',
    v_claim_id,
    jsonb_build_object(
      'drop_id', v_drop.id,
      'room_id', p_room_id,
      'message_id', p_message_id,
      'position', v_position,
      'reaction', p_reaction
    )
  );

  RETURN jsonb_build_object(
    'claimed', true,
    'claim_id', v_claim_id,
    'drop_id', v_drop.id,
    'coins_awarded', v_drop.reward_coins,
    'position', v_position,
    'balance_after', v_balance_after
  );
END;
$$;

REVOKE ALL ON FUNCTION claim_coin_drop_v1(
  uuid, uuid, timestamptz, text
) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION claim_coin_drop_v1(
  uuid, uuid, timestamptz, text
) TO authenticated;

INSERT INTO feature_flags (key, value, description)
VALUES (
  'coin_drop_auto',
  '{
    "enabled": true,
    "weekly_target": 3,
    "cooldown_hours": 36,
    "duration_minutes": 20,
    "reward_coins": 50,
    "max_claims": 100,
    "reaction": "fire"
  }'::jsonb,
  'Controls surprise coin-drop activation from the coin-drop-broadcast cron'
)
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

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
