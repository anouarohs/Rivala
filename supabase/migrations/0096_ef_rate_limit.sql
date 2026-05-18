-- v16 ASL-001 / PRC-007 — Generic per-endpoint per-user rate limit state.
--
-- Backs the _shared/rate_limit.ts helper. One row per (user_id, endpoint)
-- carrying the sliding-window start + request count. Reset by the helper
-- when window_start expires.
--
-- Note: chat-specific cooldown lives in chat_rate_limit_state (0093) which
-- carries extra fields (bypass_until, room_id, tier-specific cooldown).
-- This table is for the generic endpoint family (predict / wheel / scratch /
-- mission / reward-claim).

CREATE TABLE IF NOT EXISTS ef_rate_limit_state (
  user_id      uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  endpoint     text NOT NULL,
  window_start timestamptz NOT NULL DEFAULT NOW(),
  count        integer NOT NULL DEFAULT 0 CHECK (count >= 0),
  updated_at   timestamptz NOT NULL DEFAULT NOW(),
  PRIMARY KEY (user_id, endpoint)
);

CREATE INDEX IF NOT EXISTS idx_ef_rate_limit_window
  ON ef_rate_limit_state (window_start);

ALTER TABLE ef_rate_limit_state ENABLE ROW LEVEL SECURITY;

CREATE POLICY "ef_rate_limit_select_own"
  ON ef_rate_limit_state FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

-- INSERT/UPDATE only via service_role.

COMMENT ON TABLE ef_rate_limit_state IS
  'v16 ASL-001 - Generic per-endpoint per-user rate limit window state. Read-only for clients.';
