-- v16 CDC-018 / PRC-005 — Chat cooldown bypass receipts.
--
-- Persists every bypass purchase (R-Coin debit) so that:
--   1. Audit trail is preserved (anti-fraud, refund disputes)
--   2. Stackable bypass windows can be reconstructed
--   3. Active bypass is mirrored to chat_rate_limit_state.bypass_until
--      (single source of truth for fast EF read path).
--
-- Bypass tiers (CDC-019):
--   5 min  : 20 R-Coins
--   30 min : 80 R-Coins (40% off vs 5×20)
--   2 hour : 200 R-Coins
--  24 hour : Stand Day pack (handled via IAP, not R-Coins)
--
-- The bypass purchase EF (chat-bypass-purchase) inserts here, debits coins,
-- then UPSERTs chat_rate_limit_state.bypass_until = MAX(existing, this.expires_at).

CREATE TABLE IF NOT EXISTS chat_cooldown_bypasses (
  id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  room_id               uuid REFERENCES chat_rooms(id) ON DELETE SET NULL,
  cost_rcoin            integer NOT NULL CHECK (cost_rcoin >= 0),
  duration_seconds      integer NOT NULL CHECK (duration_seconds > 0),
  activated_at          timestamptz NOT NULL DEFAULT NOW(),
  expires_at            timestamptz NOT NULL,
  messages_sent_during  integer NOT NULL DEFAULT 0,
  source                text NOT NULL DEFAULT 'rcoin'
                        CHECK (source IN ('rcoin', 'rewarded_ad', 'gift', 'free_daily')),
  gifted_by             uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  refunded              boolean NOT NULL DEFAULT FALSE,
  refunded_at           timestamptz,
  created_at            timestamptz NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_chat_bypasses_user_active
  ON chat_cooldown_bypasses (user_id, expires_at DESC)
  WHERE refunded = FALSE;

CREATE INDEX IF NOT EXISTS idx_chat_bypasses_user_recent
  ON chat_cooldown_bypasses (user_id, created_at DESC);

ALTER TABLE chat_cooldown_bypasses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "chat_bypasses_select_own"
  ON chat_cooldown_bypasses FOR SELECT
  TO authenticated
  USING (user_id = auth.uid() OR gifted_by = auth.uid());

-- INSERT/UPDATE only via service_role (EF). No client direct write.

COMMENT ON TABLE chat_cooldown_bypasses IS
  'v16 CDC-018 - Chat cooldown bypass purchase ledger. Auditable, refundable.';
COMMENT ON COLUMN chat_cooldown_bypasses.source IS
  'rcoin (R-Coin debit), rewarded_ad (free via ad), gift (paid by friend), free_daily (1/day free).';
COMMENT ON COLUMN chat_cooldown_bypasses.duration_seconds IS
  'Active bypass duration: 300 (5min), 1800 (30min), 7200 (2h), 86400 (24h).';
