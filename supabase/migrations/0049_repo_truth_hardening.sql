-- Migration 0049: Repo-truth hardening for active wallet RPCs and WC2026 flags
-- Aligns remaining runtime functions with profiles.coins_balance and canonical feature flag keys.

-- 1. Canonicalize legacy World Cup feature-flag keys into the lowercase repo-truth variants.
INSERT INTO feature_flags (key, value, description)
SELECT
  'wc2026_mode',
  value,
  'Canonicalized from legacy WC2026_mode'
FROM feature_flags
WHERE key = 'WC2026_mode'
ON CONFLICT (key) DO NOTHING;

INSERT INTO feature_flags (key, value, description)
SELECT
  'xp_multiplier_wc',
  value,
  'Canonicalized from legacy WC2026_points_multiplier'
FROM feature_flags
WHERE key = 'WC2026_points_multiplier'
ON CONFLICT (key) DO NOTHING;

DELETE FROM feature_flags
WHERE key IN ('WC2026_mode', 'WC2026_points_multiplier');

-- 2. Store purchase RPC: use coins_balance as the active wallet column.
CREATE OR REPLACE FUNCTION purchase_store_item_v1(p_item_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_item record;
  v_current_coins bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_item FROM store_items WHERE id = p_item_id AND is_active = true;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Item not found or inactive';
  END IF;

  SELECT coins_balance INTO v_current_coins
  FROM profiles
  WHERE id = v_user_id
  FOR UPDATE;

  IF v_current_coins < v_item.price_coins THEN
    RAISE EXCEPTION 'Insufficient coins (Required: %, Have: %)', v_item.price_coins, v_current_coins;
  END IF;

  UPDATE profiles
  SET coins_balance = coins_balance - v_item.price_coins,
      updated_at = now()
  WHERE id = v_user_id
  RETURNING coins_balance INTO v_current_coins;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_user_id, -v_item.price_coins, v_current_coins, 'store_purchase', v_item.id);

  IF v_item.item_type = 'bundle' THEN
    NULL;
  ELSE
    INSERT INTO user_inventory (user_id, item_id, quantity)
    VALUES (v_user_id, v_item.id, 1)
    ON CONFLICT (user_id, item_id)
    DO UPDATE SET quantity = user_inventory.quantity + 1;
  END IF;

  RETURN json_build_object(
    'success', true,
    'new_balance', v_current_coins,
    'item_name', v_item.name_fr
  );
END;
$$;

