-- v15.D7.042 - audit_logs table.
--
-- Append-only ledger of high-risk privileged actions performed by
-- service_role Edge Functions. Used for:
--
--   * Account deletion trail (D7.042 / D8.018)
--   * Self-exclusion lift attempts
--   * Admin moderation actions (existing flow can migrate later)
--
-- RLS posture:
--   * No policy granted to anon or authenticated  table is service_role
--     SELECT/INSERT only. The web admin dashboard (when shipped) will
--     proxy reads through a server-side authorized API.
--
-- Author : v15 sprint 4
-- Date   : 2026-05-16

CREATE TABLE IF NOT EXISTS audit_logs (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id    uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  action      text NOT NULL,
  meta        jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_actor
  ON audit_logs (actor_id);

CREATE INDEX IF NOT EXISTS idx_audit_logs_action_created
  ON audit_logs (action, created_at DESC);

ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- No SELECT/INSERT/UPDATE/DELETE policy granted to anon or authenticated.
-- service_role bypasses RLS by default.

COMMENT ON TABLE audit_logs IS
  'Append-only ledger of privileged service_role actions. service_role only.';

COMMENT ON COLUMN audit_logs.action IS
  'Stable enum: account_deletion, self_exclusion_lift_attempted, admin_moderation, ...';
