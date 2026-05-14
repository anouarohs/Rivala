-- S80.4 — Premium Subscription system
-- Rivala Premium: $4.99/mo OR 5000 coins/mo
-- Benefits: ad-free, +100 coins/day, unlimited history, AI unlimited, 2x TOTW vote

CREATE TABLE IF NOT EXISTS user_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id),
  subscription_type TEXT NOT NULL CHECK (subscription_type IN ('monthly', 'yearly', 'coins_monthly')),
  valid_until TIMESTAMPTZ NOT NULL,
  sku TEXT, -- IAP product ID (null if coins-purchased)
  coins_paid INT DEFAULT 0, -- coins spent if coins-purchased
  created_at TIMESTAMPTZ DEFAULT now(),
  cancelled_at TIMESTAMPTZ
);

ALTER TABLE user_subscriptions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "sub_select_self" ON user_subscriptions
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "sub_insert_self" ON user_subscriptions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Add premium_until to profiles for fast lookup
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS premium_until TIMESTAMPTZ;

-- Index for fast premium check
CREATE INDEX IF NOT EXISTS idx_profiles_premium_until
  ON profiles (premium_until) WHERE premium_until IS NOT NULL;

-- Feature flags for premium pricing
INSERT INTO feature_flags (key, value)
VALUES
  ('premium_monthly_coins_cost', '5000'),
  ('premium_daily_bonus_coins', '100'),
  ('premium_ai_daily_limit', '999'),
  ('premium_history_limit', '9999')
ON CONFLICT (key) DO NOTHING;

-- RPC to activate premium via coins
CREATE OR REPLACE FUNCTION activate_premium_coins_v1(p_user_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_cost INT;
  v_balance INT;
  v_valid_until TIMESTAMPTZ;
BEGIN
  -- Get cost from feature flags
  SELECT value::int INTO v_cost
  FROM feature_flags WHERE key = 'premium_monthly_coins_cost';
  v_cost := COALESCE(v_cost, 5000);

  -- Check balance
  SELECT coins_balance INTO v_balance FROM profiles WHERE id = p_user_id FOR UPDATE;
  IF v_balance < v_cost THEN
    RETURN jsonb_build_object('success', false, 'error', 'INSUFFICIENT_COINS');
  END IF;

  -- Debit coins
  UPDATE profiles SET coins_balance = coins_balance - v_cost WHERE id = p_user_id;
  v_balance := v_balance - v_cost;

  -- Set premium_until (extend if already premium)
  SELECT GREATEST(COALESCE(premium_until, now()), now()) + interval '30 days'
  INTO v_valid_until
  FROM profiles WHERE id = p_user_id;

  UPDATE profiles SET premium_until = v_valid_until WHERE id = p_user_id;

  -- Insert subscription record
  INSERT INTO user_subscriptions (user_id, subscription_type, valid_until, coins_paid)
  VALUES (p_user_id, 'coins_monthly', v_valid_until, v_cost);

  -- Audit trail
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (p_user_id, -v_cost, v_balance, 'cosmetic_purchase',
    jsonb_build_object('type', 'premium_subscription', 'valid_until', v_valid_until));

  RETURN jsonb_build_object('success', true, 'valid_until', v_valid_until, 'balance_after', v_balance);
END;
$$;
