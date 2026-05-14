-- S80.0 — Economy Rebalance
-- Target: reduce free earn from +675 to +200 coins/day net.
-- ALL changes are feature-flag driven = hot-swappable post-deploy.

-- Daily login escalator (replaces flat 25-100)
-- JSON: {"day_1": 10, "day_3": 30, "day_7": 80, "day_14": 150, "day_30": 200}
INSERT INTO feature_flags (key, value)
VALUES ('daily_login_escalator', '{"day_1":10,"day_3":30,"day_7":80,"day_14":150,"day_30":200}')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Scratch card: cooldown 4h → 12h
UPDATE feature_flags SET value = '12' WHERE key = 'scratch_free_cooldown_hours';

-- Shootout: free cap 5 → 3 shots/day
INSERT INTO feature_flags (key, value)
VALUES ('shootout_free_cap_per_day', '3')
ON CONFLICT (key) DO UPDATE SET value = '3';

-- Wheel: rebalance probabilities (reduce EV from ~400 to ~150)
-- New distribution: 40% 25coins, 25% 50coins, 15% XP, 10% energy, 5% 100coins, 3% 250coins, 1.5% 500coins, 0.5% jackpot
INSERT INTO feature_flags (key, value)
VALUES ('wheel_probability_table', '{"seg_0":{"pct":40,"type":"coins","value":25},"seg_1":{"pct":25,"type":"coins","value":50},"seg_2":{"pct":15,"type":"xp_boost","value":1},"seg_3":{"pct":10,"type":"energy","value":1},"seg_4":{"pct":5,"type":"coins","value":100},"seg_5":{"pct":3,"type":"coins","value":250},"seg_6":{"pct":1.5,"type":"coins","value":500},"seg_7":{"pct":0.5,"type":"jackpot","value":2000}}')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Welcome bonus: 50 → 100
INSERT INTO feature_flags (key, value)
VALUES ('welcome_bonus_coins', '100')
ON CONFLICT (key) DO UPDATE SET value = '100';

-- First-win bonus: 200 → 500
INSERT INTO feature_flags (key, value)
VALUES ('first_win_bonus_coins', '500')
ON CONFLICT (key) DO UPDATE SET value = '500';

-- Mission daily reward cap: 500 → 200
INSERT INTO feature_flags (key, value)
VALUES ('mission_daily_reward_cap', '200')
ON CONFLICT (key) DO UPDATE SET value = '200';

-- Quiz daily reward: 100 → 50
INSERT INTO feature_flags (key, value)
VALUES ('quiz_daily_reward_coins', '50')
ON CONFLICT (key) DO UPDATE SET value = '50';

-- Rewarded ad: coins per view (NEW)
INSERT INTO feature_flags (key, value)
VALUES
  ('ad_reward_coins_base', '75'),
  ('ad_reward_daily_cap', '2')
ON CONFLICT (key) DO NOTHING;
