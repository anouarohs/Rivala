-- ════════════════════════════════════════════════════════════════════════
-- 0127 — Derby of the Day combo (v18.3.1) — flagship #1
-- ════════════════════════════════════════════════════════════════════════
-- Closes the Hamster-Kombat daily-habit gap from the S89 competitive
-- teardown (§1.2): Rivala had NO daily-exclusive skill anchor. POWER is
-- passive (tap to claim). The Derby of the Day is the ACTIVE daily
-- skill habit — predict the day's marquee match outcome before kickoff,
-- get it right → combo bonus (coins + streak shield).
--
-- Why skill not chance: the user predicts 1X2 on a real match based on
-- football knowledge. Deterministic settlement from the real result.
-- Apple 5.3.4-safe (no chance, no wager, virtual coins only).
--
-- The SELECTION ALGORITHM scores every upcoming match on signals that
-- exist TODAY and plug into the future API anticipation feed later:
--   • league priority        (leagues.priority — top leagues weight more)
--   • is_derby / is_marquee / is_featured  (curated/API flags)
--   • importance_score        (0-100, API-settable — the main API hook)
--   • odds balance            (closer 1X2 odds = more competitive = more anticipated)
--   • match_follows count      (social anticipation signal — how many users follow it)
--   • kickoff proximity       (today's matches preferred)
-- When the real API lands, it feeds importance_score + odds + follows;
-- the formula needs zero change.
--
-- LAW-06: append-only. New table + view + functions only.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Feature flags (hot-swappable economics) ───────────────────────
INSERT INTO feature_flags(key, value) VALUES
  ('derby_enabled',          'true'),
  ('derby_combo_bonus',      '500'),    -- coins on correct combo
  ('derby_combo_shield',     '1'),      -- streak shields on correct combo
  ('derby_window_hours',     '36'),     -- selection window from now
  ('derby_min_score',        '40')      -- floor to qualify as "derby"
ON CONFLICT (key) DO NOTHING;

-- ── 2. Scoring function — the selection algorithm ────────────────────
-- Returns a 0..~150 anticipation score for a given match row. Pure
-- function of columns that exist now + plug-in points for the API feed.
CREATE OR REPLACE FUNCTION derby_score(
  p_league_priority int,
  p_is_derby boolean,
  p_is_marquee boolean,
  p_is_featured boolean,
  p_importance_score int,
  p_odds_home numeric,
  p_odds_draw numeric,
  p_odds_away numeric,
  p_follow_count int
) RETURNS numeric
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_score      numeric := 0;
  v_min_odd    numeric;
  v_max_odd    numeric;
  v_spread     numeric;
  v_balance    numeric;
BEGIN
  -- League priority: normalize (0..100) → up to 40 pts.
  v_score := v_score + LEAST(40, GREATEST(0, COALESCE(p_league_priority, 50)) * 0.40);

  -- Curated / API flags.
  IF COALESCE(p_is_derby, false)    THEN v_score := v_score + 25; END IF;
  IF COALESCE(p_is_marquee, false)  THEN v_score := v_score + 20; END IF;
  IF COALESCE(p_is_featured, false) THEN v_score := v_score + 10; END IF;

  -- Importance score (0..100, API main hook) → up to 30 pts.
  v_score := v_score + LEAST(30, GREATEST(0, COALESCE(p_importance_score, 50)) * 0.30);

  -- Odds balance: a tight 1X2 spread means a competitive (anticipated)
  -- match. Only when all three odds present. Up to 15 pts.
  IF p_odds_home IS NOT NULL AND p_odds_draw IS NOT NULL
     AND p_odds_away IS NOT NULL
     AND p_odds_home > 0 AND p_odds_draw > 0 AND p_odds_away > 0 THEN
    v_min_odd := LEAST(p_odds_home, p_odds_draw, p_odds_away);
    v_max_odd := GREATEST(p_odds_home, p_odds_draw, p_odds_away);
    -- spread ratio: 1.0 = identical odds (perfectly balanced), grows apart.
    v_spread  := (v_max_odd - v_min_odd) / NULLIF(v_max_odd, 0);
    v_balance := GREATEST(0, 1 - v_spread);   -- 1 balanced → 0 lopsided
    v_score   := v_score + (v_balance * 15);
  END IF;

  -- Social anticipation: log-scaled follow count → up to 20 pts.
  -- ln(1+follows) capped; 1 follow ≈ 1pt, ~3k follows hits the cap.
  v_score := v_score + LEAST(20, ln(1 + GREATEST(0, COALESCE(p_follow_count, 0))) * 2.5);

  RETURN ROUND(v_score, 2);
END;
$$;

COMMENT ON FUNCTION derby_score(int, boolean, boolean, boolean, int, numeric, numeric, numeric, int) IS
  'v18.3.1 — Anticipation score 0..~150 for Derby of the Day selection. '
  'Signals: league priority + flags + importance_score + odds balance + '
  'follow count. API feeds importance_score/odds/follows — formula unchanged.';

-- ── 3. Derby of the Day view ─────────────────────────────────────────
-- The single highest-scoring upcoming match within the window. One row.
-- Deterministic: ties broken by earliest kickoff then match id.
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
    derby_score(
      COALESCE(l.priority, 50),
      m.is_derby,
      m.is_marquee,
      m.is_featured,
      m.importance_score,
      m.odds_home,
      m.odds_draw,
      m.odds_away,
      (SELECT COUNT(*)::int FROM match_follows mf WHERE mf.match_id = m.id)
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
  'v18.3.1 — Single highest-anticipation upcoming match within the '
  'configured window (default 36h). Drives the Derby of the Day combo. '
  'Recomputed live on each read (cheap — bounded by upcoming-match count).';

-- ── 4. Combo entries table ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS derby_combo_entries (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  match_id     uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  derby_date   date NOT NULL,                  -- UTC date of entry; enforces 24h exclusivity
  pick         text NOT NULL CHECK (pick IN ('home','draw','away')),
  is_settled   boolean NOT NULL DEFAULT false,
  is_correct   boolean,
  bonus_coins  int NOT NULL DEFAULT 0,
  created_at   timestamptz NOT NULL DEFAULT now(),
  settled_at   timestamptz,
  UNIQUE(user_id, derby_date)                  -- one combo per user per day
);

CREATE INDEX IF NOT EXISTS idx_derby_entries_match
  ON derby_combo_entries (match_id) WHERE is_settled = false;
CREATE INDEX IF NOT EXISTS idx_derby_entries_user
  ON derby_combo_entries (user_id, created_at DESC);

ALTER TABLE derby_combo_entries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "derby_entries_select_own" ON derby_combo_entries
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));
-- INSERT/UPDATE only via the SECURITY DEFINER RPCs below.

