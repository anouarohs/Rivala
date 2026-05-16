-- v15.D7.015 - Idempotency keys table.
--
-- Stores cached responses for safe retry of state-changing Edge
-- Functions. Pattern: client passes an Idempotency-Key header (UUID
-- generated client-side per intended operation); the EF wraps the
-- handler in withIdempotency(key, handler). On a cache hit, the
-- previously computed response is returned without re-running the
-- handler.
--
-- Used by:
--   - submit-prediction (per pick UUID)
--   - verify-receipt (per Apple/Google transaction id)
--   - apply-referral (per code application)
--
-- TTL: 24h. A daily cron deletes expired rows.

CREATE TABLE IF NOT EXISTS idempotency_keys (
  key         text PRIMARY KEY,
  fn          text NOT NULL,
  user_id     uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  response    jsonb NOT NULL,
  status      int NOT NULL DEFAULT 200,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_idempotency_keys_created
  ON idempotency_keys (created_at);

CREATE INDEX IF NOT EXISTS idx_idempotency_keys_user
  ON idempotency_keys (user_id, fn);

ALTER TABLE idempotency_keys ENABLE ROW LEVEL SECURITY;

-- service_role only. The Edge Function invokes the upsert/lookup with
-- the admin client; users never touch this table directly.

COMMENT ON TABLE idempotency_keys IS
  'Cached responses for retry-safe Edge Functions. Service-role only. 24h TTL via cron.';
