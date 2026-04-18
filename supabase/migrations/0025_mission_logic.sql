-- Migration 0025: Mission Logic & Activity Tracking
-- Automates mission progress updates when key actions occur

-- 1. Helper: Get Current Period Key
CREATE OR REPLACE FUNCTION get_period_key(p_type text) 
RETURNS text AS $$
BEGIN
  IF p_type = 'daily' THEN
    RETURN to_char(now(), 'YYYY-MM-DD');
  ELSIF p_type = 'weekly' THEN
    RETURN to_char(now(), 'IYYY-"W"IW'); -- e.g. 2026-W16
  ELSE
    RETURN 'permanent';
  END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- 2. Activity Tracking Function
-- Called by triggers or other RPCs
CREATE OR REPLACE FUNCTION track_activity(
  p_user_id uuid,
  p_action_code text, -- e.g. 'predict', 'message', 'follow'
  p_amount int DEFAULT 1
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mission record;
  v_period_key text;
BEGIN
  -- Find active missions matching this action
  FOR v_mission IN (
    SELECT id, type, condition->>'count' as target_count 
    FROM missions 
    WHERE is_active = true 
    AND condition->>'action' = p_action_code
  ) LOOP
    v_period_key := get_period_key(v_mission.type);

    INSERT INTO user_mission_progress (user_id, mission_id, period_key, target, progress)
    VALUES (p_user_id, v_mission.id, v_period_key, (v_mission.target_count)::int, p_amount)
    ON CONFLICT (user_id, mission_id, period_key) 
    DO UPDATE SET 
      progress = LEAST(user_mission_progress.target, user_mission_progress.progress + p_amount),
      is_completed = CASE 
        WHEN user_mission_progress.progress + p_amount >= user_mission_progress.target THEN true 
        ELSE user_mission_progress.is_completed 
      END,
      completed_at = CASE 
        WHEN user_mission_progress.progress + p_amount >= user_mission_progress.target AND NOT user_mission_progress.is_completed THEN now() 
        ELSE user_mission_progress.completed_at 
      END;
  END LOOP;
END;
$$;

-- 3. Triggers for Automatic Tracking

-- [A] Predictions
CREATE OR REPLACE FUNCTION trg_track_prediction()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM track_activity(new.user_id, 'predict');
  RETURN new;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_prediction_placed
  AFTER INSERT ON predictions
  FOR EACH ROW EXECUTE FUNCTION trg_track_prediction();

-- [B] Chat Messages
CREATE OR REPLACE FUNCTION trg_track_message()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM track_activity(new.user_id, 'message');
  RETURN new;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_message_sent
  AFTER INSERT ON chat_messages
  FOR EACH ROW EXECUTE FUNCTION trg_track_message();

-- [C] Tipster Follows
CREATE OR REPLACE FUNCTION trg_track_follow()
RETURNS TRIGGER AS $$
BEGIN
  PERFORM track_activity(new.user_id, 'follow');
  RETURN new;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_tipster_followed
  AFTER INSERT ON tipster_follows
  FOR EACH ROW EXECUTE FUNCTION trg_track_follow();

-- 4. Reward Claim RPC
CREATE OR REPLACE FUNCTION claim_mission_reward(
  p_mission_id uuid,
  p_period_key text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_progress record;
  v_mission record;
  v_current_coins bigint;
BEGIN
  -- 1. Check progress
  SELECT * INTO v_progress 
  FROM user_mission_progress 
  WHERE user_id = v_user_id 
  AND mission_id = p_mission_id 
  AND period_key = p_period_key 
  FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'Mission progress not found'; END IF;
  IF NOT v_progress.is_completed THEN RAISE EXCEPTION 'Mission not completed'; END IF;
  IF v_progress.coins_claimed THEN RAISE EXCEPTION 'Reward already claimed'; END IF;

  -- 2. Fetch mission rewards
  SELECT * INTO v_mission FROM missions WHERE id = p_mission_id;

  -- 3. Payout Coins
  IF v_mission.reward_coins > 0 THEN
    UPDATE profiles SET coins = coins + v_mission.reward_coins WHERE id = v_user_id
    RETURNING coins INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, v_mission.reward_coins, v_current_coins, 'mission_reward', v_progress.id);
  END IF;

  -- 4. Payout XP
  IF v_mission.reward_xp > 0 THEN
    UPDATE profiles SET xp = xp + v_mission.reward_xp WHERE id = v_user_id;
  END IF;

  -- 5. Payout Badge (Optional)
  IF v_mission.reward_badge_id IS NOT NULL THEN
    PERFORM earn_badge(v_user_id, (SELECT code FROM badges WHERE id = v_mission.reward_badge_id));
  END IF;

  -- 6. Mark as claimed
  UPDATE user_mission_progress SET coins_claimed = true WHERE id = v_progress.id;

  RETURN json_build_object(
    'coins_rewarded', v_mission.reward_coins,
    'xp_rewarded', v_mission.reward_xp
  );
END;
$$;

-- 5. Helper RPC for UI
CREATE OR REPLACE FUNCTION get_missions_with_progress_v1(
  p_user_id uuid,
  p_period_key text
)
RETURNS TABLE (
  id uuid,
  code text,
  type text,
  name_fr text,
  name_ar text,
  description_fr text,
  condition jsonb,
  reward_coins int,
  reward_xp int,
  progress int,
  target int,
  is_completed boolean,
  coins_claimed boolean,
  period_key text
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    m.id, m.code, m.type, m.name_fr, m.name_ar, m.description_fr, 
    m.condition, m.reward_coins, m.reward_xp,
    COALESCE(ump.progress, 0) as progress,
    COALESCE(ump.target, (m.condition->>'count')::int) as target,
    COALESCE(ump.is_completed, false) as is_completed,
    COALESCE(ump.coins_claimed, false) as coins_claimed,
    p_period_key as period_key
  FROM missions m
  LEFT JOIN user_mission_progress ump ON 
    ump.mission_id = m.id AND 
    ump.user_id = p_user_id AND 
    ump.period_key = p_period_key
  WHERE m.is_active = true
  ORDER BY m.sort_order ASC;
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION claim_mission_reward(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION get_missions_with_progress_v1(uuid, text) TO authenticated;
