ALTER TABLE profiles ADD COLUMN IF NOT EXISTS streak_freeze_used_at timestamptz;
COMMENT ON COLUMN profiles.streak_freeze_used_at IS 'D3.008 - last time the user used their weekly streak freeze. NULL = never used or >7 days ago.';
