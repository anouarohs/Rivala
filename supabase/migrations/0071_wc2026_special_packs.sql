-- S76.7.2 — WC2026 Special Coin Packs
-- Feature-flag driven, active 1 June → 31 July 2026.
-- These packs appear in StoreScreen only when wc2026_pack_active = 'true'.

-- Repair (LAW-06 self-heal): coin_packs from 0007_economy.sql lacks i18n
-- label columns. Add them idempotently before INSERT so this migration
-- can apply cleanly on a fresh DB. Original 0071 had never deployed.
ALTER TABLE coin_packs ADD COLUMN IF NOT EXISTS label_en text;
ALTER TABLE coin_packs ADD COLUMN IF NOT EXISTS label_fr text;
ALTER TABLE coin_packs ADD COLUMN IF NOT EXISTS label_ar text;

-- Insert WC2026 special pack (inactive by default — activate 1 June 2026)
INSERT INTO coin_packs (sku, coins, price_usd, label_en, label_fr, label_ar, is_active)
VALUES
  ('rivala_wc2026', 5000, 7.99, 'WC2026 Pack', 'Pack CM2026', 'باقة كأس العالم 2026', false),
  ('rivala_season_pass', 15000, 14.99, 'Season Pass', 'Pass Saison', 'تذكرة الموسم', true)
ON CONFLICT (sku) DO NOTHING;

-- Feature flag for WC2026 pack activation
INSERT INTO feature_flags (key, value)
VALUES ('wc2026_pack_active', 'false')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Feature flag for premium subscription pricing
INSERT INTO feature_flags (key, value)
VALUES
  ('premium_monthly_price_usd', '4.99'),
  ('premium_yearly_price_usd', '39.99')
ON CONFLICT (key) DO NOTHING;
