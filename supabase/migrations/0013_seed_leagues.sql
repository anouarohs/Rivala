-- Migration 0013: Seed leagues (30 active leagues)

INSERT INTO leagues (external_id, name, country_code, priority, is_active) VALUES
-- International
(1, 'World Cup 2026', 'XX', 100, true),
(2, 'UEFA Champions League', 'EU', 95, true),
(4, 'UEFA Europa League', 'EU', 85, true),
(848, 'UEFA Conference League', 'EU', 75, true),
(6, 'Africa Cup of Nations', 'AF', 90, true),
(5, 'UEFA Nations League', 'EU', 70, true),
-- Top 5 European
(39, 'Premier League', 'GB', 92, true),
(140, 'La Liga', 'ES', 90, true),
(78, 'Bundesliga', 'DE', 88, true),
(135, 'Serie A', 'IT', 87, true),
(61, 'Ligue 1', 'FR', 86, true),
-- MENA focus
(200, 'Botola Pro', 'MA', 95, true),
(197, 'Ligue Professionnelle 1', 'DZ', 88, true),
(201, 'Ligue 1 (Tunisia)', 'TN', 85, true),
(65, 'Egyptian Premier League', 'EG', 84, true),
(307, 'Saudi Pro League', 'SA', 83, true),
(188, 'UAE Pro League', 'AE', 80, true),
-- Africa
(12, 'CAF Champions League', 'AF', 88, true),
(13, 'CAF Confederation Cup', 'AF', 78, true),
(207, 'CHAN', 'AF', 72, true),
-- Other major leagues
(94, 'Primeira Liga', 'PT', 80, true),
(88, 'Eredivisie', 'NL', 78, true),
(144, 'Jupiler Pro League', 'BE', 75, true),
(113, 'Allsvenskan', 'SE', 65, true),
(283, 'Super Lig', 'TR', 77, true),
(235, 'Russian Premier League', 'RU', 70, true),
(169, 'Scottish Premiership', 'GB', 68, true),
(218, 'MLS', 'US', 72, true),
(2013, 'Liga MX', 'MX', 73, true),
(71, 'Serie A Brasil', 'BR', 74, true)
ON CONFLICT (external_id) DO NOTHING;
