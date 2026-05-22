-- v17 — Europe expansion: Anouar directive (2026-05-23) "on vise aussi
-- les grosses ligues, zone Europe importante !"
--
-- Closes gaps in 3 areas:
--   1. Stand slots league_banner_* for Liga / Bundesliga / Serie A /
--      Champions League / Europa League (top European cups).
--   2. Stand slots chat_room_pin_country_* for ES / DE / IT / GB / NL /
--      PT / BE (top European fan markets).
--   3. Leaderboard slots top3_country_* for ES / DE / IT / GB / NL / PT /
--      BE (matches the chat zones for full localized featuring).
--
-- All three categories are append-only; no edits to 0013 / 0016 / 0103.
-- Pricing for Europe stand slots aligns with existing pattern :
--   premium_league (UCL / Premier League / Liga) : 19 / 89 / 299 USD
--   tier_1        (Bundesliga / Serie A / Ligue1) : 14-19 / 69-89 / 229-299
--   tier_2        (Eredivisie / Primeira Liga)    : 9 / 49 / 149
--   country_pin   (FR / GB / ES / DE / IT / etc.)  : 9 / 49 / 159 (matches MENA)

-- ── 1. European league banners (3 new entries) ──────────────────────
INSERT INTO stand_slots
  (code, zone, description_fr, max_simultaneous, price_24h_usd,
   price_7d_usd, price_30d_usd, sort_order, kind)
VALUES
  ('league_banner_la_liga',
   'league_banner_la_liga',
   'Page La Liga — bannière sponsorisée',
   1, 19, 89, 299, 63, 'purchased'),
  ('league_banner_bundesliga',
   'league_banner_bundesliga',
   'Page Bundesliga — bannière sponsorisée',
   1, 14, 69, 229, 64, 'purchased'),
  ('league_banner_serie_a',
   'league_banner_serie_a',
   'Page Serie A — bannière sponsorisée',
   1, 14, 69, 229, 65, 'purchased'),
  ('league_banner_ucl',
   'league_banner_ucl',
   'Page UEFA Champions League — bannière sponsorisée premium',
   1, 29, 149, 499, 66, 'purchased'),
  ('league_banner_uel',
   'league_banner_uel',
   'Page UEFA Europa League — bannière sponsorisée',
   1, 14, 69, 229, 67, 'purchased'),
  ('league_banner_eredivisie',
   'league_banner_eredivisie',
   'Page Eredivisie — bannière sponsorisée',
   1, 9, 49, 149, 68, 'purchased'),
  ('league_banner_primeira',
   'league_banner_primeira',
   'Page Primeira Liga — bannière sponsorisée',
   1, 9, 49, 149, 69, 'purchased')
ON CONFLICT (code) DO UPDATE SET
  zone = EXCLUDED.zone,
  description_fr = EXCLUDED.description_fr,
  price_24h_usd = EXCLUDED.price_24h_usd,
  price_7d_usd = EXCLUDED.price_7d_usd,
  price_30d_usd = EXCLUDED.price_30d_usd,
  kind = EXCLUDED.kind,
  is_active = true;

-- ── 2. European country chat room pins ────────────────────────────
-- ISO codes matching profiles.country_code values used by chat rooms.
INSERT INTO stand_slots
  (code, zone, description_fr, max_simultaneous, price_24h_usd,
   price_7d_usd, price_30d_usd, sort_order, kind)
VALUES
  ('chat_room_pin_country_ES',
   'chat_room_pin_country_ES',
   'Salon Espagne — pin haut de page',
   1, 9, 49, 159, 44, 'purchased'),
  ('chat_room_pin_country_DE',
   'chat_room_pin_country_DE',
   'Salon Allemagne — pin haut de page',
   1, 9, 49, 159, 45, 'purchased'),
  ('chat_room_pin_country_IT',
   'chat_room_pin_country_IT',
   'Salon Italie — pin haut de page',
   1, 9, 49, 159, 46, 'purchased'),
  ('chat_room_pin_country_GB',
   'chat_room_pin_country_GB',
   'Salon UK — pin haut de page',
   1, 14, 69, 229, 47, 'purchased'),
  ('chat_room_pin_country_NL',
   'chat_room_pin_country_NL',
   'Salon Pays-Bas — pin haut de page',
   1, 9, 49, 159, 48, 'purchased'),
  ('chat_room_pin_country_PT',
   'chat_room_pin_country_PT',
   'Salon Portugal — pin haut de page',
   1, 9, 49, 159, 49, 'purchased'),
  ('chat_room_pin_country_BE',
   'chat_room_pin_country_BE',
   'Salon Belgique — pin haut de page',
   1, 9, 49, 159, 50, 'purchased')
