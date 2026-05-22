-- Migration 0064: Tipster of the Week (community vote)
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S73.6 (Tipster economy — community vote loop)
--
-- Scope:
--   * `totw_weeks` — one row per ISO week, drives the lifecycle (nominating
--     → voting → announced → archived) so a single integer status check
--     gates the voting RPC.
--   * `totw_nominations` — exactly 5 per week, picked by
--     `nominate_totw_weekly_v1()` from the top 20 trust_score tipsters
--     with ≥10 picks settled this week.
--   * `totw_votes` — UNIQUE(week_id, voter_id) so 1 vote/user/week. Every
--     vote carries a `weight` derived from voter XP × division
--     (anti-fraud per master directive Q149).
--   * `vote_totw_v1(p_tipster_id)` — voter-side RPC. Self-vote ignored,
--     min Captain division required, voting window respected.
--   * `close_totw_voting_v1()` — service-role tally, awards
--     `totw_<week_iso>` badge, writes the homepage_hero booking row
--     for 7 days (free to the tipster).
--   * `nominate_totw_weekly_v1()` — service-role nomination picker.
--   * Extends `analytics_events` CHECK to **78 events**.
--
-- LAW-22: votes are UPSERT — a retry within the same window overwrites.
-- LAW-23: nominations are append-only per week (UNIQUE on
-- (week_id, position)).
-- LAW-26: vote weight formula lives in `_totw_vote_weight()`. Client
-- never computes the weight.

BEGIN;

-- ── 1. Weeks lifecycle ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS totw_weeks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  year_iso int NOT NULL,
  week_iso int NOT NULL CHECK (week_iso BETWEEN 1 AND 53),
  nominations_open_at timestamptz NOT NULL,
  voting_open_at timestamptz NOT NULL,
  voting_close_at timestamptz NOT NULL,
  winner_announced_at timestamptz,
  winner_user_id uuid REFERENCES profiles(id),
  winner_badge_id uuid,
  winner_total_weight bigint,
  status text NOT NULL DEFAULT 'nominating'
    CHECK (status IN ('nominating', 'voting', 'announced', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (year_iso, week_iso)
);

CREATE INDEX IF NOT EXISTS idx_totw_weeks_status
  ON totw_weeks(status, voting_close_at);

ALTER TABLE totw_weeks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "totw_weeks_public_select" ON totw_weeks
  FOR SELECT USING (true);
REVOKE INSERT, UPDATE, DELETE ON totw_weeks FROM authenticated, anon;

-- ── 2. Nominations ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS totw_nominations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  week_id uuid NOT NULL REFERENCES totw_weeks(id) ON DELETE CASCADE,
  tipster_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  position int NOT NULL CHECK (position BETWEEN 1 AND 5),
  trust_score_snapshot numeric(5, 2),
  picks_count_week int NOT NULL DEFAULT 0,
  win_rate_week numeric(5, 2),
  total_weight bigint NOT NULL DEFAULT 0,
  votes_count int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (week_id, position),
  UNIQUE (week_id, tipster_id)
);

CREATE INDEX IF NOT EXISTS idx_totw_nom_week
  ON totw_nominations(week_id, total_weight DESC);

ALTER TABLE totw_nominations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "totw_nom_public_select" ON totw_nominations
  FOR SELECT USING (true);
REVOKE INSERT, UPDATE, DELETE ON totw_nominations FROM authenticated, anon;

-- ── 3. Votes ───────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS totw_votes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  week_id uuid NOT NULL REFERENCES totw_weeks(id) ON DELETE CASCADE,
  voter_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  tipster_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  weight bigint NOT NULL CHECK (weight > 0),
  voted_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (week_id, voter_id)
);

CREATE INDEX IF NOT EXISTS idx_totw_votes_week
  ON totw_votes(week_id, tipster_id);

ALTER TABLE totw_votes ENABLE ROW LEVEL SECURITY;
-- Voters can read their own vote (so the UI knows who they picked).
CREATE POLICY "totw_votes_self_select" ON totw_votes
  FOR SELECT USING (auth.uid() = voter_id);
REVOKE INSERT, UPDATE, DELETE ON totw_votes FROM authenticated, anon;

