-- Migration 0040 : Daily Rewards & Economy
-- P62 Ground Truth Reset

-- 1. Étendre les raisons de transaction
DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE 'buy_shield';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE 'booster_open';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- 2. Ajouter le compteur de boucliers au profil
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS streak_shield_count int DEFAULT 0;

-- 3. Table de suivi des réclamations quotidiennes
CREATE TABLE IF NOT EXISTS daily_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  claimed_at date DEFAULT CURRENT_DATE,
  coins_amount bigint NOT NULL,
  UNIQUE(user_id, claimed_at)
);

-- 4. RPC : Réclamer le bonus quotidien
CREATE OR REPLACE FUNCTION claim_daily_bonus(u_id uuid)
RETURNS json AS $$
DECLARE
  v_bonus bigint;
  v_already_claimed boolean;
  v_new_balance bigint;
BEGIN
  -- Récupérer le montant du bonus (fallback 25)
  SELECT (value::bigint) INTO v_bonus FROM feature_flags WHERE key = 'daily_login_bonus';
  IF v_bonus IS NULL THEN v_bonus := 25; END IF;

  -- Vérifier si déjà réclamé
  SELECT EXISTS(SELECT 1 FROM daily_claims WHERE user_id = u_id AND claimed_at = CURRENT_DATE) INTO v_already_claimed;
  
  IF v_already_claimed THEN
    RETURN json_build_object('success', false, 'message', 'Déjà réclamé aujourd''hui');
  END IF;

  -- Enregistrer la réclamation
  INSERT INTO daily_claims (user_id, coins_amount) VALUES (u_id, v_bonus);

  -- Mettre à jour le solde
  UPDATE profiles SET coins = coins + v_bonus WHERE id = u_id RETURNING coins INTO v_new_balance;

  -- Journaliser la transaction
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (u_id, v_bonus, v_new_balance, 'daily_login', json_build_object('date', CURRENT_DATE));

  RETURN json_build_object('success', true, 'amount', v_bonus, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. RPC : Acheter un bouclier de streak
CREATE OR REPLACE FUNCTION buy_streak_shield(u_id uuid)
RETURNS json AS $$
DECLARE
  v_cost bigint;
  v_user_coins bigint;
  v_new_balance bigint;
  v_new_shields int;
BEGIN
  -- Récupérer le coût (fallback 200)
  SELECT (value::bigint) INTO v_cost FROM feature_flags WHERE key = 'streak_shield_cost';
  IF v_cost IS NULL THEN v_cost := 200; END IF;

  -- Vérifier les fonds
  SELECT coins INTO v_user_coins FROM profiles WHERE id = u_id;
  IF v_user_coins < v_cost THEN
    RETURN json_build_object('success', false, 'message', 'Fonds insuffisants');
  END IF;

  -- Déduction et incrémentation atomique
  UPDATE profiles 
  SET coins = coins - v_cost, 
      streak_shield_count = streak_shield_count + 1 
  WHERE id = u_id 
  RETURNING coins, streak_shield_count INTO v_new_balance, v_new_shields;

  -- Journaliser la transaction
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (u_id, -v_cost, v_new_balance, 'buy_shield', json_build_object('cost', v_cost));

  RETURN json_build_object('success', true, 'new_shield_count', v_new_shields, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. RPC : Ouverture de Pack (Avatar Booster)
CREATE OR REPLACE FUNCTION open_pack(u_id uuid, pack_id text, p_cost int)
RETURNS json AS $$
DECLARE
  v_user_coins bigint;
  v_new_balance bigint;
  v_avatar_pool text[];
  v_won_avatar text;
BEGIN
  -- Vérifier les fonds
  SELECT coins INTO v_user_coins FROM profiles WHERE id = u_id;
  IF v_user_coins < p_cost THEN
    RETURN json_build_object('success', false, 'message', 'Fonds insuffisants');
  END IF;

  -- Définir le pool d'avatars
  IF pack_id = 'mythic_chest' THEN
    v_avatar_pool := ARRAY['lion_atlas', 'coq_fr', 'wall_keeper', 'arena_oracle'];
  ELSE
    v_avatar_pool := ARRAY['referee', 'ultra_fan', 'lion_atlas', 'gentleman_uk', 'coq_fr'];
  END IF;

  -- Sélectionner un gagnant au hasard
  v_won_avatar := v_avatar_pool[floor(random() * array_length(v_avatar_pool, 1)) + 1];

  -- Déduire les coins
  UPDATE profiles SET coins = coins - p_cost WHERE id = u_id RETURNING coins INTO v_new_balance;

  -- Ajouter à l'inventaire
  INSERT INTO avatar_inventory (user_id, avatar_id)
  VALUES (u_id, v_won_avatar)
  ON CONFLICT (user_id, avatar_id) DO NOTHING;

  -- Journaliser la transaction
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (u_id, -p_cost, v_new_balance, 'booster_open', json_build_object('pack_id', pack_id, 'reward', v_won_avatar));

  RETURN json_build_object('success', true, 'avatar_id', v_won_avatar, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
