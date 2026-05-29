-- ════════════════════════════════════════════════════════════════════════
-- 0133 — Economy v2: fair "everyone wins" calibration (v18.3.7)
-- ════════════════════════════════════════════════════════════════════════
-- Implements docs/RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md. S90 diagnosed
-- free-earn inflation (~2,300c/day engaged vs the 0073 target of 200/day):
-- coins became worthless → no pride for the community, no value for payers,
-- no sustainable revenue for the founder. The fix is NOT to gut earning (that
-- punishes the community + retention) — it is to (1) TRIM the 3 runaway
-- faucets ~30%, keeping the casual newcomer's day UNCHANGED, and (2) DEEPEN
-- the sinks so the coin loop closes and an aspirational gap appears.
--
-- DOCTRINE: you WIN with skill (free, equal ladder); you BUY expression /
-- reach / convenience — never rank. This keeps everyone winning on their own
-- axis and keeps Rivala clear of Apple 5.3.4.
--
-- 100% feature-flag driven → HOT-SWAPPABLE post-deploy without a migration.
-- These are the recommended LAUNCH DEFAULTS; A/B vs retention + ARPU in week 1
-- and tune live. Upserts → idempotent + reversible. LAW-06: no prior file
-- edited; coin values were always flags, not hardcode.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Faucet trims — "generous but meaningful" (targets the optimizer,
--       NOT the newcomer; daily-login / missions / quiz / wheel untouched) ──
INSERT INTO feature_flags (key, value, description) VALUES
  ('power_slot_rewards', '[20,40,75]',
   'v18.3.7 fair-calibration: trimmed from [25,50,100] (-23% base).'),
  ('power_combo_bonus', '40',
   'v18.3.7: trimmed from 50 (3-slot completion bonus).'),
  ('derby_combo_bonus', '350',
   'v18.3.7: trimmed from 500; still 350-1050 with the x1->x3 streak escalator (top daily prize).'),
  ('ad_reward_coins_base', '50',
   'v18.3.7: per-view 75->50, but daily cap 2->3 = +50% impressions, same ~150c/day (2-sided win).'),
  ('ad_reward_daily_cap', '3',
   'v18.3.7: 2->3 rewarded-ad views/day (more ad revenue at lower coin/view).')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── 2. Sink ladder — give coins a desirable destination (coin standard:
--       1c ≈ $0.0071 from the $9.99=1400c pack). Prices seeded as flags;
--       cosmetics/contest/double-down UI follows incrementally. ────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('cosmetic_price_common',    '1000',
   'v18.3.7 sink: entry cosmetic (~1 day of engaged earn).'),
  ('cosmetic_price_rare',      '5000',
   'v18.3.7 sink: rare club skin / mascot variant (~4 days).'),
  ('cosmetic_price_epic',      '15000',
   'v18.3.7 sink: seasonal cosmetic (~2 weeks).'),
  ('cosmetic_price_legendary', '40000',
   'v18.3.7 sink: prestige — the ~1-month aspirational target (or buy the Legend pack).'),
  ('derby_double_down_cost',   '500',
   'v18.3.7 sink: spend coins to 2x a Derby pick reward. Risk/reward, NOT chance-for-cash (virtual in, virtual out).'),
  ('contest_entry_cost',       '250',
   'v18.3.7 sink: weekly skill-contest buy-in -> coin prize pool.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── 3. Store reposition — sell expression/reach/convenience, not coins ────
INSERT INTO feature_flags (key, value, description) VALUES
  ('store_lead_with', 'premium',
   'v18.3.7: store leads with Premium (x1.5 + perks) + WC2026 Pass + cosmetics, not coin packs.'),
  ('coin_packs_role', 'gift',
   'v18.3.7: coin packs framed as gifting/convenience (engaged users out-earn them — by design).')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── 4. Inflation telemetry marker (for the weekly emission-vs-sink watch) ─
INSERT INTO feature_flags (key, value, description) VALUES
  ('economy_version', '2',
   'v18.3.7: fair-calibration active. Watch mining_blocks net emission vs sink weekly; tune faucets via flags.')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
