-- Migration 0056: Streak multipliers for prediction win rewards

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE 'streak_bonus';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS streak_multipliers_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  prediction_id uuid NOT NULL REFERENCES predictions(id) ON DELETE CASCADE,
  match_id uuid REFERENCES matches(id) ON DELETE SET NULL,
  base_coins int NOT NULL CHECK (base_coins >= 0),
  bonus_coins int NOT NULL CHECK (bonus_coins >= 0),
  multiplier numeric(4,2) NOT NULL CHECK (multiplier >= 1 AND multiplier <= 2.5),
  modifiers jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(prediction_id)
);

CREATE INDEX IF NOT EXISTS idx_streak_multipliers_user_created
  ON streak_multipliers_log(user_id, created_at DESC);

ALTER TABLE streak_multipliers_log ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "streak_multipliers_select_self" ON streak_multipliers_log;
CREATE POLICY "streak_multipliers_select_self" ON streak_multipliers_log
  FOR SELECT USING (auth.uid() = user_id);

REVOKE INSERT, UPDATE, DELETE ON streak_multipliers_log FROM anon, authenticated;

CREATE OR REPLACE FUNCTION calculate_streak_multiplier_v1(
  p_user_id uuid,
  p_match_id uuid DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_login_streak int := 0;
  v_quiz_streak int := 0;
  v_multiplier numeric := 1;
  v_login_multiplier numeric := 1;
  v_login_code text;
  v_modifiers jsonb := '[]'::jsonb;
  v_wc_flag text := 'false';
  v_wc_active boolean := false;
  v_match_has_morocco boolean := false;
  v_match_names text := '';
BEGIN
  SELECT
    coalesce(streak_days, 0),
    coalesce(streak_quiz_days, 0)
  INTO v_login_streak, v_quiz_streak
  FROM profiles
  WHERE id = p_user_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('multiplier', 1, 'modifiers', '[]'::jsonb);
  END IF;

  IF v_login_streak >= 100 THEN
    v_login_multiplier := 1.5;
    v_login_code := 'login_100';
  ELSIF v_login_streak >= 30 THEN
    v_login_multiplier := 1.2;
    v_login_code := 'login_30';
  ELSIF v_login_streak >= 7 THEN
    v_login_multiplier := 1.1;
    v_login_code := 'login_7';
  END IF;

  IF v_login_multiplier > 1 THEN
    v_multiplier := v_multiplier + (v_login_multiplier - 1);
    v_modifiers := v_modifiers || jsonb_build_array(
      jsonb_build_object('code', v_login_code, 'multiplier', v_login_multiplier)
    );
  END IF;

  IF v_quiz_streak >= 7 THEN
    v_multiplier := v_multiplier + 0.05;
    v_modifiers := v_modifiers || jsonb_build_array(
      jsonb_build_object('code', 'quiz_7', 'multiplier', 1.05)
    );
  END IF;

  SELECT lower(trim(both '"' from value::text))
    INTO v_wc_flag
    FROM feature_flags
   WHERE key = 'wc2026_mode'
     AND is_active = true;

  v_wc_active := v_wc_flag IN ('true', '1', 'yes');

  IF v_wc_active AND p_match_id IS NOT NULL THEN
    SELECT lower(concat_ws(
      ' ',
      home_team_name,
      away_team_name,
      home_team_name_en,
      away_team_name_en,
      home_team_name_fr,
      away_team_name_fr
    ))
    INTO v_match_names
    FROM matches
    WHERE id = p_match_id;

    v_match_has_morocco :=
      v_match_names LIKE '%morocco%' OR v_match_names LIKE '%maroc%';

    IF v_match_has_morocco THEN
      v_multiplier := v_multiplier + 1;
      v_modifiers := v_modifiers || jsonb_build_array(
        jsonb_build_object('code', 'wc_morocco', 'multiplier', 2)
      );
    END IF;
  END IF;

  v_multiplier := LEAST(v_multiplier, 2.5);

  RETURN jsonb_build_object(
    'multiplier', v_multiplier,
    'modifiers', v_modifiers
  );
END;
$$;

CREATE OR REPLACE FUNCTION apply_streak_bonus_v1(
  p_prediction_id uuid,
  p_user_id uuid,
  p_match_id uuid,
  p_base_payout_coins int
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_payload jsonb;
  v_multiplier numeric := 1;
  v_modifiers jsonb := '[]'::jsonb;
  v_bonus int := 0;
BEGIN
  IF p_base_payout_coins <= 0 THEN
    RETURN jsonb_build_object(
      'multiplier', 1,
      'bonus_coins', 0,
      'modifiers', '[]'::jsonb
    );
  END IF;

  v_payload := calculate_streak_multiplier_v1(p_user_id, p_match_id);
  v_multiplier := coalesce((v_payload->>'multiplier')::numeric, 1);
  v_modifiers := coalesce(v_payload->'modifiers', '[]'::jsonb);
  v_bonus := GREATEST(
    floor((p_base_payout_coins::numeric * v_multiplier) - p_base_payout_coins)::int,
    0
  );

  INSERT INTO streak_multipliers_log (
    user_id,
    prediction_id,
    match_id,
    base_coins,
    bonus_coins,
    multiplier,
    modifiers
  ) VALUES (
    p_user_id,
    p_prediction_id,
    p_match_id,
    p_base_payout_coins,
    v_bonus,
    v_multiplier,
    v_modifiers
  )
  ON CONFLICT (prediction_id) DO NOTHING;

  RETURN jsonb_build_object(
    'multiplier', v_multiplier,
    'bonus_coins', v_bonus,
    'modifiers', v_modifiers
  );
END;
$$;

DROP FUNCTION IF EXISTS settle_prediction_v3(uuid, text, int, int, int);

CREATE OR REPLACE FUNCTION settle_prediction_v3(
  p_prediction_id uuid,
  p_status text,
  p_stake_coins int,
  p_payout_coins int,
  p_xp_reward int
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid;
  v_match_id uuid;
  v_coins bigint;
  v_cashback int := 0;
  v_current text;
  v_bonus_payload jsonb := '{}'::jsonb;
  v_bonus_coins int := 0;
  v_total_payout int := 0;
  v_multiplier numeric := 1;
  v_modifiers jsonb := '[]'::jsonb;
  v_balance_before bigint;
  v_prediction_after bigint;
  v_bonus_after bigint;
BEGIN
  SELECT user_id, match_id, status::text
    INTO v_user_id, v_match_id, v_current
    FROM predictions
   WHERE id = p_prediction_id
   FOR UPDATE;

  IF NOT FOUND OR v_current != 'pending' THEN
    RETURN jsonb_build_object('settled', false, 'reason', 'not_pending');
  END IF;

  UPDATE predictions
     SET status = p_status::prediction_status,
         settled_at = now()
   WHERE id = p_prediction_id;

  IF p_status = 'lost' AND p_stake_coins > 0 THEN
    v_cashback := floor(p_stake_coins * 0.1);
  END IF;

  IF p_status = 'won' AND p_payout_coins > 0 THEN
    v_bonus_payload := apply_streak_bonus_v1(
      p_prediction_id,
      v_user_id,
      v_match_id,
      p_payout_coins
    );
    v_bonus_coins := coalesce((v_bonus_payload->>'bonus_coins')::int, 0);
    v_multiplier := coalesce((v_bonus_payload->>'multiplier')::numeric, 1);
    v_modifiers := coalesce(v_bonus_payload->'modifiers', '[]'::jsonb);
  END IF;

  v_total_payout := p_payout_coins + v_bonus_coins;

  IF v_total_payout > 0 OR v_cashback > 0 THEN
    UPDATE profiles
       SET coins_balance = coins_balance + v_total_payout + v_cashback,
           lifetime_coins_earned = lifetime_coins_earned + v_total_payout
     WHERE id = v_user_id
     RETURNING coins_balance INTO v_coins;

    v_balance_before := v_coins - v_total_payout - v_cashback;
    v_prediction_after := v_balance_before + p_payout_coins;
    v_bonus_after := v_prediction_after + v_bonus_coins;

    IF p_payout_coins > 0 THEN
      INSERT INTO coin_transactions (
        user_id,
        amount,
        balance_after,
        reason,
        reference_id,
        metadata
      ) VALUES (
        v_user_id,
        p_payout_coins,
        v_prediction_after,
        'prediction_win',
        p_prediction_id,
        jsonb_build_object(
          'total_payout_coins', v_total_payout,
          'streak_multiplier', v_multiplier
        )
      );
    END IF;

    IF v_bonus_coins > 0 THEN
      INSERT INTO coin_transactions (
        user_id,
        amount,
        balance_after,
        reason,
        reference_id,
        metadata
      ) VALUES (
        v_user_id,
        v_bonus_coins,
        v_bonus_after,
        'streak_bonus',
        p_prediction_id,
        jsonb_build_object(
          'base_coins', p_payout_coins,
          'multiplier', v_multiplier,
          'modifiers', v_modifiers
        )
      );
    END IF;

    IF v_cashback > 0 THEN
      INSERT INTO coin_transactions (
        user_id,
        amount,
        balance_after,
        reason,
        reference_id,
        metadata
      ) VALUES (
        v_user_id,
        v_cashback,
        v_coins,
        'pick_refund',
        p_prediction_id,
        '{"type":"cashback_10"}'::jsonb
      );
    END IF;
  END IF;

  UPDATE profiles
     SET xp = xp + GREATEST(p_xp_reward, 5)
   WHERE id = v_user_id;

  PERFORM update_user_stats(v_user_id);
  IF p_status = 'won' THEN
    PERFORM earn_badge(v_user_id, 'first_win');
  END IF;

  RETURN jsonb_build_object(
    'settled', true,
    'status', p_status,
    'prediction_id', p_prediction_id,
    'base_payout_coins', p_payout_coins,
    'bonus_coins', v_bonus_coins,
    'total_payout_coins', v_total_payout,
    'multiplier', v_multiplier,
    'modifiers', v_modifiers,
    'cashback_coins', v_cashback
  );
END;
$$;

REVOKE ALL ON FUNCTION calculate_streak_multiplier_v1(uuid, uuid)
  FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION apply_streak_bonus_v1(uuid, uuid, uuid, int)
  FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION settle_prediction_v3(uuid, text, int, int, int)
  FROM PUBLIC, authenticated, anon;

GRANT EXECUTE ON FUNCTION calculate_streak_multiplier_v1(uuid, uuid)
  TO service_role;
GRANT EXECUTE ON FUNCTION apply_streak_bonus_v1(uuid, uuid, uuid, int)
  TO service_role;
GRANT EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int)
  TO service_role;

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
    'streak.multiplier_badge_tapped',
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
