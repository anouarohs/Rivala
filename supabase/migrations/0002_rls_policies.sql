-- Rivala RLS Policies Migration
-- Version: 0002
-- Date: 2026-04-17
-- Description: Row Level Security policies for all tables

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE predictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE coin_transactions ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Profiles are viewable by everyone"
  ON profiles FOR SELECT
  USING (NOT is_deleted);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Matches policies
CREATE POLICY "Matches are viewable by everyone"
  ON matches FOR SELECT
  USING (true);

-- Predictions policies
CREATE POLICY "Users can view own predictions"
  ON predictions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own predictions"
  ON predictions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Coin transactions policies
CREATE POLICY "Users can view own transactions"
  ON coin_transactions FOR SELECT
  USING (auth.uid() = user_id);

-- Comments
COMMENT ON POLICY "Profiles are viewable by everyone" ON profiles IS 'Public profiles for leaderboards and social features';
COMMENT ON POLICY "Users can update own profile" ON profiles IS 'Users can only modify their own profile';
COMMENT ON POLICY "Matches are viewable by everyone" ON matches IS 'All matches are public';
COMMENT ON POLICY "Users can view own predictions" ON predictions IS 'Privacy: users see only their own predictions';
COMMENT ON POLICY "Users can view own transactions" ON coin_transactions IS 'Privacy: users see only their own coin history';
