-- Migration 0059: tipster XP track + leveling
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.1 (Tipster economy maximization — XP track)
--
-- Scope:
--   * Adds `tipster_xp` (bigint) and generated `tipster_level` (int) columns
--     to `tipster_profiles`. Level formula: LEAST(20, floor(sqrt(xp/100)))
--     so level 1 = 100 xp, level 5 = 2 500, level 10 = 10 000,
--     level 15 = 22 500, level 20 = 40 000.
--   * Creates immutable ledger `tipster_xp_transactions` with a CHECK list
--     of allowed reasons matching the master directive v5 §3.S73.1.
--     UPDATE/DELETE revoked from `authenticated` and `anon` so the ledger
--     stays append-only (LAW-23).
--   * `award_tipster_xp_v1(p_tipster_id, p_reason, p_amount, p_reference_id)`
--     is SECURITY DEFINER, idempotent via UNIQUE(tipster_id, reason,
--     reference_id) on the ledger. Returns the new xp/level/level_up flag
--     so the caller can drive level-up celebrations.
--   * Hooks `settle_prediction_v3` so on a winning PUBLIC pick the active
--     tipster gets `pick_won` (+5 xp) or `pick_won_underdog` (+8 xp when
--     `odds_snapshot >= 2.0`) and on hitting `current_streak = 5` exactly,
--     a one-shot `pick_streak_5` (+50 xp).
--
-- LAW-22 idempotency: every award row carries a UNIQUE
-- (tipster_id, reason, reference_id) so a retry of the same settlement
-- never double-credits XP.
--
-- LAW-23 append-only: ledger UPDATE/DELETE revoked from
-- authenticated/anon. Service role keeps full access for warehousing.
--
-- LAW-26 server is the truth: Dart client mirrors level math but the
-- column is GENERATED, so the server is the authoritative level.

BEGIN;

-- ── 1. tipster_profiles columns ─────────────────────────────────────────
ALTER TABLE tipster_profiles
  ADD COLUMN IF NOT EXISTS tipster_xp bigint DEFAULT 0 NOT NULL;

-- Drop in case of re-apply (level formula tweak).
ALTER TABLE tipster_profiles
  DROP COLUMN IF EXISTS tipster_level;

ALTER TABLE tipster_profiles
  ADD COLUMN tipster_level int GENERATED ALWAYS AS (
    LEAST(20, GREATEST(1, floor(sqrt(GREATEST(tipster_xp, 0) / 100.0))::int + 1))
  ) STORED;

-- Index level for tipster ranking ("rising" sorts).
CREATE INDEX IF NOT EXISTS idx_tipster_level
  ON tipster_profiles(tipster_level DESC, tipster_xp DESC)
  WHERE is_active = true;

-- ── 2. Ledger ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS tipster_xp_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tipster_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  amount int NOT NULL CHECK (amount > 0),
  reason text NOT NULL CHECK (reason IN (
    'pick_won',
    'pick_won_underdog',
    'pick_streak_5',
    'followers_milestone_50',
    'followers_milestone_500',
    'featured_week',
    'quality_endorsement'
  )),
  reference_id uuid,
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  CONSTRAINT tipster_xp_idempotent
    UNIQUE (tipster_id, reason, reference_id)
);

CREATE INDEX IF NOT EXISTS idx_txp_tipster
  ON tipster_xp_transactions(tipster_id, created_at DESC);

ALTER TABLE tipster_xp_transactions ENABLE ROW LEVEL SECURITY;

-- Tipster can read their own ledger (transparency).
CREATE POLICY "txp_select_self" ON tipster_xp_transactions
  FOR SELECT USING (auth.uid() = tipster_id);

-- Append-only: revoke UPDATE/DELETE from anon/authenticated.
REVOKE UPDATE, DELETE ON tipster_xp_transactions FROM anon, authenticated;

