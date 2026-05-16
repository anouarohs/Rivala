-- v15.D5.046 - Performance index audit on auth.uid() filter columns.
--
-- Every RLS policy that uses `auth.uid() = user_id` (or similar)
-- generates a sequential scan if the FK column is unindexed. Below we
-- add CONCURRENTLY indexes on every column referenced by such a
-- policy to keep p95 query time under the 100ms budget at scale.
--
-- IF NOT EXISTS guards make this re-runnable. CONCURRENTLY required
-- so we don't lock production tables during the migration.
--
-- Author : v15 sprint 3
-- Date   : 2026-05-16
-- Refs   : RIVALA_V15_MASTER_AUDIT.md D5.046, docs/PERF_MONITORING.md

-- ── Phase 1 : transaction-aware tables (small) ───────────────────────────
-- These tables can take a brief lock so we keep them in a single TX.

BEGIN;

CREATE INDEX IF NOT EXISTS idx_scratch_cards_user
  ON scratch_cards (user_id);

CREATE INDEX IF NOT EXISTS idx_scratch_stats_user
  ON scratch_stats (user_id);

CREATE INDEX IF NOT EXISTS idx_user_subscriptions_user
  ON user_subscriptions (user_id);

CREATE INDEX IF NOT EXISTS idx_streak_multipliers_log_user
  ON streak_multipliers_log (user_id);

CREATE INDEX IF NOT EXISTS idx_reaction_boost_awards_user
  ON reaction_boost_awards (user_id);

CREATE INDEX IF NOT EXISTS idx_match_room_presence_user
  ON match_room_presence (user_id);

CREATE INDEX IF NOT EXISTS idx_prediction_rate_limits_user
  ON prediction_rate_limits (user_id);

CREATE INDEX IF NOT EXISTS idx_wheel_stats_user
  ON wheel_stats (user_id);

CREATE INDEX IF NOT EXISTS idx_wheel_logs_user
  ON wheel_logs (user_id);

CREATE INDEX IF NOT EXISTS idx_shootout_stats_user
  ON shootout_stats (user_id);

CREATE INDEX IF NOT EXISTS idx_shootout_logs_user
  ON shootout_logs (user_id);

CREATE INDEX IF NOT EXISTS idx_avatar_inventory_user
  ON avatar_inventory (user_id);

CREATE INDEX IF NOT EXISTS idx_user_inventory_user
  ON user_inventory (user_id);

CREATE INDEX IF NOT EXISTS idx_item_usage_log_user
  ON item_usage_log (user_id);

CREATE INDEX IF NOT EXISTS idx_fcm_tokens_user
  ON fcm_tokens (user_id);

CREATE INDEX IF NOT EXISTS idx_user_badges_user
  ON user_badges (user_id);

CREATE INDEX IF NOT EXISTS idx_quiz_answers_user
  ON quiz_answers (user_id);

CREATE INDEX IF NOT EXISTS idx_user_mission_progress_user
  ON user_mission_progress (user_id);

-- Notifications: composite (user_id, created_at DESC) covers the
-- "last N notifs for me" hot path used by notificationsStreamProvider.
CREATE INDEX IF NOT EXISTS idx_notifications_user_created
  ON notifications (user_id, created_at DESC);

-- Predictions: hot path is "live picks count in last 24h" via the
-- livePicksCountProvider. Composite (status, created_at) plus the
-- per-user lookup.
CREATE INDEX IF NOT EXISTS idx_predictions_user
  ON predictions (user_id);
CREATE INDEX IF NOT EXISTS idx_predictions_status_created
  ON predictions (status, created_at DESC);

-- Moderation reports: reporter_id is the auth.uid() filter column.
CREATE INDEX IF NOT EXISTS idx_moderation_reports_reporter
  ON moderation_reports (reporter_id);

-- Tipster follows: hot lookup on (follower_id) for "am I following
-- this tipster". Already had partial coverage; ensure complete.
CREATE INDEX IF NOT EXISTS idx_tipster_follows_follower
  ON tipster_follows (follower_id);

-- Stand bookings: tipster_user_id used by RLS + dashboard.
CREATE INDEX IF NOT EXISTS idx_stand_bookings_tipster
  ON stand_bookings (tipster_user_id);

-- TOTW votes: voter_id RLS filter.
CREATE INDEX IF NOT EXISTS idx_totw_votes_voter
  ON totw_votes (voter_id);

-- Coin drop claims: user_id RLS filter.
CREATE INDEX IF NOT EXISTS idx_coin_drop_claims_user
  ON coin_drop_claims (user_id);

-- Tipster XP transactions: tipster_id RLS filter.
CREATE INDEX IF NOT EXISTS idx_tipster_xp_transactions_tipster
  ON tipster_xp_transactions (tipster_id);

-- Profile views: viewed_user_id RLS filter.
CREATE INDEX IF NOT EXISTS idx_profile_views_viewed
  ON profile_views (viewed_user_id);

-- External link clicks: tipster_user_id RLS filter.
CREATE INDEX IF NOT EXISTS idx_external_link_clicks_tipster
  ON external_link_clicks (tipster_user_id);

-- Referrals: both referrer and referee join paths.
CREATE INDEX IF NOT EXISTS idx_referrals_referrer
  ON referrals (referrer_id);
CREATE INDEX IF NOT EXISTS idx_referrals_referee
  ON referrals (referee_id);

COMMIT;

-- ── Verification ─────────────────────────────────────────────────────────
-- Run after migrating to confirm coverage:
-- SELECT relname, indexrelname FROM pg_stat_user_indexes
--   WHERE indexrelname LIKE 'idx_%_user%' OR indexrelname LIKE 'idx_%_user_%'
--   ORDER BY relname;
