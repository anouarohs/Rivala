-- Migration 0009: Tipsters marketplace tables

-- Tipster profiles (extends profiles)
CREATE TABLE IF NOT EXISTS tipster_profiles (
  user_id uuid PRIMARY KEY REFERENCES profiles ON DELETE CASCADE,
  pitch text CHECK (length(pitch) <= 200),
  telegram_url text,
  whatsapp_url text,
  snap_handle text,
  website_url text,
  is_verified boolean DEFAULT false,
  verified_at timestamptz,
  win_rate_7d numeric(5,2),
  win_rate_30d numeric(5,2),
  win_rate_lifetime numeric(5,2),
  roi_7d numeric(6,2),
  roi_30d numeric(6,2),
  roi_lifetime numeric(6,2),
  avg_pick_lead_time_minutes int,
  total_picks int DEFAULT 0,
  picks_won int DEFAULT 0,
  picks_lost int DEFAULT 0,
  picks_void int DEFAULT 0,
  current_streak int DEFAULT 0,
  best_streak int DEFAULT 0,
  followers_count int DEFAULT 0,
  trust_score_snapshot numeric(5,2),
  response_rate numeric(5,2),
  is_active boolean DEFAULT true,
  activated_at timestamptz DEFAULT now(),
  last_recompute_at timestamptz
);

CREATE INDEX IF NOT EXISTS idx_tipster_verified ON tipster_profiles(is_verified, win_rate_lifetime DESC)
  WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_tipster_trust ON tipster_profiles(trust_score_snapshot DESC)
  WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_tipster_followers ON tipster_profiles(followers_count DESC)
  WHERE is_active = true;

ALTER TABLE tipster_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "tipster_select_public" ON tipster_profiles FOR SELECT USING (is_active = true);
CREATE POLICY "tipster_update_self" ON tipster_profiles FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Tipster follows
CREATE TABLE IF NOT EXISTS tipster_follows (
  follower_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  tipster_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  PRIMARY KEY (follower_id, tipster_id),
  CHECK (follower_id != tipster_id)
);

CREATE INDEX IF NOT EXISTS idx_tf_tipster ON tipster_follows(tipster_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_tf_follower ON tipster_follows(follower_id, created_at DESC);

ALTER TABLE tipster_follows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "tf_select_public" ON tipster_follows FOR SELECT USING (true);
CREATE POLICY "tf_insert_self" ON tipster_follows FOR INSERT
  WITH CHECK (auth.uid() = follower_id);
CREATE POLICY "tf_delete_self" ON tipster_follows FOR DELETE
  USING (auth.uid() = follower_id);

-- Tipster stats snapshots (historical for charts)
CREATE TABLE IF NOT EXISTS tipster_stats_snapshots (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tipster_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  snapshot_date date NOT NULL,
  win_rate numeric(5,2),
  roi numeric(6,2),
  total_picks int,
  followers_count int,
  trust_score numeric(5,2),
  created_at timestamptz DEFAULT now(),
  UNIQUE(tipster_id, snapshot_date)
);

CREATE INDEX IF NOT EXISTS idx_tss_tipster_date ON tipster_stats_snapshots(tipster_id, snapshot_date DESC);

ALTER TABLE tipster_stats_snapshots ENABLE ROW LEVEL SECURITY;
CREATE POLICY "tss_select_public" ON tipster_stats_snapshots FOR SELECT USING (true);
