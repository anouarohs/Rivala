-- P27 : Visual polish & coin balance fixes

-- Ensure coins_balance is always consistent (defensive)
UPDATE profiles 
SET coins_balance = 0 
WHERE coins_balance IS NULL;

ALTER TABLE profiles 
  ALTER COLUMN coins_balance SET DEFAULT 0,
  ALTER COLUMN coins_balance SET NOT NULL;

-- Add streak tracking helper
CREATE OR REPLACE FUNCTION get_streak_bonus_eligible(u_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
  p profiles;
BEGIN
  SELECT * INTO p FROM profiles WHERE id = u_id;
  -- Eligible if last_login_at was yesterday (streak active but not yet collected today)
  RETURN (
    p.streak_days > 0 AND
    p.last_login_at::date = current_date - 1
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Feature flag for streak bonus
INSERT INTO feature_flags (key, value, description) VALUES
  ('streak_daily_bonus', '50', 'Bonus coins pour streak quotidien')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Add segment_index to wheel_logs for frontend sync
ALTER TABLE wheel_logs ADD COLUMN IF NOT EXISTS segment_index INT DEFAULT 0;
