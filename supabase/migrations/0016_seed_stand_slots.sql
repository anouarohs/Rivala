-- Migration 0016: Seed stand slots catalog (section 12.2)

INSERT INTO stand_slots (code, zone, description_fr, max_simultaneous, price_24h_usd, price_7d_usd, price_30d_usd, sort_order) VALUES
('homepage_hero', 'homepage_hero', 'Accueil — top bannière (1 seul actif)', 1, 29, 149, 499, 10),
('homepage_tipster_1', 'homepage_tipster', 'Accueil — section tipsters slot 1', 3, 19, 89, 299, 20),
('homepage_tipster_2', 'homepage_tipster', 'Accueil — section tipsters slot 2', 3, 19, 89, 299, 21),
('homepage_tipster_3', 'homepage_tipster', 'Accueil — section tipsters slot 3', 3, 19, 89, 299, 22),
('chat_room_pin_fr', 'chat_room_pin_fr', 'Salon Général FR — pin haut de page', 1, 14, 69, 229, 30),
('chat_room_pin_ar', 'chat_room_pin_ar', 'Salon Général AR — pin haut de page', 1, 14, 69, 229, 31),
('chat_room_pin_country_MA', 'chat_room_pin_country_MA', 'Salon Maroc — pin haut de page', 1, 9, 49, 159, 40),
('chat_room_pin_country_DZ', 'chat_room_pin_country_DZ', 'Salon Algérie — pin haut de page', 1, 9, 49, 159, 41),
('chat_room_pin_country_TN', 'chat_room_pin_country_TN', 'Salon Tunisie — pin haut de page', 1, 9, 49, 159, 42),
('chat_room_pin_country_FR', 'chat_room_pin_country_FR', 'Salon France — pin haut de page', 1, 9, 49, 159, 43),
('chat_match_pin', 'chat_match_pin', 'Room match — pin pendant le match', 1, 9, NULL, NULL, 50),
('league_banner_botola', 'league_banner_botola', 'Page ligue Botola Pro', 1, 9, 49, 149, 60),
('league_banner_ligue1', 'league_banner_ligue1', 'Page Ligue 1', 1, 14, 69, 229, 61),
('league_banner_premier_league', 'league_banner_premier_league', 'Page Premier League', 1, 19, 89, 299, 62),
('tipster_tab_featured_1', 'tipster_tab_featured', 'Onglet Tipsters — vedette slot 1', 5, 19, 89, 299, 70),
('tipster_tab_featured_2', 'tipster_tab_featured', 'Onglet Tipsters — vedette slot 2', 5, 19, 89, 299, 71),
('tipster_tab_featured_3', 'tipster_tab_featured', 'Onglet Tipsters — vedette slot 3', 5, 19, 89, 299, 72),
('tipster_tab_featured_4', 'tipster_tab_featured', 'Onglet Tipsters — vedette slot 4', 5, 19, 89, 299, 73),
('tipster_tab_featured_5', 'tipster_tab_featured', 'Onglet Tipsters — vedette slot 5', 5, 19, 89, 299, 74),
('profile_suggested_1', 'profile_suggested', 'Suggéré sur profils similaires slot 1', 3, 14, 69, 229, 80),
('profile_suggested_2', 'profile_suggested', 'Suggéré sur profils similaires slot 2', 3, 14, 69, 229, 81),
('profile_suggested_3', 'profile_suggested', 'Suggéré sur profils similaires slot 3', 3, 14, 69, 229, 82)
ON CONFLICT (code) DO NOTHING;
