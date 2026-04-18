-- Migration 0033: Propagation of 'coins_balance' and security hardening
-- Version: 1.0.0
-- Date: 2026-04-18
-- Targets: PROPAGATION of coins -> coins_balance in all RPCs

BEGIN;

-- 1. [FIX] debit_coins_for_prediction (Atomic spend)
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
  -- Lock profile for update to prevent race conditions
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

-- 2. [FIX] credit_coins (Admin/Refund credit)
CREATE OR REPLACE FUNCTION credit_coins(
  p_user_id   uuid,
  p_amount    int,
  p_reason    text,
  p_reference_id uuid
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance_after bigint;
BEGIN
  UPDATE profiles
     SET coins_balance = coins_balance + p_amount,
         updated_at    = now()
   WHERE id = p_user_id
  RETURNING coins_balance INTO v_balance_after;

  INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
  VALUES (p_user_id, p_amount, v_balance_after, p_reason::coin_tx_reason, p_reference_id);

  RETURN v_balance_after;
END;
$$;

-- 3. [FIX] submit_quiz_answers_v2 (Quiz reward)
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
  IF EXISTS (
    SELECT 1 FROM quiz_answers 
    WHERE user_id = v_user_id 
    AND created_at > now() - interval '24 hours'
  ) THEN
    RAISE EXCEPTION 'Tu ne peux faire qu''un seul quiz toutes les 24 heures. Reviens plus tard !';
  END IF;

  SELECT * INTO v_quiz FROM quizzes WHERE id = p_quiz_id AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'Quiz introuvable ou inactif'; END IF;

  v_total_questions := jsonb_array_length(v_quiz.payload->'questions');
  
  FOR v_question_idx IN 0..(v_total_questions - 1) LOOP
    v_user_answer := (p_answers->>v_question_idx::text)::int;
    v_correct_answer := (v_quiz.payload->'questions'->v_question_idx->>'correct')::int;
    IF v_user_answer = v_correct_answer THEN v_correct_count := v_correct_count + 1; END IF;
  END LOOP;

  v_score := v_correct_count;

  IF v_score = v_total_questions THEN v_coins_reward := v_quiz.reward_perfect_coins;
  ELSIF v_score >= (v_total_questions / 2.0) THEN v_coins_reward := v_quiz.reward_partial_coins;
  ELSIF v_score > 0 THEN v_coins_reward := v_quiz.reward_minimal_coins;
  ELSE v_coins_reward := v_quiz.reward_zero_coins; END IF;

  v_xp_reward := v_quiz.reward_xp;

  IF v_coins_reward > 0 THEN
    UPDATE profiles SET coins_balance = coins_balance + v_coins_reward WHERE id = v_user_id
    RETURNING coins_balance INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, v_coins_reward, v_current_coins, 'quiz_reward', p_quiz_id);
  END IF;

  IF v_xp_reward > 0 THEN
    UPDATE profiles SET xp = xp + v_xp_reward WHERE id = v_user_id;
  END IF;

  INSERT INTO quiz_answers (quiz_id, user_id, answers, score, max_score, coins_rewarded, xp_rewarded)
  VALUES (p_quiz_id, v_user_id, p_answers, v_score, v_total_questions, v_coins_reward, v_xp_reward);

  RETURN json_build_object('score', v_score, 'total', v_total_questions, 'coins_rewarded', v_coins_reward, 'xp_rewarded', v_xp_reward);
END;
$$;

-- 4. [FIX] refund_abandoned_predictions_v1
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
    SELECT p.id, p.user_id, p.stake_coins
    FROM predictions p
    JOIN matches m ON p.match_id = m.id
    WHERE p.status = 'pending'
    AND m.status IN ('cancelled', 'postponed')
    AND m.kickoff_at < now() - interval '24 hours'
  ) LOOP
    UPDATE profiles SET coins_balance = coins_balance + v_pred.stake_coins WHERE id = v_pred.user_id
    RETURNING coins_balance INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_pred.user_id, v_pred.stake_coins, v_current_coins, 'pick_refund', v_pred.id);

    UPDATE predictions SET status = 'void', settled_at = now() WHERE id = v_pred.id;
    v_count := v_count + 1;
  END LOOP;
  RETURN json_build_object('refunded_count', v_count);
END;
$$;

-- 5. [FIX] settle_prediction_v2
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
  SELECT user_id INTO v_user_id FROM predictions WHERE id = p_prediction_id FOR UPDATE;
  IF NOT FOUND THEN RETURN; END IF;

  UPDATE predictions SET status = p_status::prediction_status, settled_at = now() WHERE id = p_prediction_id;

  IF p_payout_coins > 0 THEN
    UPDATE profiles SET coins_balance = coins_balance + p_payout_coins WHERE id = v_user_id
    RETURNING coins_balance INTO v_current_coins;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, p_payout_coins, v_current_coins, 'prediction_win', p_prediction_id);
  END IF;

  UPDATE profiles SET xp = xp + GREATEST(p_xp_reward, 5) WHERE id = v_user_id;
  
  IF p_status = 'won' THEN
    UPDATE profiles SET streak_days = streak_days + 1 WHERE id = v_user_id AND last_login_at > now() - interval '24 hours';
  END IF;
END;
$$;

-- 6. [FIX] settle_prediction_v3 (The Master Reference)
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
  v_coins bigint;
  v_cashback int := 0;
  v_current text;
BEGIN
  SELECT user_id, status::text INTO v_user_id, v_current
    FROM predictions WHERE id = p_prediction_id FOR UPDATE;
  
  IF NOT FOUND OR v_current != 'pending' THEN RETURN; END IF;

  UPDATE predictions SET status = p_status::prediction_status, settled_at = now()
    WHERE id = p_prediction_id;

  IF p_status = 'lost' AND p_stake_coins > 0 THEN
    v_cashback := floor(p_stake_coins * 0.1);
  END IF;

  IF p_payout_coins > 0 OR v_cashback > 0 THEN
    UPDATE profiles SET coins_balance = coins_balance + p_payout_coins + v_cashback
      WHERE id = v_user_id RETURNING coins_balance INTO v_coins;
      
    IF p_payout_coins > 0 THEN
      INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
      VALUES(v_user_id, p_payout_coins, v_coins, 'prediction_win', p_prediction_id);
    END IF;
    
    IF v_cashback > 0 THEN
      INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id, metadata)
      VALUES(v_user_id, v_cashback, v_coins, 'pick_refund', p_prediction_id, '{"type":"cashback_10"}'::jsonb);
    END IF;
  END IF;
  
  UPDATE profiles SET xp = xp + GREATEST(p_xp_reward, 5) WHERE id = v_user_id;
  PERFORM update_user_stats(v_user_id);
  IF p_status = 'won' THEN PERFORM earn_badge(v_user_id, 'first_win'); END IF;
END; $$;

-- 7. [SECURITY] Re-apply strict permissions
REVOKE ALL ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION settle_prediction_v2(uuid, text, int, int) FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION refund_abandoned_predictions_v1() FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) FROM PUBLIC, authenticated, anon;
REVOKE ALL ON FUNCTION credit_coins(uuid, int, text, uuid) FROM PUBLIC, authenticated, anon;

GRANT EXECUTE ON FUNCTION settle_prediction_v3(uuid, text, int, int, int) TO service_role;
GRANT EXECUTE ON FUNCTION settle_prediction_v2(uuid, text, int, int) TO service_role;
GRANT EXECUTE ON FUNCTION refund_abandoned_predictions_v1() TO service_role;
GRANT EXECUTE ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) TO service_role;
GRANT EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) TO service_role;

COMMIT;
