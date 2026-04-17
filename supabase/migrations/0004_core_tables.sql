-- Migration 0004: Core identity tables
-- clubs, leagues, seasons, username_history, device_installations
-- Profiles extended columns

-- Clubs table
CREATE TABLE IF NOT EXISTS clubs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  external_id int,                          -- API-Football team_id
  name text NOT NULL,
  short_name text,
  country_code text CHECK (length(country_code) = 2),
  logo_url text,
  is_national_team boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_clubs_country ON clubs(country_code);
CREATE INDEX IF NOT EXISTS idx_clubs_external ON clubs(external_id) WHERE external_id IS NOT NULL;

ALTER TABLE clubs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "clubs_select_public" ON clubs FOR SELECT USING (true);

-- Leagues table
CREATE TABLE IF NOT EXISTS leagues (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  external_id int,                          -- API-Football league_id
  name text NOT NULL,
  country_code text,
  logo_url text,
  is_active boolean DEFAULT true,
  priority int DEFAULT 50,                  -- higher = shown first
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_leagues_country ON leagues(country_code);
CREATE INDEX IF NOT EXISTS idx_leagues_external ON leagues(external_id) WHERE external_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_leagues_priority ON leagues(priority DESC) WHERE is_active = true;

ALTER TABLE leagues ENABLE ROW LEVEL SECURITY;
CREATE POLICY "leagues_select_public" ON leagues FOR SELECT USING (true);

-- Seasons table
CREATE TABLE IF NOT EXISTS seasons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  league_id uuid REFERENCES leagues,
  year int NOT NULL,
  starts_at timestamptz,
  ends_at timestamptz,
  is_current boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  UNIQUE(league_id, year)
);

ALTER TABLE seasons ENABLE ROW LEVEL SECURITY;
CREATE POLICY "seasons_select_public" ON seasons FOR SELECT USING (true);

-- Extend profiles table with missing columns from blueprint
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS club_id uuid REFERENCES clubs,
  ADD COLUMN IF NOT EXISTS favorite_national_team text,
  ADD COLUMN IF NOT EXISTS favorite_league_id uuid REFERENCES leagues,
  ADD COLUMN IF NOT EXISTS timezone text DEFAULT 'UTC',
  ADD COLUMN IF NOT EXISTS display_name text,
  ADD COLUMN IF NOT EXISTS reputation_score numeric(5,2) DEFAULT 50.00,
  ADD COLUMN IF NOT EXISTS lifetime_coins_earned bigint DEFAULT 500,
  ADD COLUMN IF NOT EXISTS lifetime_coins_burned bigint DEFAULT 0,
  ADD COLUMN IF NOT EXISTS streak_quiz_days int DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_seen_at timestamptz,
  ADD COLUMN IF NOT EXISTS is_shadow_banned boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS deleted_at timestamptz;

-- Username history (for pseudo changes)
CREATE TABLE IF NOT EXISTS username_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  old_username text NOT NULL,
  new_username text NOT NULL,
  changed_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_username_hist_user ON username_history(user_id, changed_at DESC);

ALTER TABLE username_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "username_history_select_self" ON username_history FOR SELECT
  USING (auth.uid() = user_id);

-- Device installations (anti-multi-account)
CREATE TABLE IF NOT EXISTS device_installations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  device_fingerprint text NOT NULL,
  platform text NOT NULL CHECK (platform IN ('android','ios','web')),
  app_version text,
  ip_hash text,
  first_seen_at timestamptz DEFAULT now(),
  last_seen_at timestamptz DEFAULT now(),
  UNIQUE(user_id, device_fingerprint)
);

CREATE INDEX IF NOT EXISTS idx_device_fp ON device_installations(device_fingerprint);
CREATE INDEX IF NOT EXISTS idx_device_user ON device_installations(user_id);

ALTER TABLE device_installations ENABLE ROW LEVEL SECURITY;
-- Only service_role can write; users can see their own
CREATE POLICY "device_select_self" ON device_installations FOR SELECT
  USING (auth.uid() = user_id);
