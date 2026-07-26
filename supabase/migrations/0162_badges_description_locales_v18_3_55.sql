-- ════════════════════════════════════════════════════════════════════════
-- 0162 — S118: badges.description_en / description_ar were never added.
--
-- THE GAP
-- -------
-- `0011_leaderboards_badges.sql:31` created `badges` with `description_fr`
-- only. `0064_tipster_of_the_week.sql:394-396` explicitly acknowledged the
-- omission ("a future 011x-series migration may add description_en /
-- description_ar" — never authored). The Dart reader consequently defaulted
-- to French for every English and Arabic user in the detail sheet
-- (badges_screen.dart:307 pre-S118).
--
-- The client-side fix is already shipped (S118 commit: RivalaBadge now
-- carries all six locale fields and resolves via `descriptionFor`). This
-- migration completes the loop server-side so the resolver has real data
-- to pick from — not the FR string aliased under `description_en`.
--
-- BACKFILL POLICY
-- ---------------
-- We seed `description_en` and `description_ar` from `description_fr` as a
-- one-shot default so no locale renders blank. This is intentional: it
-- keeps the UI populated the moment the migration lands, and it flags every
-- badge that still needs a real translation (they will read visibly French).
-- The catalog re-seed with true EN/AR copy is a separate content task —
-- schema is the load-bearing bit.
--
-- LAW-06: append-only. `0011` and `0110` (the last ALTER) are untouched;
-- this migration adds the two columns idempotently.
-- ════════════════════════════════════════════════════════════════════════

ALTER TABLE badges
  ADD COLUMN IF NOT EXISTS description_en text,
  ADD COLUMN IF NOT EXISTS description_ar text;

-- Backfill so no active badge reads blank in EN or AR. `COALESCE` protects
-- the two badges that already had a description_en stashed in
-- unlock_condition (0064 workaround) if a later hand-migration copied them
-- across — those wins over description_fr.
UPDATE badges
   SET description_en = COALESCE(description_en, description_fr)
 WHERE description_en IS NULL
   AND description_fr IS NOT NULL;

UPDATE badges
   SET description_ar = COALESCE(description_ar, description_fr)
 WHERE description_ar IS NULL
   AND description_fr IS NOT NULL;

COMMENT ON COLUMN badges.description_en IS
  'v18.3.55 S118 — English badge description. Backfilled from description_fr '
  'in 0162; catalog re-seed with real EN copy is a follow-up content task.';
COMMENT ON COLUMN badges.description_ar IS
  'v18.3.55 S118 — Arabic badge description. Same backfill policy as _en.';
