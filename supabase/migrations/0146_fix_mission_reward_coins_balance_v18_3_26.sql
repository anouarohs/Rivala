-- ════════════════════════════════════════════════════════════════════════
-- 0146 — B13 (NEW): mission rewards credit the DEAD `coins` column (v18.3.26)
-- ════════════════════════════════════════════════════════════════════════
-- Found while wiring B11 quest×2. claim_mission_reward (0025) was never
-- migrated in the 0033 "coins → coins_balance" propagation, so it still does:
--     UPDATE profiles SET coins = coins + reward   (legacy column)
--     INSERT INTO coin_transactions (... 'mission_reward' ...)
-- profiles.coins and profiles.coins_balance are INDEPENDENT (no sync trigger,
-- no generated column — verified). The app reads coins_balance. Net effect:
--   * the user's SPENDABLE balance (coins_balance) never increases → completing
--     missions/quests pays nothing real,
--   * BUT the hand-inserted coin_transactions row still auto-mines a
--     mining_blocks entry → the airdrop ledger is INFLATED vs. real granted
--     supply (exactly the drift v_mining_reconciliation surfaces, B9).
--
-- The app DOES call this RPC (missions_repository.dart) — the bug is live.
--
-- FIX: route the payout through credit_coins — the single faucet that writes
-- coins_balance, inserts ONE coin_transactions row, and auto-mines. This also
-- removes the hand-rolled INSERT (which, alongside the balance update, was a
-- second write path — the B5 double-write shape). XP/badge/claim logic and the
-- return shape are unchanged. Hardened with search_path.
-- LAW-06: CREATE OR REPLACE (function), no edit to 0025.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION claim_mission_reward(
  p_mission_id uuid,
  p_period_key text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id       uuid := auth.uid();
  v_progress      record;
  v_mission       record;
  v_current_coins bigint;
BEGIN
  -- 1. Check progress (row-locked).
  SELECT * INTO v_progress
    FROM user_mission_progress
   WHERE user_id = v_user_id
     AND mission_id = p_mission_id
     AND period_key = p_period_key
   FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'Mission progress not found'; END IF;
  IF NOT v_progress.is_completed THEN RAISE EXCEPTION 'Mission not completed'; END IF;
  IF v_progress.coins_claimed THEN RAISE EXCEPTION 'Reward already claimed'; END IF;

  -- 2. Fetch mission rewards.
  SELECT * INTO v_mission FROM missions WHERE id = p_mission_id;

  -- 3. Payout coins via the single faucet → coins_balance + one ledger row +
  --    auto-mine (was: legacy `coins` update + hand-inserted coin_transactions).
  IF v_mission.reward_coins > 0 THEN
    v_current_coins := credit_coins(
      v_user_id, v_mission.reward_coins, 'mission_reward', v_progress.id
    );
  END IF;

  -- 4. Payout XP.
  IF v_mission.reward_xp > 0 THEN
    UPDATE profiles SET xp = xp + v_mission.reward_xp WHERE id = v_user_id;
  END IF;

  -- 5. Payout badge (optional).
  IF v_mission.reward_badge_id IS NOT NULL THEN
    PERFORM earn_badge(v_user_id, (SELECT code FROM badges WHERE id = v_mission.reward_badge_id));
  END IF;

  -- 6. Mark claimed.
  UPDATE user_mission_progress SET coins_claimed = true WHERE id = v_progress.id;

  RETURN json_build_object(
    'coins_rewarded', v_mission.reward_coins,
    'xp_rewarded', v_mission.reward_xp
  );
END;
$$;

COMMENT ON FUNCTION claim_mission_reward(uuid, text) IS
  'v18.3.26 B13 — pays mission coins via credit_coins (coins_balance + single '
  'ledger row + auto-mine). Prior body credited the dead legacy `coins` column.';
