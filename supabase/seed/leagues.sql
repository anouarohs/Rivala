-- Seed data for major leagues
-- This is reference data, actual fixtures come from API-Football

-- Note: In production, leagues will be synced from API-Football
-- This is just for local dev reference

INSERT INTO public.leagues (id, name, country, logo_url) VALUES
  (39, 'Premier League', 'England', 'https://media.api-sports.io/football/leagues/39.png'),
  (140, 'La Liga', 'Spain', 'https://media.api-sports.io/football/leagues/140.png'),
  (78, 'Bundesliga', 'Germany', 'https://media.api-sports.io/football/leagues/78.png'),
  (135, 'Serie A', 'Italy', 'https://media.api-sports.io/football/leagues/135.png'),
  (61, 'Ligue 1', 'France', 'https://media.api-sports.io/football/leagues/61.png'),
  (2, 'UEFA Champions League', 'World', 'https://media.api-sports.io/football/leagues/2.png'),
  (3, 'UEFA Europa League', 'World', 'https://media.api-sports.io/football/leagues/3.png'),
  (1, 'World Cup', 'World', 'https://media.api-sports.io/football/leagues/1.png'),
  (12, 'CAF Africa Cup of Nations', 'Africa', 'https://media.api-sports.io/football/leagues/12.png'),
  (200, 'Botola Pro', 'Morocco', 'https://media.api-sports.io/football/leagues/200.png')
ON CONFLICT (id) DO NOTHING;
