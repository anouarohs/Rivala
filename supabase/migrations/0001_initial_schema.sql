-- Rivala Initial Schema Migration
-- Version: 0001
-- Date: 2026-04-17
-- Description: Core tables for profiles, matches, predictions, economy

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create enums
CREATE TYPE user_role AS ENUM ('member','premium','tipster','verified_tipster','sponsor','founder');
CREATE TYPE division_tier AS ENUM ('rookie','starter','captain','ultra','elite','legend','icon');
CREATE TYPE match_status AS ENUM ('scheduled','live','ht','finished','postponed','cancelled');
CREATE TYPE prediction_status AS ENUM ('pending','won','lost','void','refunded');

-- Profiles table
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE,
  username text UNIQUE NOT NULL CHECK (username ~ '^[a-zA-Z0-9_]{3,20}$'),
  display_name text,
  avatar_url text,
  bio text CHECK (length(bio) <= 160),
  country_code text CHECK (length(country_code) = 2),
  language_pref text DEFAULT 'fr' CHECK (language_pref IN ('fr','ar','en')),
  role user_role DEFAULT 'member',
  division division_tier DEFAULT 'rookie',
  xp bigint DEFAULT 0,
  coins bigint DEFAULT 500 CHECK (coins >= -10000),
  lifetime_coins_earned bigint DEFAULT 500,
  lifetime_coins_burned bigint DEFAULT 0,
  streak_days int DEFAULT 0,
  last_login_at timestamptz,
  trust_score numeric(5,2) DEFAULT 50.00,
  is_banned boolean DEFAULT false,
  is_deleted boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Matches table
CREATE TABLE matches (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  api_football_id bigint UNIQUE NOT NULL,
  league_id bigint NOT NULL,
  season int NOT NULL,
  round text,
  home_team_id bigint NOT NULL,
  home_team_name text NOT NULL,
  away_team_id bigint NOT NULL,
  away_team_name text NOT NULL,
  kickoff_at timestamptz NOT NULL,
  status match_status DEFAULT 'scheduled',
  home_score int,
  away_score int,
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Predictions table
CREATE TABLE predictions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  match_id uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  pick_type text NOT NULL,
  pick_value jsonb NOT NULL,
  stake_coins bigint NOT NULL CHECK (stake_coins > 0),
  potential_return bigint NOT NULL,
  status prediction_status DEFAULT 'pending',
  settled_at timestamptz,
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_id, match_id, pick_type),
  UNIQUE(id, created_at)
);

-- Coin transactions ledger (append-only)
CREATE TABLE coin_transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  amount bigint NOT NULL,
  balance_after bigint NOT NULL,
  reason text NOT NULL,
  reference_id uuid,
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

-- Indexes
CREATE INDEX idx_profiles_username ON profiles(lower(username));
CREATE INDEX idx_profiles_country ON profiles(country_code) WHERE NOT is_deleted;
CREATE INDEX idx_profiles_division ON profiles(division);

CREATE INDEX idx_matches_kickoff ON matches(kickoff_at DESC);
CREATE INDEX idx_matches_status ON matches(status);
CREATE INDEX idx_matches_league_season ON matches(league_id, season);

CREATE INDEX idx_predictions_user ON predictions(user_id, created_at DESC);
CREATE INDEX idx_predictions_match ON predictions(match_id);
CREATE INDEX idx_predictions_status ON predictions(status);

CREATE INDEX idx_coin_tx_user ON coin_transactions(user_id, created_at DESC);

-- Updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_matches_updated_at BEFORE UPDATE ON matches
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Comments
COMMENT ON TABLE profiles IS 'User profiles with XP, coins, division, and trust score';
COMMENT ON TABLE matches IS 'Football matches from API-Football';
COMMENT ON TABLE predictions IS 'User predictions on matches';
COMMENT ON TABLE coin_transactions IS 'Append-only ledger for all coin movements';
