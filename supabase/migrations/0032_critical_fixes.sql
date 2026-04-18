-- Migration 0032: Critical fixes — Aligning Database with "The Truth"
-- Version: 1.0.1 (Post-Audit Fixes)
-- Date: 2026-04-18

BEGIN;

-- 1. [C-01] Rename profiles columns for consistency with RPCs and Flutter
-- Rename 'coins' to 'coins_balance'
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'profiles' AND column_name = 'coins') THEN
    ALTER TABLE profiles RENAME COLUMN coins TO coins_balance;
  END IF;
END $$;

-- 2. [C-03] Fix coin_transactions duplicate / text type issue
-- Ensure the reason column is using the enum type if it was created as text in 0001
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'coin_transactions' AND column_name = 'reason' AND data_type = 'text') THEN
    ALTER TABLE coin_transactions ALTER COLUMN reason TYPE coin_tx_reason USING reason::coin_tx_reason;
  END IF;
END $$;

-- 3. [H-05] Security: Revoke settlement and admin functions from authenticated users
-- These must only be called by Edge Functions via service_role
REVOKE EXECUTE ON FUNCTION settle_prediction_v2(uuid, text, int, int) FROM authenticated, anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) FROM authenticated, anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION refund_abandoned_predictions_v1() FROM authenticated, anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION earn_badge(uuid, text) FROM authenticated, anon, PUBLIC;
REVOKE EXECUTE ON FUNCTION update_user_stats(uuid) FROM authenticated, anon, PUBLIC;

GRANT EXECUTE ON FUNCTION settle_prediction_v2(uuid, text, int, int) TO service_role;
GRANT EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) TO service_role;
GRANT EXECUTE ON FUNCTION refund_abandoned_predictions_v1() TO service_role;
GRANT EXECUTE ON FUNCTION earn_badge(uuid, text) TO service_role;
GRANT EXECUTE ON FUNCTION update_user_stats(uuid) TO service_role;

-- 4. [H-06/C-01] Fix debit_coins_for_prediction to use 'coins_balance'
CREATE OR REPLACE FUNCTION debit_coins_for_prediction(
  p_user_id  uuid,
  p_amount   int,
  p_match_id uuid
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance       bigint;
  v_balance_after bigint;
BEGIN
  SELECT coins_balance INTO v_balance FROM profiles WHERE id = p_user_id FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'profile_not_found' USING ERRCODE = 'P0001';
  END IF;

  IF v_balance < p_amount THEN
    RAISE EXCEPTION 'insufficient_coins: balance=%, required=%', v_balance, p_amount USING ERRCODE = 'P0002';
  END IF;

  v_balance_after := v_balance - p_amount;

  UPDATE profiles SET coins_balance = v_balance_after, updated_at = now() WHERE id = p_user_id;

  RETURN v_balance_after;
END;
$$;

-- 5. [H-10] Fix settle_prediction_v3 with idempotent guard and coins_balance
CREATE OR REPLACE FUNCTION settle_prediction_v3(
  p_prediction_id uuid,
  p_status text,
  p_stake_coins int,
  p_payout_coins int,
  p_xp_reward int
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid;
  v_current_coins bigint;
  v_cashback_amount int := 0;
  v_current_status text;
BEGIN
  -- 1. Fetch and Lock prediction
  SELECT user_id, status::text INTO v_user_id, v_current_status
    FROM predictions
   WHERE id = p_prediction_id
     FOR UPDATE;

  IF NOT FOUND THEN RETURN; END IF;
  
  -- 2. Idempotent guard: only settle if pending
  IF v_current_status != 'pending' THEN RETURN; END IF;

  -- 3. Update status
  UPDATE predictions
     SET status = p_status::prediction_status,
         settled_at = now()
   WHERE id = p_prediction_id;

  -- 4. Calculate 10% cashback if lost (Rivala Protect)
  IF p_status = 'lost' AND p_stake_coins > 0 THEN
    v_cashback_amount := floor(p_stake_coins * 0.1);
  END IF;

  -- 5. Update wallet (coins_balance)
  IF p_payout_coins > 0 OR v_cashback_amount > 0 THEN
    UPDATE profiles
       SET coins_balance = coins_balance + p_payout_coins + v_cashback_amount
     WHERE id = v_user_id
    RETURNING coins_balance INTO v_current_coins;

    -- 6. Log transactions
    IF p_payout_coins > 0 THEN
      INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
      VALUES(v_user_id, p_payout_coins, v_current_coins, 'prediction_win', p_prediction_id);
    END IF;

    IF v_cashback_amount > 0 THEN
      INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id, metadata)
      VALUES(v_user_id, v_cashback_amount, v_current_coins, 'pick_refund', p_prediction_id, 
             '{"type":"cashback_10"}'::jsonb);
    END IF;
  END IF;

  -- 7. Grant XP
  UPDATE profiles
     SET xp = xp + GREATEST(p_xp_reward, 5),
         updated_at = now()
   WHERE id = v_user_id;

  -- 8. Refresh stats and potentially level up division
  PERFORM update_user_stats(v_user_id);

  -- 9. Achievements check
  IF p_status = 'won' THEN
    PERFORM earn_badge(v_user_id, 'first_win');
  END IF;
END;
$$;

-- 6. [H-09] Fix missing columns in matches table
ALTER TABLE matches
  ADD COLUMN IF NOT EXISTS home_team_logo text,
  ADD COLUMN IF NOT EXISTS away_team_logo text,
  ADD COLUMN IF NOT EXISTS home_external_id int,
  ADD COLUMN IF NOT EXISTS away_external_id int,
  ADD COLUMN IF NOT EXISTS league_logo text,
  ADD COLUMN IF NOT EXISTS api_league_id int,
  ADD COLUMN IF NOT EXISTS home_score_ht int,
  ADD COLUMN IF NOT EXISTS away_score_ht int;

-- 7. [H-08] Fix match_picks_aggregates PK (Allow multiple pick types per match)
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'match_picks_aggregates_pkey') THEN
    ALTER TABLE match_picks_aggregates DROP CONSTRAINT match_picks_aggregates_pkey;
  END IF;
