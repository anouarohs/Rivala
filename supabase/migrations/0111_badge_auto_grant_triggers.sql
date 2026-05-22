-- Migration 0111: Auto-grant monetary + nation badges via triggers
--
-- Wires badge grants to existing profile mutations so the rail stays in sync
-- without requiring the verify-receipt EF to know about badges.

-- ── 0111.1  helper: grant badge by code (silent, no error if missing) ──
CREATE OR REPLACE FUNCTION _grant_badge_silent(p_user_id uuid, p_code text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_badge_id uuid;
BEGIN
  IF p_user_id IS NULL OR p_code IS NULL THEN RETURN; END IF;
  SELECT id INTO v_badge_id FROM badges WHERE code = p_code AND is_active = true;
  IF v_badge_id IS NULL THEN RETURN; END IF;
  INSERT INTO user_badges (user_id, badge_id) VALUES (p_user_id, v_badge_id)
  ON CONFLICT (user_id, badge_id) DO NOTHING;
END $$;

REVOKE ALL ON FUNCTION _grant_badge_silent(uuid, text) FROM public;

-- ── 0111.2  Trigger: grant nation badge when country_code changes ──────
CREATE OR REPLACE FUNCTION trg_grant_nation_badge()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_code text;
BEGIN
  IF NEW.country_code IS NULL THEN RETURN NEW; END IF;
  IF TG_OP = 'UPDATE' AND OLD.country_code IS NOT DISTINCT FROM NEW.country_code THEN
    RETURN NEW;
  END IF;

  v_code := CASE lower(NEW.country_code)
    WHEN 'ma' THEN 'nation_morocco'
    WHEN 'dz' THEN 'nation_algeria'
    WHEN 'tn' THEN 'nation_tunisia'
    WHEN 'fr' THEN 'nation_france'
    ELSE NULL
  END;

  IF v_code IS NOT NULL THEN
    PERFORM _grant_badge_silent(NEW.id, v_code);
  END IF;

  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_profiles_grant_nation_badge ON profiles;
CREATE TRIGGER trg_profiles_grant_nation_badge
  AFTER INSERT OR UPDATE OF country_code ON profiles
  FOR EACH ROW EXECUTE FUNCTION trg_grant_nation_badge();

-- ── 0111.3  Trigger: grant monetary badges on entitlement window changes ─
CREATE OR REPLACE FUNCTION trg_grant_monetary_badges()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Premium subscriber
  IF NEW.premium_until IS NOT NULL AND NEW.premium_until > now() THEN
    PERFORM _grant_badge_silent(NEW.id, 'premium_holder');
  END IF;

  -- Ad-free standalone (column exists from 0108)
  IF NEW.ad_free_until IS NOT NULL AND NEW.ad_free_until > now() THEN
    PERFORM _grant_badge_silent(NEW.id, 'adfree_holder');
  END IF;

  -- Founding supporter — any premium/adfree purchase before 2026-07-01
  IF (NEW.premium_until IS NOT NULL OR NEW.ad_free_until IS NOT NULL)
     AND now() < timestamptz '2026-07-01 00:00:00+00' THEN
    PERFORM _grant_badge_silent(NEW.id, 'founding_supporter');
  END IF;

  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS trg_profiles_grant_monetary_badges ON profiles;
CREATE TRIGGER trg_profiles_grant_monetary_badges
  AFTER UPDATE OF premium_until, ad_free_until ON profiles
  FOR EACH ROW EXECUTE FUNCTION trg_grant_monetary_badges();

-- ── 0111.4  Trigger: battle pass holder when premium track unlocked ─────
CREATE OR REPLACE FUNCTION trg_grant_battle_pass_holder()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.is_premium = true AND (TG_OP = 'INSERT' OR OLD.is_premium = false) THEN
    PERFORM _grant_badge_silent(NEW.user_id, 'battle_pass_holder');
  END IF;
  RETURN NEW;
END $$;

-- Only attach if the table exists (migration 0106 introduces user_battle_pass).
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'user_battle_pass'
  ) THEN
    EXECUTE 'DROP TRIGGER IF EXISTS trg_user_battle_pass_grant_holder ON user_battle_pass';
    EXECUTE 'CREATE TRIGGER trg_user_battle_pass_grant_holder
              AFTER INSERT OR UPDATE OF is_premium ON user_battle_pass
              FOR EACH ROW EXECUTE FUNCTION trg_grant_battle_pass_holder()';
  END IF;
END $$;

-- ── 0111.5  Backfill — grant badges for users that already qualify ─────
INSERT INTO user_badges (user_id, badge_id)
SELECT p.id, b.id
  FROM profiles p
  JOIN badges  b ON b.code = CASE lower(p.country_code)
                                WHEN 'ma' THEN 'nation_morocco'
                                WHEN 'dz' THEN 'nation_algeria'
                                WHEN 'tn' THEN 'nation_tunisia'
                                WHEN 'fr' THEN 'nation_france'
                                ELSE NULL END
 WHERE p.country_code IS NOT NULL AND b.is_active = true
ON CONFLICT (user_id, badge_id) DO NOTHING;

INSERT INTO user_badges (user_id, badge_id)
SELECT p.id, b.id
  FROM profiles p
  JOIN badges  b ON b.code = 'premium_holder'
 WHERE p.premium_until IS NOT NULL AND p.premium_until > now() AND b.is_active = true
ON CONFLICT (user_id, badge_id) DO NOTHING;

INSERT INTO user_badges (user_id, badge_id)
SELECT p.id, b.id
  FROM profiles p
  JOIN badges  b ON b.code = 'adfree_holder'
 WHERE p.ad_free_until IS NOT NULL AND p.ad_free_until > now() AND b.is_active = true
ON CONFLICT (user_id, badge_id) DO NOTHING;
