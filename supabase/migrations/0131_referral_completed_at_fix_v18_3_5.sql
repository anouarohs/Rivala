-- ════════════════════════════════════════════════════════════════════════
-- 0131 — Referral completed_at lockstep fix (v18.3.5)
-- ════════════════════════════════════════════════════════════════════════
-- [HIGH] The Security Circle network boost (0124/0126), get_mining_dashboard
-- (0124/0130), and the ReferralStats provider (0119 partial index) ALL count
-- confirmed referrals via `WHERE completed_at IS NOT NULL`.
--
-- BUT the canonical reward path — trg_reward_referrer_on_first_win (0049) —
-- sets `status='rewarded'` + `rewarded_at = now()` and NEVER sets
-- `completed_at`. The only writer of completed_at was the ONE-TIME backfill
-- in 0086 (line 24). Therefore every referral rewarded AFTER 0086 has
-- completed_at = NULL, so:
--   • mining_network_boost counts 0 referrals for everyone → the entire
--     v18.2.10/v18.3.0 Security Circle boost is silently stuck at 1.000×.
--   • the profile "confirmed referrals" stat reads 0 for everyone.
--
-- FIX (minimal, non-invasive — does NOT touch the reward logic): a BEFORE
-- INSERT/UPDATE trigger keeps completed_at in lockstep with the rewarded
-- state. Plus a backfill for already-rewarded rows, plus a boost recompute.
-- LAW-06 append-only: net-new trigger; no prior migration edited.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Lockstep trigger ──────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION trg_referral_sync_completed_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  -- A referral is "confirmed" the moment it is rewarded (referee's first
  -- win). The historical reward trigger forgot completed_at; this keeps the
  -- column the boost/dashboard read in sync regardless of which path sets
  -- the rewarded state. BEFORE trigger mutating NEW — no recursion.
  IF NEW.status = 'rewarded' AND NEW.completed_at IS NULL THEN
    NEW.completed_at := COALESCE(NEW.rewarded_at, now());
  END IF;
  RETURN NEW;
END;
$$;

COMMENT ON FUNCTION trg_referral_sync_completed_at() IS
  'v18.3.5 — Keeps referrals.completed_at in lockstep with status=rewarded so '
  'the network boost + dashboard confirmed-referral counts work. The 0049 '
  'reward trigger sets rewarded_at but not completed_at.';

DROP TRIGGER IF EXISTS referral_sync_completed_at ON referrals;
CREATE TRIGGER referral_sync_completed_at
  BEFORE INSERT OR UPDATE ON referrals
  FOR EACH ROW EXECUTE FUNCTION trg_referral_sync_completed_at();

-- ── 2. Backfill already-rewarded rows that slipped through ───────────────
UPDATE referrals
   SET completed_at = COALESCE(completed_at, rewarded_at, now())
 WHERE status = 'rewarded'
   AND completed_at IS NULL;

-- ── 3. Recompute every profile's mining_network_boost from the now-correct
--       confirmed-referral counts (function defined in 0124/0126). ────────
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_proc WHERE proname = 'cron_refresh_mining_boost'
  ) THEN
    PERFORM cron_refresh_mining_boost();
  END IF;
END $$;
