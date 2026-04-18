-- Migration 0028: Store Revamp & Inventory Logic
-- Introduces virtual items (boosters, customization) and inventory management

-- 1. Store Items Catalog
CREATE TABLE IF NOT EXISTS store_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,       -- 'booster_125', 'ring_gold', 'bundle_starter'
  item_type text NOT NULL CHECK (item_type IN ('booster','customization','bundle','currency')),
  name_fr text NOT NULL,
  name_ar text,
  name_en text,
  description_fr text,
  price_coins bigint NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb, -- {multiplier: 1.25, hex_color: '#FFD700', internal_items: [...]}
  is_active boolean DEFAULT true,
  is_limited boolean DEFAULT false,
  limit_count int,
  sort_order int DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_store_active ON store_items(is_active, sort_order);

ALTER TABLE store_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "store_items_select_public" ON store_items FOR SELECT USING (is_active = true);

-- 2. User Inventory
CREATE TABLE IF NOT EXISTS user_inventory (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  item_id uuid NOT NULL REFERENCES store_items ON DELETE CASCADE,
  quantity int NOT NULL DEFAULT 1 CHECK (quantity >= 0),
  acquired_at timestamptz DEFAULT now(),
  UNIQUE(user_id, item_id)
);

CREATE INDEX IF NOT EXISTS idx_inventory_user ON user_inventory(user_id, acquired_at DESC);

ALTER TABLE user_inventory ENABLE ROW LEVEL SECURITY;
CREATE POLICY "inventory_select_self" ON user_inventory FOR SELECT USING (auth.uid() = user_id);

-- 3. Item Usage Log
CREATE TABLE IF NOT EXISTS item_usage_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  item_id uuid NOT NULL REFERENCES store_items ON DELETE CASCADE,
  target_type text NOT NULL,        -- 'prediction', 'profile'
  target_id uuid NOT NULL,
  used_at timestamptz DEFAULT now()
);

ALTER TABLE item_usage_log ENABLE ROW LEVEL SECURITY;
CREATE POLICY "usage_select_self" ON item_usage_log FOR SELECT USING (auth.uid() = user_id);

-- 4. RPC: Purchase Item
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
  -- 1. Get item details
  SELECT * INTO v_item FROM store_items WHERE id = p_item_id AND is_active = true;
  IF NOT FOUND THEN RAISE EXCEPTION 'Item not found or inactive'; END IF;

  -- 2. Check balance
  SELECT coins INTO v_current_coins FROM profiles WHERE id = v_user_id;
  IF v_current_coins < v_item.price_coins THEN
    RAISE EXCEPTION 'Insufficient coins (Required: %, Have: %)', v_item.price_coins, v_current_coins;
  END IF;

  -- 3. Handle Limited Scarcity
  IF v_item.is_limited THEN
    -- Potential logic here
  END IF;

  -- 4. Debit Coins
  UPDATE profiles SET coins = coins - v_item.price_coins WHERE id = v_user_id
  RETURNING coins INTO v_current_coins;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_user_id, -v_item.price_coins, v_current_coins, 'store_purchase', v_item.id);

  -- 5. Grant Item (Handle Bundles vs Single)
  IF v_item.item_type = 'bundle' THEN
    -- Logic for bundles (grant internal items)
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

-- 5. RPC: Apply Booster
CREATE OR REPLACE FUNCTION apply_booster_v1(
  p_prediction_id uuid,
  p_inventory_item_id uuid
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_inventory record;
  v_item record;
  v_pred record;
  v_multiplier numeric;
BEGIN
  -- 1. Validate Inventory ownership
  SELECT * INTO v_inventory FROM user_inventory WHERE id = p_inventory_item_id AND user_id = v_user_id;
  IF NOT FOUND OR v_inventory.quantity <= 0 THEN RAISE EXCEPTION 'Booster not found in inventory'; END IF;

  -- 2. Validate Item Type
  SELECT * INTO v_item FROM store_items WHERE id = v_inventory.item_id;
  IF v_item.item_type != 'booster' THEN RAISE EXCEPTION 'Selected item is not a booster'; END IF;

  v_multiplier := (v_item.metadata->>'multiplier')::numeric;

  -- 3. Validate Prediction
  SELECT * INTO v_pred FROM predictions WHERE id = p_prediction_id AND user_id = v_user_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Prediction not found'; END IF;
  IF v_pred.status != 'pending' THEN RAISE EXCEPTION 'Only pending predictions can be boosted'; END IF;
  
  -- Prevent stack (MVP rule)
  IF v_pred.booster_multiplier > 1.0 THEN RAISE EXCEPTION 'Booster already applied to this prediction'; END IF;

  -- 4. Update Prediction
  UPDATE predictions 
  SET booster_multiplier = v_multiplier 
  WHERE id = p_prediction_id;

  -- 5. Consume Item
  IF v_inventory.quantity > 1 THEN
    UPDATE user_inventory SET quantity = quantity - 1 WHERE id = v_inventory.id;
  ELSE
    DELETE FROM user_inventory WHERE id = v_inventory.id;
  END IF;

  -- 6. Log Usage
  INSERT INTO item_usage_log (user_id, item_id, target_type, target_id)
  VALUES (v_user_id, v_item.id, 'prediction', p_prediction_id);

  RETURN json_build_object(
    'success', true,
    'new_multiplier', v_multiplier
  );
END;
$$;

-- 6. Initial Seed
INSERT INTO store_items (code, item_type, name_fr, name_en, description_fr, price_coins, metadata, sort_order) VALUES
('booster_125', 'booster', 'Booster x1.25', '1.25x Booster', 'Augmente tes gains de 25% sur un pronostic', 100, '{"multiplier": 1.25}'::jsonb, 1),
('booster_150', 'booster', 'Booster x1.50', '1.50x Booster', 'Augmente tes gains de 50% sur un pronostic', 250, '{"multiplier": 1.50}'::jsonb, 2),
('booster_200', 'booster', 'Double Gain x2.0', 'Double Win x2.0', 'Double tes gains sur un pronostic — À utiliser avec sagesse !', 600, '{"multiplier": 2.0}'::jsonb, 3),
('ring_gold', 'customization', 'Cercle Doré', 'Golden Ring', 'Un cercle permanent étincelant autour de ton avatar', 2000, '{"hex_color": "#FFD700"}'::jsonb, 10);

-- Permissions
GRANT EXECUTE ON FUNCTION purchase_store_item_v1(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION apply_booster_v1(uuid, uuid) TO authenticated;
