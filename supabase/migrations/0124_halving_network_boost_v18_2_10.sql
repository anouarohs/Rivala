-- ════════════════════════════════════════════════════════════════════════
-- 0124 — Halving exposure + Network Boost (v18.2.10 P0.2)
-- ════════════════════════════════════════════════════════════════════════
-- Closes the mining gap from the S88 master audit (§3.2): the halving
-- math already exists in mine_block (0115 — `floor(genesis / 2^N)`) but
-- it's INVISIBLE to the user. Pi Network's whole retention loop is built
-- on making the halving feelable. Rivala has the same math, no UI.
--
-- This migration:
--   1. Adds `profiles.mining_network_boost numeric` recomputed nightly
--      from confirmed referrals (+1% per referral, capped at +50%)
--   2. Creates `v_current_mining_epoch` view for one-shot UI reads
--   3. Adds `get_mining_dashboard(p_user_id)` RPC that returns
--      everything MyClubCard needs in a single roundtrip (epoch,
--      blocks-to-next-halving, current rate, network boost, confirmed
--      referrals count)
--   4. Schedules `cron_refresh_mining_boost()` via pg_cron daily 03:00
--
-- LAW-06: append-only. Doesn't edit mine_block. The boost multiplier
-- is applied at the CALLER level (claim-power-slot EF) — keeps the
-- mining_blocks log decoupled from the network economy.
--
-- Reversibility: DROP COLUMN + DROP FUNCTION + DROP VIEW restores
-- pre-0124 behavior. Ledger rows preserved.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Network boost column ──────────────────────────────────────────
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS mining_network_boost numeric(4,3)
    NOT NULL DEFAULT 1.000
    CHECK (mining_network_boost BETWEEN 1.000 AND 1.500);

COMMENT ON COLUMN profiles.mining_network_boost IS
  'v18.2.10 — Multiplier applied to POWER claim reward by claim-power-slot EF. '
  '+1.0%% per confirmed referral, capped at +50%%. Recomputed nightly via '
  'cron_refresh_mining_boost(). Default 1.000 = no boost.';

CREATE INDEX IF NOT EXISTS idx_profiles_mining_network_boost
  ON profiles (mining_network_boost DESC)
  WHERE mining_network_boost > 1.000;

-- ── 2. Recompute function ────────────────────────────────────────────
CREATE OR REPLACE FUNCTION cron_refresh_mining_boost()
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  UPDATE profiles p
     SET mining_network_boost = LEAST(
           1.000 + (
             SELECT COUNT(*)::numeric * 0.010
             FROM referrals r
             WHERE r.referrer_id = p.id
               AND r.completed_at IS NOT NULL
           ),
           1.500
         );
$$;

REVOKE EXECUTE ON FUNCTION cron_refresh_mining_boost() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION cron_refresh_mining_boost() TO service_role;

COMMENT ON FUNCTION cron_refresh_mining_boost() IS
  'v18.2.10 — Recomputes every profiles.mining_network_boost from confirmed referrals. '
  'Called nightly by pg_cron. service_role only. O(N profiles) — acceptable up to ~5M users.';

-- ── 3. pg_cron schedule (idempotent — unschedule first if re-running) ─
DO $$
BEGIN
  -- Only schedule if pg_cron extension is installed (Supabase Cloud has it).
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    -- Unschedule existing job if any
    BEGIN
      PERFORM cron.unschedule('refresh_mining_boost_nightly');
    EXCEPTION WHEN OTHERS THEN
      -- No existing job; ignore
      NULL;
    END;
    -- Schedule fresh
    PERFORM cron.schedule(
      'refresh_mining_boost_nightly',
      '0 3 * * *',
      $cron$SELECT cron_refresh_mining_boost();$cron$
    );
  ELSE
    RAISE NOTICE 'pg_cron not installed; skipping refresh_mining_boost_nightly schedule. Call cron_refresh_mining_boost() manually or via external scheduler.';
  END IF;
END $$;

-- ── 4. Current mining epoch view ─────────────────────────────────────
DROP VIEW IF EXISTS v_current_mining_epoch;
CREATE VIEW v_current_mining_epoch AS
WITH halving_period AS (
  SELECT COALESCE((value::int), 1000000) AS period
  FROM feature_flags WHERE key = 'mining_halving_period_blocks'
),
genesis_reward AS (
  SELECT COALESCE((value::int), 50) AS reward
  FROM feature_flags WHERE key = 'mining_genesis_reward'
),
last_block AS (
  SELECT COALESCE(MAX(block_height), 0) AS height,
         COALESCE(MAX(halving_epoch), 0) AS epoch
  FROM mining_blocks
)
SELECT
  lb.epoch                                            AS current_epoch,
  hp.period                                           AS halving_period,
  hp.period - (lb.height % hp.period)                 AS blocks_to_next_halving,
  GREATEST(1, floor(gr.reward::numeric / power(2, lb.epoch))::int)
                                                      AS current_genesis_reward,
  GREATEST(1, floor(gr.reward::numeric / power(2, lb.epoch + 1))::int)
                                                      AS next_genesis_reward,
  lb.height                                           AS total_blocks_mined
FROM last_block lb, halving_period hp, genesis_reward gr;

GRANT SELECT ON v_current_mining_epoch TO authenticated;

COMMENT ON VIEW v_current_mining_epoch IS
  'v18.2.10 — Dashboard view exposing current halving epoch + blocks_to_next + '
  'current_genesis_reward + next_genesis_reward. Read-only, lightweight (single '
  'aggregate). Consumed by MyClubCard MiningEpochChip + HalvingProgressBar.';

-- ── 5. Dashboard RPC for one-shot MyClubCard read ────────────────────
CREATE OR REPLACE FUNCTION get_mining_dashboard(p_user_id uuid)
RETURNS jsonb
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'network_boost', (
      SELECT mining_network_boost FROM profiles WHERE id = p_user_id
    ),
    'confirmed_referrals', (
      SELECT COUNT(*)::int FROM referrals
      WHERE referrer_id = p_user_id AND completed_at IS NOT NULL
    ),
    'current_epoch',           (SELECT current_epoch           FROM v_current_mining_epoch),
    'blocks_to_next_halving',  (SELECT blocks_to_next_halving  FROM v_current_mining_epoch),
    'halving_period',          (SELECT halving_period          FROM v_current_mining_epoch),
    'current_genesis_reward',  (SELECT current_genesis_reward  FROM v_current_mining_epoch),
    'next_genesis_reward',     (SELECT next_genesis_reward     FROM v_current_mining_epoch),
    'total_blocks_mined',      (SELECT total_blocks_mined      FROM v_current_mining_epoch)
  );
$$;

GRANT EXECUTE ON FUNCTION get_mining_dashboard(uuid) TO authenticated;

COMMENT ON FUNCTION get_mining_dashboard(uuid) IS
  'v18.2.10 — One-shot dashboard RPC for MyClubCard. Returns network boost + '
  'confirmed referrals count + epoch + halving progress + current/next genesis '
  'reward. STABLE for Postgres query cache. service_role + authenticated.';

-- ── 6. Optional: backfill mining_network_boost on apply ──────────────
-- Runs once to seed all existing profiles. Safe even with empty referrals.
SELECT cron_refresh_mining_boost();
