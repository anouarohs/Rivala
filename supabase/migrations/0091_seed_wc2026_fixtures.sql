-- v15.API.02 - Seed WC2026 group stage fixtures + teams.
--
-- Parses the static JSON in supabase/seed/wc2026_fixtures.json and
-- populates the matches + teams tables with 48 group stage matches
-- and 32 qualified teams.
--
-- This is PLACEHOLDER data based on realistic WC2026 projections.
-- Once the official FIFA draw is published, re-run with updated JSON
-- or let the sync-fixtures EF (API-Football) overwrite with real data.
--
-- Idempotent: ON CONFLICT DO NOTHING on all inserts.

-- ── 1. Ensure league row for WC2026 exists ──────────────────────────────

INSERT INTO leagues (id, name, country, logo_url, type, is_active)
VALUES (
  'wc2026-00000000-0000-0000-0000-000000000001'::uuid,
  'FIFA World Cup 2026',
  'World',
  NULL,
  'cup',
  true
)
ON CONFLICT (id) DO NOTHING;

-- ── 2. Seed 32 teams ────────────────────────────────────────────────────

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
    {"code":"GB-ENG","name":"England","group":"E"},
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
BEGIN
  FOR t IN SELECT * FROM jsonb_array_elements(teams)
  LOOP
    INSERT INTO teams (external_id, name, country_code, league_id, is_national_team)
    VALUES (
      'wc2026-' || (t->>'code'),
      t->>'name',
      LOWER(REPLACE(t->>'code', 'GB-ENG', 'gb')),
      'wc2026-00000000-0000-0000-0000-000000000001'::uuid,
      true
    )
    ON CONFLICT DO NOTHING;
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
    {"home":"MX","away":"AU","date":"2026-06-16T21:00:00Z","stadium":"Estadio Azteca, Mexico City","group":"C","md":1},
    {"home":"ES","away":"IR","date":"2026-06-17T18:00:00Z","stadium":"Mercedes-Benz Stadium, Atlanta","group":"D","md":1},
    {"home":"US","away":"SN","date":"2026-06-17T21:00:00Z","stadium":"Lincoln Financial Field, Philadelphia","group":"D","md":1},
    {"home":"GB-ENG","away":"CA","date":"2026-06-18T18:00:00Z","stadium":"BMO Field, Toronto","group":"E","md":1},
    {"home":"NL","away":"EG","date":"2026-06-18T21:00:00Z","stadium":"Lumen Field, Seattle","group":"E","md":1},
    {"home":"PT","away":"SA","date":"2026-06-19T18:00:00Z","stadium":"Levis Stadium, San Francisco","group":"F","md":1},
    {"home":"CO","away":"TN","date":"2026-06-19T21:00:00Z","stadium":"NRG Stadium, Houston","group":"F","md":1},
    {"home":"IT","away":"CR","date":"2026-06-20T18:00:00Z","stadium":"Gillette Stadium, Boston","group":"G","md":1},
    {"home":"UY","away":"CM","date":"2026-06-20T21:00:00Z","stadium":"BC Place, Vancouver","group":"G","md":1},
    {"home":"BE","away":"CI","date":"2026-06-21T18:00:00Z","stadium":"Arrowhead Stadium, Kansas City","group":"H","md":1},
    {"home":"HR","away":"QA","date":"2026-06-21T21:00:00Z","stadium":"Guadalajara Stadium","group":"H","md":1},
    {"home":"BR","away":"JP","date":"2026-06-22T18:00:00Z","stadium":"MetLife Stadium, New Jersey","group":"A","md":2},
    {"home":"MA","away":"NG","date":"2026-06-22T21:00:00Z","stadium":"SoFi Stadium, Los Angeles","group":"A","md":2},
    {"home":"AR","away":"GH","date":"2026-06-23T18:00:00Z","stadium":"Hard Rock Stadium, Miami","group":"B","md":2},
    {"home":"FR","away":"KR","date":"2026-06-23T21:00:00Z","stadium":"AT&T Stadium, Dallas","group":"B","md":2},
    {"home":"MX","away":"DZ","date":"2026-06-24T18:00:00Z","stadium":"Estadio Azteca, Mexico City","group":"C","md":2},
    {"home":"DE","away":"AU","date":"2026-06-24T21:00:00Z","stadium":"Mercedes-Benz Stadium, Atlanta","group":"C","md":2},
    {"home":"US","away":"IR","date":"2026-06-25T18:00:00Z","stadium":"Lincoln Financial Field, Philadelphia","group":"D","md":2},
    {"home":"ES","away":"SN","date":"2026-06-25T21:00:00Z","stadium":"NRG Stadium, Houston","group":"D","md":2},
    {"home":"NL","away":"CA","date":"2026-06-26T18:00:00Z","stadium":"BMO Field, Toronto","group":"E","md":2},
    {"home":"GB-ENG","away":"EG","date":"2026-06-26T21:00:00Z","stadium":"Lumen Field, Seattle","group":"E","md":2},
    {"home":"CO","away":"SA","date":"2026-06-27T18:00:00Z","stadium":"Levis Stadium, San Francisco","group":"F","md":2},
    {"home":"PT","away":"TN","date":"2026-06-27T21:00:00Z","stadium":"NRG Stadium, Houston","group":"F","md":2},
    {"home":"UY","away":"CR","date":"2026-06-28T18:00:00Z","stadium":"Gillette Stadium, Boston","group":"G","md":2},
    {"home":"IT","away":"CM","date":"2026-06-28T21:00:00Z","stadium":"BC Place, Vancouver","group":"G","md":2},
    {"home":"HR","away":"CI","date":"2026-06-29T18:00:00Z","stadium":"Arrowhead Stadium, Kansas City","group":"H","md":2},
    {"home":"BE","away":"QA","date":"2026-06-29T21:00:00Z","stadium":"Guadalajara Stadium","group":"H","md":2},
    {"home":"NG","away":"BR","date":"2026-06-30T18:00:00Z","stadium":"MetLife Stadium, New Jersey","group":"A","md":3},
    {"home":"JP","away":"MA","date":"2026-06-30T18:00:00Z","stadium":"SoFi Stadium, Los Angeles","group":"A","md":3},
    {"home":"KR","away":"AR","date":"2026-07-01T18:00:00Z","stadium":"Hard Rock Stadium, Miami","group":"B","md":3},
    {"home":"GH","away":"FR","date":"2026-07-01T18:00:00Z","stadium":"AT&T Stadium, Dallas","group":"B","md":3},
    {"home":"AU","away":"MX","date":"2026-07-02T18:00:00Z","stadium":"Estadio Azteca, Mexico City","group":"C","md":3},
    {"home":"DZ","away":"DE","date":"2026-07-02T18:00:00Z","stadium":"Mercedes-Benz Stadium, Atlanta","group":"C","md":3},
    {"home":"SN","away":"US","date":"2026-07-03T18:00:00Z","stadium":"Lincoln Financial Field, Philadelphia","group":"D","md":3},
    {"home":"IR","away":"ES","date":"2026-07-03T18:00:00Z","stadium":"NRG Stadium, Houston","group":"D","md":3},
    {"home":"CA","away":"GB-ENG","date":"2026-07-04T18:00:00Z","stadium":"BMO Field, Toronto","group":"E","md":3},
    {"home":"EG","away":"NL","date":"2026-07-04T18:00:00Z","stadium":"Lumen Field, Seattle","group":"E","md":3},
    {"home":"SA","away":"PT","date":"2026-07-05T18:00:00Z","stadium":"Levis Stadium, San Francisco","group":"F","md":3},
    {"home":"TN","away":"CO","date":"2026-07-05T18:00:00Z","stadium":"NRG Stadium, Houston","group":"F","md":3},
    {"home":"CR","away":"IT","date":"2026-07-06T18:00:00Z","stadium":"Gillette Stadium, Boston","group":"G","md":3},
    {"home":"CM","away":"UY","date":"2026-07-06T18:00:00Z","stadium":"BC Place, Vancouver","group":"G","md":3},
    {"home":"CI","away":"BE","date":"2026-07-07T18:00:00Z","stadium":"Arrowhead Stadium, Kansas City","group":"H","md":3},
    {"home":"QA","away":"HR","date":"2026-07-07T18:00:00Z","stadium":"Guadalajara Stadium","group":"H","md":3}
  ]'::jsonb;
  m jsonb;
  v_home_id uuid;
  v_away_id uuid;
BEGIN
  FOR m IN SELECT * FROM jsonb_array_elements(matches)
  LOOP
    SELECT id INTO v_home_id FROM teams WHERE external_id = 'wc2026-' || (m->>'home') LIMIT 1;
    SELECT id INTO v_away_id FROM teams WHERE external_id = 'wc2026-' || (m->>'away') LIMIT 1;

    IF v_home_id IS NOT NULL AND v_away_id IS NOT NULL THEN
      INSERT INTO matches (
        home_team_id, away_team_id, league_id, kickoff_at, status,
        stadium, metadata
      ) VALUES (
        v_home_id, v_away_id,
        'wc2026-00000000-0000-0000-0000-000000000001'::uuid,
        (m->>'date')::timestamptz,
        'scheduled',
        m->>'stadium',
        jsonb_build_object('group', m->>'group', 'matchday', (m->>'md')::int, 'tournament', 'WC2026')
      )
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;
END $$;

-- ── Verification ─────────────────────────────────────────────────────────
-- SELECT count(*) FROM matches WHERE metadata->>'tournament' = 'WC2026';
-- Expected: 48
-- SELECT count(*) FROM teams WHERE external_id LIKE 'wc2026-%';
-- Expected: 32
