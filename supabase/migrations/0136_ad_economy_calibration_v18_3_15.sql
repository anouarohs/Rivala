-- ════════════════════════════════════════════════════════════════════════
-- 0136 — Ad-economy calibration: ads are the revenue engine (v18.3.15)
-- ════════════════════════════════════════════════════════════════════════
-- Implements Scenario B of RIVALA_S93_MASTER_CTO_BRAINSTORM.md. Founder
-- insight (correct, backed by 2026 data): rewarded video ads are the scalable
-- revenue engine — a user watching 8-10 opt-in ads/day is where the money is,
-- and rewarded is the SAFE format (opt-in, 85-95% completion, 50% of users
-- WANT it, rewarded users buy 4x more). Benchmark is ~1.5 ads/session × ~5
-- sessions ≈ 7-8/day. The old `0133` cap of 3 left money on the table.
--
-- THE KEY ECONOMIC MOVE: raise the daily ad CAP (more monetized views) while
-- LOWERING coins/view — so ad-minted coin emission stays ~flat (no extra
-- inflation) but ad REVENUE ~2.6x. Same economy, more money.
--   old: 3 views × 50c = 150c/day   →   new: 8 views × 25c = 200c/day
--   (≈ flat emission, +166% monetized views)
--
-- Ads gate ONLY the farming/casual loops (mining, wheel, scratch, quiz,
-- derby, quests) — NEVER the prediction/tipster/leaderboard core (that would
-- cheapen the skill moat). These flags seed the per-loop opt-in ad slots the
-- Phase-1 UI will read. 100% feature-flag = hot-swappable, reversible.
-- LAW-06: flags only, no schema/logic edited.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Core ad lever: more views, same coin emission ─────────────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('ad_reward_daily_cap', '8',
   'v18.3.15: 3->8 rewarded-ad views/day. Rewarded is opt-in + wanted; benchmark ~7-8/day. The revenue engine.'),
  ('ad_reward_coins_base', '25',
   'v18.3.15: 50->25 coins/view. Cap x base held ~flat (8x25=200 ~ old 3x50=150) so more monetized views != more inflation.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── 2. Per-loop opt-in ad slots (config for the Phase-1 UI wiring) ────────
-- Pattern everywhere: "▶ watch a 15s ad → [bonus]". Opt-in, value-add, never
-- forced, never on the prediction/tipster core.
INSERT INTO feature_flags (key, value, description) VALUES
  ('ad_wheel_extra_spin_cap',    '2',
   'v18.3.15: ▶ ad -> +1 Rival Wheel spin, up to N/day (was coin-cost).'),
  ('ad_scratch_skip_cooldown_cap','1',
   'v18.3.15: ▶ ad -> skip the 12h scratch cooldown, up to N/day.'),
  ('ad_shootout_extra_shots',    '2',
   'v18.3.15: ▶ ad -> +N shootout shots beyond the free 3.'),
  ('ad_quiz_retry_cap',          '1',
   'v18.3.15: ▶ ad -> retry a wrong quiz for half credit, up to N/day.'),
  ('ad_derby_dd_discount_pct',   '50',
   'v18.3.15: ▶ ad -> N% off the Derby Double-Down cost, once/day.'),
  ('ad_daily_bonus_double_cap',  '1',
   'v18.3.15: ▶ ad -> 2x today''s daily-login bonus, up to N/day.'),
  ('ad_coin_topup_amount',       '50',
   'v18.3.15: ▶ ad -> +N coins at a coin-low / checkout moment (soft cap).'),
  ('ad_quest_double_cap',        '2',
   'v18.3.15: ▶ ad -> 2x a completed social-quest reward, up to N/day.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── 3. GCC growth signal (higher-eCPM markets to court) ──────────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('ad_priority_markets', '["SA","AE","QA","KW","BH","OM"]',
   'v18.3.15: GCC markets rival Tier-1 rewarded eCPM (Saudi iOS ~$17.5). Prioritize for ad-heavy surfaces / growth; Maghreb drives volume+virality.'),
  ('economy_version', '3',
   'v18.3.15: ad-monetized hybrid model active. Ads = revenue engine (farming loops); prediction/tipster core stays skill-pure + ad-free.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
