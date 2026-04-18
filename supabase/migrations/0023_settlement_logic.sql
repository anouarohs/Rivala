-- Migration 0023: Settlement Logic & Refined Divisions
-- Refines division criteria and adds transaction-safe payout logic

-- 1. Refined Division Logic (Activity + Performance)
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
  -- Aggregate stats
  SELECT 
    COUNT(*) FILTER (WHERE status = 'won'),
    COUNT(*)
  INTO v_win_count, v_total_picks
  FROM predictions
  WHERE user_id = p_user_id AND status IN ('won','lost');

  IF v_total_picks > 0 THEN
    v_win_rate := (v_win_count::numeric / v_total_picks::numeric) * 100;
  ELSE
    v_win_rate := 0;
  END IF;

  -- Logic: Performance Gate + Activity Threshold
  -- Legend: 150+ Wins AND 55%+ WR
  -- Elite: 75+ Wins AND 50%+ WR
  -- Ultra: 35+ Wins AND 45%+ WR
  -- Captain: 15+ Wins AND 40%+ WR
  -- Starter: 5+ Wins AND 30%+ WR
  
  IF v_win_count >= 150 AND v_win_rate >= 55 THEN v_new_tier := 'legend';
  ELSIF v_win_count >= 75 AND v_win_rate >= 50 THEN v_new_tier := 'elite';
  ELSIF v_win_count >= 35 AND v_win_rate >= 45 THEN v_new_tier := 'ultra';
  ELSIF v_win_count >= 15 AND v_win_rate >= 40 THEN v_new_tier := 'captain';
  ELSIF v_win_count >= 5 AND v_win_rate >= 30 THEN v_new_tier := 'starter';
  ELSE v_new_tier := 'rookie';
  END IF;

  UPDATE profiles
  SET 
    division = v_new_tier,
    updated_at = now()
  WHERE id = p_user_id;

  -- Division badges (internal call to earn_badge)
  IF v_new_tier = 'starter' THEN PERFORM earn_badge(p_user_id, 'div_starter'); END IF;
  IF v_new_tier = 'captain' THEN PERFORM earn_badge(p_user_id, 'div_captain'); END IF;
  IF v_new_tier = 'ultra' THEN PERFORM earn_badge(p_user_id, 'div_ultra'); END IF;
  IF v_new_tier = 'elite' THEN PERFORM earn_badge(p_user_id, 'div_elite'); END IF;
  IF v_new_tier = 'legend' THEN PERFORM earn_badge(p_user_id, 'div_legend'); END IF;
END;
$$;

-- 2. Secure Settlement RPC
-- Intended to be called by the settle-predictions Edge Function
CREATE OR REPLACE FUNCTION settle_prediction(
  p_prediction_id uuid,
  p_status prediction_status, -- 'won', 'lost', 'void'
  p_payout_coins int DEFAULT 0,
  p_xp_reward int DEFAULT 0
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid;
  v_current_coins bigint;
  v_reason coin_tx_reason;
  v_xp_reason xp_tx_reason;
BEGIN
  -- 1. Get prediction & Lock row
  SELECT user_id INTO v_user_id FROM predictions WHERE id = p_prediction_id FOR UPDATE;
  
  -- 2. Update prediction status
  UPDATE predictions 
  SET 
    status = p_status, 
    settled_at = now() 
  WHERE id = p_prediction_id;

  -- 3. Handle Coins
  IF p_payout_coins > 0 THEN
    v_reason := CASE 
      WHEN p_status = 'won' THEN 'prediction_win'::coin_tx_reason 
      ELSE 'pick_refund'::coin_tx_reason 
    END;

    UPDATE profiles 
    SET 
      coins = coins + p_payout_coins,
      lifetime_coins_earned = CASE WHEN p_status = 'won' THEN lifetime_coins_earned + p_payout_coins ELSE lifetime_coins_earned END
    WHERE id = v_user_id 
    RETURNING coins INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, p_payout_coins, v_current_coins, v_reason, p_prediction_id);
  END IF;

  -- 4. Handle XP
  IF p_xp_reward > 0 THEN
    v_xp_reason := 'prediction_correct'::xp_tx_reason;
    
    UPDATE profiles SET xp = xp + p_xp_reward WHERE id = v_user_id;
    
    -- Potential: Log XP transaction if table exists
  END IF;

  -- 5. Trigger Stats update
  PERFORM update_user_stats(v_user_id);

  -- 6. Check for First Win badge
  IF p_status = 'won' THEN
    PERFORM earn_badge(v_user_id, 'first_win');
  END IF;
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION settle_prediction(uuid, prediction_status, int, int) TO service_role;