-- 3. Daily bonus RPC: use auth.uid() + coins_balance.
CREATE OR REPLACE FUNCTION claim_daily_bonus(u_id uuid)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_bonus bigint;
  v_already_claimed boolean;
  v_new_balance bigint;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized daily claim';
  END IF;

  SELECT (value::bigint) INTO v_bonus
  FROM feature_flags
  WHERE key = 'daily_login_bonus';

  IF v_bonus IS NULL THEN
    v_bonus := 25;
  END IF;

  SELECT EXISTS(
    SELECT 1
    FROM daily_claims
    WHERE user_id = v_user_id
      AND claimed_at = CURRENT_DATE
  ) INTO v_already_claimed;

  IF v_already_claimed THEN
    RETURN json_build_object('success', false, 'message', 'Déjà réclamé aujourd''hui');
  END IF;

  INSERT INTO daily_claims (user_id, coins_amount)
  VALUES (v_user_id, v_bonus);

  UPDATE profiles
  SET coins_balance = coins_balance + v_bonus,
      updated_at = now()
  WHERE id = v_user_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (v_user_id, v_bonus, v_new_balance, 'daily_login', json_build_object('date', CURRENT_DATE));

  RETURN json_build_object('success', true, 'amount', v_bonus, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. Streak shield purchase RPC: use auth.uid() + coins_balance.
CREATE OR REPLACE FUNCTION buy_streak_shield(u_id uuid)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_cost bigint;
  v_user_coins bigint;
  v_new_balance bigint;
  v_new_shields int;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized shield purchase';
  END IF;

  SELECT (value::bigint) INTO v_cost
  FROM feature_flags
  WHERE key = 'streak_shield_cost';

  IF v_cost IS NULL THEN
    v_cost := 200;
  END IF;

  SELECT coins_balance INTO v_user_coins
  FROM profiles
  WHERE id = v_user_id
  FOR UPDATE;

  IF v_user_coins < v_cost THEN
    RETURN json_build_object('success', false, 'message', 'Fonds insuffisants');
  END IF;

  UPDATE profiles
  SET coins_balance = coins_balance - v_cost,
      streak_shield_count = streak_shield_count + 1,
      updated_at = now()
  WHERE id = v_user_id
  RETURNING coins_balance, streak_shield_count INTO v_new_balance, v_new_shields;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (v_user_id, -v_cost, v_new_balance, 'buy_shield', json_build_object('cost', v_cost));

  RETURN json_build_object(
    'success', true,
    'new_shield_count', v_new_shields,
    'new_balance', v_new_balance
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. Pack opening RPC: use auth.uid() + coins_balance.
CREATE OR REPLACE FUNCTION open_pack(u_id uuid, pack_id text, p_cost int)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_user_coins bigint;
  v_new_balance bigint;
  v_avatar_pool text[];
  v_won_avatar text;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized pack opening';
  END IF;

  SELECT coins_balance INTO v_user_coins
  FROM profiles
  WHERE id = v_user_id
  FOR UPDATE;

  IF v_user_coins < p_cost THEN
    RETURN json_build_object('success', false, 'message', 'Fonds insuffisants');
  END IF;

  IF pack_id = 'mythic_chest' THEN
    v_avatar_pool := ARRAY['lion_atlas', 'coq_fr', 'wall_keeper', 'arena_oracle'];
  ELSE
    v_avatar_pool := ARRAY['referee', 'ultra_fan', 'lion_atlas', 'gentleman_uk', 'coq_fr'];
  END IF;

  v_won_avatar := v_avatar_pool[floor(random() * array_length(v_avatar_pool, 1)) + 1];

  UPDATE profiles
  SET coins_balance = coins_balance - p_cost,
      updated_at = now()
  WHERE id = v_user_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO avatar_inventory (user_id, avatar_id)
  VALUES (v_user_id, v_won_avatar)
  ON CONFLICT (user_id, avatar_id) DO NOTHING;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (
    v_user_id,
    -p_cost,
    v_new_balance,
    'booster_open',
    json_build_object('pack_id', pack_id, 'reward', v_won_avatar)
  );

  RETURN json_build_object('success', true, 'avatar_id', v_won_avatar, 'new_balance', v_new_balance);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. Referral application RPC: use coins_balance.
CREATE OR REPLACE FUNCTION apply_referral_code(p_code text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_referrer record;
  v_referee_id uuid := auth.uid();
  v_reward_referee int := 100;
  v_new_balance bigint;
BEGIN
  IF v_referee_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF EXISTS (SELECT 1 FROM referrals WHERE referee_id = v_referee_id) THEN
    RAISE EXCEPTION 'You have already used a referral code';
  END IF;

  SELECT id, username INTO v_referrer
  FROM profiles
  WHERE referral_code = upper(p_code);

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid referral code';
  END IF;

  IF v_referrer.id = v_referee_id THEN
    RAISE EXCEPTION 'You cannot refer yourself';
  END IF;

  INSERT INTO referrals (referrer_id, referee_id, referral_code, status)
  VALUES (v_referrer.id, v_referee_id, upper(p_code), 'pending');

  UPDATE profiles
  SET coins_balance = coins_balance + v_reward_referee,
      updated_at = now()
  WHERE id = v_referee_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_referee_id, v_reward_referee, v_new_balance, 'referral_signup_bonus', v_referee_id);

  RETURN json_build_object(
    'success', true,
    'referrer_username', v_referrer.username,
    'bonus_received', v_reward_referee
  );
END;
$$;

-- 7. Referral success trigger: use coins_balance.
CREATE OR REPLACE FUNCTION trg_reward_referrer_on_first_win()
RETURNS TRIGGER AS $$
DECLARE
  v_referral record;
  v_referee_win_count int;
  v_reward_referrer_coins int := 250;
  v_reward_referrer_xp int := 50;
  v_new_balance bigint;
BEGIN
  IF NEW.status != 'won' OR (OLD.status IS NOT NULL AND OLD.status = 'won') THEN
    RETURN NEW;
  END IF;

  SELECT * INTO v_referral
  FROM referrals
  WHERE referee_id = NEW.user_id
    AND status = 'pending';

  IF NOT FOUND THEN
    RETURN NEW;
  END IF;

  SELECT COUNT(*)
  INTO v_referee_win_count
  FROM predictions
  WHERE user_id = NEW.user_id
    AND status = 'won';

  IF v_referee_win_count = 1 THEN
    UPDATE profiles
    SET coins_balance = coins_balance + v_reward_referrer_coins,
        xp = xp + v_reward_referrer_xp,
        updated_at = now()
    WHERE id = v_referral.referrer_id
    RETURNING coins_balance INTO v_new_balance;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (
      v_referral.referrer_id,
      v_reward_referrer_coins,
      v_new_balance,
      'referral_success_bonus',
      v_referral.id
    );

    UPDATE referrals
    SET status = 'rewarded',
        rewarded_at = now()
    WHERE id = v_referral.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
