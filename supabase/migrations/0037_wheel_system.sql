-- P24 : The Rival Wheel System (UHD Immersive)

-- 1. Create wheel stats to track the 72h cooldown
CREATE TABLE IF NOT EXISTS wheel_stats (
    user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    last_free_spin_at TIMESTAMPTZ DEFAULT (now() - interval '73 hours'), -- Ready for first spin
    total_spins_lifetime INT DEFAULT 0
);

-- 2. Create history log for all spins
CREATE TABLE IF NOT EXISTS wheel_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    prize_type TEXT NOT NULL, -- 'coins', 'xp_boost', 'item', 'jackpot'
    prize_value INT DEFAULT 0,
    is_paid BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 3. Enable RLS
ALTER TABLE wheel_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE wheel_logs ENABLE ROW LEVEL SECURITY;

-- 4. Policies
CREATE POLICY "Users can view their wheel stats" ON wheel_stats FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can view their wheel logs" ON wheel_logs FOR SELECT USING (auth.uid() = user_id);

-- 5. Seed feature flags for P24
INSERT INTO feature_flags (key, value, description) VALUES
('wheel_spin_cost', '100', 'Coût en coins d''un spin supplémentaire'),
('wheel_free_cooldown_hours', '72', 'Heures entre chaque spin gratuit'),
('wheel_jackpot_value', '1000', 'Valeur du Jackpot en coins')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- 6. Helper function for wheel logic
CREATE OR REPLACE FUNCTION get_user_wheel_eligibility(u_id UUID)
RETURNS JSONB AS $$
DECLARE
    stats wheel_stats;
    cooldown_h INT;
    can_free BOOLEAN;
    next_free TIMESTAMPTZ;
BEGIN
    SELECT value::INT INTO cooldown_h FROM feature_flags WHERE key = 'wheel_free_cooldown_hours';
    
    INSERT INTO wheel_stats (user_id) VALUES (u_id)
    ON CONFLICT (user_id) DO NOTHING;

    SELECT * INTO stats FROM wheel_stats WHERE user_id = u_id;
    
    next_free := stats.last_free_spin_at + (cooldown_h * interval '1 hour');
    can_free := (next_free <= now());

    RETURN jsonb_build_object(
        'can_spin_free', can_free,
        'next_free_spin_at', next_free,
        'total_spins', stats.total_spins_lifetime
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
