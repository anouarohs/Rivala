-- P62 : Feature Flags V2 pour contrôle des features en beta
-- Lancement de la Phase Ground Truth Reset

INSERT INTO feature_flags (key, value, description) VALUES
  ('voice_rooms_enabled', 'false', 'Voice Rooms — désactivé Beta 1, intégration V2'),
  ('ia_analyst_real', 'false', 'IA Analyst appel Groq réel — false = mock safe locale'),
  ('marketplace_enabled', 'true', 'Arena Marketplace et Pack Opening'),
  ('tournament_enabled', 'true', 'Tournament Hub et Arena Cup weekly'),
  ('wc2026_mode', 'false', 'Mode World Cup 2026 — à activer début juin 2026'),
  ('xp_multiplier_wc', '2', 'Multiplicateur XP pendant WC2026'),
  ('streak_shield_cost', '200', 'Coût en coins pour protéger un streak cassé'),
  ('daily_login_bonus', '25', 'Bonus coins pour login quotidien'),
  ('live_picks_window_hours', '1', 'Fenêtre en heures pour le compteur GlobalArenaHud')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- Index manquant pour les queries de performance (P62 Audit)
CREATE INDEX IF NOT EXISTS idx_predictions_status_created 
  ON predictions(status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_predictions_user_match 
  ON predictions(user_id, match_id);

CREATE INDEX IF NOT EXISTS idx_profiles_country_code 
  ON profiles(country_code);

CREATE INDEX IF NOT EXISTS idx_profiles_division 
  ON profiles(division, xp DESC);

-- Cleanup : Assainissement des données de test si nécessaire (Optionnel)
-- DELETE FROM predictions WHERE user_id IN (SELECT id FROM profiles WHERE username LIKE 'test%');
