-- RIVALA ARENA — P62 GROUND TRUTH RESET DIAGNOSTICS
-- Rule #0 : Proof-Driven Mandatory Verification

-- [1] Verification Migration 0039 : Feature Flags
-- Objectives: Check if wc2026_mode and other flags are alive
SELECT key, value, description FROM feature_flags
WHERE key IN ('wc2026_mode', 'xp_multiplier_wc', 'voice_rooms_enabled', 'ia_analyst_enabled');

-- [2] Verification Migration 0040 : Economy
-- Objectives: Check if daily rewards and coin transactions are logging correctly
SELECT * FROM coin_transactions 
ORDER BY created_at DESC LIMIT 10;

-- Verification of Streak Shield table/columns
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'profiles' AND column_name = 'streak_shield_count';

-- [3] Verification Migration 0041 : World Cup Missions
-- Objectives: Check if WC missions are seeded and profile has wc_points
SELECT code, name_fr, is_active FROM missions 
WHERE code LIKE 'wc_%';

SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'profiles' AND column_name = 'wc_points';

-- [4] Verification Inventory Consistency
-- Objectives: Ensure open_pack RPC can find avatars
SELECT count(*) FROM avatars;
