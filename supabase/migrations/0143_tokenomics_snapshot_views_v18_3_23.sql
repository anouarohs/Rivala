-- ════════════════════════════════════════════════════════════════════════
-- 0143 — Tokenomics snapshot + reconciliation layer (B9 slice 1, v18.3.23)
-- ════════════════════════════════════════════════════════════════════════
-- S94 B9: a mining-ledger snapshot today is non-verifiable + inflated. The full
-- fix is phased. This ships the SAFE, read-only OBSERVABILITY layer — the
-- "credible-airdrop prerequisite" (S94 §137) — WITHOUT touching the hot mint
-- path:
--   * v_global_mining_supply     — total emitted supply vs soft cap, epoch.
--   * v_user_mining_ledger        — per-user cumulative mined (airdrop basis).
--   * v_mining_reconciliation     — earned-vs-purchased + a DRIFT diagnostic:
--       drift = mined-eligible coin credits − mined_blocks coins.
--       drift > 0  => silent drops (a credit that never minted a block).
--       drift < 0  => over-mint (the B5 arcade double-write signature —
--                     historical rows fixed forward by 0139-era EF changes).
--       drift = 0  => the ledger reconciles for that user.
--
-- These views are the measurement instrument for the REMAINING B9 phases
-- (still open): unify the dual hash-payload schema (mine_block vs the 0123
-- auto-mine trigger), serialize the prev_block_hash link under an advisory lock
-- so the chain is a chain (not a forest), and stop silently swallowing failed
-- mints. Plus the trilingual RIVALA_TOKENOMICS_v1 explainer.
--
-- Access: service_role only (airdrop/analytics). Users already see their OWN
-- rows via the mining_blocks select-own RLS; these aggregate views must never
-- be exposed to anon/authenticated (a plain view bypasses row RLS).
-- LAW-06 append-only; views are net-new (CREATE OR REPLACE).
-- ════════════════════════════════════════════════════════════════════════

-- ── Global emitted supply ────────────────────────────────────────────────
CREATE OR REPLACE VIEW v_global_mining_supply AS
SELECT
  COALESCE(SUM(reward_coins), 0)::bigint AS total_mined_coins,
  COUNT(*)::bigint                       AS total_blocks,
  COUNT(DISTINCT user_id)::bigint        AS distinct_miners,
  COALESCE(MAX(block_height), 0)::bigint AS max_block_height,
  COALESCE(MAX(halving_epoch), 0)        AS current_epoch,
  (SELECT (value::text)::bigint FROM feature_flags WHERE key = 'mining_max_supply_soft_cap') AS soft_cap,
  MIN(mined_at)                          AS first_mined_at,
  MAX(mined_at)                          AS last_mined_at
FROM mining_blocks;

COMMENT ON VIEW v_global_mining_supply IS
  'v18.3.23 B9 — single-row global emitted R-Coin supply vs soft cap + epoch.';

-- ── Per-user cumulative mined (airdrop basis) ────────────────────────────
CREATE OR REPLACE VIEW v_user_mining_ledger AS
SELECT
  user_id,
  COUNT(*)::bigint                       AS mined_blocks,
  COALESCE(SUM(reward_coins), 0)::bigint AS mined_coins,
  MIN(mined_at)                          AS first_mined_at,
  MAX(mined_at)                          AS last_mined_at
FROM mining_blocks
GROUP BY user_id;

COMMENT ON VIEW v_user_mining_ledger IS
  'v18.3.23 B9 — per-user cumulative mined coins/blocks (the airdrop basis).';

-- ── Reconciliation: earned-vs-purchased + drift diagnostic ───────────────
CREATE OR REPLACE VIEW v_mining_reconciliation AS
WITH mined AS (
  SELECT user_id, SUM(reward_coins)::bigint AS mined_coins
  FROM mining_blocks
  GROUP BY user_id
),
credits AS (
  SELECT
    user_id,
    COALESCE(SUM(amount) FILTER (
      WHERE amount > 0 AND reason::text NOT IN (
        'iap_purchase','iap_refund','admin_adjust','pick_refund','pick_stake',
        'badge_purchase','stand_purchase','booster_purchase','pin_purchase',
        'cosmetic_purchase','follow_upgrade'
      )
    ), 0)::bigint AS earned_credits,
    COALESCE(SUM(amount) FILTER (WHERE reason::text = 'iap_purchase'), 0)::bigint AS purchased_credits
  FROM coin_transactions
  GROUP BY user_id
)
SELECT
  COALESCE(m.user_id, c.user_id)                              AS user_id,
  COALESCE(c.earned_credits, 0)                               AS earned_credits,
  COALESCE(m.mined_coins, 0)                                  AS mined_coins,
  COALESCE(c.earned_credits, 0) - COALESCE(m.mined_coins, 0)  AS drift,
  COALESCE(c.purchased_credits, 0)                            AS purchased_credits
FROM mined m
FULL OUTER JOIN credits c ON c.user_id = m.user_id;

COMMENT ON VIEW v_mining_reconciliation IS
  'v18.3.23 B9 — per-user earned-vs-purchased + drift (earned credits − mined). '
  'drift>0 silent drop, drift<0 over-mint (B5 signature), 0 reconciled.';

-- ── Lock down: airdrop/analytics only; never anon/authenticated ──────────
REVOKE ALL ON v_global_mining_supply  FROM anon, authenticated;
REVOKE ALL ON v_user_mining_ledger    FROM anon, authenticated;
REVOKE ALL ON v_mining_reconciliation FROM anon, authenticated;
GRANT SELECT ON v_global_mining_supply  TO service_role;
GRANT SELECT ON v_user_mining_ledger    TO service_role;
GRANT SELECT ON v_mining_reconciliation TO service_role;
