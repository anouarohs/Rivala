-- S80.3 — Underdog of the Day system
-- Daily cron picks the top FREE tipster (biggest 7d score gain).
-- Awards: free 6h amplification credit + push notification + home banner.

CREATE TABLE IF NOT EXISTS underdog_daily (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id),
  username TEXT NOT NULL,
  score_7d NUMERIC NOT NULL DEFAULT 0,
  score_gain NUMERIC NOT NULL DEFAULT 0,
  win_rate_7d NUMERIC,
  current_streak INT DEFAULT 0,
  awarded_at DATE NOT NULL DEFAULT CURRENT_DATE,
  amplification_credited BOOLEAN DEFAULT false,
  push_sent BOOLEAN DEFAULT false,
  UNIQUE(awarded_at) -- Only 1 underdog per day
);

ALTER TABLE underdog_daily ENABLE ROW LEVEL SECURITY;

CREATE POLICY "underdog_select_all" ON underdog_daily
  FOR SELECT USING (true); -- Public read (displayed on home)

-- Feature flag for underdog system (LAW-06: jsonb requires quoted JSON
-- string literals, hence the doubled quotes around the template name)
INSERT INTO feature_flags (key, value)
VALUES
  ('underdog_enabled', 'true'),
  ('underdog_free_amplify_hours', '6'),
  ('underdog_push_template', '"underdog_of_the_day"')
ON CONFLICT (key) DO NOTHING;

-- RPC to compute and award underdog (called by cron daily 08:00 UTC)
CREATE OR REPLACE FUNCTION compute_underdog_of_the_day_v1()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_winner RECORD;
  v_enabled TEXT;
BEGIN
  -- Check feature flag
  SELECT value INTO v_enabled FROM feature_flags WHERE key = 'underdog_enabled';
  IF v_enabled != 'true' THEN
    RETURN jsonb_build_object('success', false, 'reason', 'disabled');
  END IF;

  -- Skip if already computed today
  IF EXISTS (SELECT 1 FROM underdog_daily WHERE awarded_at = CURRENT_DATE) THEN
    RETURN jsonb_build_object('success', false, 'reason', 'already_computed');
  END IF;

  -- Find top FREE tipster with biggest 7d score gain
  -- Score = win_rate_7d × 0.4 + streak × 0.2 + volume × 0.15 + trust × 0.1
  -- "Free" = never paid for amplification in last 30 days
  SELECT
    tp.user_id,
    p.username,
    COALESCE(tp.win_rate_7d, 0) AS win_rate_7d,
    tp.current_streak,
    (COALESCE(tp.win_rate_7d, 0) * 0.4 +
     LEAST(tp.current_streak, 10) * 2.0 +
     LEAST(tp.total_picks, 50) * 0.3) AS score_7d
  INTO v_winner
  FROM tipster_profiles tp
  JOIN profiles p ON p.id = tp.user_id
  WHERE tp.total_picks >= 5 -- Minimum sample size
    AND COALESCE(tp.win_rate_7d, 0) > 50 -- Must be winning
    AND NOT EXISTS (
      -- Never paid for amplification in last 30d = truly "free"
      SELECT 1 FROM amplified_picks ap
      WHERE ap.user_id = tp.user_id
        AND ap.created_at > now() - interval '30 days'
    )
  ORDER BY
    (COALESCE(tp.win_rate_7d, 0) * 0.4 +
     LEAST(tp.current_streak, 10) * 2.0 +
     LEAST(tp.total_picks, 50) * 0.3) DESC
  LIMIT 1;

  IF v_winner IS NULL THEN
    RETURN jsonb_build_object('success', false, 'reason', 'no_eligible_tipster');
  END IF;

  -- Insert underdog record
  INSERT INTO underdog_daily (user_id, username, score_7d, score_gain, win_rate_7d, current_streak)
  VALUES (v_winner.user_id, v_winner.username, v_winner.score_7d, v_winner.score_7d, v_winner.win_rate_7d, v_winner.current_streak);

  RETURN jsonb_build_object(
    'success', true,
    'user_id', v_winner.user_id,
    'username', v_winner.username,
    'score_7d', v_winner.score_7d
  );
END;
$$;
