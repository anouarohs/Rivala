-- Migration 0029: Logic Refinements (Refunds, XP, Quiz Limits, Mission Sorting)

-- 1. Refined Mission Progress Retrieval (Sorting completed at bottom)
CREATE OR REPLACE FUNCTION get_missions_with_progress_v2(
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
  ORDER BY 
    COALESCE(ump.is_completed, false) ASC, -- Completed last
    m.sort_order ASC;
END;
$$;

-- 2. Enhanced Quiz Logic: 1 Quiz Per 24h Limit
CREATE OR REPLACE FUNCTION submit_quiz_answers_v2(
  p_quiz_id uuid,
  p_answers jsonb
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_quiz record;
  v_correct_count int := 0;
  v_total_questions int;
  v_score int;
  v_coins_reward int := 0;
  v_xp_reward int := 0;
  v_current_coins bigint;
  v_question_idx int;
  v_user_answer int;
  v_correct_answer int;
BEGIN
  -- [NEW] GLOBAL 24h LIMIT CHECK
  IF EXISTS (
    SELECT 1 FROM quiz_answers 
    WHERE user_id = v_user_id 
    AND created_at > now() - interval '24 hours'
  ) THEN
    RAISE EXCEPTION 'Tu ne peux faire qu''un seul quiz toutes les 24 heures. Reviens plus tard !';
  END IF;

  -- 1. Check if user already completed THIS specific quiz (Redundant but safe)
  IF EXISTS (SELECT 1 FROM quiz_answers WHERE quiz_id = p_quiz_id AND user_id = v_user_id) THEN
    RAISE EXCEPTION 'Quiz déjà complété';
  END IF;

  -- 2. Fetch quiz details
  SELECT * INTO v_quiz FROM quizzes WHERE id = p_quiz_id AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'Quiz introuvable ou inactif'; END IF;

  -- 3. Validate Timing
  IF v_quiz.available_from > now() OR (v_quiz.available_until IS NOT NULL AND v_quiz.available_until < now()) THEN
    RAISE EXCEPTION 'Ce quiz n''est plus disponible';
  END IF;

  -- 4. Calculate Score
  v_total_questions := jsonb_array_length(v_quiz.payload->'questions');
  
  FOR v_question_idx IN 0..(v_total_questions - 1) LOOP
    v_user_answer := (p_answers->>v_question_idx::text)::int;
    v_correct_answer := (v_quiz.payload->'questions'->v_question_idx->>'correct')::int;
    
    IF v_user_answer = v_correct_answer THEN
      v_correct_count := v_correct_count + 1;
    END IF;
  END LOOP;

  v_score := v_correct_count;

  -- 5. Determine Rewards
  IF v_score = v_total_questions THEN
    v_coins_reward := v_quiz.reward_perfect_coins;
  ELSIF v_score >= (v_total_questions / 2.0) THEN
    v_coins_reward := v_quiz.reward_partial_coins;
  ELSIF v_score > 0 THEN
    v_coins_reward := v_quiz.reward_minimal_coins;
  ELSE
    v_coins_reward := v_quiz.reward_zero_coins;
  END IF;

  v_xp_reward := v_quiz.reward_xp;

  -- 6. Payout Coins
  IF v_coins_reward > 0 THEN
    UPDATE profiles SET coins = coins + v_coins_reward WHERE id = v_user_id
    RETURNING coins INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, v_coins_reward, v_current_coins, 'quiz_reward', p_quiz_id);
  END IF;

  -- 7. Payout XP
  IF v_xp_reward > 0 THEN
    UPDATE profiles SET xp = xp + v_xp_reward WHERE id = v_user_id;
  END IF;

  -- 8. Record Completion
  INSERT INTO quiz_answers (quiz_id, user_id, answers, score, max_score, coins_rewarded, xp_rewarded)
  VALUES (p_quiz_id, v_user_id, p_answers, v_score, v_total_questions, v_coins_reward, v_xp_reward);

  RETURN json_build_object(
    'score', v_score,
    'total', v_total_questions,
    'coins_rewarded', v_coins_reward,
    'xp_rewarded', v_xp_reward
  );
END;
$$;

-- 3. Refund Logic: Postponed/Cancelled Match Policy (> 24h)
CREATE OR REPLACE FUNCTION refund_abandoned_predictions_v1()
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_count int := 0;
  v_pred record;
  v_current_coins bigint;
BEGIN
  FOR v_pred IN (
    SELECT p.id, p.user_id, p.stake_coins, m.status as match_status
    FROM predictions p
    JOIN matches m ON p.match_id = m.id
    WHERE p.status = 'pending'
    AND m.status IN ('cancelled', 'postponed')
    AND m.kickoff_at < now() - interval '24 hours'
  ) LOOP
    -- 1. Refund Coins
    UPDATE profiles SET coins = coins + v_pred.stake_coins WHERE id = v_pred.user_id
    RETURNING coins INTO v_current_coins;

    -- 2. Log Transaction
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_pred.user_id, v_pred.stake_coins, v_current_coins, 'pick_refund', v_pred.id);

    -- 3. Mark Prediction as Void
    UPDATE predictions SET status = 'void', settled_at = now() WHERE id = v_pred.id;

    v_count := v_count + 1;
  END LOOP;

  RETURN json_build_object('refunded_count', v_count);
END;
$$;

-- 4. Participation XP Adjustment
-- We update settle_prediction to ensure 5 XP for loss (participation)
-- and 25 XP for win.
CREATE OR REPLACE FUNCTION settle_prediction_v2(
  p_prediction_id uuid,
  p_status text,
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
BEGIN
  -- 1. Get prediction details and lock
  SELECT user_id INTO v_user_id FROM predictions WHERE id = p_prediction_id FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;

  -- 2. Update prediction status
  UPDATE predictions 
  SET status = p_status::prediction_status, 
      settled_at = now() 
  WHERE id = p_prediction_id;

  -- 3. Payout coins if won
  IF p_payout_coins > 0 THEN
    UPDATE profiles SET coins = coins + p_payout_coins WHERE id = v_user_id
    RETURNING coins INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, p_payout_coins, v_current_coins, 'prediction_win', p_prediction_id);
  END IF;

  -- 4. ALWAYS Award Participation XP
  -- Even if p_xp_reward is low, we ensure at least a base for participation
  UPDATE profiles SET xp = xp + GREATEST(p_xp_reward, 5) WHERE id = v_user_id;

  -- 5. Handle Streaks (Basic logic)
  IF p_status = 'won' THEN
    UPDATE profiles SET streak_days = streak_days + 1 WHERE id = v_user_id AND last_login_at > now() - interval '24 hours';
  END IF;
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION get_missions_with_progress_v2(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION submit_quiz_answers_v2(uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION refund_abandoned_predictions_v1() TO authenticated;
GRANT EXECUTE ON FUNCTION settle_prediction_v2(uuid, text, int, int) TO authenticated;
