-- ════════════════════════════════════════════════════════════════════════
-- 0149 — B11 quest×2 UI enabler: expose `reward_doubled` in
--        get_missions_with_progress_v2 (v18.3.30)
-- ════════════════════════════════════════════════════════════════════════
-- The quest×2 backend shipped in 0147 (double_mission_reward_with_ad +
-- user_mission_progress.reward_doubled). The missions screen needs that flag
-- to gate the "▶ ad → ×2" CTA (show only when coins_claimed AND NOT
-- reward_doubled) — but the v2 progress RPC (0029) doesn't return it.
--
-- Postgres cannot change a function's RETURNS TABLE via CREATE OR REPLACE,
-- so this migration DROPs and recreates v2 with one appended column. Body is
-- the 0029 body verbatim + reward_doubled; grant re-applied identically
-- (authenticated). LAW-06 append-only: 0029 is not edited.
-- NOTE: appended LAST so any positional consumers stay compatible; the Dart
-- client reads by column name anyway.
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
  reward_doubled boolean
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
    COALESCE(ump.reward_doubled, false) as reward_doubled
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
  'v18.3.30 B11 — 0029 body + reward_doubled (appended last) so the missions '
  'UI can gate the "ad → x2" CTA. Recreated via DROP (return-type change).';