COMMENT ON TABLE derby_combo_entries IS
  'v18.3.1 — Derby of the Day combo picks. One per user per UTC day '
  '(24h exclusivity habit anchor). Settled by settle_derby_combos().';

-- ── 5. enter_derby_combo RPC ─────────────────────────────────────────
-- Records the user's combo pick for today's derby. Idempotent per day.
CREATE OR REPLACE FUNCTION enter_derby_combo(p_pick text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id    uuid := auth.uid();
  v_enabled    boolean;
  v_match_id   uuid;
  v_kickoff    timestamptz;
  v_today      date := (now() AT TIME ZONE 'UTC')::date;
  v_existing   derby_combo_entries%ROWTYPE;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'DERBY_NOT_AUTHENTICATED';
  END IF;

  IF p_pick NOT IN ('home','draw','away') THEN
    RAISE EXCEPTION 'DERBY_INVALID_PICK';
  END IF;

  SELECT (value::text)::boolean INTO v_enabled FROM feature_flags WHERE key='derby_enabled';
  IF NOT COALESCE(v_enabled, true) THEN
    RAISE EXCEPTION 'DERBY_DISABLED';
  END IF;

  -- Resolve today's derby.
  SELECT id, kickoff_at INTO v_match_id, v_kickoff FROM v_derby_of_the_day;
  IF v_match_id IS NULL THEN
    RAISE EXCEPTION 'DERBY_NONE_TODAY';
  END IF;

  -- Window closed once kickoff passes.
  IF v_kickoff <= now() THEN
    RAISE EXCEPTION 'DERBY_WINDOW_CLOSED';
  END IF;

  -- Already entered today? Allow updating the pick while window open.
  SELECT * INTO v_existing FROM derby_combo_entries
   WHERE user_id = v_user_id AND derby_date = v_today;

  IF v_existing.id IS NOT NULL THEN
    IF v_existing.is_settled THEN
      RAISE EXCEPTION 'DERBY_ALREADY_SETTLED';
    END IF;
    UPDATE derby_combo_entries
       SET pick = p_pick, match_id = v_match_id
     WHERE id = v_existing.id;
    RETURN jsonb_build_object(
      'success', true, 'updated', true,
      'match_id', v_match_id, 'pick', p_pick
    );
  END IF;

  INSERT INTO derby_combo_entries (user_id, match_id, derby_date, pick)
  VALUES (v_user_id, v_match_id, v_today, p_pick);

  RETURN jsonb_build_object(
    'success', true, 'updated', false,
    'match_id', v_match_id, 'pick', p_pick
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION enter_derby_combo(text) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION enter_derby_combo(text) TO authenticated;

COMMENT ON FUNCTION enter_derby_combo(text) IS
  'v18.3.1 — Records/updates the caller''s Derby of the Day combo pick '
  'for today. Idempotent per UTC day. Window closes at kickoff.';

-- ── 6. settle_derby_combos RPC (cron / post-match) ───────────────────
-- Settles all unsettled entries for a finished match. Awards combo bonus
-- + streak shield to correct pickers. Idempotent (is_settled guard).
CREATE OR REPLACE FUNCTION settle_derby_combos(p_match_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_home_score   int;
  v_away_score   int;
  v_result       text;
  v_bonus        int;
  v_shield       int;
  v_settled_cnt  int := 0;
  v_correct_cnt  int := 0;
  r              record;
BEGIN
  SELECT home_score, away_score INTO v_home_score, v_away_score
    FROM matches WHERE id = p_match_id AND status = 'finished';
  IF v_home_score IS NULL OR v_away_score IS NULL THEN
    RETURN jsonb_build_object('success', false, 'reason', 'match_not_finished');
  END IF;

  v_result := CASE
    WHEN v_home_score > v_away_score THEN 'home'
    WHEN v_home_score < v_away_score THEN 'away'
    ELSE 'draw'
  END;

  v_bonus  := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key='derby_combo_bonus'), 500);
  v_shield := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key='derby_combo_shield'), 1);

  FOR r IN
    SELECT * FROM derby_combo_entries
     WHERE match_id = p_match_id AND is_settled = false
     FOR UPDATE
  LOOP
    v_settled_cnt := v_settled_cnt + 1;
    IF r.pick = v_result THEN
      v_correct_cnt := v_correct_cnt + 1;
      -- Award bonus coins via canonical faucet (auto-mined by 0123 trigger).
      PERFORM credit_coins(r.user_id, v_bonus, 'mission_reward', NULL);
      -- Grant streak shield(s).
      IF v_shield > 0 THEN
        UPDATE profiles
           SET streak_shield_count = COALESCE(streak_shield_count, 0) + v_shield
         WHERE id = r.user_id;
      END IF;
      UPDATE derby_combo_entries
         SET is_settled = true, is_correct = true,
             bonus_coins = v_bonus, settled_at = now()
       WHERE id = r.id;
    ELSE
      UPDATE derby_combo_entries
         SET is_settled = true, is_correct = false, settled_at = now()
       WHERE id = r.id;
    END IF;
  END LOOP;

  RETURN jsonb_build_object(
    'success', true,
    'result', v_result,
    'settled', v_settled_cnt,
    'correct', v_correct_cnt,
    'bonus_each', v_bonus
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION settle_derby_combos(uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION settle_derby_combos(uuid) TO service_role;

COMMENT ON FUNCTION settle_derby_combos(uuid) IS
  'v18.3.1 — Settles Derby combo entries for a finished match. Awards '
  'combo_bonus coins + streak shield to correct pickers. Idempotent. '
  'Called by the settle-predictions cron after the derby match finishes.';

-- ── 7. my_derby_combo helper RPC (UI one-shot read) ──────────────────
-- Returns today's derby + the caller's entry (if any) in one round-trip.
CREATE OR REPLACE FUNCTION get_my_derby_combo()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
DECLARE
  v_user_id  uuid := auth.uid();
  v_today    date := (now() AT TIME ZONE 'UTC')::date;
  v_derby    record;
  v_entry    record;
BEGIN
  SELECT * INTO v_derby FROM v_derby_of_the_day;
  IF v_derby.id IS NULL THEN
    RETURN jsonb_build_object('has_derby', false);
  END IF;

  SELECT * INTO v_entry FROM derby_combo_entries
   WHERE user_id = v_user_id AND derby_date = v_today;

  RETURN jsonb_build_object(
    'has_derby',  true,
    'match_id',   v_derby.id,
    'kickoff_at', v_derby.kickoff_at,
    'score',      v_derby.score,
    'is_derby',   v_derby.is_derby,
    'is_marquee', v_derby.is_marquee,
    'window_open', v_derby.kickoff_at > now(),
    'my_pick',    v_entry.pick,
    'entered',    (v_entry.id IS NOT NULL),
    'is_settled', COALESCE(v_entry.is_settled, false),
    'is_correct', v_entry.is_correct,
    'bonus_coins', COALESCE(v_entry.bonus_coins, 0)
  );
END;
$$;

GRANT EXECUTE ON FUNCTION get_my_derby_combo() TO authenticated;

COMMENT ON FUNCTION get_my_derby_combo() IS
  'v18.3.1 — One-shot read for the Derby of the Day card: today''s derby '
  'match + the caller''s entry status. STABLE for query cache.';

-- ── 8. Verification (manual) ─────────────────────────────────────────
-- SELECT * FROM v_derby_of_the_day;
-- SELECT get_my_derby_combo();
-- SELECT enter_derby_combo('home');
-- (after match finished) SELECT settle_derby_combos('<match_id>');
