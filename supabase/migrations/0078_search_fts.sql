-- S75.5: Postgres FTS search infrastructure
-- Provides search across tipsters, matches, users via tsvector indices.

-- Add search_text computed column on profiles (for tipster + user search)
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS search_text tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('simple', coalesce(username, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(display_name, '')), 'B')
  ) STORED;

CREATE INDEX IF NOT EXISTS idx_profiles_search ON profiles USING GIN(search_text);

-- Add search_text on matches (home/away team names + league)
ALTER TABLE matches
  ADD COLUMN IF NOT EXISTS search_text tsvector
  GENERATED ALWAYS AS (
    setweight(to_tsvector('simple', coalesce(home_team_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(away_team_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(league_name_en, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(league_name_fr, '')), 'B')
  ) STORED;

CREATE INDEX IF NOT EXISTS idx_matches_search ON matches USING GIN(search_text);

-- Unified search RPC: returns top tipsters + matches + users matching query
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

  -- Build a forgiving prefix-match tsquery from the user input
  v_tsquery := plainto_tsquery('simple', p_query) ||
               to_tsquery('simple', regexp_replace(trim(p_query), '\s+', ':*&', 'g') || ':*');

  -- Top matching tipsters (must be active tipsters)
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

  -- Top matching matches (upcoming + live, not finished long ago)
  SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb) INTO v_matches
  FROM (
    SELECT id, home_team_name, away_team_name,
           home_team_logo, away_team_logo,
           home_score, away_score,
           status, kickoff_at,
           league_name_en, league_name_fr
    FROM matches
    WHERE search_text @@ v_tsquery
      AND (status = 'live' OR kickoff_at > now() - interval '6 hours')
    ORDER BY ts_rank(search_text, v_tsquery) DESC, kickoff_at ASC
    LIMIT p_limit
  ) m;

  -- Top matching users (everyone, not just tipsters)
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
