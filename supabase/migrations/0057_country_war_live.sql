-- Migration 0057: Country War 24h leaderboard

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_country_leaderboard_24h AS
WITH current_window AS (
  SELECT
    upper(p.country_code) AS country_code,
    coalesce(sum(ls.points), 0)::bigint AS points_24h,
    count(DISTINCT ls.user_id)::int AS active_users
  FROM leaderboard_snapshots ls
  JOIN profiles p ON p.id = ls.user_id
  WHERE p.country_code IS NOT NULL
    AND ls.computed_at >= now() - interval '24 hours'
  GROUP BY upper(p.country_code)
),
previous_window AS (
  SELECT
    upper(p.country_code) AS country_code,
    coalesce(sum(ls.points), 0)::bigint AS previous_points_24h
  FROM leaderboard_snapshots ls
  JOIN profiles p ON p.id = ls.user_id
  WHERE p.country_code IS NOT NULL
    AND ls.computed_at >= now() - interval '48 hours'
    AND ls.computed_at < now() - interval '24 hours'
  GROUP BY upper(p.country_code)
)
SELECT
  row_number() OVER (ORDER BY c.points_24h DESC, c.country_code ASC)::int AS rank,
  c.country_code,
  c.points_24h,
  (c.points_24h - coalesce(p.previous_points_24h, 0))::bigint AS delta_24h,
  c.active_users,
  now() AS refreshed_at
FROM current_window c
LEFT JOIN previous_window p ON p.country_code = c.country_code;

CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_country_leaderboard_24h_country
  ON mv_country_leaderboard_24h(country_code);

CREATE INDEX IF NOT EXISTS idx_mv_country_leaderboard_24h_rank
  ON mv_country_leaderboard_24h(rank);

GRANT SELECT ON mv_country_leaderboard_24h TO anon, authenticated;

CREATE OR REPLACE FUNCTION refresh_country_war_leaderboard_v1()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW mv_country_leaderboard_24h;
END;
$$;

REVOKE ALL ON FUNCTION refresh_country_war_leaderboard_v1()
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION refresh_country_war_leaderboard_v1() TO service_role;

CREATE OR REPLACE FUNCTION get_country_war_top_users_v1(
  p_country_code text,
  p_limit int DEFAULT 10
)
RETURNS TABLE (
  rank int,
  user_id uuid,
  username text,
  display_name text,
  avatar_url text,
  country_code text,
  division text,
  points bigint,
  win_rate numeric,
  picks_count int
)
LANGUAGE sql
SECURITY INVOKER
SET search_path = public
AS $$
  WITH latest_per_user AS (
    SELECT DISTINCT ON (ls.user_id)
      ls.user_id,
      ls.points,
      ls.win_rate,
      ls.picks_count,
      ls.computed_at
    FROM leaderboard_snapshots ls
    JOIN profiles p ON p.id = ls.user_id
    WHERE upper(p.country_code) = upper(p_country_code)
      AND ls.computed_at >= now() - interval '24 hours'
    ORDER BY ls.user_id, ls.computed_at DESC
  ),
  ranked AS (
    SELECT
      row_number() OVER (ORDER BY l.points DESC, l.user_id)::int AS rank,
      l.user_id,
      p.username,
      p.display_name,
      p.avatar_url,
      upper(p.country_code) AS country_code,
      p.division::text AS division,
      l.points,
      l.win_rate,
      l.picks_count
    FROM latest_per_user l
    JOIN profiles p ON p.id = l.user_id
  )
  SELECT *
  FROM ranked
  ORDER BY rank
  LIMIT LEAST(GREATEST(p_limit, 1), 50);
$$;

GRANT EXECUTE ON FUNCTION get_country_war_top_users_v1(text, int)
  TO authenticated;

ALTER TABLE analytics_events
  DROP CONSTRAINT IF EXISTS analytics_events_event_name_check;

ALTER TABLE analytics_events
  ADD CONSTRAINT analytics_events_event_name_check CHECK (event_name IN (
    'auth.signup_started',
    'auth.otp_sent',
    'auth.otp_verified',
    'auth.signin_apple',
    'auth.signin_google',
    'auth.signout',
    'onboarding.language_selected',
    'onboarding.country_selected',
    'onboarding.club_selected',
    'onboarding.username_set',
    'onboarding.completed',
    'prediction.sheet_opened',
    'prediction.locked',
    'prediction.shared',
    'prediction.settled',
    'chat.room_opened',
    'chat.message_sent',
    'chat.message_reported',
    'chat.user_blocked',
    'chat.user_unblocked',
    'chat.pin.sheet_opened',
    'chat.pin.tier_selected',
    'chat.pin.purchased',
    'chat.pin.purchase_failed',
    'chat.pin.early_unpin',
    'chat.pin.notify_subscribed',
    'chat.pinned_message_tapped',
    'match.goal.received',
    'match.goal.overlay_dismissed',
    'match.goal.notif_tapped',
    'boost.reaction_awarded',
    'boost.position',
    'streak.multiplier_badge_tapped',
    'leaderboard.country_war_opened',
    'leaderboard.country_drilldown_opened',
    'mission.shootout_kicked',
    'mission.wheel_spun',
    'mission.streak_continued',
    'mission.daily_claimed',
    'mission.quiz_answered',
    'iap.checkout_opened',
    'iap.purchase_succeeded',
    'iap.purchase_failed',
    'iap.purchase_cancelled',
    'iap.restore_attempted',
    'iap.restore_succeeded',
    'notif.permission_prompted',
    'notif.permission_denied',
    'notif.permission_granted',
    'notif.permission_provisional',
    'notif.tapped',
    'app.session_started',
    'app.foregrounded',
    'app.backgrounded'
  ));
