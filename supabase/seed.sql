-- =============================================================================
-- Rivala Dev Seed — Idempotent local development data
-- Applied automatically by `supabase db reset`
-- =============================================================================

-- 0. Dev user profile (for guest bypass mode)
-- This creates a fake profile so providers that need auth.uid() have data.
INSERT INTO profiles (id, username, display_name, country_code, coins_balance, streak_count, division, role, avatar_url)
VALUES (
  '00000000-0000-0000-0000-000000000001',
  'dev_user',
  'Dev Tester',
  'MA',
  5000,
  7,
  'captain',
  'user',
  null
) ON CONFLICT (id) DO UPDATE SET
  coins_balance = 5000,
  streak_count = 7;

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

-- 6. Tipster profiles (for Explore tab)
INSERT INTO tipster_profiles (user_id, is_active, win_rate_7d, win_rate_30d, total_picks, best_streak, followers_count, tipster_xp, tipster_level)
VALUES
  ('00000000-0000-0000-0000-000000000001', true, 72.5, 68.3, 156, 12, 340, 4500, 8)
ON CONFLICT (user_id) DO NOTHING;

-- 7. Missions seed (daily + permanent)
INSERT INTO missions (code, type, title_fr, title_en, title_ar, description_fr, coins_reward, xp_reward, is_active)
VALUES
  ('daily_3_picks', 'daily', '3 Pronostics', '3 Predictions', '3 توقعات', 'Fais 3 pronostics aujourd''hui', 50, 10, true),
  ('daily_chat', 'daily', 'Participe au Chat', 'Join the Chat', 'شارك في الدردشة', 'Envoie un message dans un salon', 30, 5, true),
  ('permanent_first_win', 'permanent', 'Première Victoire', 'First Win', 'أول فوز', 'Gagne ton premier pronostic', 200, 50, true),
  ('permanent_streak_5', 'permanent', 'Série de 5', 'Streak of 5', 'سلسلة 5', 'Atteins une série de 5 victoires', 500, 100, true)
ON CONFLICT (code) DO NOTHING;

-- 8. Leaderboard snapshots (for Country War section)
INSERT INTO leaderboard_snapshots (user_id, scope, rank, points, win_rate, picks_count)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'weekly', 1, 2450, 72.5, 28)
ON CONFLICT DO NOTHING;

