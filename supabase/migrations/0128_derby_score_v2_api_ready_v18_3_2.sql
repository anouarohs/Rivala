-- ════════════════════════════════════════════════════════════════════════
-- 0128 — Derby score v2: tunable weights + kickoff proximity + API contract (v18.3.2)
-- ════════════════════════════════════════════════════════════════════════
-- Per the founder directive: "il faut un bon algo combiné à l'API qu'on
-- va ajouter pour sélectionner les meilleurs matchs / les plus attendus."
--
-- The v1 derby_score (0127) was a fixed linear formula. v2 makes it:
--   1. TUNABLE — every weight lives in feature_flags so the economics
--      team retunes the "what makes a match anticipated" formula WITHOUT
--      a migration. Critical for live ops post-launch.
--   2. TIME-AWARE — adds a kickoff-proximity bonus so today's marquee
--      beats an equally-rated match 30h out (recency = anticipation).
--   3. API-READY — documents exactly which future API fields feed which
--      score component. When the fixtures/odds API lands, it populates
--      matches.importance_score + odds_* + raw_payload; the formula reads
--      them with zero code change.
--
-- ── API INTEGRATION CONTRACT (the "combiné à l'API" part) ─────────────
-- The future fixtures API (API-Football / Sportmonks / Opta) feeds these
-- columns; derby_score_v2 consumes them. Mapping:
--
--   API field                          → matches column        → score component
--   ─────────────────────────────────────────────────────────────────────────
--   fixture.importance / hype index    → importance_score      → up to W_importance
--   odds (1X2 decimal)                 → odds_home/draw/away    → up to W_balance
--   league.tier / popularity rank      → leagues.priority       → up to W_league
--   derby flag (same city/historic)    → is_derby               → +W_derby
--   featured/marquee editorial         → is_marquee/is_featured → +W_marquee/+W_featured
--   team market value / star players   → raw_payload.star_power → up to W_starpower (NEW)
--   live pre-match buzz / social       → match_follows count    → up to W_social
--   kickoff time                       → kickoff_at             → up to W_proximity
--
-- Until the API lands, curated seed data + match_follows drive it. The
-- weights below are the v2 defaults; tune via feature_flags in prod.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Tunable weight feature flags ──────────────────────────────────
INSERT INTO feature_flags(key, value) VALUES
  ('derby_w_league',     '40'),   -- league priority max contribution
  ('derby_w_derby',      '25'),   -- is_derby flat bonus
  ('derby_w_marquee',    '20'),   -- is_marquee flat bonus
  ('derby_w_featured',   '10'),   -- is_featured flat bonus
  ('derby_w_importance', '30'),   -- importance_score (API hype) max
  ('derby_w_balance',    '15'),   -- odds balance max
  ('derby_w_social',     '20'),   -- follow count max (log-scaled)
  ('derby_w_starpower',  '15'),   -- raw_payload.star_power max (API NEW)
  ('derby_w_proximity',  '12')    -- kickoff proximity max
ON CONFLICT (key) DO NOTHING;

-- ── 2. derby_score_v2 — tunable, time-aware, API-ready ───────────────
CREATE OR REPLACE FUNCTION derby_score_v2(
  p_league_priority int,
  p_is_derby boolean,
  p_is_marquee boolean,
  p_is_featured boolean,
  p_importance_score int,
  p_odds_home numeric,
  p_odds_draw numeric,
  p_odds_away numeric,
  p_follow_count int,
  p_star_power int,            -- 0..100 from raw_payload.star_power (API), 0 if absent
  p_hours_to_kickoff numeric   -- for the proximity bonus
) RETURNS numeric
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  w_league     numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_league'), 40);
  w_derby      numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_derby'), 25);
  w_marquee    numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_marquee'), 20);
  w_featured   numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_featured'), 10);
  w_importance numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_importance'), 30);
  w_balance    numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_balance'), 15);
  w_social     numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_social'), 20);
  w_starpower  numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_starpower'), 15);
  w_proximity  numeric := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_w_proximity'), 12);
  v_score      numeric := 0;
  v_min_odd    numeric;
  v_max_odd    numeric;
  v_spread     numeric;
  v_prox       numeric;
BEGIN
  -- League priority (0..100) normalized to its weight.
  v_score := v_score + LEAST(w_league, GREATEST(0, COALESCE(p_league_priority, 50)) / 100.0 * w_league);

  -- Editorial / curated flags.
  IF COALESCE(p_is_derby, false)    THEN v_score := v_score + w_derby;    END IF;
  IF COALESCE(p_is_marquee, false)  THEN v_score := v_score + w_marquee;  END IF;
  IF COALESCE(p_is_featured, false) THEN v_score := v_score + w_featured; END IF;

  -- Importance score (API hype index 0..100).
  v_score := v_score + LEAST(w_importance, GREATEST(0, COALESCE(p_importance_score, 50)) / 100.0 * w_importance);

  -- Odds balance: tighter 1X2 spread = more competitive = more anticipated.
  IF p_odds_home IS NOT NULL AND p_odds_draw IS NOT NULL AND p_odds_away IS NOT NULL
     AND p_odds_home > 0 AND p_odds_draw > 0 AND p_odds_away > 0 THEN
    v_min_odd := LEAST(p_odds_home, p_odds_draw, p_odds_away);
    v_max_odd := GREATEST(p_odds_home, p_odds_draw, p_odds_away);
    v_spread  := (v_max_odd - v_min_odd) / NULLIF(v_max_odd, 0);
    v_score   := v_score + (GREATEST(0, 1 - v_spread) * w_balance);
  END IF;

  -- Social anticipation: log-scaled follow count.
  v_score := v_score + LEAST(w_social, ln(1 + GREATEST(0, COALESCE(p_follow_count, 0))) / ln(3001) * w_social);

  -- Star power (API team market value / marquee players, 0..100).
  v_score := v_score + LEAST(w_starpower, GREATEST(0, COALESCE(p_star_power, 0)) / 100.0 * w_starpower);

  -- Kickoff proximity: matches within 6h get full bonus, decaying to 0
  -- at the 36h window edge. Recency = anticipation peak.
  IF p_hours_to_kickoff IS NOT NULL AND p_hours_to_kickoff >= 0 THEN
    v_prox  := GREATEST(0, 1 - (GREATEST(0, p_hours_to_kickoff - 6) / 30.0));
    v_score := v_score + (v_prox * w_proximity);
  END IF;

  RETURN ROUND(v_score, 2);
