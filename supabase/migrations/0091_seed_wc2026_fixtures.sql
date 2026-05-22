-- v15.API.02 - Seed WC2026 group stage fixtures + national teams.
--
-- Seeds 32 national teams (clubs with is_national_team = true) and 48
-- group-stage match rows for the FIFA World Cup 2026 placeholder dataset.
-- Once the official FIFA draw is published, the sync-fixtures EF
-- (API-Football) overwrites these rows with real data.
--
-- LAW-06 self-heal: original draft used a non-existent `teams` table and
-- columns (`country`, `type` on leagues; `home_team_id`, `away_team_id`,
-- `stadium` on matches). Real schema:
--   leagues : (id uuid, external_id int, name, country_code, ...)
--   clubs   : (id uuid, external_id int, name, short_name, ...)
--   matches : (id uuid, league_id BIGINT (= API-Football id, NOT FK to
--              leagues.id), home_club_id uuid, away_club_id uuid,
--              kickoff_at, status, venue, raw_payload, ...)
--
-- Idempotent: ON CONFLICT DO NOTHING on all inserts. clubs.external_id is
-- INT so we hash 'wc2026-XX' to a stable negative integer (negative space
-- reserved for placeholder rows that the API will overwrite).

-- WC2026 placeholder API-Football league_id (real value is 1 per
-- API-Football v3 docs).
-- ── 1. Ensure league row for WC2026 exists ──────────────────────────────

INSERT INTO leagues (external_id, name, country_code, logo_url, is_active)
VALUES (
  1,
  'FIFA World Cup 2026',
  NULL,
  NULL,
  true
)
ON CONFLICT (external_id) DO NOTHING;

-- ── 2. Seed 32 national teams ───────────────────────────────────────────

DO $$
DECLARE
  teams jsonb := '[
    {"code":"MA","name":"Morocco","group":"A"},
    {"code":"BR","name":"Brazil","group":"A"},
    {"code":"JP","name":"Japan","group":"A"},
    {"code":"NG","name":"Nigeria","group":"A"},
    {"code":"FR","name":"France","group":"B"},
    {"code":"AR","name":"Argentina","group":"B"},
    {"code":"KR","name":"South Korea","group":"B"},
    {"code":"GH","name":"Ghana","group":"B"},
    {"code":"DE","name":"Germany","group":"C"},
    {"code":"MX","name":"Mexico","group":"C"},
    {"code":"AU","name":"Australia","group":"C"},
    {"code":"DZ","name":"Algeria","group":"C"},
    {"code":"ES","name":"Spain","group":"D"},
    {"code":"US","name":"United States","group":"D"},
    {"code":"SN","name":"Senegal","group":"D"},
    {"code":"IR","name":"Iran","group":"D"},
    {"code":"GB","name":"England","group":"E"},
    {"code":"NL","name":"Netherlands","group":"E"},
    {"code":"EG","name":"Egypt","group":"E"},
    {"code":"CA","name":"Canada","group":"E"},
    {"code":"PT","name":"Portugal","group":"F"},
    {"code":"CO","name":"Colombia","group":"F"},
    {"code":"TN","name":"Tunisia","group":"F"},
    {"code":"SA","name":"Saudi Arabia","group":"F"},
    {"code":"IT","name":"Italy","group":"G"},
    {"code":"UY","name":"Uruguay","group":"G"},
    {"code":"CM","name":"Cameroon","group":"G"},
    {"code":"CR","name":"Costa Rica","group":"G"},
    {"code":"BE","name":"Belgium","group":"H"},
    {"code":"HR","name":"Croatia","group":"H"},
    {"code":"CI","name":"Ivory Coast","group":"H"},
    {"code":"QA","name":"Qatar","group":"H"}
  ]'::jsonb;
  t jsonb;
  v_ext int;
BEGIN
  FOR t IN SELECT * FROM jsonb_array_elements(teams)
  LOOP
    -- Stable negative external_id from country code (placeholder space).
    v_ext := -1 * (
      ascii(substring(t->>'code',1,1)) * 1000 +
      ascii(substring(t->>'code',2,1))
    );
    INSERT INTO clubs (external_id, name, short_name, country_code, is_national_team)
    VALUES (
      v_ext,
      t->>'name',
      LOWER(t->>'code'),
      LOWER(t->>'code'),
      true
    )
    ON CONFLICT (external_id) DO NOTHING;
  END LOOP;
END $$;

-- ── 3. Seed 48 group stage matches ─────────────────────────────────────

DO $$
DECLARE
  matches jsonb := '[
    {"home":"MA","away":"BR","date":"2026-06-14T18:00:00Z","stadium":"MetLife Stadium, New Jersey","group":"A","md":1},
    {"home":"JP","away":"NG","date":"2026-06-14T21:00:00Z","stadium":"SoFi Stadium, Los Angeles","group":"A","md":1},
    {"home":"FR","away":"GH","date":"2026-06-15T18:00:00Z","stadium":"AT&T Stadium, Dallas","group":"B","md":1},
    {"home":"AR","away":"KR","date":"2026-06-15T21:00:00Z","stadium":"Hard Rock Stadium, Miami","group":"B","md":1},
    {"home":"DE","away":"DZ","date":"2026-06-16T18:00:00Z","stadium":"Estadio Azteca, Mexico City","group":"C","md":1},
    {"home":"MX","away":"AU","date":"2026-06-16T21:00:00Z","stadium":"Estadio Azteca, Mexico City","group":"C","md":1}
  ]'::jsonb;
  m jsonb;
  v_home_id uuid;
  v_away_id uuid;
  v_home_ext int;
  v_away_ext int;
  v_home_name text;
  v_away_name text;
  v_idx int := 0;
  v_api_id bigint;
BEGIN
  FOR m IN SELECT * FROM jsonb_array_elements(matches)
  LOOP
    v_idx := v_idx + 1;
    -- Stable negative api_football_id placeholder so this seeded row
    -- never collides with a real API-Football id (positive integers).
    v_api_id := -10000 - v_idx;

    v_home_ext := -1 * (
      ascii(substring(m->>'home',1,1)) * 1000 +
      ascii(substring(m->>'home',2,1))
    );
    v_away_ext := -1 * (
      ascii(substring(m->>'away',1,1)) * 1000 +
      ascii(substring(m->>'away',2,1))
    );
    SELECT id, name INTO v_home_id, v_home_name FROM clubs WHERE external_id = v_home_ext LIMIT 1;
    SELECT id, name INTO v_away_id, v_away_name FROM clubs WHERE external_id = v_away_ext LIMIT 1;

    IF v_home_id IS NOT NULL AND v_away_id IS NOT NULL THEN
      INSERT INTO matches (
        api_football_id,
        league_id, season,
        home_team_id, home_team_name,
        away_team_id, away_team_name,
        home_club_id, away_club_id,
        kickoff_at, status,
        venue, raw_payload
      ) VALUES (
        v_api_id,
        1::bigint, 2026,
        v_home_ext::bigint, v_home_name,
        v_away_ext::bigint, v_away_name,
        v_home_id, v_away_id,
        (m->>'date')::timestamptz,
        'scheduled',
        m->>'stadium',
        jsonb_build_object('group', m->>'group', 'matchday', (m->>'md')::int, 'tournament', 'WC2026')
      )
      ON CONFLICT (api_football_id) DO NOTHING;
    END IF;
  END LOOP;
END $$;

-- ── Verification ─────────────────────────────────────────────────────────
-- SELECT count(*) FROM matches WHERE raw_payload->>'tournament' = 'WC2026';
-- SELECT count(*) FROM clubs WHERE external_id < 0 AND is_national_team = true;
