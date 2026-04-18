-- Migration 0030: Logic Final Polish (Cashback + Social Mission)

-- 1. Updated Settlement RPC with 10% LOSS CASHBACK
CREATE OR REPLACE FUNCTION settle_prediction_v3(
  p_prediction_id uuid,
  p_status text,
  p_stake_coins int, -- Added for cashback calculation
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
BEGIN
  -- 1. Get prediction details and lock
  SELECT user_id INTO v_user_id FROM predictions WHERE id = p_prediction_id FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;

  -- 2. Update prediction status
  UPDATE predictions 
  SET status = p_status::prediction_status, 
      settled_at = now() 
  WHERE id = p_prediction_id;

  -- 3. [CASHBACK LOGIC] 10% Loss Cashback
  IF p_status = 'lost' AND p_stake_coins > 0 THEN
    v_cashback_amount := floor(p_stake_coins * 0.1); -- 10% cashback
  END IF;

  -- 4. Payout coins (Win or Cashback)
  IF p_payout_coins > 0 OR v_cashback_amount > 0 THEN
    UPDATE profiles SET coins = coins + p_payout_coins + v_cashback_amount WHERE id = v_user_id
    RETURNING coins INTO v_current_coins;

    IF p_payout_coins > 0 THEN
      INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
      VALUES (v_user_id, p_payout_coins, v_current_coins, 'prediction_win', p_prediction_id);
    END IF;

    IF v_cashback_amount > 0 THEN
      INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id, metadata)
      VALUES (v_user_id, v_cashback_amount, v_current_coins, 'pick_refund', p_prediction_id, '{"type": "cashback_10"}'::jsonb);
    END IF;
  END IF;

  -- 5. ALWAYS Award Participation XP
  UPDATE profiles SET xp = xp + GREATEST(p_xp_reward, 5) WHERE id = v_user_id;

  -- 6. Handle Streaks
  IF p_status = 'won' THEN
    UPDATE profiles SET streak_days = streak_days + 1 WHERE id = v_user_id AND last_login_at > now() - interval '24 hours';
  END IF;
END;
$$;

-- 2. Helper RPC for Social Share Activity
CREATE OR REPLACE FUNCTION track_share_activity(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  PERFORM track_activity(p_user_id, 'share_prediction', 1);
END;
$$;

-- 3. Seed Social Mission
INSERT INTO missions (code, type, name_fr, name_ar, name_en, description_fr, condition, reward_coins, reward_xp, sort_order) VALUES
(
  'daily_share', 'daily',
  'Ambassadeur Rivala', 'رئيس ريفالا', 'Rivala Ambassador',
  'Partage un prono sur WhatsApp ou Instagram',
  '{"action": "share_prediction", "count": 1}',
  50, 10, 0
)
ON CONFLICT (code) DO UPDATE SET 
  condition = EXCLUDED.condition,
  reward_coins = EXCLUDED.reward_coins;

-- Permissions
GRANT EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) TO authenticated;
GRANT EXECUTE ON FUNCTION track_share_activity(uuid) TO authenticated;
