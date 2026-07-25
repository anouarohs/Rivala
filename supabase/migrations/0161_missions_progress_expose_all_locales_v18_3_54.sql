-- ════════════════════════════════════════════════════════════════════════
-- 0161 — S118: get_missions_with_progress_v2 must return EVERY locale.
--
-- THE BUG
-- -------
-- The v2 RPC (0029, extended by 0149) selected only:
--     m.name_fr, m.name_ar, m.description_fr
-- but the client resolves DB copy through
-- `LocalizationExt.getLocalizedName` (app/lib/core/utils/localization_ext.dart:25):
--
--     model['<base>_<languageCode>']  ??  model['<base>_en']  ??  model['<base>']  ??  ''
--
-- so every locale the RPC does NOT return collapses to an EMPTY STRING —
-- silently, with no error anywhere:
--
--     locale │ mission name          │ mission description
--     ───────┼───────────────────────┼─────────────────────
--     en     │ '' (BLANK)            │ '' (BLANK)
--     ar     │ ok (name_ar)          │ '' (BLANK)
--     fr     │ ok (name_fr)          │ ok (description_fr)
--
-- English is the app's PRIMARY language, so the most-used locale rendered a
-- Games hub of untitled, undescribed mission cards. The columns existed all
-- along (`name_en` since 0011:120, `description_en`/`description_ar` since
-- 0031:52-54) — they were simply never projected.
--
-- THE FIX
-- -------
-- DROP + recreate (RETURNS TABLE cannot change via CREATE OR REPLACE, same
-- constraint 0149 hit) with name_en, description_en and description_ar
-- APPENDED LAST, so any positional consumer stays compatible — the Dart
-- client reads by column name.
--
-- LAW-06: append-only. 0029 / 0149 are untouched; this migration supersedes
-- them for this function. Body is 0149's body verbatim + 3 projected columns.
-- ════════════════════════════════════════════════════════════════════════

DROP FUNCTION IF EXISTS get_missions_with_progress_v2(uuid, text);

CREATE FUNCTION get_missions_with_progress_v2(
  p_user_id uuid,
  p_period_key text
)
RETURNS TABLE (
  id uuid,
  code text,
  type text,
  name_fr text,
  name_ar text,
  description_fr text,
  condition jsonb,
  reward_coins int,
  reward_xp int,
  progress int,
  target int,
  is_completed boolean,
  coins_claimed boolean,
  period_key text,
  reward_doubled boolean,
  -- v18.3.54 — appended last (positional compatibility).
  name_en text,
  description_en text,
  description_ar text
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN QUERY
  SELECT
    m.id, m.code, m.type, m.name_fr, m.name_ar, m.description_fr,
    m.condition, m.reward_coins, m.reward_xp,
    COALESCE(ump.progress, 0) as progress,
    COALESCE(ump.target, (m.condition->>'count')::int) as target,
    COALESCE(ump.is_completed, false) as is_completed,
    COALESCE(ump.coins_claimed, false) as coins_claimed,
    p_period_key as period_key,
    COALESCE(ump.reward_doubled, false) as reward_doubled,
    m.name_en, m.description_en, m.description_ar
  FROM missions m
  LEFT JOIN user_mission_progress ump ON
    ump.mission_id = m.id AND
    ump.user_id = p_user_id AND
    ump.period_key = p_period_key
  WHERE m.is_active = true
  ORDER BY
    COALESCE(ump.is_completed, false) ASC, -- Completed last
    m.sort_order ASC;
END;
$$;

GRANT EXECUTE ON FUNCTION get_missions_with_progress_v2(uuid, text) TO authenticated;

COMMENT ON FUNCTION get_missions_with_progress_v2(uuid, text) IS
  'v18.3.54 S118 — 0149 body + name_en/description_en/description_ar '
  '(appended last). Without them getLocalizedName fell through to '''' and '
  'EN (the primary locale) rendered blank mission titles + descriptions.';

-- ── Backfill: never leave a locale NULL for an ACTIVE mission ────────────
-- Rows seeded before this migration are uneven: 0017/0026/0030 set name_en
-- but no description_en/_ar; 0041 set neither. A NULL now means a blank card
-- again, so fall back to the locale that IS populated. French is the
-- historical source of truth for `description_*`, English for `name_*`.
UPDATE missions
   SET name_en = COALESCE(name_en, name_fr)
 WHERE name_en IS NULL;

UPDATE missions
   SET description_en = COALESCE(description_en, description_fr),
       description_ar = COALESCE(description_ar, description_fr)
 WHERE description_fr IS NOT NULL
   AND (description_en IS NULL OR description_ar IS NULL);