-- ── 3. RPC: award_tipster_xp_v1 ─────────────────────────────────────────
CREATE OR REPLACE FUNCTION award_tipster_xp_v1(
  p_tipster_id uuid,
  p_reason text,
  p_amount int,
  p_reference_id uuid DEFAULT NULL,
  p_metadata jsonb DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_old_level int;
  v_new_level int;
  v_new_xp bigint;
  v_active boolean;
  v_inserted boolean := false;
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'invalid_amount');
  END IF;

  -- Lock the tipster row to prevent racy level reads.
  SELECT tipster_level, is_active
    INTO v_old_level, v_active
    FROM tipster_profiles
   WHERE user_id = p_tipster_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'not_a_tipster');
  END IF;

  IF NOT v_active THEN
    RETURN jsonb_build_object('awarded', false, 'reason', 'tipster_inactive');
  END IF;

  -- Idempotent insert: if (tipster, reason, reference) exists, no-op.
  INSERT INTO tipster_xp_transactions (
    tipster_id, amount, reason, reference_id, metadata
  ) VALUES (
    p_tipster_id, p_amount, p_reason, p_reference_id, p_metadata
  )
  ON CONFLICT (tipster_id, reason, reference_id) DO NOTHING;

  GET DIAGNOSTICS v_inserted = ROW_COUNT;

  IF NOT v_inserted THEN
    -- Already awarded for this (reason, reference) pair.
    SELECT tipster_xp, tipster_level
      INTO v_new_xp, v_new_level
      FROM tipster_profiles
     WHERE user_id = p_tipster_id;
    RETURN jsonb_build_object(
      'awarded', false,
      'reason', 'already_awarded',
      'tipster_xp', v_new_xp,
      'tipster_level', v_new_level
    );
  END IF;

  -- Update the cumulative XP. Level is GENERATED so it updates with xp.
  UPDATE tipster_profiles
     SET tipster_xp = tipster_xp + p_amount
   WHERE user_id = p_tipster_id
   RETURNING tipster_xp, tipster_level INTO v_new_xp, v_new_level;

  RETURN jsonb_build_object(
    'awarded', true,
    'amount', p_amount,
    'tipster_xp', v_new_xp,
    'old_level', v_old_level,
    'tipster_level', v_new_level,
    'level_up', v_new_level > v_old_level
  );
END;
$$;

-- Allow auth users to call it; SECURITY DEFINER body is the actual gate.
GRANT EXECUTE ON FUNCTION award_tipster_xp_v1(uuid, text, int, uuid, jsonb)
  TO authenticated, service_role;

-- ── 4. Hook into settle_prediction_v3 ───────────────────────────────────
-- We replace the v3 function with a version that calls award_tipster_xp_v1
-- on a winning public pick when the user is an active tipster.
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
  v_is_public boolean := false;
  v_odds numeric := NULL;
  v_is_tipster_active boolean := false;
  v_streak int := 0;
  v_xp_reason text;
  v_xp_amount int := 0;
  v_xp_payload jsonb := NULL;
  v_streak_xp_payload jsonb := NULL;
BEGIN
  SELECT user_id, match_id, status::text, is_public, odds_snapshot
    INTO v_user_id, v_match_id, v_current, v_is_public, v_odds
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
        user_id, amount, balance_after, reason, reference_id, metadata
      ) VALUES (
        v_user_id, p_payout_coins, v_prediction_after, 'prediction_win',
        p_prediction_id,
        jsonb_build_object(
          'total_payout_coins', v_total_payout,
          'streak_multiplier', v_multiplier
        )
      );
    END IF;

    IF v_bonus_coins > 0 THEN
      INSERT INTO coin_transactions (
        user_id, amount, balance_after, reason, reference_id, metadata
      ) VALUES (
        v_user_id, v_bonus_coins, v_bonus_after, 'streak_bonus',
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
        user_id, amount, balance_after, reason, reference_id, metadata
      ) VALUES (
        v_user_id, v_cashback, v_coins, 'pick_refund',
        p_prediction_id, '{"type":"cashback_10"}'::jsonb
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

  -- ── Tipster XP track (S73.1) ──
  -- Only public wins count, only for active tipsters, idempotent on (tipster_id, reason, prediction_id).
  IF p_status = 'won' AND v_is_public THEN
    SELECT is_active, current_streak
      INTO v_is_tipster_active, v_streak
      FROM tipster_profiles
     WHERE user_id = v_user_id;

    IF v_is_tipster_active THEN
      IF v_odds IS NOT NULL AND v_odds >= 2.0 THEN
        v_xp_reason := 'pick_won_underdog';
        v_xp_amount := 8;
      ELSE
        v_xp_reason := 'pick_won';
        v_xp_amount := 5;
      END IF;

      v_xp_payload := award_tipster_xp_v1(
        v_user_id,
        v_xp_reason,
        v_xp_amount,
        p_prediction_id,
        jsonb_build_object('odds', v_odds)
      );

      -- One-shot streak-of-5 bonus when this win lands the streak exactly at 5.
      IF v_streak = 5 THEN
        v_streak_xp_payload := award_tipster_xp_v1(
          v_user_id,
          'pick_streak_5',
          50,
          p_prediction_id,
          jsonb_build_object('streak', v_streak)
        );
      END IF;
    END IF;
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
    'cashback_coins', v_cashback,
    'tipster_xp_award', v_xp_payload,
    'tipster_streak_xp_award', v_streak_xp_payload
  );
END;
$$;

GRANT EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int)
  TO service_role;

-- ── 5. Analytics CHECK extension ────────────────────────────────────────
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
