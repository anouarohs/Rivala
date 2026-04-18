-- Migration 0027: Social & Referral Logic
-- Handles referral code generation, link application, and viral rewards

-- 1. Add referral_code to profiles
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS referral_code text UNIQUE;
CREATE INDEX IF NOT EXISTS idx_profiles_referral_code ON profiles(referral_code);

-- 2. Function: Generate Unique Referral Code
CREATE OR REPLACE FUNCTION generate_unique_referral_code(p_username text) 
RETURNS text AS $$
DECLARE
  v_base text;
  v_suffix text;
  v_final text;
BEGIN
  v_base := upper(substring(p_username from 1 for 4));
  -- Add a random 4-char alphanumeric suffix
  v_suffix := upper(substring(md5(random()::text) from 1 for 4));
  v_final := v_base || '-' || v_suffix;
  RETURN v_final;
END;
$$ LANGUAGE plpgsql;

-- 3. Trigger: Auto-generate code on signup
CREATE OR REPLACE FUNCTION trg_on_signup_gen_ref_code() 
RETURNS TRIGGER AS $$
BEGIN
  NEW.referral_code := generate_unique_referral_code(NEW.username);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_signup_gen_ref_code
  BEFORE INSERT ON profiles
  FOR EACH ROW
  WHEN (NEW.referral_code IS NULL)
  EXECUTE FUNCTION trg_on_signup_gen_ref_code();

-- Backfill codes for existing users (if any)
UPDATE profiles SET referral_code = generate_unique_referral_code(username) WHERE referral_code IS NULL;

-- 4. RPC: Apply Referral Code
CREATE OR REPLACE FUNCTION apply_referral_code(p_code text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_referrer record;
  v_referee_id uuid := auth.uid();
  v_reward_referee int := 100; -- Initial bonus
BEGIN
  -- 1. Check if user already referred
  IF EXISTS (SELECT 1 FROM referrals WHERE referee_id = v_referee_id) THEN
    RAISE EXCEPTION 'You have already used a referral code';
  END IF;

  -- 2. Validate code
  SELECT id, username INTO v_referrer FROM profiles WHERE referral_code = upper(p_code);
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid referral code';
  END IF;

  -- 3. Prevent self-referral
  IF v_referrer.id = v_referee_id THEN
    RAISE EXCEPTION 'You cannot refer yourself';
  END IF;

  -- 4. Record referral
  INSERT INTO referrals (referrer_id, referee_id, referral_code, status)
  VALUES (v_referrer.id, v_referee_id, upper(p_code), 'pending');

  -- 5. Referee initial reward
  UPDATE profiles SET coins = coins + v_reward_referee WHERE id = v_referee_id;
  
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_referee_id, v_reward_referee, (SELECT coins FROM profiles WHERE id = v_referee_id), 'referral_signup_bonus', v_referee_id);

  RETURN json_build_object(
    'success', true,
    'referrer_username', v_referrer.username,
    'bonus_received', v_reward_referee
  );
END;
$$;

-- 5. Trigger: Reward Referrer on First Win
CREATE OR REPLACE FUNCTION trg_reward_referrer_on_first_win()
RETURNS TRIGGER AS $$
DECLARE
  v_referral record;
  v_referee_win_count int;
  v_reward_referrer_coins int := 250;
  v_reward_referrer_xp int := 50;
BEGIN
  -- Only trigger on 'won' status
  IF NEW.status != 'won' OR (OLD.status IS NOT NULL AND OLD.status = 'won') THEN
    RETURN NEW;
  END IF;

  -- Check if user was referred
  SELECT * INTO v_referral FROM referrals WHERE referee_id = NEW.user_id AND status = 'pending';
  IF NOT FOUND THEN RETURN NEW; END IF;

  -- Check if it's their first win
  SELECT COUNT(*) INTO v_referee_win_count FROM predictions WHERE user_id = NEW.user_id AND status = 'won';
  
  IF v_referee_win_count = 1 THEN
    -- Reward Referrer
    UPDATE profiles 
    SET 
      coins = coins + v_reward_referrer_coins,
      xp = xp + v_reward_referrer_xp
    WHERE id = v_referral.referrer_id;

    -- Log coins
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (
      v_referral.referrer_id, 
      v_reward_referrer_coins, 
      (SELECT coins FROM profiles WHERE id = v_referral.referrer_id), 
      'referral_success_bonus', 
      v_referral.id
    );

    -- Mark referral as rewarded
    UPDATE referrals SET status = 'rewarded', rewarded_at = now() WHERE id = v_referral.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_first_win_reward_referrer
  AFTER UPDATE ON predictions
  FOR EACH ROW
  EXECUTE FUNCTION trg_reward_referrer_on_first_win();

-- Permissions
GRANT EXECUTE ON FUNCTION apply_referral_code(text) TO authenticated;