ON CONFLICT (code) DO UPDATE SET
  zone = EXCLUDED.zone,
  description_fr = EXCLUDED.description_fr,
  price_24h_usd = EXCLUDED.price_24h_usd,
  price_7d_usd = EXCLUDED.price_7d_usd,
  price_30d_usd = EXCLUDED.price_30d_usd,
  kind = EXCLUDED.kind,
  is_active = true;

-- ── 3. European leaderboard top-3 slots (kind=leaderboard, free) ───
-- Auto-rotated weekly by assign-leaderboard-stands EF.
INSERT INTO stand_slots
  (code, zone, description_fr, max_simultaneous, price_24h_usd,
   price_7d_usd, price_30d_usd, sort_order, kind)
VALUES
  ('leaderboard_top3_country_FR',
   'homepage_top_country_FR',
   'Top 3 France — featured this week',
   3, NULL, NULL, NULL, 10, 'leaderboard'),
  ('leaderboard_top3_country_ES',
   'homepage_top_country_ES',
   'Top 3 Espagne — featured this week',
   3, NULL, NULL, NULL, 11, 'leaderboard'),
  ('leaderboard_top3_country_DE',
   'homepage_top_country_DE',
   'Top 3 Allemagne — featured this week',
   3, NULL, NULL, NULL, 12, 'leaderboard'),
  ('leaderboard_top3_country_IT',
   'homepage_top_country_IT',
   'Top 3 Italie — featured this week',
   3, NULL, NULL, NULL, 13, 'leaderboard'),
  ('leaderboard_top3_country_GB',
   'homepage_top_country_GB',
   'Top 3 UK — featured this week',
   3, NULL, NULL, NULL, 14, 'leaderboard'),
  ('leaderboard_top3_country_PT',
   'homepage_top_country_PT',
   'Top 3 Portugal — featured this week',
   3, NULL, NULL, NULL, 15, 'leaderboard'),
  ('leaderboard_top3_country_NL',
   'homepage_top_country_NL',
   'Top 3 Pays-Bas — featured this week',
   3, NULL, NULL, NULL, 16, 'leaderboard'),
  ('leaderboard_top3_country_BE',
   'homepage_top_country_BE',
   'Top 3 Belgique — featured this week',
   3, NULL, NULL, NULL, 17, 'leaderboard'),
  -- Top European league winners (top tipster per league per week)
  ('leaderboard_league_top_ucl',
   'homepage_top_league_ucl',
   'Top tipster UCL — featured this week',
   1, NULL, NULL, NULL, 20, 'leaderboard'),
  ('leaderboard_league_top_premier',
   'homepage_top_league_premier',
   'Top tipster Premier League — featured this week',
   1, NULL, NULL, NULL, 21, 'leaderboard'),
  ('leaderboard_league_top_la_liga',
   'homepage_top_league_la_liga',
   'Top tipster La Liga — featured this week',
   1, NULL, NULL, NULL, 22, 'leaderboard')
ON CONFLICT (code) DO UPDATE SET
  zone = EXCLUDED.zone,
  description_fr = EXCLUDED.description_fr,
  max_simultaneous = EXCLUDED.max_simultaneous,
  kind = EXCLUDED.kind,
  is_active = true;

-- ── Summary ────────────────────────────────────────────────────────
-- Total Europe additions in 0107:
--   Purchased league banners      : +7  (Liga, Bundesliga, Serie A,
--                                        UCL, UEL, Eredivisie, Primeira)
--   Purchased country chat pins  : +7  (ES, DE, IT, GB, NL, PT, BE)
--   Leaderboard country slots    : +8  (FR, ES, DE, IT, GB, PT, NL, BE)
--   Leaderboard league slots     : +3  (UCL, Premier, La Liga)
--   ─────────────────────────────────
--   Total new slots              : +25
--
-- Stand slot pool after 0107:
--   23 (existing 0016) + 9 (0103 leaderboard) + 7 (0104 partner) + 25 (0107)
--   = 64 active zones across 3 stand kinds, MENA + Europe coverage.

COMMENT ON TABLE stand_slots IS
  'v17 - Multi-region stand slot catalog. MENA (MA/DZ/TN/EG) + Europe '
  '(FR/ES/DE/IT/GB/NL/PT/BE) + Africa CAF + UEFA cups (UCL/UEL).';
