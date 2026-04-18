-- P22 : Avatars & Frames System

-- 1. Update profiles table
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS avatar_id TEXT;

-- 2. Create avatar inventory table
CREATE TABLE IF NOT EXISTS avatar_inventory (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    avatar_id TEXT NOT NULL,
    unlocked_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id, avatar_id)
);

-- 3. Enable RLS
ALTER TABLE avatar_inventory ENABLE ROW LEVEL SECURITY;

-- 4. Policies
CREATE POLICY "Users can view their own inventory"
    ON avatar_inventory FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Service role can manage inventory"
    ON avatar_inventory FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);

-- 5. RPC to unlock avatar (checking coins)
-- Note: Requires coin_transactions table/logic from previous migrations
CREATE OR REPLACE FUNCTION unlock_avatar(u_id UUID, a_id TEXT, a_price INT)
RETURNS void AS $$
DECLARE
    current_balance INT;
BEGIN
    SELECT coins_balance INTO current_balance FROM profiles WHERE id = u_id;
    
    IF current_balance < a_price THEN
        RAISE EXCEPTION 'Insufficient coins';
    END IF;

    -- Deduct coins
    UPDATE profiles SET coins_balance = coins_balance - a_price WHERE id = u_id;
    
    -- Add to transaction ledger
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
    VALUES (u_id, -a_price, current_balance - a_price, 'cosmetic_purchase', jsonb_build_object('avatar_id', a_id));

    -- Add to inventory
    INSERT INTO avatar_inventory (user_id, avatar_id)
    VALUES (u_id, a_id)
    ON CONFLICT (user_id, avatar_id) DO NOTHING;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