END $$;
ALTER TABLE match_picks_aggregates ADD PRIMARY KEY (match_id, pick_type);

-- 8. [H-11] Fix RLS on predictions: allow public picks visibility
DROP POLICY IF EXISTS "Users can view own predictions" ON predictions;
CREATE POLICY "predictions_viewable_self_or_public"
  ON predictions FOR SELECT
  USING (auth.uid() = user_id OR is_public = true);

-- 9. [H-05] Fix update_user_stats to include 'icon' tier
CREATE OR REPLACE FUNCTION update_user_stats(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_win_count int;
  v_total_picks int;
  v_win_rate numeric(5,2);
  v_new_tier division_tier;
BEGIN
  -- 1. Calculate stats from settled predictions
  SELECT COUNT(*) FILTER (WHERE status = 'won'),
         COUNT(*)
    INTO v_win_count, v_total_picks
    FROM predictions
   WHERE user_id = p_user_id
     AND status IN ('won', 'lost');

  -- 2. Prevent division by zero
  v_win_rate := CASE 
    WHEN v_total_picks > 0 THEN (v_win_count::numeric / v_total_picks) * 100 
    ELSE 0 
  END;

  -- 3. Determine new tier based on merit (blueprint alignment)
  -- Icon: 300+ wins AND 60%+ win rate
  -- Legend: 150+ wins AND 55%+ win rate
  -- Elite: 75+ wins AND 50%+ win rate
  -- Ultra: 35+ wins AND 45%+ win rate
  -- Captain: 15+ wins AND 40%+ win rate
  -- Starter: 5+ wins AND 30%+ win rate
  IF v_win_count >= 300 AND v_win_rate >= 60 THEN
    v_new_tier := 'icon';
  ELSIF v_win_count >= 150 AND v_win_rate >= 55 THEN
    v_new_tier := 'legend';
  ELSIF v_win_count >= 75 AND v_win_rate >= 50 THEN
    v_new_tier := 'elite';
  ELSIF v_win_count >= 35 AND v_win_rate >= 45 THEN
    v_new_tier := 'ultra';
  ELSIF v_win_count >= 15 AND v_win_rate >= 40 THEN
    v_new_tier := 'captain';
  ELSIF v_win_count >= 5 AND v_win_rate >= 30 THEN
    v_new_tier := 'starter';
  ELSE
    v_new_tier := 'rookie';
  END IF;

  -- 4. Update profile
  UPDATE profiles
     SET division = v_new_tier,
         updated_at = now()
   WHERE id = p_user_id;

  -- 5. Trigger badges (idempotent via earn_badge)
  IF v_new_tier = 'starter' THEN PERFORM earn_badge(p_user_id, 'div_starter'); END IF;
  IF v_new_tier = 'captain' THEN PERFORM earn_badge(p_user_id, 'div_captain'); END IF;
  IF v_new_tier = 'ultra'   THEN PERFORM earn_badge(p_user_id, 'div_ultra');   END IF;
  IF v_new_tier = 'elite'   THEN PERFORM earn_badge(p_user_id, 'div_elite');   END IF;
  IF v_new_tier = 'legend'  THEN PERFORM earn_badge(p_user_id, 'div_legend');  END IF;
  IF v_new_tier = 'icon'    THEN PERFORM earn_badge(p_user_id, 'div_icon');    END IF;
END;
$$;

COMMIT;
