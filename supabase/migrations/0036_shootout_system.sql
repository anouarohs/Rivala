-- P23 : Penalty Shootout System

-- 1. Create shootout stats to track daily free shots
CREATE TABLE IF NOT EXISTS shootout_stats (
    user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    free_shots_today INT DEFAULT 5,
    last_shot_at TIMESTAMPTZ DEFAULT now(),
    total_shots_lifetime INT DEFAULT 0,
    total_goals_lifetime INT DEFAULT 0
);

-- 2. Create history log for all shots
CREATE TABLE IF NOT EXISTS shootout_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    outcome TEXT NOT NULL CHECK (outcome IN ('goal', 'save', 'miss')),
    coins_won INT DEFAULT 0,
    is_paid BOOLEAN DEFAULT false,
    target_zone INT NOT NULL, -- 1 to 9 (3x3 grid)
    gk_zone INT NOT NULL,     -- 1 to 9
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 3. Enable RLS
ALTER TABLE shootout_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE shootout_logs ENABLE ROW LEVEL SECURITY;

-- 4. Policies
CREATE POLICY "Users can view their shootout stats" ON shootout_stats FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can view their shootout logs" ON shootout_logs FOR SELECT USING (auth.uid() = user_id);

-- 5. Seed feature flags for P23
INSERT INTO feature_flags (key, value, description) VALUES
('shootout_free_limit', '5', 'Nombre de tirs gratuits par 24h'),
('shootout_paid_cost', '50', 'Coût en coins d''un tir supplémentaire'),
('shootout_goal_reward', '75', 'Récompense en coins pour un but')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- 6. Function to reset daily shots (can be called by cron or on first shot of the day)
CREATE OR REPLACE FUNCTION check_and_reset_shootout_stats(u_id UUID)
RETURNS shootout_stats AS $$
DECLARE
    stats shootout_stats;
BEGIN
    INSERT INTO shootout_stats (user_id) VALUES (u_id)
    ON CONFLICT (user_id) DO NOTHING;

    SELECT * INTO stats FROM shootout_stats WHERE user_id = u_id;

    -- Reset if last_shot_at was more than 24h ago OR different day (UTC)
    IF stats.last_shot_at < current_date THEN
        UPDATE shootout_stats 
        SET free_shots_today = 5,
            last_shot_at = now()
        WHERE user_id = u_id
        RETURNING * INTO stats;
    END IF;

    RETURN stats;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
