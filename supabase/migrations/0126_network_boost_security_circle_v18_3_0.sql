-- ════════════════════════════════════════════════════════════════════════
-- 0126 — Network boost "Security Circle" upgrade (v18.3.0)
-- ════════════════════════════════════════════════════════════════════════
-- Closes the Pi Network gap surfaced in the S89 competitive teardown
-- (docs/RIVALA_S89_COMPETITIVE_POSITIONING_SKILLS.md §1.1): Pi's Security
-- Circle gives +20% mining per trusted contact (cap +100% at 5 users).
-- Rivala's 0124 boost of +1% per confirmed referral (cap +50% at 50
-- referrals) was 20x too timid — inviting a friend felt meaningless.
--
-- This migration rebalances to +3% per confirmed referral, cap +60%
-- (= 20 referrals to max out). Still inflation-safe because:
--   1. The boost ONLY applies to POWER claims (themselves capped at
--      3 slots/24h with escalating-but-bounded rewards)
--   2. Confirmed referrals require the referee to make a real first pick
--      (genuine engagement, not bot-farmable)
--   3. The +60% cap is reached at 20 genuine referrals — a meaningful
--      social achievement, not trivial
--
-- LAW-06: CREATE OR REPLACE the function (allowed — replacement, not
-- file edit). The CHECK constraint must be widened 1.500 → 1.600 to
-- permit the new cap.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Widen the CHECK constraint 1.500 → 1.600 ──────────────────────
-- Drop the old constraint (named by Postgres convention) and add the
-- new bound. We look up the actual constraint name defensively since
-- the auto-generated name can vary.
DO $$
DECLARE
  v_constraint_name text;
BEGIN
  SELECT con.conname INTO v_constraint_name
  FROM pg_constraint con
  JOIN pg_class rel ON rel.oid = con.conrelid
  JOIN pg_attribute att ON att.attrelid = con.conrelid
       AND att.attnum = ANY(con.conkey)
  WHERE rel.relname = 'profiles'
    AND att.attname = 'mining_network_boost'
    AND con.contype = 'c'
  LIMIT 1;

  IF v_constraint_name IS NOT NULL THEN
    EXECUTE format(
      'ALTER TABLE profiles DROP CONSTRAINT %I',
      v_constraint_name
    );
  END IF;

  ALTER TABLE profiles
    ADD CONSTRAINT mining_network_boost_range
    CHECK (mining_network_boost BETWEEN 1.000 AND 1.600);
END $$;

COMMENT ON COLUMN profiles.mining_network_boost IS
  'v18.3.0 — Multiplier applied to POWER claim reward by claim-power-slot EF. '
  '+3.0%% per confirmed referral, capped at +60%% (20 referrals). Recomputed '
  'nightly via cron_refresh_mining_boost(). Default 1.000 = no boost. '
  'Pi-Network Security-Circle-style social compound (S89 §1.1).';

-- ── 2. Rebalanced recompute function ─────────────────────────────────
CREATE OR REPLACE FUNCTION cron_refresh_mining_boost()
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  UPDATE profiles p
     SET mining_network_boost = LEAST(
           1.000 + (
             SELECT COUNT(*)::numeric * 0.030          -- +3% per referral (was 0.010)
             FROM referrals r
             WHERE r.referrer_id = p.id
               AND r.completed_at IS NOT NULL
           ),
           1.600                                        -- cap +60% (was 1.500)
         );
$$;

COMMENT ON FUNCTION cron_refresh_mining_boost() IS
  'v18.3.0 — Recomputes mining_network_boost = 1.0 + 0.03 × confirmed_referrals, '
  'capped at 1.6 (+60%% at 20 referrals). Pi-Network Security-Circle social '
  'compound. service_role only. Called nightly by pg_cron.';

-- ── 3. get_mining_dashboard already returns network_boost +
--      confirmed_referrals — no change needed. The UI (MyClubCard
--      NetworkBoostBadge) reads boostPercent which auto-reflects the
--      new values. ────────────────────────────────────────────────────

-- ── 4. Re-seed existing profiles with the new formula ────────────────
SELECT cron_refresh_mining_boost();

-- ── 5. Verification (manual) ─────────────────────────────────────────
-- SELECT id, mining_network_boost FROM profiles
--   WHERE mining_network_boost > 1.000 ORDER BY mining_network_boost DESC LIMIT 10;
-- Expected: a user with 20+ confirmed referrals shows 1.600 (+60%);
-- 10 referrals → 1.300 (+30%); 1 referral → 1.030 (+3%).
