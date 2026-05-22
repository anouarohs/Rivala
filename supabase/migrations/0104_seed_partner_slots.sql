-- v17 — Seed 7 partner stand slots (zones reserved for B2B contracts).
--
-- These slots are NEVER auto-rotated. They sit empty until a row is added
-- to partner_stand_contracts pointing at the slot. Pricing is contract-
-- negotiated, so price columns stay NULL.
--
-- The slots themselves are seeded so the v_active_stands view + the Flutter
-- StandRepository.getActiveStandsForZone(zone) call works on day 1 (returns
-- empty until a contract activates).
--
-- See docs/RIVALA_v17_3STAND_ARCHITECTURE.md §4 for the partner type spec.

INSERT INTO stand_slots
  (code, zone, description_fr, max_simultaneous, price_24h_usd, price_7d_usd, price_30d_usd, sort_order, kind)
VALUES
  ('partner_homepage_banner',
   'homepage_partner_top',
   'Bannière partenaire haut de page (16:5, plein écran)',
   1, NULL, NULL, NULL, 100, 'partner'),
  ('partner_match_sponsor_marquee',
   'match_marquee_sponsor',
   'Marquee match — sponsor banner header',
   1, NULL, NULL, NULL, 110, 'partner'),
  ('partner_match_room_sponsor',
   'chat_match_partner',
   'Sponsor strip in match chat room (during match window)',
   1, NULL, NULL, NULL, 120, 'partner'),
  ('partner_push_sponsor',
   'push_partner_inline',
   'Push notification sponsor inline label',
   1, NULL, NULL, NULL, 130, 'partner'),
  ('partner_onboarding_welcome',
   'onboarding_partner',
   'Onboarding welcome screen — sponsor logo (1× per session)',
   1, NULL, NULL, NULL, 140, 'partner'),
  ('partner_wallet_promo',
   'wallet_partner_offer',
   'Wallet screen partner promo (e.g. Inwi 100 R-Coins offer)',
   1, NULL, NULL, NULL, 150, 'partner'),
  ('partner_leaderboard_sponsor',
   'leaderboard_top_sponsor',
   'Leaderboard header sponsor — "Top 10 powered by X"',
   1, NULL, NULL, NULL, 160, 'partner')
ON CONFLICT (code) DO UPDATE SET
  zone = EXCLUDED.zone,
  description_fr = EXCLUDED.description_fr,
  max_simultaneous = EXCLUDED.max_simultaneous,
  kind = EXCLUDED.kind,
  is_active = true;

-- These 7 zones never appear in the purchased pool. Even if a tipster
-- accidentally tries to book one, the existing book_stand_v1 RPC checks
-- max_simultaneous and slot kind via 0102 — flow rejects the booking.
