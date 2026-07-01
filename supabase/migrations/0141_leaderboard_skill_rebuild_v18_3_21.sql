-- ════════════════════════════════════════════════════════════════════════
-- 0141 — Leaderboard skill rebuild: the sacred skill core, done right (B4)
--        (v18.3.21)
-- ════════════════════════════════════════════════════════════════════════
-- S94 B4: refresh_leaderboard_snapshots (0022) was fake competition data —
--   * ranked by raw profiles.xp (XP is a farmable engagement counter, NOT
--     prediction skill),
--   * win_rate hardcoded to 0 for everyone ("keeping 0 for now"),
--   * no eligibility floor (1 lucky pick could rank #1),
--   * weekly == global (both read all-time xp; only period_start differed).
--
-- The leaderboard is the SKILL CORE (doctrine: rank is unbuyable, never
-- ad-gated) — it must reflect genuine prediction skill. This rebuild computes,
-- per scope, over SETTLED predictions in the period:
--   * points  — odds-weighted skill score with anti-herding + a loss penalty,
--   * win_rate — real wins / settled %,
--   * picks_count — settled picks in the period,
--   * an eligibility floor so small samples can't top the board,
--   * true period scoping (weekly / monthly / global differ by settled_at).
--
-- SKILL FORMULA (per settled pick, summed per user, floored at 0):
--   won  → round(10 · LEAST(odds, 5) · herd_factor)
--   lost → −2
--   where odds = potential_return / stake_coins (server-set at pick time, so
--   not user-inflatable — a correct 2.0 pick beats a correct 1.2 pick), capped
--   at 5 so longshot-spam can't dominate; herd_factor = 0.7 when the pick was
--   the MAJORITY selection for that (match, pick_type) — a correct contrarian
--   pick is worth more than following the crowd (anti-herding); the −2 loss
--   penalty makes accuracy matter, not just volume.
--
-- Runs from the leaderboard cron / assign-leaderboard-stands EF (service_role).
-- CREATE OR REPLACE keeps existing grants (LAW-06 append-only; no edit to 0022).
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION refresh_leaderboard_snapshots(p_scope text DEFAULT 'weekly')
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_start timestamptz;
  v_end   timestamptz := now();
  v_floor int;
BEGIN
  -- Period window (settled_at based) + eligibility floor per scope.
  IF p_scope = 'weekly' THEN
    v_start := date_trunc('week', now());
    v_floor := 5;
  ELSIF p_scope = 'monthly' THEN
    v_start := date_trunc('month', now());
    v_floor := 10;
  ELSE  -- 'global' / all-time
    v_start := '1970-01-01'::timestamptz;
    v_floor := 20;
  END IF;

  -- Clean snapshot: replace the whole scope (players category) so the read
  -- path never sees stale or duplicate rows.
  DELETE FROM leaderboard_snapshots WHERE scope = p_scope AND category = 'players';

  INSERT INTO leaderboard_snapshots
    (scope, period_start, period_end, user_id, rank, points, picks_count, win_rate, category)
  WITH settled_picks AS (
    SELECT
      p.user_id, p.match_id, p.pick_type, p.pick_value, p.status,
      (p.potential_return::numeric / NULLIF(p.stake_coins, 0)) AS odds
    FROM predictions p
    WHERE p.status IN ('won', 'lost')
      AND p.settled_at >= v_start
      AND p.settled_at <= v_end
  ),
  -- Herd = the modal pick_value per (match, pick_type). Bounded to the matches
  -- that actually appear in the period for efficiency.
  consensus AS (
    SELECT match_id, pick_type, modal_value
    FROM (
      SELECT match_id, pick_type, pick_value AS modal_value,
             ROW_NUMBER() OVER (
               PARTITION BY match_id, pick_type ORDER BY count(*) DESC
             ) AS rn
      FROM predictions
      WHERE match_id IN (SELECT match_id FROM settled_picks)
      GROUP BY match_id, pick_type, pick_value
    ) ranked
    WHERE rn = 1
  ),
  scored AS (
    SELECT
      sp.user_id,
      sp.status,
      CASE
        WHEN sp.status = 'won' THEN
          round(
            10 * LEAST(COALESCE(sp.odds, 1.0), 5.0)
               * CASE
                   WHEN c.modal_value IS NOT NULL AND sp.pick_value = c.modal_value
                   THEN 0.7 ELSE 1.0
                 END
          )::int
        ELSE -2
      END AS pick_points
    FROM settled_picks sp
    LEFT JOIN consensus c
      ON c.match_id = sp.match_id AND c.pick_type = sp.pick_type
  ),
  agg AS (
    SELECT
      user_id,
      count(*)                                   AS settled_count,
      count(*) FILTER (WHERE status = 'won')     AS wins,
      GREATEST(COALESCE(SUM(pick_points), 0), 0) AS points
    FROM scored
    GROUP BY user_id
    HAVING count(*) >= v_floor
  )
  SELECT
    p_scope,
    v_start,
    v_end,
    a.user_id,
    ROW_NUMBER() OVER (ORDER BY a.points DESC, a.wins DESC, a.user_id),
    a.points,
    a.settled_count,
    round(100.0 * a.wins / NULLIF(a.settled_count, 0), 2),
    'players'
  FROM agg a
  JOIN profiles pr ON pr.id = a.user_id
  WHERE NOT pr.is_banned AND NOT COALESCE(pr.is_deleted, false)
  ORDER BY a.points DESC, a.wins DESC, a.user_id
  LIMIT 500;
END;
$$;

COMMENT ON FUNCTION refresh_leaderboard_snapshots(text) IS
  'v18.3.21 B4 — skill leaderboard: odds-weighted points with anti-herding '
  '(x0.7 on herd picks) + loss penalty, real win_rate, eligibility floor '
  '(weekly>=5 / monthly>=10 / global>=20), true period scoping via settled_at.';
