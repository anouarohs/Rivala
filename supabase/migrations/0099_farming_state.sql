-- v17 DE-011 / Phase 1.1 — HomeFarmChip persistent farming state.
--
-- Adds farming columns to profiles + a single RPC to claim the farmed
-- R-Coins after a 24h cycle. Pi Network / Bee Network mining-style:
--   1. User taps "Start farming" → farm_started_at = NOW()
--   2. UI shows pulsing teal circle + countdown 24h
--   3. After 24h elapsed → farm_ready=true, claim CTA pulses
--   4. Tap claim → credit_coins() runs + farm_started_at reset to NULL
--
-- The reward escalates with login streak (existing 'daily_login_escalator'
-- feature_flag). Base reward is 50 R-Coins, multiplied by the escalator
-- tier. Apple 5.3.4 compliant: pure engagement reward, no chance, no
-- cash-out, R-Coins are virtual.

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS farm_started_at timestamptz,
  ADD COLUMN IF NOT EXISTS farm_total_claims integer NOT NULL DEFAULT 0;

COMMENT ON COLUMN profiles.farm_started_at IS
  'v17 DE-011 - Last farming cycle start. NULL = idle. Cycle = 24h.';
COMMENT ON COLUMN profiles.farm_total_claims IS
  'v17 DE-011 - Lifetime farming claim count (analytics + Rivalry Score input).';

-- ── Feature flag for base reward (overrides app constant) ────────────
INSERT INTO feature_flags (key, value)
VALUES ('farm_base_reward', '50')
ON CONFLICT (key) DO NOTHING;

INSERT INTO feature_flags (key, value)
VALUES ('farm_cycle_seconds', '86400')
ON CONFLICT (key) DO NOTHING;

-- ──────────────────────────────────────────────────────────────────────
-- start_farming(p_user_id) RPC
--
-- Sets farm_started_at = NOW() if currently NULL or expired (>24h ago).
-- Returns { started: bool, started_at: timestamptz, ends_at: timestamptz }.
-- Idempotent: starting twice in a row is a no-op (returns existing state).
-- ──────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION start_farming(p_user_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_now timestamptz := NOW();
  v_existing timestamptz;
  v_cycle_seconds int;
  v_ends_at timestamptz;
BEGIN
  SELECT (value::int) INTO v_cycle_seconds FROM feature_flags WHERE key = 'farm_cycle_seconds';
  IF v_cycle_seconds IS NULL THEN v_cycle_seconds := 86400; END IF;

  SELECT farm_started_at INTO v_existing FROM profiles WHERE id = p_user_id FOR UPDATE;

  -- Already farming and not yet ready to claim → idempotent return.
  IF v_existing IS NOT NULL AND v_existing + (v_cycle_seconds || ' seconds')::interval > v_now THEN
    v_ends_at := v_existing + (v_cycle_seconds || ' seconds')::interval;
    RETURN json_build_object(
      'started', false,
      'reason', 'already_farming',
      'started_at', v_existing,
      'ends_at', v_ends_at
    );
  END IF;

  -- Either idle or expired (user forgot to claim) → start a new cycle.
  -- Note: if expired without claim, the farmed coins are forfeited
  -- (encourages discipline + dailies). v1.1 may auto-claim on expiry.
  UPDATE profiles SET farm_started_at = v_now WHERE id = p_user_id;

  v_ends_at := v_now + (v_cycle_seconds || ' seconds')::interval;
  RETURN json_build_object(
    'started', true,
    'started_at', v_now,
    'ends_at', v_ends_at
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION start_farming(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION start_farming(uuid) TO authenticated, service_role;

-- ──────────────────────────────────────────────────────────────────────
-- claim_farming(p_user_id) RPC
--
-- Validates that farm_started_at is set AND elapsed >= 24h.
-- Computes reward: base × streak escalator (existing escalator logic).
-- Credits via credit_coins, resets farm_started_at to NULL, increments
-- farm_total_claims.
-- ──────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION claim_farming(p_user_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_now timestamptz := NOW();
  v_started timestamptz;
  v_cycle_seconds int;
  v_base_reward int;
  v_streak_days int;
  v_multiplier numeric;
  v_reward int;
  v_new_balance bigint;
BEGIN
  SELECT farm_started_at INTO v_started FROM profiles WHERE id = p_user_id FOR UPDATE;

  IF v_started IS NULL THEN
    RAISE EXCEPTION 'FARMING_NOT_STARTED';
  END IF;

  SELECT (value::int) INTO v_cycle_seconds FROM feature_flags WHERE key = 'farm_cycle_seconds';
  IF v_cycle_seconds IS NULL THEN v_cycle_seconds := 86400; END IF;

  IF v_started + (v_cycle_seconds || ' seconds')::interval > v_now THEN
    RAISE EXCEPTION 'FARMING_NOT_READY:% seconds',
      EXTRACT(EPOCH FROM (v_started + (v_cycle_seconds || ' seconds')::interval - v_now))::int;
  END IF;

  SELECT (value::int) INTO v_base_reward FROM feature_flags WHERE key = 'farm_base_reward';
  IF v_base_reward IS NULL THEN v_base_reward := 50; END IF;

  -- Streak multiplier: simple bracket on consecutive login days.
  -- profiles.streak_days is incremented daily by track_activity logic.
  -- Cap at 2.5×.
  SELECT COALESCE(streak_days, 0) INTO v_streak_days
    FROM profiles WHERE id = p_user_id;

  v_multiplier := CASE
    WHEN v_streak_days >= 30 THEN 2.5
    WHEN v_streak_days >= 14 THEN 2.0
    WHEN v_streak_days >= 7 THEN 1.5
    WHEN v_streak_days >= 3 THEN 1.2
    ELSE 1.0
  END;

  v_reward := (v_base_reward * v_multiplier)::int;

  -- Reset state + increment lifetime claim count.
  UPDATE profiles
     SET farm_started_at = NULL,
         farm_total_claims = farm_total_claims + 1
   WHERE id = p_user_id;

  -- Credit through the canonical RPC for ledger + trigger consistency.
  v_new_balance := credit_coins(p_user_id, v_reward, 'mission_reward', NULL);

  RETURN json_build_object(
    'success', true,
    'reward', v_reward,
    'multiplier', v_multiplier,
    'streak_days', v_streak_days,
    'new_balance', v_new_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION claim_farming(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION claim_farming(uuid) TO authenticated, service_role;

COMMENT ON FUNCTION start_farming(uuid) IS
  'v17 DE-011 - Start a 24h farming cycle. Idempotent.';
COMMENT ON FUNCTION claim_farming(uuid) IS
  'v17 DE-011 - Claim accumulated farming reward (base × streak multiplier).';
