-- Migration 0005: Matches + match events + match follows

-- Drop and recreate matches with full schema (0001 had a simplified version)
-- We add columns if they don't exist to be additive.

ALTER TABLE matches
  ADD COLUMN IF NOT EXISTS season_id uuid REFERENCES seasons,
  ADD COLUMN IF NOT EXISTS home_club_id uuid REFERENCES clubs,
  ADD COLUMN IF NOT EXISTS away_club_id uuid REFERENCES clubs,
  ADD COLUMN IF NOT EXISTS venue text,
  ADD COLUMN IF NOT EXISTS phase text,
  ADD COLUMN IF NOT EXISTS is_competitive boolean DEFAULT true,
  ADD COLUMN IF NOT EXISTS is_featured boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS is_derby boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS importance_score int DEFAULT 50,
  ADD COLUMN IF NOT EXISTS odds_home numeric(6,2),
  ADD COLUMN IF NOT EXISTS odds_draw numeric(6,2),
  ADD COLUMN IF NOT EXISTS odds_away numeric(6,2),
  ADD COLUMN IF NOT EXISTS odds_last_updated_at timestamptz,
  ADD COLUMN IF NOT EXISTS raw_payload jsonb;

-- Ensure the canonical external_id column name matches blueprint
-- Blueprint uses external_id (int), 0001 used api_football_id (bigint)
-- Add external_id as alias if not already present
ALTER TABLE matches ADD COLUMN IF NOT EXISTS external_id int;

-- Index for live matches
CREATE INDEX IF NOT EXISTS idx_match_live ON matches(status) WHERE status = 'live';
CREATE INDEX IF NOT EXISTS idx_match_league_season ON matches(league_id, season_id);

-- Match events (goals, cards, subs from API-Football)
CREATE TABLE IF NOT EXISTS match_events (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  match_id uuid NOT NULL REFERENCES matches ON DELETE CASCADE,
  minute int,
  type text NOT NULL CHECK (type IN ('goal','card','substitution','var','penalty')),
  team_id int,                             -- API-Football team_id
  player_id int,                           -- API-Football player_id
  player_name text,
  assist_player_id int,
  assist_player_name text,
  detail text,                             -- 'Normal Goal', 'Penalty', 'Yellow Card', etc.
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

-- Partition for 2026 matches
CREATE TABLE IF NOT EXISTS match_events_2026_05 PARTITION OF match_events
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE IF NOT EXISTS match_events_2026_06 PARTITION OF match_events
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');
CREATE TABLE IF NOT EXISTS match_events_2026_07 PARTITION OF match_events
  FOR VALUES FROM ('2026-07-01') TO ('2026-08-01');

ALTER TABLE match_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "match_events_select_public" ON match_events FOR SELECT USING (true);

-- Match follows (user follows a match for alerts)
CREATE TABLE IF NOT EXISTS match_follows (
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  match_id uuid NOT NULL REFERENCES matches ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  PRIMARY KEY (user_id, match_id)
);

CREATE INDEX IF NOT EXISTS idx_match_follows_match ON match_follows(match_id);

ALTER TABLE match_follows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "match_follows_select_self" ON match_follows FOR SELECT
  USING (auth.uid() = user_id);
CREATE POLICY "match_follows_insert_self" ON match_follows FOR INSERT
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY "match_follows_delete_self" ON match_follows FOR DELETE
  USING (auth.uid() = user_id);
