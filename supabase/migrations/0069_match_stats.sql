-- Migration 0069: Live match stats (DB-backed, with xG)
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S74.5 (Match detail polish — stats live tab with xG)
--
-- Scope:
--   * `match_stats` — one row per match, populated by the
--     `sync-live-scores` EF (S30 shipped) from API-Football's
--     `fixtures/statistics` endpoint. Carries possession, shots,
--     shots-on-target, attacks, dangerous attacks, AND **xG**
--     (expected goals — the launch-blocking column the original
--     mock-backed model didn't have).
--   * `get_match_stats_v1(p_match_id)` SECURITY DEFINER RPC reads the
--     row for a given match. Defaults all numeric columns to 0 on
--     missing rows so the UI never crashes on a freshly-kicked-off
--     match.
--   * Replaces the Flutter mock fetcher (kept for offline / golden
--     test use) with a real Supabase-backed read.
--
-- LAW-22 idempotency: `(match_id)` is PK, the EF can re-run without
-- duplicating rows.
-- LAW-26 server-as-truth: client reads only.

BEGIN;

-- ── 1. Stats table ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS match_stats (
  match_id uuid PRIMARY KEY REFERENCES matches(id) ON DELETE CASCADE,
  home_possession int NOT NULL DEFAULT 50
    CHECK (home_possession BETWEEN 0 AND 100),
  away_possession int NOT NULL DEFAULT 50
    CHECK (away_possession BETWEEN 0 AND 100),
  home_shots int NOT NULL DEFAULT 0,
  away_shots int NOT NULL DEFAULT 0,
  home_shots_on_target int NOT NULL DEFAULT 0,
  away_shots_on_target int NOT NULL DEFAULT 0,
  home_attacks int NOT NULL DEFAULT 0,
  away_attacks int NOT NULL DEFAULT 0,
  home_dangerous_attacks int NOT NULL DEFAULT 0,
  away_dangerous_attacks int NOT NULL DEFAULT 0,
  -- xG: stored as numeric(4,2) so 99.99 fits. API-Football typically
  -- returns 0.00 - 5.00 per side over a full 90-minute match.
  home_xg numeric(4, 2) DEFAULT 0,
  away_xg numeric(4, 2) DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_match_stats_updated
  ON match_stats(updated_at DESC);

ALTER TABLE match_stats ENABLE ROW LEVEL SECURITY;
CREATE POLICY "match_stats_public_select" ON match_stats
  FOR SELECT USING (true);
REVOKE INSERT, UPDATE, DELETE ON match_stats FROM authenticated, anon;

-- ── 2. Read helper ─────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION get_match_stats_v1(p_match_id uuid)
RETURNS TABLE (
  match_id uuid,
  home_possession int,
  away_possession int,
  home_shots int,
  away_shots int,
  home_shots_on_target int,
  away_shots_on_target int,
  home_attacks int,
  away_attacks int,
  home_dangerous_attacks int,
  away_dangerous_attacks int,
  home_xg numeric,
  away_xg numeric,
  has_data boolean,
  updated_at timestamptz
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    coalesce(s.match_id, p_match_id) AS match_id,
    coalesce(s.home_possession, 50) AS home_possession,
    coalesce(s.away_possession, 50) AS away_possession,
    coalesce(s.home_shots, 0) AS home_shots,
    coalesce(s.away_shots, 0) AS away_shots,
    coalesce(s.home_shots_on_target, 0) AS home_shots_on_target,
    coalesce(s.away_shots_on_target, 0) AS away_shots_on_target,
    coalesce(s.home_attacks, 0) AS home_attacks,
    coalesce(s.away_attacks, 0) AS away_attacks,
    coalesce(s.home_dangerous_attacks, 0) AS home_dangerous_attacks,
    coalesce(s.away_dangerous_attacks, 0) AS away_dangerous_attacks,
    coalesce(s.home_xg, 0)::numeric AS home_xg,
    coalesce(s.away_xg, 0)::numeric AS away_xg,
    (s.match_id IS NOT NULL) AS has_data,
    s.updated_at
    FROM (SELECT 1) z
    LEFT JOIN match_stats s ON s.match_id = p_match_id;
$$;

GRANT EXECUTE ON FUNCTION get_match_stats_v1(uuid)
  TO authenticated, anon;

-- ── 3. Analytics CHECK extension (→ 84 events) ─────────────────────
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
    'match.chat_preview_seen', 'match.chat_preview_tapped',
    'match.stats_live_seen',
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
