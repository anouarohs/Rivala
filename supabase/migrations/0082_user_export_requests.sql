-- v15.D8.017 - GDPR Article 15 + 20 right to access + portability.
--
-- Tracks user-initiated data export requests. The export-user-data
-- Edge Function pushes pending rows to 'completed' once the JSON
-- archive is uploaded to the user-exports/ private storage bucket
-- and the email containing the signed URL has been dispatched.
--
-- Anti-abuse: clients should rate-limit one pending request per user
-- every 24h (enforced UI-side; defence-in-depth via partial unique
-- index below).

CREATE TABLE IF NOT EXISTS user_export_requests (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  status        text NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending', 'completed', 'failed')),
  export_url    text,
  failure_code  text,
  requested_at  timestamptz NOT NULL DEFAULT now(),
  completed_at  timestamptz
);

CREATE INDEX IF NOT EXISTS idx_user_export_requests_user
  ON user_export_requests (user_id, requested_at DESC);

CREATE INDEX IF NOT EXISTS idx_user_export_requests_status
  ON user_export_requests (status, requested_at)
  WHERE status = 'pending';

-- Defence-in-depth: at most ONE pending request per user.
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_export_requests_pending
  ON user_export_requests (user_id)
  WHERE status = 'pending';

ALTER TABLE user_export_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "uer_select_self" ON user_export_requests
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "uer_insert_self" ON user_export_requests
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Updates restricted to service_role (Edge Function flow). No DELETE
-- granted to anyone (audit trail preservation).

COMMENT ON TABLE user_export_requests IS
  'GDPR Art 15 + 20 export requests. Service role updates status; user reads own.';
