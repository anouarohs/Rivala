-- S76.4: Anti-scam user reporting system
-- Allows users to report tipsters/users for scam, fake picks, harassment, etc.
-- Reports are reviewed by admin; repeat offenders get flagged.

CREATE TABLE IF NOT EXISTS user_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id uuid NOT NULL REFERENCES profiles(id),
  reported_user_id uuid NOT NULL REFERENCES profiles(id),
  reason text NOT NULL CHECK (reason IN (
    'scam', 'fake_picks', 'harassment', 'spam', 'impersonation', 'other'
  )),
  details text CHECK (char_length(details) <= 200),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'actioned', 'dismissed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  reviewed_at timestamptz,
  reviewed_by uuid REFERENCES profiles(id),
  action_taken text,
  -- Prevent spam: 1 report per reporter per reported user per 24h
  CONSTRAINT unique_report_24h UNIQUE (reporter_id, reported_user_id)
);

CREATE INDEX IF NOT EXISTS idx_reports_status ON user_reports(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reports_reported ON user_reports(reported_user_id, created_at DESC);

ALTER TABLE user_reports ENABLE ROW LEVEL SECURITY;

-- Users can see their own reports
CREATE POLICY "reports_select_own" ON user_reports FOR SELECT
  USING (reporter_id = auth.uid());

-- Users can insert reports (not against themselves)
CREATE POLICY "reports_insert_self" ON user_reports FOR INSERT
  WITH CHECK (reporter_id = auth.uid() AND reported_user_id != auth.uid());

-- RPC to submit a report (handles the 24h cooldown gracefully)
CREATE OR REPLACE FUNCTION submit_user_report_v1(
  p_reported_user_id uuid,
  p_reason text,
  p_details text DEFAULT NULL
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
AS $$
DECLARE
  v_reporter_id uuid := auth.uid();
  v_existing_id uuid;
  v_report_id uuid;
BEGIN
  IF v_reporter_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'UNAUTHORIZED');
  END IF;

  IF v_reporter_id = p_reported_user_id THEN
    RETURN jsonb_build_object('success', false, 'code', 'CANNOT_REPORT_SELF');
  END IF;

  -- Check 24h cooldown (delete old report to allow re-report after 24h)
  SELECT id INTO v_existing_id
  FROM user_reports
  WHERE reporter_id = v_reporter_id
    AND reported_user_id = p_reported_user_id
    AND created_at > now() - interval '24 hours';

  IF v_existing_id IS NOT NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'COOLDOWN_ACTIVE');
  END IF;

  -- Delete any older report from same pair (allows the UNIQUE to work)
  DELETE FROM user_reports
  WHERE reporter_id = v_reporter_id
    AND reported_user_id = p_reported_user_id;

  -- Insert new report
  INSERT INTO user_reports (reporter_id, reported_user_id, reason, details)
  VALUES (v_reporter_id, p_reported_user_id, p_reason, p_details)
  RETURNING id INTO v_report_id;

  RETURN jsonb_build_object(
    'success', true,
    'report_id', v_report_id
  );
END;
$$;
