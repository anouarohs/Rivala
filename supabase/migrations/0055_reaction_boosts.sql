-- Migration 0055: Live reaction boosts

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE 'reaction_boost';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

ALTER TABLE chat_reactions
  DROP CONSTRAINT IF EXISTS chat_reactions_reaction_check;

ALTER TABLE chat_reactions
  ADD CONSTRAINT chat_reactions_reaction_check CHECK (reaction IN (
    'but',
    'rouge',
    'masterclass',
    'fire',
    'scam',
    'hold',
    'wtf',
    'respect'
  ));

CREATE TABLE IF NOT EXISTS reaction_boosts (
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
  first_reward_coins int NOT NULL DEFAULT 20 CHECK (first_reward_coins > 0),
  regular_reward_coins int NOT NULL DEFAULT 5 CHECK (regular_reward_coins > 0),
  max_awards int NOT NULL DEFAULT 50 CHECK (max_awards > 0),
  max_daily_user_coins int NOT NULL DEFAULT 200 CHECK (max_daily_user_coins > 0),
  starts_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_by uuid REFERENCES profiles(id),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at > starts_at)
);

CREATE INDEX IF NOT EXISTS idx_reaction_boosts_room_active
  ON reaction_boosts(room_id, starts_at, ends_at)
  WHERE is_active = true;

ALTER TABLE reaction_boosts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "reaction_boosts_select_active" ON reaction_boosts;
CREATE POLICY "reaction_boosts_select_active" ON reaction_boosts
  FOR SELECT USING (is_active = true AND starts_at <= now() AND ends_at > now());

REVOKE INSERT, UPDATE, DELETE ON reaction_boosts FROM anon, authenticated;

CREATE TABLE IF NOT EXISTS reaction_boost_awards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  boost_id uuid NOT NULL REFERENCES reaction_boosts(id) ON DELETE CASCADE,
  message_id uuid NOT NULL,
  message_created_at timestamptz NOT NULL,
  room_id uuid NOT NULL REFERENCES chat_rooms(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reaction text NOT NULL,
  position int NOT NULL CHECK (position > 0),
  coins_awarded int NOT NULL CHECK (coins_awarded > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(boost_id, user_id, message_id),
  UNIQUE(boost_id, position),
  FOREIGN KEY (message_id, message_created_at)
    REFERENCES chat_messages(id, created_at)
);

CREATE INDEX IF NOT EXISTS idx_reaction_boost_awards_user_day
  ON reaction_boost_awards(user_id, created_at DESC);

ALTER TABLE reaction_boost_awards ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "reaction_boost_awards_select_self" ON reaction_boost_awards;
CREATE POLICY "reaction_boost_awards_select_self" ON reaction_boost_awards
  FOR SELECT USING (auth.uid() = user_id);

REVOKE INSERT, UPDATE, DELETE ON reaction_boost_awards FROM anon, authenticated;

CREATE OR REPLACE VIEW v_active_reaction_boosts
WITH (security_invoker = true)
AS
SELECT
  id,
  room_id,
  match_id,
  reaction,
  first_reward_coins,
  regular_reward_coins,
  max_awards,
  max_daily_user_coins,
  starts_at,
  ends_at,
  created_at
FROM reaction_boosts
WHERE is_active = true
  AND starts_at <= now()
  AND ends_at > now();

GRANT SELECT ON v_active_reaction_boosts TO anon, authenticated;

CREATE OR REPLACE FUNCTION award_reaction_boost_v1(
  p_boost_id uuid,
  p_message_id uuid,
  p_message_created_at timestamptz,
  p_user_id uuid,
  p_reaction text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_boost reaction_boosts%ROWTYPE;
  v_position int;
  v_award_id uuid := gen_random_uuid();
  v_coins int;
  v_daily_awarded int;
  v_cap_remaining int;
  v_balance_after bigint;
BEGIN
  SELECT *
    INTO v_boost
    FROM reaction_boosts
   WHERE id = p_boost_id
   FOR UPDATE;

  IF NOT FOUND OR NOT v_boost.is_active OR v_boost.starts_at > now()
     OR v_boost.ends_at <= now() THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'inactive');
  END IF;

  IF v_boost.reaction <> p_reaction THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'wrong_reaction');
  END IF;

  IF EXISTS (
    SELECT 1 FROM reaction_boost_awards
     WHERE boost_id = p_boost_id
       AND user_id = p_user_id
       AND message_id = p_message_id
  ) THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'already_awarded');
  END IF;

  SELECT count(*) + 1
    INTO v_position
    FROM reaction_boost_awards
   WHERE boost_id = p_boost_id;

  IF v_position > v_boost.max_awards THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'boost_full');
  END IF;

  SELECT coalesce(sum(coins_awarded), 0)::int
    INTO v_daily_awarded
    FROM reaction_boost_awards
   WHERE user_id = p_user_id
     AND created_at > now() - interval '24 hours';

  v_cap_remaining := v_boost.max_daily_user_coins - v_daily_awarded;
  IF v_cap_remaining <= 0 THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'daily_cap');
  END IF;

  v_coins := CASE
    WHEN v_position = 1 THEN v_boost.first_reward_coins
    ELSE v_boost.regular_reward_coins
  END;
  v_coins := LEAST(v_coins, v_cap_remaining);

  UPDATE profiles
     SET coins_balance = coins_balance + v_coins,
         lifetime_coins_earned = lifetime_coins_earned + v_coins
   WHERE id = p_user_id
   RETURNING coins_balance INTO v_balance_after;

  IF v_balance_after IS NULL THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'profile_not_found');
  END IF;

  INSERT INTO reaction_boost_awards (
    id,
    boost_id,
    message_id,
    message_created_at,
    room_id,
    user_id,
    reaction,
    position,
    coins_awarded
  ) VALUES (
    v_award_id,
    p_boost_id,
    p_message_id,
    p_message_created_at,
    v_boost.room_id,
    p_user_id,
    p_reaction,
    v_position,
    v_coins
  );

  INSERT INTO coin_transactions (
    user_id,
    amount,
    balance_after,
    reason,
    reference_id,
    metadata
  ) VALUES (
    p_user_id,
    v_coins,
    v_balance_after,
    'reaction_boost',
    v_award_id,
    jsonb_build_object(
      'boost_id', p_boost_id,
      'room_id', v_boost.room_id,
      'message_id', p_message_id,
      'position', v_position,
      'reaction', p_reaction
    )
  );

  RETURN jsonb_build_object(
    'awarded', true,
    'award_id', v_award_id,
    'boost_id', p_boost_id,
    'coins_awarded', v_coins,
    'position', v_position,
    'balance_after', v_balance_after
  );
END;
$$;

REVOKE ALL ON FUNCTION award_reaction_boost_v1(
  uuid, uuid, timestamptz, uuid, text
) FROM PUBLIC, anon, authenticated;

INSERT INTO feature_flags (key, value, description)
VALUES (
  'boost_reactions_now',
  '{"enabled":false}'::jsonb,
  'Admin orchestration flag for manually activated reaction boosts'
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
