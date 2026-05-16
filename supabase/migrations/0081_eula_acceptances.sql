-- v15.D8.032 - EULA acceptances ledger.
--
-- Records each user's explicit acceptance of the Privacy Policy and
-- Terms of Service, with versions, so we can prove informed consent
-- at any later date (Apple App Review 5.1.1, GDPR Art 6 + 7).
--
-- One row per user. Updates on re-acceptance overwrite the prior row
-- via UPSERT (PRIMARY KEY user_id).
--
-- Versions are date-stamped strings (e.g. "2026-05-16") matching the
-- LegalVersions constants in app/lib/core/constants/legal_versions.dart.
-- When either version is bumped client-side, the next sign-in surfaces
-- a re-acceptance modal until accepted_at is updated.

CREATE TABLE IF NOT EXISTS eula_acceptances (
  user_id          uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  privacy_version  text NOT NULL,
  terms_version    text NOT NULL,
  accepted_at      timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_eula_acceptances_versions
  ON eula_acceptances (privacy_version, terms_version);

ALTER TABLE eula_acceptances ENABLE ROW LEVEL SECURITY;

-- Owner can read their own acceptance.
CREATE POLICY "eula_select_self" ON eula_acceptances
  FOR SELECT USING (auth.uid() = user_id);

-- Owner can insert/upsert their own row only.
CREATE POLICY "eula_upsert_self" ON eula_acceptances
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "eula_update_self" ON eula_acceptances
  FOR UPDATE USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

COMMENT ON TABLE eula_acceptances IS
  'GDPR Art 6/7 + Apple 5.1.1 informed consent ledger. One row per user.';