END;
$$;

COMMENT ON FUNCTION derby_score_v2(int, boolean, boolean, boolean, int, numeric, numeric, numeric, int, int, numeric) IS
  'v18.3.2 — Tunable, time-aware, API-ready anticipation score. Weights '
  'from feature_flags (derby_w_*), retunable in prod without migration. '
  'Adds star_power (raw_payload.star_power, API) + kickoff proximity to '
  'the v1 signals. See migration header for the full API integration contract.';

-- ── 3. Rebuild v_derby_of_the_day on the v2 algo ─────────────────────
CREATE OR REPLACE VIEW v_derby_of_the_day AS
WITH cfg AS (
  SELECT
    COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key='derby_window_hours'), 36) AS window_hours,
    COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key='derby_min_score'), 40)    AS min_score
),
scored AS (
  SELECT
    m.id,
    m.kickoff_at,
    m.home_club_id,
    m.away_club_id,
    m.league_id,
    m.is_derby,
    m.is_marquee,
    derby_score_v2(
      COALESCE(l.priority, 50),
      m.is_derby,
      m.is_marquee,
      m.is_featured,
      m.importance_score,
      m.odds_home,
      m.odds_draw,
      m.odds_away,
      (SELECT COUNT(*)::int FROM match_follows mf WHERE mf.match_id = m.id),
      -- API hook: star_power from raw_payload, defaults 0 until API feeds it.
      COALESCE((m.raw_payload ->> 'star_power')::int, 0),
      EXTRACT(EPOCH FROM (m.kickoff_at - now())) / 3600.0
    ) AS score
  FROM matches m
  LEFT JOIN leagues l ON l.id = m.league_id
  CROSS JOIN cfg
  WHERE m.status = 'scheduled'
    AND m.kickoff_at > now()
    AND m.kickoff_at < now() + (cfg.window_hours || ' hours')::interval
)
SELECT s.*
FROM scored s, cfg
WHERE s.score >= cfg.min_score
ORDER BY s.score DESC, s.kickoff_at ASC, s.id ASC
LIMIT 1;

GRANT SELECT ON v_derby_of_the_day TO authenticated, anon;

COMMENT ON VIEW v_derby_of_the_day IS
  'v18.3.2 — Now scored by derby_score_v2 (tunable + proximity + star_power). '
  'API-ready: feeds importance_score/odds/raw_payload.star_power when the '
  'fixtures API lands. Selection logic + window unchanged from v1.';

-- ── 4. Diagnostic view — top 5 candidates with scores (ops tuning) ───
-- Lets the team SEE why a match was/wasn''t picked and tune weights.
CREATE OR REPLACE VIEW v_derby_candidates AS
SELECT
  m.id,
  m.kickoff_at,
  m.is_derby,
  m.is_marquee,
  m.is_featured,
  m.importance_score,
  (SELECT COUNT(*)::int FROM match_follows mf WHERE mf.match_id = m.id) AS follow_count,
  COALESCE((m.raw_payload ->> 'star_power')::int, 0) AS star_power,
  ROUND(EXTRACT(EPOCH FROM (m.kickoff_at - now())) / 3600.0, 1) AS hours_to_kickoff,
  derby_score_v2(
    COALESCE(l.priority, 50), m.is_derby, m.is_marquee, m.is_featured,
    m.importance_score, m.odds_home, m.odds_draw, m.odds_away,
    (SELECT COUNT(*)::int FROM match_follows mf WHERE mf.match_id = m.id),
    COALESCE((m.raw_payload ->> 'star_power')::int, 0),
    EXTRACT(EPOCH FROM (m.kickoff_at - now())) / 3600.0
  ) AS score
FROM matches m
LEFT JOIN leagues l ON l.id = m.league_id
WHERE m.status = 'scheduled'
  AND m.kickoff_at > now()
  AND m.kickoff_at < now() + interval '36 hours'
ORDER BY score DESC
LIMIT 5;

GRANT SELECT ON v_derby_candidates TO service_role;

COMMENT ON VIEW v_derby_candidates IS
  'v18.3.2 — Ops diagnostic: top 5 derby candidates with their component '
  'inputs + final score. Use to tune derby_w_* feature flags. service_role.';

-- ── 5. Verification (manual) ─────────────────────────────────────────
-- SELECT * FROM v_derby_candidates;        -- see scoring breakdown
-- SELECT * FROM v_derby_of_the_day;        -- the chosen one
-- To retune (no migration): UPDATE feature_flags SET value='25'
--   WHERE key='derby_w_proximity';         -- e.g. weight recency more
--
-- v1 derby_score(...) is kept (LAW-06) but no longer referenced by the
-- view. Safe to leave for any external caller; remove in a later cleanup.
