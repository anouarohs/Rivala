-- ════════════════════════════════════════════════════════════════════════
-- 0147 — B11 quest×2: "▶ ad → double a claimed mission reward" (v18.3.26)
-- ════════════════════════════════════════════════════════════════════════
-- Fifth B11 count-based slot. ad_quest_double_cap (0136) was config-only.
-- After a user CLAIMS a completed mission/quest reward (now correct via B13),
-- they may watch an ad to double it. Reuses the 0144 primitive
-- (try_consume_ad_game_bonus, capped/day) and credits the same reward again via
-- the single faucet (credit_coins → coins_balance + one ledger row + auto-mine).
--
-- A new reward_doubled flag on user_mission_progress prevents doubling the SAME
-- mission twice; the daily cap limits how many distinct rewards can be doubled.
-- Farming-loop only; never the skill core.
-- LAW-06 append-only.
-- ════════════════════════════════════════════════════════════════════════

ALTER TABLE user_mission_progress
  ADD COLUMN IF NOT EXISTS reward_doubled boolean NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION double_mission_reward_with_ad(
  p_mission_id uuid,
  p_period_key text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id     uuid := auth.uid();
  v_progress    record;
  v_mission     record;
  v_cap         int;
  v_new_balance bigint;
  v_granted     boolean;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Unauthorized quest double';
  END IF;

  SELECT * INTO v_progress
    FROM user_mission_progress
   WHERE user_id = v_user_id
     AND mission_id = p_mission_id
     AND period_key = p_period_key
   FOR UPDATE;

  IF NOT FOUND THEN
    RETURN json_build_object('success', false, 'message', 'not_found');
  END IF;
  IF NOT v_progress.coins_claimed THEN
    RETURN json_build_object('success', false, 'message', 'not_claimed');
  END IF;
  IF v_progress.reward_doubled THEN
    RETURN json_build_object('success', false, 'message', 'already_doubled');
  END IF;

  SELECT * INTO v_mission FROM missions WHERE id = p_mission_id;
  IF COALESCE(v_mission.reward_coins, 0) <= 0 THEN
    RETURN json_build_object('success', false, 'message', 'no_coin_reward');
  END IF;

  -- Consume one quest-double bonus under the daily cap (client-asserted ad).
  v_cap := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'ad_quest_double_cap'),
    2
  );
  v_granted := try_consume_ad_game_bonus(v_user_id, 'quest_double', v_cap);
  IF NOT v_granted THEN
    RETURN json_build_object('success', false, 'message', 'cap_reached');
  END IF;

  -- Credit the same reward again (2x total) via the single faucet.
  v_new_balance := credit_coins(
    v_user_id, v_mission.reward_coins, 'mission_reward', v_progress.id
  );

  UPDATE user_mission_progress SET reward_doubled = true WHERE id = v_progress.id;

  RETURN json_build_object(
    'success', true,
    'amount', v_mission.reward_coins,
    'new_balance', v_new_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION double_mission_reward_with_ad(uuid, text) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION double_mission_reward_with_ad(uuid, text) TO authenticated;

COMMENT ON FUNCTION double_mission_reward_with_ad(uuid, text) IS
  'v18.3.26 B11 — doubles a CLAIMED mission reward once for a watched ad, capped '
  'by ad_quest_double_cap via try_consume_ad_game_bonus. Guarded by '
  'user_mission_progress.reward_doubled.';
