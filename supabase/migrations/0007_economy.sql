-- Migration 0007: Coin economy tables
-- coin_transactions (append-only ledger), xp_transactions, coin_packs, purchases, iap_refunds

-- Coin transactions (append-only ledger — never UPDATE or DELETE)
CREATE TABLE IF NOT EXISTS coin_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  amount bigint NOT NULL,          -- positive = earn, negative = burn
  balance_after bigint NOT NULL,
  reason coin_tx_reason NOT NULL,
  reference_id uuid,               -- id of pred/quiz/purchase/stand
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ctx_user_created ON coin_transactions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ctx_reason ON coin_transactions(reason, created_at DESC);

ALTER TABLE coin_transactions ENABLE ROW LEVEL SECURITY;
-- Immuable: no client UPDATE or DELETE
REVOKE UPDATE, DELETE ON coin_transactions FROM authenticated;
REVOKE UPDATE, DELETE ON coin_transactions FROM anon;
CREATE POLICY "ctx_select_self" ON coin_transactions FOR SELECT
  USING (auth.uid() = user_id);

-- XP transactions (append-only)
CREATE TABLE IF NOT EXISTS xp_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  amount int NOT NULL,             -- always positive
  reason xp_tx_reason NOT NULL,
  reference_id uuid,
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_xp_user_created ON xp_transactions(user_id, created_at DESC);

ALTER TABLE xp_transactions ENABLE ROW LEVEL SECURITY;
REVOKE UPDATE, DELETE ON xp_transactions FROM authenticated;
REVOKE UPDATE, DELETE ON xp_transactions FROM anon;
CREATE POLICY "xp_select_self" ON xp_transactions FOR SELECT
  USING (auth.uid() = user_id);

-- Coin packs (IAP product catalog)
CREATE TABLE IF NOT EXISTS coin_packs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sku text UNIQUE NOT NULL,        -- 'rivala.coins.starter', etc.
  coins int NOT NULL,
  bonus_coins int DEFAULT 0,
  price_usd numeric(6,2) NOT NULL,
  is_active boolean DEFAULT true,
  sort_order int DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE coin_packs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "coin_packs_select_public" ON coin_packs FOR SELECT USING (is_active = true);

-- Purchases (IAP + Stripe receipts)
CREATE TABLE IF NOT EXISTS purchases (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  coin_pack_id uuid REFERENCES coin_packs,
  platform text NOT NULL CHECK (platform IN ('apple','google','stripe','web')),
  transaction_id text UNIQUE NOT NULL,
  receipt_data text,               -- raw receipt for validation
  status purchase_status DEFAULT 'pending',
  coins_granted int,
  amount_usd numeric(8,2),
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  completed_at timestamptz
);

CREATE INDEX IF NOT EXISTS idx_purchases_user ON purchases(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_purchases_tx ON purchases(transaction_id);

ALTER TABLE purchases ENABLE ROW LEVEL SECURITY;
CREATE POLICY "purchases_select_self" ON purchases FOR SELECT
  USING (auth.uid() = user_id);

-- IAP refunds
CREATE TABLE IF NOT EXISTS iap_refunds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  purchase_id uuid NOT NULL REFERENCES purchases,
  user_id uuid NOT NULL REFERENCES profiles,
  coins_revoked int NOT NULL,
  reason text,
  processed_at timestamptz DEFAULT now()
);

ALTER TABLE iap_refunds ENABLE ROW LEVEL SECURITY;
CREATE POLICY "iap_refunds_select_self" ON iap_refunds FOR SELECT
  USING (auth.uid() = user_id);
