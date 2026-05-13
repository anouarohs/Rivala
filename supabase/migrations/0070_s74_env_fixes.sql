-- Migration 0070: S74 environment stabilization fixes
-- Date: 2026-05-10
-- Scope: Fix enum values, missions CHECK, and amplified_picks generated column.
--        All ON CONFLICT / UNIQUE fixes have been pushed back into the original
--        migration files (0004, 0013, 0019) since those were always broken and
--        had never successfully applied on a clean reset.

BEGIN;

-- ── 1. room_type enum: add missing values used by 0019 seed ───────────────
-- Original enum only had: 'permanent','match','event','dm'
-- 0019 inserts 'general','regional','transverse' rows which need these values
DO $$ BEGIN
  BEGIN ALTER TYPE room_type ADD VALUE IF NOT EXISTS 'general';    EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER TYPE room_type ADD VALUE IF NOT EXISTS 'regional';   EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER TYPE room_type ADD VALUE IF NOT EXISTS 'transverse'; EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER TYPE room_type ADD VALUE IF NOT EXISTS 'country';    EXCEPTION WHEN duplicate_object THEN NULL; END;
  BEGIN ALTER TYPE room_type ADD VALUE IF NOT EXISTS 'league';     EXCEPTION WHEN duplicate_object THEN NULL; END;
END $$;

COMMIT;

-- Enum changes must be committed before use
BEGIN;


-- ── 2. amplified_picks: backfill is_active based on expires_at ───────────
-- The generated column was replaced with a plain boolean in 0062.
-- Backfill so existing rows reflect the correct state.
UPDATE amplified_picks
   SET is_active = (expires_at > now())
 WHERE true;

COMMIT;
