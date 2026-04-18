-- Migration 0024: Quiz Submission Logic
-- Handles secure validation and payouts for football quizzes

CREATE OR REPLACE FUNCTION submit_quiz_answers(
  p_quiz_id uuid,
  p_answers jsonb -- Format: {"0": 1, "1": 0, ...} (index: option_index)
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
  -- 1. Check if user already completed this quiz
  IF EXISTS (SELECT 1 FROM quiz_answers WHERE quiz_id = p_quiz_id AND user_id = v_user_id) THEN
    RAISE EXCEPTION 'Quiz already completed';
  END IF;

  -- 2. Fetch quiz details
  SELECT * INTO v_quiz FROM quizzes WHERE id = p_quiz_id AND is_active = true;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Quiz not found or inactive';
  END IF;

  -- 3. Validate Timing
  IF v_quiz.available_from > now() OR (v_quiz.available_until IS NOT NULL AND v_quiz.available_until < now()) THEN
    RAISE EXCEPTION 'Quiz is not currently available';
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
    -- Recalculate division implicitly if needed (or via trigger)
  END IF;

  -- 8. Record Completion
  INSERT INTO quiz_answers (quiz_id, user_id, answers, score, max_score, coins_rewarded, xp_rewarded)
  VALUES (p_quiz_id, v_user_id, p_answers, v_score, v_total_questions, v_coins_reward, v_xp_reward);

  -- 9. Trigger activity event
  IF v_score = v_total_questions THEN
    INSERT INTO activity_events (type, user_id, metadata)
    VALUES ('quiz_perfect', v_user_id, jsonb_build_object('quiz_id', p_quiz_id, 'score', v_score));
  END IF;

  RETURN json_build_object(
    'score', v_score,
    'total', v_total_questions,
    'coins_rewarded', v_coins_reward,
    'xp_rewarded', v_xp_reward
  );
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION submit_quiz_answers(uuid, jsonb) TO authenticated;
