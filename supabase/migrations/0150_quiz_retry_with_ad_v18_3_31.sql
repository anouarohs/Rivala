-- ════════════════════════════════════════════════════════════════════════
-- 0150 — B11 quiz retry: "▶ ad → retry a missed question at half credit"
--        (v18.3.31, last count-based ad slot)
-- ════════════════════════════════════════════════════════════════════════
-- DESIGN VALIDATED AGAINST THE REAL SCHEMA (per the sprint brief):
-- quiz rewards are TIER-based (perfect / partial >=50% / minimal >0 / zero
-- from quizzes.reward_*_coins — 0033:113-116), aggregated in ONE quiz_answers
-- row (answers jsonb + score + coins_rewarded). No per-question attempt table
-- is needed: turning one wrong answer correct = recompute the tier at score+1
-- and credit HALF the tier delta. If score+1 doesn't cross a tier boundary the
-- delta is 0 → we return no_gain WITHOUT consuming the ad bonus or the retry
-- (the client should pre-check the boundary and not even offer the ad).
--
-- Guards: one retry per quiz session (quiz_answers.retried), daily cap via
-- try_consume_ad_game_bonus('quiz_retry', ad_quiz_retry_cap=1, 0136), the
-- retried question must have been answered WRONG, and the new answer must be
-- correct. Credit flows through credit_coins ('quiz_reward' → auto-mined).
-- LAW-06 append-only.
-- ════════════════════════════════════════════════════════════════════════

ALTER TABLE quiz_answers
  ADD COLUMN IF NOT EXISTS retried boolean NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION quiz_retry_with_ad(
  p_quiz_id uuid,
  p_question_idx int,
  p_answer int
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id     uuid := auth.uid();
  v_row         record;
  v_quiz        record;
  v_total       int;
  v_stored      int;
  v_correct     int;
  v_old_reward  int;
  v_new_reward  int;
  v_half_delta  int;
  v_cap         int;
  v_granted     boolean;
  v_new_balance bigint;
  v_new_answers jsonb;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized quiz retry';
  END IF;

  SELECT * INTO v_row
    FROM quiz_answers
   WHERE quiz_id = p_quiz_id AND user_id = v_user_id
   FOR UPDATE;
  IF NOT FOUND THEN
    RETURN json_build_object('success', false, 'message', 'not_played');
  END IF;
  IF v_row.retried THEN
    RETURN json_build_object('success', false, 'message', 'already_retried');
  END IF;

  SELECT * INTO v_quiz FROM quizzes WHERE id = p_quiz_id;
  IF NOT FOUND THEN
    RETURN json_build_object('success', false, 'message', 'quiz_not_found');
  END IF;

  v_total := jsonb_array_length(v_quiz.payload->'questions');
  IF p_question_idx < 0 OR p_question_idx >= v_total THEN
    RETURN json_build_object('success', false, 'message', 'bad_question');
  END IF;

  v_stored  := (v_row.answers->>p_question_idx::text)::int;
  v_correct := (v_quiz.payload->'questions'->p_question_idx->>'correct')::int;

  -- The question must have been missed. (Whether the RETRY answer is correct
  -- is judged AFTER the cap consumption below — the ad already ran client-side,
  -- so a wrong retry still spends the daily bonus + the session retry.)
  IF v_stored = v_correct THEN
    RETURN json_build_object('success', false, 'message', 'was_correct');
  END IF;

  -- Tier function f(score) per 0033:113-116.
  v_old_reward := CASE
    WHEN v_row.score = v_total                THEN v_quiz.reward_perfect_coins
    WHEN v_row.score >= (v_total / 2.0)       THEN v_quiz.reward_partial_coins
    WHEN v_row.score > 0                      THEN v_quiz.reward_minimal_coins
    ELSE v_quiz.reward_zero_coins END;
  v_new_reward := CASE
    WHEN v_row.score + 1 = v_total            THEN v_quiz.reward_perfect_coins
    WHEN v_row.score + 1 >= (v_total / 2.0)   THEN v_quiz.reward_partial_coins
    WHEN v_row.score + 1 > 0                  THEN v_quiz.reward_minimal_coins
    ELSE v_quiz.reward_zero_coins END;
  v_half_delta := GREATEST(0, (v_new_reward - v_old_reward) / 2);

  -- No tier gain → nothing to earn: do NOT consume the ad bonus or the retry.
  IF v_half_delta <= 0 THEN
    RETURN json_build_object('success', false, 'message', 'no_gain');
  END IF;

  -- Consume the daily ad-retry bonus (the ad was watched client-side).
  v_cap := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'ad_quiz_retry_cap'),
    1
  );
  v_granted := try_consume_ad_game_bonus(v_user_id, 'quiz_retry', v_cap);
  IF NOT v_granted THEN
    RETURN json_build_object('success', false, 'message', 'cap_reached');
  END IF;

  -- The retry is spent either way now (ad watched + bonus consumed).
  IF p_answer <> v_correct THEN
    UPDATE quiz_answers SET retried = true WHERE id = v_row.id;
    RETURN json_build_object('success', false, 'message', 'wrong_again');
  END IF;

  -- Correct: half-credit the tier delta via the single faucet (auto-mined).
  v_new_balance := credit_coins(v_user_id, v_half_delta, 'quiz_reward', p_quiz_id);

  v_new_answers := jsonb_set(
    v_row.answers, ARRAY[p_question_idx::text], to_jsonb(p_answer), true
  );
  UPDATE quiz_answers
     SET retried = true,
         answers = v_new_answers,
         score = v_row.score + 1,
         coins_rewarded = v_row.coins_rewarded + v_half_delta
   WHERE id = v_row.id;

  RETURN json_build_object(
    'success', true,
    'amount', v_half_delta,
    'new_score', v_row.score + 1,
    'new_balance', v_new_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION quiz_retry_with_ad(uuid, int, int) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION quiz_retry_with_ad(uuid, int, int) TO authenticated;

COMMENT ON FUNCTION quiz_retry_with_ad(uuid, int, int) IS
  'v18.3.31 B11 — retry ONE missed quiz question after a rewarded ad; credits '
  'half the tier delta (f(score+1)−f(score))/2 via credit_coins. Guards: '
  'retried flag (1/session), ad_quiz_retry_cap/day, no_gain pre-check.';
