-- Migration 0041 : World Cup 2026 Foundations
-- P62 Ground Truth Reset

-- 1. Mode Coupe du Monde 2026 (Feature Flag)
INSERT INTO feature_flags (key, value, description) VALUES
('WC2026_mode', 'false', 'Active l''interface et les missions spécifiques Coupe du Monde 2026'),
('WC2026_points_multiplier', '1', 'Multiplicateur de gain pour les missions WC')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- 2. Colonne de points WC dans le profil
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS wc_points bigint DEFAULT 0;

-- 3. Missions thématiques WC
INSERT INTO missions (code, type, name_fr, description_fr, reward_coins, reward_xp, condition, is_active, sort_order) VALUES
('wc_predictor_starter', 'permanent', 'Pionnier du Mondial', 'Place ta première prédiction sur un match de qualification WC2026.', 100, 200, '{"action": "predict", "count": 1, "is_wc": true}', true, 100),
('wc_vocal_pioneer', 'permanent', 'Voix de la Nation', 'Participe à un salon vocal pendant un match de la Coupe du Monde.', 250, 500, '{"action": "message", "count": 10, "is_wc": true}', true, 110)
ON CONFLICT (code) DO NOTHING;

-- 4. RPC : Créditer des points WC
CREATE OR REPLACE FUNCTION earn_wc_points(u_id uuid, p_amount bigint)
RETURNS json AS $$
DECLARE
  v_new_total bigint;
BEGIN
  UPDATE profiles SET wc_points = wc_points + p_amount WHERE id = u_id
  RETURNING wc_points INTO v_new_total;

  RETURN json_build_object('success', true, 'new_total', v_new_total);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
