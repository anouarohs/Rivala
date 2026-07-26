-- ════════════════════════════════════════════════════════════════════════
-- 0163 — S118: search_v1 returns ONE locale for team names, TWO for league.
--
-- THE GAP
-- -------
-- `0078_search_fts.sql:73-77` shipped `search_v1` selecting
--     home_team_name, away_team_name,          -- base column (whatever the
--                                              -- ETL wrote first, usually EN)
--     league_name_en, league_name_fr           -- no _ar
--
-- Arabic users therefore see the base column (typically the English name)
-- for team names AND get an empty league label. The three `*_ar` columns
-- have been populated on `matches` since 0031_localization_support.sql:31-36
-- — the RPC just never asked for them.
--
-- THE FIX
-- -------
-- CREATE OR REPLACE (the signature stays `(text, int) → jsonb`, so no DROP
-- is needed — cf. the 0149/0161 DROP dance which only applied to RETURNS
-- TABLE changes). Widened match SELECT: 3 locale columns per team name +
-- the missing `league_name_ar`. `SearchMatchResult.fromJson` already reads
-- the base column; the client-side S118 helpers (`getLocalizedName` /
-- `getLocalizedLeagueName`) can now find the localized field they expect.
--
-- Also refresh the `search_text` generated column to index the _ar copy —
-- otherwise typing an Arabic query never matches even after this migration
-- lands. Postgres does not allow ALTER on generated columns, so we DROP +
-- ADD via a swap column dance. Safe: it's a search index only, no data
-- loss; the GIN index rebuild is fast on the matches table size.
--
-- LAW-06: append-only. `0078` untouched; this migration supersedes.
-- ════════════════════════════════════════════════════════════════════════

-- 1) Refresh the generated search_text to include Arabic + French team names
--    and Arabic league name, so Arabic queries hit rows again.
DROP INDEX IF EXISTS idx_matches_search;

ALTER TABLE matches DROP COLUMN IF EXISTS search_text;

ALTER TABLE matches
  ADD COLUMN search_text tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('simple', coalesce(home_team_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(home_team_name_en, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(home_team_name_fr, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(home_team_name_ar, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(away_team_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(away_team_name_en, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(away_team_name_fr, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(away_team_name_ar, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(league_name_en, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(league_name_fr, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(league_name_ar, '')), 'B')
  ) STORED;

CREATE INDEX idx_matches_search ON matches USING GIN(search_text);

-- 2) Widen the match SELECT so `SearchMatchResult` sees all three locales
--    per side. The Dart side already resolves via `getLocalizedName`.
CREATE OR REPLACE FUNCTION search_v1(
  p_query text,
  p_limit int DEFAULT 10
) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
AS $$
DECLARE
  v_tsquery tsquery;
  v_tipsters jsonb;
  v_matches jsonb;
  v_users jsonb;
BEGIN
  IF p_query IS NULL OR length(trim(p_query)) < 2 THEN
    RETURN jsonb_build_object(
      'tipsters', '[]'::jsonb,
      'matches', '[]'::jsonb,
      'users', '[]'::jsonb
    );
  END IF;

  v_tsquery := plainto_tsquery('simple', p_query) ||
               to_tsquery('simple', regexp_replace(trim(p_query), '\s+', ':*&', 'g') || ':*');

  SELECT COALESCE(jsonb_agg(row_to_json(t)), '[]'::jsonb) INTO v_tipsters
  FROM (
    SELECT p.id AS user_id,
           p.username,
           p.display_name,
           p.avatar_url,
           p.country_code,
           tp.win_rate_lifetime,
           tp.followers_count,
           tp.is_verified
    FROM profiles p
    INNER JOIN tipster_profiles tp ON tp.user_id = p.id
    WHERE p.search_text @@ v_tsquery
      AND tp.is_active = true
    ORDER BY ts_rank(p.search_text, v_tsquery) DESC, tp.followers_count DESC
    LIMIT p_limit
  ) t;

  -- v18.3.56 S118 — 3 locales per team + league so Arabic + English users
  -- read the right language. Base columns kept for backward compat with
  -- `SearchMatchResult.fromJson` when a locale is null.
  SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb) INTO v_matches
  FROM (
    SELECT id,
           home_team_name, home_team_name_en, home_team_name_fr, home_team_name_ar,
           away_team_name, away_team_name_en, away_team_name_fr, away_team_name_ar,
           home_team_logo, away_team_logo,
           home_score, away_score,
           status, kickoff_at,
           league_name_en, league_name_fr, league_name_ar
    FROM matches
    WHERE search_text @@ v_tsquery
      AND (status = 'live' OR kickoff_at > now() - interval '6 hours')
    ORDER BY ts_rank(search_text, v_tsquery) DESC, kickoff_at ASC
    LIMIT p_limit
  ) m;

  SELECT COALESCE(jsonb_agg(row_to_json(u)), '[]'::jsonb) INTO v_users
  FROM (
    SELECT id AS user_id,
           username,
           display_name,
           avatar_url,
           country_code,
           xp,
           division
    FROM profiles
    WHERE search_text @@ v_tsquery
    ORDER BY ts_rank(search_text, v_tsquery) DESC, xp DESC NULLS LAST
    LIMIT p_limit
  ) u;

  RETURN jsonb_build_object(
    'tipsters', v_tipsters,
    'matches', v_matches,
    'users', v_users
  );
END;
$$;

COMMENT ON FUNCTION search_v1(text, int) IS
  'v18.3.56 S118 — 0078 body + 3 locales per team name + league_name_ar '
  '(previously the RPC dropped _ar entirely, and Arabic queries never '
  'matched because the search_text index skipped _ar columns).';
