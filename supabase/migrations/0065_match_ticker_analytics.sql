-- Migration 0065: Extend analytics_events CHECK with the live ticker event
-- Version: 1.0.0
-- Date: 2026-05-09
-- Pass: S74.1 (Match detail polish — live ticker bar)
--
-- Scope:
--   * Adds `match.ticker_event_seen` to the `analytics_events_event_name_check`
--     constraint so the LiveTickerBar (S74.1) can emit one breadcrumb per
--     realtime sub-event without the insert being rejected.
--
-- LAW-33: every new feature gets ≥1 typed analytics event. The Dart
-- constant lives in `app/lib/core/analytics/analytics_events.dart` and
-- is roundtrip-tested in `app/test/analytics_events_test.dart`. This
-- migration is the server-side mirror.
--
-- Taxonomy size: **78 → 79 events**.

BEGIN;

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
    'match.ticker_event_seen',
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
