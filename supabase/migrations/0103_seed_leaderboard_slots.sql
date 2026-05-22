-- v17 — Seed 9 leaderboard stand slots.
--
-- These slots are NEVER purchased. They are auto-populated weekly by the
-- assign-leaderboard-stands cron EF (Monday 00:01 UTC). Selection criteria
-- pull from leaderboard_entries snapshots.
--
-- All prices are 0 (NULL) because there is no purchase path. The columns
-- price_24h_usd / price_7d_usd / price_30d_usd remain NULL on these rows.
--
-- See docs/RIVALA_v17_3STAND_ARCHITECTURE.md §2 for the criteria spec.

INSERT INTO stand_slots
  (code, zone, description_fr, max_simultaneous, price_24h_usd, price_7d_usd, price_30d_usd, sort_order, kind)
VALUES
  ('leaderboard_top1_global',
   'homepage_top_global',
   'Top 1 mondial — featured this week',
   1, NULL, NULL, NULL, 1, 'leaderboard'),
  ('leaderboard_top3_country_MA',
   'homepage_top_country_MA',
   'Top 3 Maroc — featured this week',
   3, NULL, NULL, NULL, 2, 'leaderboard'),
  ('leaderboard_top3_country_DZ',
   'homepage_top_country_DZ',
   'Top 3 Algérie — featured this week',
   3, NULL, NULL, NULL, 3, 'leaderboard'),
  ('leaderboard_top3_country_TN',
   'homepage_top_country_TN',
   'Top 3 Tunisie — featured this week',
   3, NULL, NULL, NULL, 4, 'leaderboard'),
  ('leaderboard_top3_country_EG',
   'homepage_top_country_EG',
   'Top 3 Égypte — featured this week',
   3, NULL, NULL, NULL, 5, 'leaderboard'),
  ('leaderboard_tipster_otw',
   'homepage_tipster_otw',
   'Tipster of the Week — voted by community',
   1, NULL, NULL, NULL, 6, 'leaderboard'),
  ('leaderboard_underdog_week',
   'homepage_underdog',
   'Underdog of the week — best upset wins last 7d',
   1, NULL, NULL, NULL, 7, 'leaderboard'),
  ('leaderboard_streak_week',
   'homepage_streak',
   'Longest active streak — featured this week',
   1, NULL, NULL, NULL, 8, 'leaderboard'),
  ('leaderboard_climber_week',
   'homepage_climber',
   'Biggest rank delta — featured climber',
   1, NULL, NULL, NULL, 9, 'leaderboard')
ON CONFLICT (code) DO UPDATE SET
  zone = EXCLUDED.zone,
  description_fr = EXCLUDED.description_fr,
  max_simultaneous = EXCLUDED.max_simultaneous,
  kind = EXCLUDED.kind,
  is_active = true;

COMMENT ON TABLE leaderboard_stands IS
  'v17 - Auto-rotated weekly featured users. 9 slots seeded in 0103.';