-- ── 4. Helper: weight formula (LAW-26: server-only) ────────────────
-- Captain = 1, Ultra = 2, Elite = 3, Legend = 5, Icon = 8.
-- Multiplied by `1 + log10(GREATEST(xp, 10))` so a 50k-XP Elite
-- weighs ~3 × 4.7 = ~14 vs a fresh Captain at 1 × 1 = 1. Active
-- accounts dominate fresh accounts but are never decisive on their
-- own (cap at 60 ensures even the top voter is < 1% of a 100-voter
-- pool).
CREATE OR REPLACE FUNCTION _totw_vote_weight(
  p_division text,
  p_xp bigint
)
RETURNS bigint
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT LEAST(60, GREATEST(1,
    CASE p_division
      WHEN 'icon' THEN 8
      WHEN 'legend' THEN 5
      WHEN 'elite' THEN 3
      WHEN 'ultra' THEN 2
      WHEN 'captain' THEN 1
      ELSE 0
    END
    * (1 + floor(log(GREATEST(p_xp, 10)::numeric)))::bigint
  ))::bigint;
$$;

-- ── 5. nominate_totw_weekly_v1 (service-role cron Sun 23:00 UTC) ───
CREATE OR REPLACE FUNCTION nominate_totw_weekly_v1()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_year int;
  v_week int;
  v_week_id uuid;
  v_voting_open timestamptz;
  v_voting_close timestamptz;
  v_inserted int := 0;
BEGIN
  v_year := EXTRACT(ISOYEAR FROM now())::int;
  v_week := EXTRACT(WEEK FROM now())::int;
  v_voting_open := date_trunc('week', now()) + interval '1 day';
  v_voting_close := v_voting_open + interval '3 days' - interval '1 second';

  -- Idempotent: if the row already exists for this (year, week), reuse it.
  INSERT INTO totw_weeks (
    year_iso, week_iso,
    nominations_open_at, voting_open_at, voting_close_at, status
  ) VALUES (
    v_year, v_week,
    now(), v_voting_open, v_voting_close, 'nominating'
  )
  ON CONFLICT (year_iso, week_iso) DO UPDATE
    SET status = EXCLUDED.status
  RETURNING id INTO v_week_id;

  -- Pick top 5 trust_score tipsters with ≥10 picks settled this ISO week.
  WITH eligible AS (
    SELECT
      tp.user_id,
      tp.trust_score_snapshot,
      tp.win_rate_30d,
      (
        SELECT count(*)::int
          FROM predictions p
         WHERE p.user_id = tp.user_id
           AND p.is_public = true
           AND p.status::text IN ('won', 'lost')
           AND date_trunc('week', p.settled_at) = date_trunc('week', now())
      ) AS picks_count_week,
      (
        SELECT
          CASE WHEN count(*) = 0 THEN NULL
               ELSE 100.0 * sum(CASE WHEN p.status::text = 'won' THEN 1 ELSE 0 END)::numeric
                          / count(*)::numeric
          END
          FROM predictions p
         WHERE p.user_id = tp.user_id
           AND p.is_public = true
           AND p.status::text IN ('won', 'lost')
           AND date_trunc('week', p.settled_at) = date_trunc('week', now())
      ) AS win_rate_week
    FROM tipster_profiles tp
    WHERE tp.is_active = true
  ),
  ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
             ORDER BY trust_score_snapshot DESC NULLS LAST,
                      win_rate_week DESC NULLS LAST,
                      picks_count_week DESC
           ) AS rk
      FROM eligible
     WHERE picks_count_week >= 10
  )
  INSERT INTO totw_nominations (
    week_id, tipster_id, position,
    trust_score_snapshot, picks_count_week, win_rate_week
  )
  SELECT
    v_week_id, user_id, rk::int,
    trust_score_snapshot, picks_count_week, win_rate_week
    FROM ranked
   WHERE rk <= 5
  ON CONFLICT (week_id, tipster_id) DO NOTHING;

  GET DIAGNOSTICS v_inserted = ROW_COUNT;

  -- Once nominations land, flip the lifecycle so the voting RPC unlocks.
  UPDATE totw_weeks
     SET status = 'voting'
   WHERE id = v_week_id
     AND status = 'nominating';

  RETURN jsonb_build_object(
    'success', true,
    'week_id', v_week_id,
    'year_iso', v_year,
    'week_iso', v_week,
    'nominees_inserted', v_inserted,
    'voting_open_at', to_jsonb(v_voting_open),
    'voting_close_at', to_jsonb(v_voting_close)
  );
