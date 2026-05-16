-- v15.D4.032 / D9.021 - Referrals reward columns + per-profile code.
--
-- Builds on 0011_leaderboards_badges.sql which already created the
-- referrals table. This migration:
--
--   1. Adds reward_referrer / reward_referred / completed_at columns
--      so we can model the reward payout schedule (default 500 / 200,
--      configurable per-row for promo campaigns later).
--   2. Adds profiles.referral_code (unique, 8 chars) generated at
--      signup via a trigger so every user has a personal share code
--      from day one without an extra round-trip.
--   3. Insert/Update policies on referrals (RLS already enabled).

-- ── 1. Reward columns ─────────────────────────────────────────────────────

ALTER TABLE referrals
  ADD COLUMN IF NOT EXISTS reward_referrer integer NOT NULL DEFAULT 500,
  ADD COLUMN IF NOT EXISTS reward_referred integer NOT NULL DEFAULT 200,
  ADD COLUMN IF NOT EXISTS completed_at    timestamptz;

-- Backfill rewarded_at -> completed_at where the historical column
-- was set (idempotent).
UPDATE referrals
   SET completed_at = COALESCE(completed_at, rewarded_at);

-- ── 2. profiles.referral_code ─────────────────────────────────────────────

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS referral_code text;

CREATE UNIQUE INDEX IF NOT EXISTS uq_profiles_referral_code
  ON profiles (referral_code)
  WHERE referral_code IS NOT NULL;

-- 8 uppercase chars, exclude visually-ambiguous (0/O, 1/I/L).
CREATE OR REPLACE FUNCTION generate_referral_code()
RETURNS text
LANGUAGE plpgsql
AS $$
DECLARE
  alphabet text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  out text;
  attempts int := 0;
BEGIN
  LOOP
    out := '';
    FOR i IN 1..8 LOOP
      out := out || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    END LOOP;
    -- Uniqueness check; bail after a generous retry budget.
    EXIT WHEN NOT EXISTS (SELECT 1 FROM profiles WHERE referral_code = out)
              OR attempts > 16;
    attempts := attempts + 1;
  END LOOP;
  RETURN out;
END;
$$;

-- Backfill existing profiles in batches.
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT id FROM profiles WHERE referral_code IS NULL LOOP
    UPDATE profiles SET referral_code = generate_referral_code() WHERE id = r.id;
  END LOOP;
END $$;

-- Trigger: assign on insert if not provided.
CREATE OR REPLACE FUNCTION assign_referral_code_on_insert()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.referral_code IS NULL THEN
    NEW.referral_code := generate_referral_code();
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_profiles_referral_code ON profiles;
CREATE TRIGGER trg_profiles_referral_code
  BEFORE INSERT ON profiles
  FOR EACH ROW EXECUTE FUNCTION assign_referral_code_on_insert();

-- ── 3. RLS additions ──────────────────────────────────────────────────────
-- Inserts must be done by service_role (apply-referral EF). Users do
-- not insert referrals directly. So no INSERT/UPDATE policy granted.

COMMENT ON COLUMN profiles.referral_code IS
  'Per-profile share code (8 chars, generated at signup). Used by apply-referral EF.';
