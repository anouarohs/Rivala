-- =============================================================================
-- Rivala Dev Seed — Idempotent local development data
-- Applied automatically by `supabase db reset`
-- =============================================================================

-- 0. Dev user profile
-- NOTE: Cannot insert directly into profiles because id is FK to auth.users.
-- The dev bypass in login_screen.dart handles profile creation after signUp.
-- This section is intentionally empty.

-- 1. Featured live match: PSG vs Real Madrid (Champions League)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  home_score, away_score,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900001, 1, 2026,
  85, 541,
  'Paris SG', 'Real Madrid',
  'Paris Saint-Germain', 'Real Madrid',
  'Paris SG', 'Real Madrid',
  'باريس سان جيرمان', 'ريال مدريد',
  'live', now() - interval '42 minutes',
  2, 1,
  'Ligue des Champions', 'Champions League', 'دوري أبطال أوروبا',
  'https://media.api-sports.io/football/leagues/2.png',
  true, false, 2
) ON CONFLICT (api_football_id) DO UPDATE SET
  status = 'live',
  home_score = 2,
  away_score = 1,
  kickoff_at = now() - interval '42 minutes';

-- 2. Upcoming match: Man City vs Bayern (tomorrow)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900002, 1, 2026,
  50, 157,
  'Manchester City', 'Bayern Munich',
  'Manchester City', 'Bayern Munich',
  'Manchester City', 'Bayern Munich',
  'مانشستر سيتي', 'بايرن ميونخ',
  'scheduled', now() + interval '1 day' + interval '3 hours',
  'Ligue des Champions', 'Champions League', 'دوري أبطال أوروبا',
  'https://media.api-sports.io/football/leagues/2.png',
  true, false, 2
) ON CONFLICT (api_football_id) DO NOTHING;

-- 3. Upcoming match: Wydad vs Raja (Botola derby)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900003, 1, 2026,
  1050, 1051,
  'Wydad AC', 'Raja CA',
  'Wydad AC', 'Raja CA',
  'Wydad AC', 'Raja CA',
  'الوداد الرياضي', 'الرجاء الرياضي',
  'scheduled', now() + interval '2 days',
  'Botola Pro', 'Botola Pro', 'البطولة الاحترافية',
  'https://media.api-sports.io/football/leagues/200.png',
  true, true, 200
) ON CONFLICT (api_football_id) DO NOTHING;

-- 4. Match stats for the live match
INSERT INTO match_stats (match_id, home_possession, away_possession, home_shots, away_shots, home_xg, away_xg)
SELECT id, 58, 42, 14, 9, 1.82, 0.94
FROM matches WHERE api_football_id = 900001
ON CONFLICT (match_id) DO UPDATE SET
  home_possession = 58,
  away_possession = 42,
  home_shots = 14,
  away_shots = 9,
  home_xg = 1.82,
  away_xg = 0.94;

-- 5. Match events for the live match
INSERT INTO match_events (match_id, type, minute, player_name, team_id)
SELECT id, 'goal', 23, 'Ousmane Dembélé', 85
FROM matches WHERE api_football_id = 900001;

INSERT INTO match_events (match_id, type, minute, player_name, team_id)
SELECT id, 'goal', 38, 'Achraf Hakimi', 85
FROM matches WHERE api_football_id = 900001;

INSERT INTO match_events (match_id, type, minute, player_name, team_id)
SELECT id, 'goal', 41, 'Vinícius Jr', 541
FROM matches WHERE api_football_id = 900001;

INSERT INTO match_events (match_id, type, minute, player_name, team_id, detail)
SELECT id, 'card', 35, 'Casemiro', 541, 'Yellow Card'
FROM matches WHERE api_football_id = 900001;

-- 6. Tipster profiles
-- NOTE: tipster_profiles.user_id is FK to profiles which is FK to auth.users.
-- Cannot seed without a real auth user. The dev bypass handles this.

-- 7. Missions seed (daily + permanent)
INSERT INTO missions (code, type, name_fr, name_en, name_ar, description_fr, reward_coins, reward_xp, condition, is_active)
VALUES
  ('daily_3_picks', 'daily', '3 Pronostics', '3 Predictions', '3 توقعات', 'Fais 3 pronostics aujourd''hui', 50, 10, '{"action": "predict", "count": 3}', true),
  ('daily_chat', 'daily', 'Participe au Chat', 'Join the Chat', 'شارك في الدردشة', 'Envoie un message dans un salon', 30, 5, '{"action": "chat_message", "count": 1}', true),
  ('permanent_first_win', 'permanent', 'Première Victoire', 'First Win', 'أول فوز', 'Gagne ton premier pronostic', 200, 50, '{"action": "prediction_won", "count": 1}', true),
  ('permanent_streak_5', 'permanent', 'Série de 5', 'Streak of 5', 'سلسلة 5', 'Atteins une série de 5 victoires', 500, 100, '{"action": "streak", "count": 5}', true)
