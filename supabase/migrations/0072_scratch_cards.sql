-- S75.6 — Scratch Card game system
-- Free every 4h, paid 200 coins on-demand.
-- Result is SERVER-COMPUTED (LAW-39: never client-decided).

CREATE TABLE IF NOT EXISTS scratch_cards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id),
  session_id TEXT NOT NULL,
  is_free BOOLEAN NOT NULL DEFAULT true,
  cost_coins INT DEFAULT 0,
  result_coins INT NOT NULL DEFAULT 0,
  tier TEXT NOT NULL CHECK (tier IN ('zero', 'small', 'medium', 'large', 'jackpot')),
  scratched_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, session_id)
);

ALTER TABLE scratch_cards ENABLE ROW LEVEL SECURITY;

CREATE POLICY "scratch_select_self" ON scratch_cards
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "scratch_insert_self" ON scratch_cards
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Track last free scratch time in a lightweight table
-- (reuses wheel_stats pattern but for scratch)
CREATE TABLE IF NOT EXISTS scratch_stats (
  user_id UUID PRIMARY KEY REFERENCES profiles(id),
  last_free_scratch_at TIMESTAMPTZ DEFAULT '2000-01-01',
  total_scratches_lifetime INT DEFAULT 0,
  total_coins_won_lifetime INT DEFAULT 0
);

ALTER TABLE scratch_stats ENABLE ROW LEVEL SECURITY;

CREATE POLICY "scratch_stats_select_self" ON scratch_stats
  FOR SELECT USING (auth.uid() = user_id);

-- Feature flag for scratch card cooldown
INSERT INTO feature_flags (key, value)
VALUES
  ('scratch_free_cooldown_hours', '4'),
  ('scratch_paid_cost', '200')
ON CONFLICT (key) DO NOTHING;
