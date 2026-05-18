-- v16 CDC-004 / PRC-004 — Chat rate limit per-user state.
--
-- Tracks last message time, sliding-window count, cooldown end, and active
-- bypass window (set by the bypass purchase flow in 0094_chat_bypass.sql).
--
-- Used by `send-chat-message` Edge Function to enforce tiered cooldowns:
--   L0 new user      : 30s between · 5/min
--   L1 active user   : 15s · 8/min
--   L2 verified tip  : 8s · 12/min
--   Premium          : 3s · 20/min
--   Stand pack       : 0s · 100/min hard cap (anti-bot)
--
-- The EF computes the user's tier from profiles + tipster_profiles + premium
-- entitlement, then upserts this row with an updated `messages_last_minute`
-- counter and `cooldown_until`.
--
-- Sliding window is approximated by resetting `messages_last_minute` to 1
-- whenever `last_message_at < NOW() - 60s`. Good enough for the cooldown
-- enforcement; not used for billing.

CREATE TABLE IF NOT EXISTS chat_rate_limit_state (
  user_id              uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  room_id              uuid REFERENCES chat_rooms(id) ON DELETE SET NULL,
  last_message_at      timestamptz,
  messages_last_minute integer NOT NULL DEFAULT 0,
  cooldown_until       timestamptz,
  bypass_until         timestamptz,
  updated_at           timestamptz NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_chat_rate_limit_cooldown
  ON chat_rate_limit_state (user_id, cooldown_until)
  WHERE cooldown_until IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_chat_rate_limit_bypass
  ON chat_rate_limit_state (user_id, bypass_until)
  WHERE bypass_until IS NOT NULL;

-- RLS: row owned by user_id, server-side EF (service_role) bypasses RLS.
ALTER TABLE chat_rate_limit_state ENABLE ROW LEVEL SECURITY;

CREATE POLICY "chat_rate_limit_select_own"
  ON chat_rate_limit_state FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

-- INSERT/UPDATE/DELETE only via service_role (EF). No client write path.

COMMENT ON TABLE chat_rate_limit_state IS
  'v16 CDC-004 - Per-user chat rate limit state. Server-managed; clients read-only.';
COMMENT ON COLUMN chat_rate_limit_state.cooldown_until IS
  'Next allowed message timestamp. NULL = no active cooldown.';
COMMENT ON COLUMN chat_rate_limit_state.bypass_until IS
  'Active bypass window end (set by 0094 bypass purchase). NULL = no bypass.';
