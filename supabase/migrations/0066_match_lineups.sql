-- Migration 0066: Match lineups + formations
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S74.2 (Match detail polish — lineups + formations renderer)
--
-- Scope:
--   * `match_lineups` — one row per (match, team). Carries the formation
--     string ("4-3-3", "4-4-2", "3-5-2", etc.) and coach name. The
--     11 starters live in `match_lineup_players` (a child table) so a
--     bench-vs-starters distinction is naturally a `is_starter` boolean.
--   * `match_lineup_players` — one row per player per lineup. The
--     `(grid_x, grid_y)` pair is normalized 0-100 so the Flutter pitch
--     renderer can draw any formation parametrically, not just the
--     hardcoded set.
--   * RLS: public read, no client write. Population is done by
--     `sync-fixtures` EF (S30 shipped) when API-Football returns
--     lineup data ~30 minutes before kickoff.
--
-- LAW-22 idempotency: `(match_id, team_id)` is UNIQUE on lineups,
-- `(lineup_id, player_number)` is UNIQUE on players. The cron can
-- re-run without inserting duplicates.
-- LAW-26 server-as-truth: client never writes lineups. The Flutter
-- side only reads.
-- LAW-27: position labels (`G`, `D`, `M`, `F`) are wire constants,
-- never localized — the UI maps them to localized strings.

BEGIN;

-- ── 1. Lineups ─────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS match_lineups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
  team_id int NOT NULL,                     -- API-Football team_id
  is_home boolean NOT NULL,
  formation text,                            -- "4-3-3", "4-4-2", etc.
  coach_name text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (match_id, team_id)
);

CREATE INDEX IF NOT EXISTS idx_match_lineups_match
  ON match_lineups(match_id);

ALTER TABLE match_lineups ENABLE ROW LEVEL SECURITY;
CREATE POLICY "match_lineups_public_select" ON match_lineups
  FOR SELECT USING (true);
REVOKE INSERT, UPDATE, DELETE ON match_lineups FROM authenticated, anon;

-- ── 2. Players ─────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS match_lineup_players (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lineup_id uuid NOT NULL REFERENCES match_lineups(id) ON DELETE CASCADE,
  player_id int,                             -- API-Football player_id
  player_number int,
  player_name text NOT NULL,
  position text NOT NULL CHECK (position IN ('G', 'D', 'M', 'F')),
  -- Normalized 0..100 grid; (50, 5) is goalkeeper, (50, 95) is striker
  -- on the opposing goal line. Flutter renderer divides by 100 to get
  -- a FractionalOffset for the pitch overlay.
  grid_x int CHECK (grid_x BETWEEN 0 AND 100),
  grid_y int CHECK (grid_y BETWEEN 0 AND 100),
  is_starter boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (lineup_id, player_number)
);

CREATE INDEX IF NOT EXISTS idx_match_lineup_players_lineup
  ON match_lineup_players(lineup_id, is_starter);

ALTER TABLE match_lineup_players ENABLE ROW LEVEL SECURITY;
CREATE POLICY "match_lineup_players_public_select"
  ON match_lineup_players FOR SELECT USING (true);
REVOKE INSERT, UPDATE, DELETE ON match_lineup_players
  FROM authenticated, anon;

-- ── 3. Convenience read helper ─────────────────────────────────────
-- Returns the full lineup payload (lineup row + 11 starters) for the
-- match-detail screen. Wraps two queries into one round trip.
CREATE OR REPLACE FUNCTION get_match_lineups_v1(p_match_id uuid)
RETURNS TABLE (
  lineup_id uuid,
  team_id int,
  is_home boolean,
  formation text,
  coach_name text,
  player_id int,
  player_number int,
  player_name text,
  "position" text,
  grid_x int,
  grid_y int,
  is_starter boolean
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    ml.id AS lineup_id,
    ml.team_id,
    ml.is_home,
    ml.formation,
    ml.coach_name,
    mlp.player_id,
    mlp.player_number,
    mlp.player_name,
    mlp.position AS "position",
    mlp.grid_x,
    mlp.grid_y,
    mlp.is_starter
    FROM match_lineups ml
    LEFT JOIN match_lineup_players mlp ON mlp.lineup_id = ml.id
   WHERE ml.match_id = p_match_id
   ORDER BY ml.is_home DESC, mlp.is_starter DESC, mlp.position, mlp.player_number;
$$;

GRANT EXECUTE ON FUNCTION get_match_lineups_v1(uuid)
  TO authenticated, anon;

-- ── 4. Analytics event extension (→ 80 events) ─────────────────────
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