ON CONFLICT (code) DO NOTHING;

-- 8. Leaderboard snapshots
-- NOTE: leaderboard_snapshots.user_id is FK to profiles.
-- Cannot seed without a real auth user. Country War section will show empty
-- in dev until a real user makes predictions.


-- ═══════════════════════════════════════════════════════════════════════════════
-- 9. Additional matches for richer local testing (S75.v11)
-- ═══════════════════════════════════════════════════════════════════════════════

-- Upcoming: Maroc vs Brésil (WC2026 — the hard launch target match)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900004, 1, 2026,
  31, 6,
  'Maroc', 'Brésil',
  'Maroc', 'Brésil',
  'Morocco', 'Brazil',
  'المغرب', 'البرازيل',
  'scheduled', '2026-06-13 18:00:00+00',
  'Coupe du Monde 2026', 'World Cup 2026', 'كأس العالم 2026',
  'https://media.api-sports.io/football/leagues/1.png',
  true, false, 1
) ON CONFLICT (api_football_id) DO NOTHING;

-- Upcoming: Algérie vs Argentine (WC2026)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900005, 1, 2026,
  1530, 26,
  'Algérie', 'Argentine',
  'Algérie', 'Argentine',
  'Algeria', 'Argentina',
  'الجزائر', 'الأرجنتين',
  'scheduled', '2026-06-14 21:00:00+00',
  'Coupe du Monde 2026', 'World Cup 2026', 'كأس العالم 2026',
  'https://media.api-sports.io/football/leagues/1.png',
  true, false, 1
) ON CONFLICT (api_football_id) DO NOTHING;

-- Upcoming: Barça vs Liverpool (Champions League)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900006, 1, 2026,
  529, 40,
  'FC Barcelona', 'Liverpool',
  'FC Barcelone', 'Liverpool',
  'FC Barcelona', 'Liverpool',
  'برشلونة', 'ليفربول',
  'scheduled', now() + interval '5 hours',
  'Ligue des Champions', 'Champions League', 'دوري أبطال أوروبا',
  'https://media.api-sports.io/football/leagues/2.png',
  true, false, 2
) ON CONFLICT (api_football_id) DO NOTHING;

-- Live: Al Ahly vs Espérance (CAF Champions League)
INSERT INTO matches (
  api_football_id, league_id, season,
  home_team_id, away_team_id,
  home_team_name, away_team_name,
  home_team_name_fr, away_team_name_fr,
  home_team_name_en, away_team_name_en,
  home_team_name_ar, away_team_name_ar,
  status, kickoff_at,
  home_score, away_score,
  league_name_fr, league_name_en, league_name_ar,
  league_logo,
  is_featured, is_derby, api_league_id
) VALUES (
  900007, 1, 2026,
  1032, 1067,
  'Al Ahly', 'Espérance Tunis',
  'Al Ahly', 'Espérance de Tunis',
  'Al Ahly', 'Espérance Tunis',
  'الأهلي', 'الترجي التونسي',
  'live', now() - interval '67 minutes',
  1, 1,
  'Ligue des Champions CAF', 'CAF Champions League', 'دوري أبطال أفريقيا',
  'https://media.api-sports.io/football/leagues/12.png',
  true, false, 12
) ON CONFLICT (api_football_id) DO UPDATE SET
  status = 'live',
  home_score = 1,
  away_score = 1,
  kickoff_at = now() - interval '67 minutes';

-- 10. Quizzes seed for local testing
-- LAW-06 self-heal: quizzes uses `payload` (jsonb) not `questions`,
-- `reward_perfect_coins` not `reward_coins`, uuid `id` (default), and
-- requires `type` (NOT NULL) per 0011_leaderboards_badges.sql.
INSERT INTO quizzes (
  type, title_fr, title_en, title_ar,
  reward_perfect_coins, is_active, payload
)
VALUES (
  'culture_foot',
  'Football IQ du Jour',
  'Daily Football IQ',
  'اختبار كرة القدم اليومي',
  100,
  true,
  '{"questions":[
    {"q_fr": "Qui a marqué le plus de buts en Coupe du Monde ?", "q_en": "Who scored the most World Cup goals?", "q_ar": "من سجل أكبر عدد من الأهداف في كأس العالم؟", "options": ["Pelé", "Miroslav Klose", "Ronaldo", "Gerd Müller"], "answer": 1},
    {"q_fr": "En quelle année le Maroc a atteint les demi-finales du Mondial ?", "q_en": "In what year did Morocco reach the World Cup semi-finals?", "q_ar": "في أي عام وصل المغرب إلى نصف نهائي كأس العالم؟", "options": ["2018", "2022", "2014", "2026"], "answer": 1},
    {"q_fr": "Combien de Ballons d''Or a Messi ?", "q_en": "How many Ballon d''Or has Messi won?", "q_ar": "كم كرة ذهبية فاز بها ميسي؟", "options": ["6", "7", "8", "5"], "answer": 2}
  ]}'::jsonb
);
