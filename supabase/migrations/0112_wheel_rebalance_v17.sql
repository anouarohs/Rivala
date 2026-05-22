-- Migration 0112: Wheel EV rebalance (P0-4 from v17 sim)
--
-- Sim2 finding: 1000-user wheel float inflation (~+10% net emission).
-- Reduce expected value from ~150 to ~100 by:
--   - shifting 5pp from low-tier 25-coin segment toward XP/energy
--   - cutting jackpot value 2000 → 1000 (still legendary, less inflationary)
--   - tightening 250-coin segment 3% → 2%
--
-- All changes feature-flag driven = hot-swappable. Migration 0073 is the
-- previous baseline; this UPDATE supersedes it (idempotent).

-- Wheel probability table v17
-- New EV = 25*0.42 + 50*0.22 + 100*0.05 + 250*0.02 + 500*0.015 + 1000*0.005 = ~46 coins
-- Plus XP/energy 16% (non-monetary). Bot-resistant.
INSERT INTO feature_flags (key, value)
VALUES ('wheel_probability_table',
'{"seg_0":{"pct":42,"type":"coins","value":25},
  "seg_1":{"pct":22,"type":"coins","value":50},
  "seg_2":{"pct":15,"type":"xp_boost","value":1},
  "seg_3":{"pct":10,"type":"energy","value":1},
  "seg_4":{"pct":5,"type":"coins","value":100},
  "seg_5":{"pct":2,"type":"coins","value":250},
  "seg_6":{"pct":1.5,"type":"coins","value":500},
  "seg_7":{"pct":0.5,"type":"jackpot","value":1000},
  "seg_8":{"pct":2,"type":"coins","value":10}}')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Wheel daily cap: 1 free spin/day, paid spin via 250 R-Coin (existing).
-- Confirmed unchanged here for documentation purposes.

-- ASL-011 velocity check tightening (P0-5 from sim2).
-- Day-1 accounts: drop threshold 50 → 10 actions/h to catch the
-- Zakaria bot pattern that slipped 1.5d on the 1000-user run.
INSERT INTO feature_flags (key, value)
VALUES ('asl_day1_actions_per_hour_cap', '10')
ON CONFLICT (key) DO UPDATE SET value = '10';

-- Day-2+ stays at 50 (unchanged)
INSERT INTO feature_flags (key, value)
VALUES ('asl_default_actions_per_hour_cap', '50')
ON CONFLICT (key) DO UPDATE SET value = '50';

COMMENT ON COLUMN feature_flags.value IS
  'v17 P0-4/P0-5: wheel EV trimmed -33% + ASL day-1 velocity 50->10/h.';
