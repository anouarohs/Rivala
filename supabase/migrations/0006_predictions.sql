-- Migration 0006: Predictions + aggregates

-- predictions already exists from 0001 — extend it
ALTER TABLE predictions
  ADD COLUMN IF NOT EXISTS pick_type pick_type_enum,
  ADD COLUMN IF NOT EXISTS pick_value jsonb,
  ADD COLUMN IF NOT EXISTS odds_snapshot numeric(6,2),
  ADD COLUMN IF NOT EXISTS stake_coins int CHECK (stake_coins >= 10 AND stake_coins <= 10000),
  ADD COLUMN IF NOT EXISTS potential_reward int,
  ADD COLUMN IF NOT EXISTS difficulty_score numeric(5,2),
  ADD COLUMN IF NOT EXISTS booster_multiplier numeric(3,2) DEFAULT 1.0,
  ADD COLUMN IF NOT EXISTS is_public boolean DEFAULT true,
  ADD COLUMN IF NOT EXISTS source_line_provider text DEFAULT 'api_football',
  ADD COLUMN IF NOT EXISTS locked_at timestamptz,
  ADD COLUMN IF NOT EXISTS settled_at timestamptz;

-- Ensure proper indexes
CREATE INDEX IF NOT EXISTS idx_pred_user ON predictions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_pred_match_status ON predictions(match_id, status);
CREATE INDEX IF NOT EXISTS idx_pred_pending_settle ON predictions(match_id) WHERE status = 'pending';

-- Match picks aggregates (% users who picked each side — for difficulty_score)
CREATE TABLE IF NOT EXISTS match_picks_aggregates (
  match_id uuid PRIMARY KEY REFERENCES matches ON DELETE CASCADE,
  pick_type pick_type_enum NOT NULL,
  home_pct numeric(5,2) DEFAULT 0,
  draw_pct numeric(5,2) DEFAULT 0,
  away_pct numeric(5,2) DEFAULT 0,
  total_picks int DEFAULT 0,
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE match_picks_aggregates ENABLE ROW LEVEL SECURITY;
CREATE POLICY "aggregates_select_public" ON match_picks_aggregates FOR SELECT USING (true);
