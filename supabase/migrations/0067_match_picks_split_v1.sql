-- Migration 0067: Match picks split read helper + analytics extension
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S74.3 (Match detail polish — prediction visualization rail)
--
-- Scope:
--   * `get_match_picks_split_v1(p_match_id, p_pick_type)` — wraps the
--     existing `match_picks_aggregates` table into a single row +
--     joins the viewer's own pick (if any) so the Flutter rail can
--     render the community split AND the "MY PICK" overlay in one
--     round trip.
--   * Extends `analytics_events` CHECK from 80 to **81 events** with
--     `match.pick_viz_seen`.
--
-- LAW-26: server is the truth on the aggregate. Client never computes
-- the percentages.
--
-- LAW-33: every new feature gets ≥1 typed analytics event. The Dart
-- constant lives in `app/lib/core/analytics/analytics_events.dart`.

BEGIN;

-- ── 1. Convenience read helper ─────────────────────────────────────
-- Returns one row carrying the community split + the viewer's own
-- side (home / draw / away) when present. The Flutter rail uses
-- `viewer_side` to draw the "MY PICK" pill above the matching bar.
--
-- Empty / un-aggregated matches return zero counts so the UI shows
-- the empty state instead of crashing on a null payload.
CREATE OR REPLACE FUNCTION get_match_picks_split_v1(
  p_match_id uuid,
  p_pick_type text DEFAULT '1x2'
)
RETURNS TABLE (
  match_id uuid,
  pick_type text,
  home_pct numeric,
  draw_pct numeric,
  away_pct numeric,
  total_picks int,
  viewer_side text,
  viewer_stake_coins int,
  updated_at timestamptz
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  WITH agg AS (
    SELECT
      coalesce(a.match_id, p_match_id) AS match_id,
      coalesce(a.pick_type::text, p_pick_type) AS pick_type,
      coalesce(a.home_pct, 0) AS home_pct,
      coalesce(a.draw_pct, 0) AS draw_pct,
      coalesce(a.away_pct, 0) AS away_pct,
      coalesce(a.total_picks, 0) AS total_picks,
      a.updated_at
      FROM match_picks_aggregates a
     WHERE a.match_id = p_match_id
       AND a.pick_type::text = p_pick_type
  ),
  mine AS (
    SELECT
      pick_value->>'side' AS viewer_side,
      stake_coins AS viewer_stake_coins
      FROM predictions
     WHERE match_id = p_match_id
       AND user_id = auth.uid()
       AND pick_type::text = p_pick_type
       AND status::text IN ('pending', 'won', 'lost')
     ORDER BY created_at DESC
     LIMIT 1
  )
  SELECT
    coalesce(agg.match_id, p_match_id) AS match_id,
    coalesce(agg.pick_type, p_pick_type) AS pick_type,
    coalesce(agg.home_pct, 0)::numeric AS home_pct,
    coalesce(agg.draw_pct, 0)::numeric AS draw_pct,
    coalesce(agg.away_pct, 0)::numeric AS away_pct,
    coalesce(agg.total_picks, 0) AS total_picks,
    mine.viewer_side,
    mine.viewer_stake_coins,
    agg.updated_at
    FROM (SELECT 1) z
    LEFT JOIN agg ON true
    LEFT JOIN mine ON true;
$$;

GRANT EXECUTE ON FUNCTION get_match_picks_split_v1(uuid, text)
  TO authenticated, anon;

-- ── 2. Analytics CHECK extension (→ 81 events) ─────────────────────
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
    'match.ticker_event_seen', 'match.lineup_viewed',
    'match.pick_viz_seen',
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
