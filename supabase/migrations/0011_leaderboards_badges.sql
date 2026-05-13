-- Migration 0011: Leaderboards, badges, quizzes, missions, referrals

-- Leaderboard snapshots (computed by cron)
CREATE TABLE IF NOT EXISTS leaderboard_snapshots (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope text NOT NULL,             -- 'global','weekly','monthly','country_MA','league_botola', etc.
  period_start timestamptz,
  period_end timestamptz,
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  rank int NOT NULL,
  points bigint NOT NULL,
  picks_count int DEFAULT 0,
  win_rate numeric(5,2),
  category text DEFAULT 'players' CHECK (category IN ('players','tipsters')),
  computed_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_lb_scope_rank ON leaderboard_snapshots(scope, rank, computed_at DESC);
CREATE INDEX IF NOT EXISTS idx_lb_user ON leaderboard_snapshots(user_id, scope, computed_at DESC);

ALTER TABLE leaderboard_snapshots ENABLE ROW LEVEL SECURITY;
CREATE POLICY "lb_select_public" ON leaderboard_snapshots FOR SELECT USING (true);

-- Badges catalog
CREATE TABLE IF NOT EXISTS badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  name_fr text NOT NULL,
  name_ar text,
  name_en text,
  description_fr text,
  rarity text NOT NULL CHECK (rarity IN ('common','rare','epic','legendary','seasonal')),
  icon_url text,
  is_active boolean DEFAULT true,
  is_seasonal boolean DEFAULT false,
  season_code text,
  unlock_condition jsonb,          -- machine-readable condition definition
  created_at timestamptz DEFAULT now()
);

ALTER TABLE badges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "badges_select_public" ON badges FOR SELECT USING (is_active = true);

-- User badges (earned)
CREATE TABLE IF NOT EXISTS user_badges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  badge_id uuid NOT NULL REFERENCES badges ON DELETE CASCADE,
  is_showcased boolean DEFAULT false,  -- shown on profile/chat
  earned_at timestamptz DEFAULT now(),
  UNIQUE(user_id, badge_id)
);

CREATE INDEX IF NOT EXISTS idx_ub_user ON user_badges(user_id, earned_at DESC);
CREATE INDEX IF NOT EXISTS idx_ub_badge ON user_badges(badge_id);
CREATE INDEX IF NOT EXISTS idx_ub_showcased ON user_badges(user_id) WHERE is_showcased = true;

ALTER TABLE user_badges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ub_select_public" ON user_badges FOR SELECT USING (true);
CREATE POLICY "ub_update_self" ON user_badges FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Quizzes
CREATE TABLE IF NOT EXISTS quizzes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  type text NOT NULL CHECK (type IN ('pre_match','post_match','live_pulse','culture_foot')),
  match_id uuid REFERENCES matches,
  title_fr text,
  title_ar text,
  title_en text,
  payload jsonb NOT NULL,           -- {questions: [{id, type, text_fr, text_ar, text_en, options, correct, explain_fr}]}
  reward_perfect_coins int DEFAULT 30,
  reward_partial_coins int DEFAULT 20,
  reward_minimal_coins int DEFAULT 10,
  reward_zero_coins int DEFAULT 5,
  reward_xp int DEFAULT 15,
  is_active boolean DEFAULT true,
  available_from timestamptz,
  available_until timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_quiz_active ON quizzes(type, available_from, available_until) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_quiz_match ON quizzes(match_id) WHERE match_id IS NOT NULL;

ALTER TABLE quizzes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "quiz_select_active" ON quizzes FOR SELECT
  USING (is_active = true AND (available_from IS NULL OR available_from <= now()));

-- Quiz answers (user responses)
CREATE TABLE IF NOT EXISTS quiz_answers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id uuid NOT NULL REFERENCES quizzes ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  answers jsonb NOT NULL,           -- {q1: 0, q2: 2, ...} (selected option indices)
  score int NOT NULL,               -- 0-5
  max_score int NOT NULL,
  coins_rewarded int DEFAULT 0,
  xp_rewarded int DEFAULT 0,
  completed_at timestamptz DEFAULT now(),
  UNIQUE(quiz_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_qa_user ON quiz_answers(user_id, completed_at DESC);
CREATE INDEX IF NOT EXISTS idx_qa_quiz ON quiz_answers(quiz_id);

ALTER TABLE quiz_answers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "qa_select_self" ON quiz_answers FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "qa_insert_self" ON quiz_answers FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Missions catalog
CREATE TABLE IF NOT EXISTS missions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  type text NOT NULL CHECK (type IN ('daily','weekly','seasonal','one_shot','permanent','special','challenge')),
  name_fr text NOT NULL,
  name_ar text,
  name_en text,
  description_fr text,
  condition jsonb NOT NULL,         -- {action: 'predict', count: 3}
  reward_coins int DEFAULT 0,
  reward_xp int DEFAULT 0,
  reward_badge_id uuid REFERENCES badges,
  is_active boolean DEFAULT true,
  sort_order int DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE missions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "missions_select_public" ON missions FOR SELECT USING (is_active = true);

-- User mission progress
CREATE TABLE IF NOT EXISTS user_mission_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  mission_id uuid NOT NULL REFERENCES missions ON DELETE CASCADE,
  period_key text NOT NULL,         -- '2026-04-17' (daily) or '2026-W16' (weekly)
  progress int DEFAULT 0,
  target int NOT NULL,
  is_completed boolean DEFAULT false,
  completed_at timestamptz,
  coins_claimed boolean DEFAULT false,
  UNIQUE(user_id, mission_id, period_key)
);

CREATE INDEX IF NOT EXISTS idx_ump_user_period ON user_mission_progress(user_id, period_key);

ALTER TABLE user_mission_progress ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ump_select_self" ON user_mission_progress FOR SELECT
  USING (auth.uid() = user_id);
CREATE POLICY "ump_update_self" ON user_mission_progress FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Referrals
CREATE TABLE IF NOT EXISTS referrals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  referrer_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  referee_id uuid UNIQUE NOT NULL REFERENCES profiles ON DELETE CASCADE,
  referral_code text NOT NULL,
  status text DEFAULT 'pending' CHECK (status IN ('pending','rewarded','fraud','review')),
  rewarded_at timestamptz,
  created_at timestamptz DEFAULT now(),
  CHECK (referrer_id != referee_id)
);

CREATE INDEX IF NOT EXISTS idx_ref_referrer ON referrals(referrer_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ref_code ON referrals(referral_code);

ALTER TABLE referrals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ref_select_self" ON referrals FOR SELECT
  USING (auth.uid() = referrer_id OR auth.uid() = referee_id);