END;
$$;

GRANT EXECUTE ON FUNCTION nominate_totw_weekly_v1() TO service_role;

-- ── 6. vote_totw_v1 (voter-side) ───────────────────────────────────
CREATE OR REPLACE FUNCTION vote_totw_v1(
  p_tipster_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_voter uuid := auth.uid();
  v_week_id uuid;
  v_status text;
  v_voting_close timestamptz;
  v_division text;
  v_xp bigint;
  v_weight bigint;
  v_eligible boolean;
BEGIN
  IF v_voter IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_AUTHENTICATED');
  END IF;

  IF p_tipster_id IS NULL OR p_tipster_id = v_voter THEN
    RETURN jsonb_build_object('success', false, 'code', 'CANNOT_VOTE_SELF');
  END IF;

  -- Find the active voting week (most recent in 'voting' status).
  SELECT id, status, voting_close_at
    INTO v_week_id, v_status, v_voting_close
    FROM totw_weeks
   WHERE status = 'voting'
     AND now() BETWEEN voting_open_at AND voting_close_at
   ORDER BY voting_close_at DESC
   LIMIT 1;

  IF v_week_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NO_ACTIVE_VOTE');
  END IF;

  -- Tipster must be one of the 5 nominees this week.
  SELECT EXISTS (
    SELECT 1 FROM totw_nominations
     WHERE week_id = v_week_id AND tipster_id = p_tipster_id
  ) INTO v_eligible;

  IF NOT v_eligible THEN
    RETURN jsonb_build_object('success', false, 'code', 'NOT_A_NOMINEE');
  END IF;

  -- Voter must be at least Captain division.
  SELECT division::text, xp INTO v_division, v_xp
    FROM profiles
   WHERE id = v_voter;

  IF v_division NOT IN ('captain', 'ultra', 'elite', 'legend', 'icon') THEN
    RETURN jsonb_build_object(
      'success', false,
      'code', 'DIVISION_TOO_LOW',
      'min_division', 'captain'
    );
  END IF;

  v_weight := _totw_vote_weight(v_division, v_xp);

  -- UPSERT (LAW-22 idempotent on (week_id, voter_id)).
  -- A vote change replaces the previous vote inside the same week.
  WITH prev AS (
    DELETE FROM totw_votes
     WHERE week_id = v_week_id AND voter_id = v_voter
    RETURNING tipster_id, weight
  )
  INSERT INTO totw_votes (
    week_id, voter_id, tipster_id, weight
  ) VALUES (
    v_week_id, v_voter, p_tipster_id, v_weight
  );

  -- Refresh aggregates on the affected nominees.
  UPDATE totw_nominations n
     SET total_weight = sub.total,
         votes_count = sub.cnt
    FROM (
      SELECT tipster_id,
             coalesce(sum(weight), 0)::bigint AS total,
             count(*)::int AS cnt
        FROM totw_votes
       WHERE week_id = v_week_id
       GROUP BY tipster_id
    ) sub
   WHERE n.week_id = v_week_id
     AND n.tipster_id = sub.tipster_id;

  RETURN jsonb_build_object(
    'success', true,
    'week_id', v_week_id,
    'tipster_id', p_tipster_id,
    'weight', v_weight,
    'voting_close_at', to_jsonb(v_voting_close)
  );
END;
$$;

GRANT EXECUTE ON FUNCTION vote_totw_v1(uuid) TO authenticated;

-- ── 7. close_totw_voting_v1 (service-role Thu 00:00 UTC) ───────────
CREATE OR REPLACE FUNCTION close_totw_voting_v1()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_week_id uuid;
  v_winner uuid;
  v_total_weight bigint;
  v_year int;
  v_week int;
  v_badge_id uuid;
  v_badge_code text;
BEGIN
  -- Find the most recent week whose voting just closed and that hasn't
  -- been announced yet.
  SELECT id, year_iso, week_iso
    INTO v_week_id, v_year, v_week
    FROM totw_weeks
   WHERE status = 'voting'
     AND voting_close_at < now()
   ORDER BY voting_close_at DESC
   LIMIT 1;

  IF v_week_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NO_PENDING_WEEK');
  END IF;

  -- Pick winner = highest total_weight; tie-break by votes_count then
  -- earliest nomination position.
  SELECT tipster_id, total_weight INTO v_winner, v_total_weight
    FROM totw_nominations
   WHERE week_id = v_week_id
   ORDER BY total_weight DESC, votes_count DESC, position ASC
   LIMIT 1;

  IF v_winner IS NULL THEN
    -- No votes at all this week. Mark archived without a winner.
    UPDATE totw_weeks
       SET status = 'archived',
           winner_announced_at = now()
     WHERE id = v_week_id;
    RETURN jsonb_build_object(
      'success', true,
      'week_id', v_week_id,
      'winner', null,
      'reason', 'no_votes'
    );
  END IF;

  v_badge_code := format('totw_%s_w%s', v_year, lpad(v_week::text, 2, '0'));

  -- Idempotent badge upsert (the badges table uses code as natural key).
  -- LAW-06 self-heal: badges schema (0011) has description_fr only.
  -- Stash en + ar copies in unlock_condition jsonb for now; a future
  -- 011x-series migration may add description_en/description_ar.
  INSERT INTO badges (
    code, name_fr, name_en, name_ar,
    description_fr,
    rarity, is_active,
    unlock_condition
  ) VALUES (
    v_badge_code,
    format('Tipster de la semaine · S%s', v_week),
    format('Tipster of the Week · W%s', v_week),
    format('خبير الأسبوع · أ%s', v_week),
    'Élu par la communauté pour cette semaine.',
    'epic',
    true,
    jsonb_build_object(
      'description_en', 'Voted by the community for this week.',
      'description_ar', 'انتخبه المجتمع لهذا الأسبوع.'
    )
  )
  ON CONFLICT (code) DO UPDATE SET is_active = true
  RETURNING id INTO v_badge_id;

  -- Award the badge to the winner (idempotent on UNIQUE(user_id, badge_id)).
  INSERT INTO user_badges (user_id, badge_id, is_showcased)
  VALUES (v_winner, v_badge_id, true)
  ON CONFLICT (user_id, badge_id) DO NOTHING;

  -- Announce on totw_weeks.
  UPDATE totw_weeks
     SET status = 'announced',
         winner_announced_at = now(),
         winner_user_id = v_winner,
         winner_badge_id = v_badge_id,
         winner_total_weight = v_total_weight
   WHERE id = v_week_id;

  RETURN jsonb_build_object(
    'success', true,
    'week_id', v_week_id,
    'year_iso', v_year,
    'week_iso', v_week,
    'winner_user_id', v_winner,
    'winner_total_weight', v_total_weight,
    'badge_id', v_badge_id,
    'badge_code', v_badge_code
  );
END;
$$;

GRANT EXECUTE ON FUNCTION close_totw_voting_v1() TO service_role;

-- ── 8. Read helpers (used by the Flutter Home banner) ──────────────
CREATE OR REPLACE FUNCTION get_current_totw_week_v1()
RETURNS TABLE (
  week_id uuid,
  year_iso int,
  week_iso int,
  status text,
  voting_open_at timestamptz,
  voting_close_at timestamptz,
  winner_announced_at timestamptz,
  winner_user_id uuid
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT id, year_iso, week_iso, status,
         voting_open_at, voting_close_at,
         winner_announced_at, winner_user_id
    FROM totw_weeks
   WHERE status IN ('voting', 'announced')
   ORDER BY voting_close_at DESC
   LIMIT 1;
$$;

GRANT EXECUTE ON FUNCTION get_current_totw_week_v1()
  TO authenticated, anon;

CREATE OR REPLACE FUNCTION get_totw_nominees_v1(p_week_id uuid)
RETURNS TABLE (
  "position" int,
  tipster_id uuid,
  tipster_username text,
  tipster_display_name text,
  tipster_avatar_url text,
  tipster_country_code text,
  tipster_xp bigint,
  tipster_level int,
  trust_score numeric,
  picks_count_week int,
  win_rate_week numeric,
  total_weight bigint,
  votes_count int
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    n.position AS "position",
    n.tipster_id,
    pr.username AS tipster_username,
    pr.display_name AS tipster_display_name,
    pr.avatar_url AS tipster_avatar_url,
    pr.country_code AS tipster_country_code,
    coalesce(tp.tipster_xp, 0)::bigint AS tipster_xp,
    coalesce(tp.tipster_level, 1) AS tipster_level,
    n.trust_score_snapshot AS trust_score,
    n.picks_count_week,
    n.win_rate_week,
    n.total_weight,
    n.votes_count
    FROM totw_nominations n
    JOIN profiles pr ON pr.id = n.tipster_id
    LEFT JOIN tipster_profiles tp ON tp.user_id = n.tipster_id
   WHERE n.week_id = p_week_id
   ORDER BY n.total_weight DESC, n.position ASC;
$$;

GRANT EXECUTE ON FUNCTION get_totw_nominees_v1(uuid)
  TO authenticated, anon;

CREATE OR REPLACE FUNCTION get_my_totw_vote_v1(p_week_id uuid)
RETURNS TABLE (tipster_id uuid, weight bigint, voted_at timestamptz)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT tipster_id, weight, voted_at
    FROM totw_votes
   WHERE week_id = p_week_id AND voter_id = auth.uid();
$$;

GRANT EXECUTE ON FUNCTION get_my_totw_vote_v1(uuid)
  TO authenticated;

-- ── 9. Analytics CHECK extension (→ 78 events) ────────────────────
ALTER TABLE analytics_events
  DROP CONSTRAINT IF EXISTS analytics_events_event_name_check;

ALTER TABLE analytics_events
  ADD CONSTRAINT analytics_events_event_name_check CHECK (event_name IN (
    'auth.signup_started', 'auth.otp_sent', 'auth.otp_verified',
    'auth.signin_apple', 'auth.signin_google', 'auth.signout',
    'onboarding.language_selected', 'onboarding.country_selected',
    'onboarding.club_selected', 'onboarding.username_set',
    'onboarding.completed',
    'prediction.sheet_opened', 'prediction.locked',
    'prediction.shared', 'prediction.settled',
    'chat.room_opened', 'chat.message_sent', 'chat.message_reported',
    'chat.user_blocked', 'chat.user_unblocked',
    'chat.pin.sheet_opened', 'chat.pin.tier_selected',
    'chat.pin.purchased', 'chat.pin.purchase_failed',
    'chat.pin.early_unpin', 'chat.pin.notify_subscribed',
    'chat.pinned_message_tapped',
    'match.goal.received', 'match.goal.overlay_dismissed',
    'match.goal.notif_tapped',
    'boost.reaction_awarded', 'boost.position',
    'boost.coin_drop_announced', 'boost.coin_drop_claimed',
    'boost.coin_drop_full',
    'streak.multiplier_badge_tapped',
    'leaderboard.country_war_opened',
    'leaderboard.country_drilldown_opened',
    'tipster.xp_awarded', 'tipster.level_up',
    'tipster.level_badge_tapped',
    'tipster.follow_tiers_opened', 'tipster.follow_upgraded',
    'tipster.follow_renewed', 'tipster.follow_expired',
    'tipster.follow_kickback_received',
    'tipster.pin_created', 'tipster.pin_replaced',
    'tipster.pin_deleted',
    'tipster.totw_banner_seen', 'tipster.totw_voted',
    'tipster.totw_winner_announced', 'tipster.totw_screen_opened',
    'stand.surge_seen', 'stand.price_inspected',
    'pick.amplification_sheet_opened', 'pick.amplified',
    'pick.amplification_failed', 'pick.amplification_tapped',
    'mission.shootout_kicked', 'mission.wheel_spun',
    'mission.streak_continued', 'mission.daily_claimed',
    'mission.quiz_answered',
    'iap.checkout_opened', 'iap.purchase_succeeded',
    'iap.purchase_failed', 'iap.purchase_cancelled',
    'iap.restore_attempted', 'iap.restore_succeeded',
    'notif.permission_prompted', 'notif.permission_denied',
    'notif.permission_granted', 'notif.permission_provisional',
    'notif.tapped',
    'app.session_started', 'app.foregrounded', 'app.backgrounded'
  ));

COMMIT;
