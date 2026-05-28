-- ════════════════════════════════════════════════════════════════════════
-- 0125 — Network boost coin_tx_reason + Match Log mapping (v18.2.11 P0.11)
-- ════════════════════════════════════════════════════════════════════════
-- Closes TROU#4 from the S88 UX matrix audit (§9): the v18.2.10 P0.6 EF
-- credits the network_boost delta with reason='mission_reward', which
-- maps to action_type='mission_reward' in the auto-mine trigger 0123,
-- which then displays as "PERFORMANCE" (generic fallback) in the Match
-- Log. Result: the halving narrative says "you got a boost!" but the
-- ledger row is unlabeled.
--
-- Fix : add 'network_boost' enum value + map it in trg_auto_mine to
-- a dedicated action_type so the UI can show "BONUS RÉSEAU" explicitly.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Extend coin_tx_reason enum ────────────────────────────────────
DO $$
BEGIN
  -- Add 'network_boost' if not already present (idempotent re-runs).
  BEGIN
    ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'network_boost';
  EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'network_boost enum value already present, skipping';
  END;
END $$;

-- ── 2. Extend _reason_to_action_type mapping (from 0123) ─────────────
-- CREATE OR REPLACE preserves LAW-06 since we're not editing 0123 file.
CREATE OR REPLACE FUNCTION _reason_to_action_type(p_reason text)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE p_reason
    WHEN 'signup_bonus'    THEN 'welcome_bonus'
    WHEN 'daily_login'     THEN 'daily_login'
    WHEN 'prediction_win'  THEN 'pick_win'
    WHEN 'quiz_reward'     THEN 'quiz_completed'
    WHEN 'mission_reward'  THEN 'mission_reward'
    WHEN 'referral_reward' THEN 'referral_referrer'
    WHEN 'streak_bonus'    THEN 'first_win_bonus'
    WHEN 'reaction_boost'  THEN 'mission_reward'
    WHEN 'coin_drop'       THEN 'mission_reward'
    WHEN 'booster_open'    THEN 'mission_reward'
    WHEN 'buy_shield'      THEN 'mission_reward'
    WHEN 'network_boost'   THEN 'network_boost'  -- v18.2.11 P0.11
    ELSE 'mission_reward'
  END;
$$;

COMMENT ON FUNCTION _reason_to_action_type(text) IS
  'v18.2.11 P0.11 — Extended to map network_boost reason → network_boost '
  'action_type so Match Log shows "BONUS RÉSEAU" instead of generic '
  '"PERFORMANCE". Other mappings unchanged from 0123.';

-- ── 3. Verification (manual) ─────────────────────────────────────────
-- After apply, the next claim with boost > 1.0 will write a coin_tx with
-- reason='network_boost' (from updated EF), which the trigger 0123 catches
-- and maps to action_type='network_boost' in mining_blocks. The Flutter
-- match_log_screen.dart actionLabel switch handles 'network_boost' →
-- 'BONUS RÉSEAU' (FR/EN/AR keys added in companion commit).
--
-- Reversibility: enum values cannot be dropped easily, but the function
-- can be reverted to 0123's body. Historical rows stay labeled
-- 'network_boost' — acceptable since they represent real boost events.
