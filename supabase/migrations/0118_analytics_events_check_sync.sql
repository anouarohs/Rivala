-- ════════════════════════════════════════════════════════════════════════
-- 0118 — analytics_events check constraint sync with the Dart catalog
-- ════════════════════════════════════════════════════════════════════════
-- The DB CHECK on analytics_events.event_name was last refreshed in 0052.
-- Since then 18+ event names were added in app/lib/core/analytics/
-- analytics_events.dart but the CHECK was never updated, so each new
-- event raises a silent INSERT error (visible in the Gemini runtime
-- audit as PostgrestException 23514).
--
-- Sync policy: this constraint is the single source of truth at INSERT
-- time. The Dart catalog is the authoritative reference (any new event
-- must be added BOTH places). On drift, we ALTER + re-add with the
-- expanded list. Idempotent via DROP IF EXISTS.
-- ════════════════════════════════════════════════════════════════════════

ALTER TABLE analytics_events
  DROP CONSTRAINT IF EXISTS analytics_events_event_name_check;

ALTER TABLE analytics_events
  ADD CONSTRAINT analytics_events_event_name_check
  CHECK (event_name = ANY (ARRAY[
    -- Auth / onboarding
    'auth.signup_started','auth.otp_sent','auth.otp_verified',
    'auth.signin_apple','auth.signin_google','auth.signout',
    'onboarding.language_selected','onboarding.country_selected',
    'onboarding.club_selected','onboarding.username_set',
    'onboarding.completed','onboarding.welcome_seen',
    'onboarding.tutorial_seen','onboarding.tutorial_skipped',
    'onboarding.first_win_seen',
    -- Predictions
    'prediction.sheet_opened','prediction.locked',
    'prediction.shared','prediction.settled',
    -- Chat / UGC
    'chat.room_opened','chat.message_sent','chat.message_reported',
    'chat.user_blocked','chat.user_unblocked',
    'chat.pin.sheet_opened','chat.pin.tier_selected','chat.pin.purchased',
    'chat.pin.purchase_failed','chat.pin.early_unpin',
    'chat.pin.notify_subscribed','chat.pinned_message_tapped',
    -- Match / live
    'match.goal.received','match.goal.overlay_dismissed',
    'match.goal.notif_tapped','match.ticker_event_seen',
    'match.lineup_viewed','match.pick_viz_seen',
    'match.chat_preview_seen','match.chat_preview_tapped',
    'match.stats_live_seen',
    -- Boosts
    'boost.reaction_awarded','boost.position',
    'boost.coin_drop_announced','boost.coin_drop_claimed','boost.coin_drop_full',
    -- Streaks
    'streak.multiplier_badge_tapped',
    -- Tipster economy
    'tipster.xp_awarded','tipster.level_up','tipster.level_badge_tapped',
    'tipster.follow_tiers_opened','tipster.follow_upgraded',
    'tipster.follow_renewed','tipster.follow_expired',
    'tipster.follow_kickback_received','tipster.pin_created',
    'tipster.pin_replaced','tipster.pin_deleted',
    -- TOTW
    'tipster.totw_banner_seen','tipster.totw_voted',
    'tipster.totw_winner_announced','tipster.totw_screen_opened',
    'tipster.stat_card_shared',
    -- Stands
    'stand.surge_seen','stand.price_inspected',
    -- Pick amplification
    'pick.amplification_sheet_opened','pick.amplified',
    'pick.amplification_failed','pick.amplification_tapped',
    -- Leaderboard
    'leaderboard.country_war_opened','leaderboard.country_drilldown_opened',
    -- Missions
    'mission.shootout_kicked','mission.wheel_spun',
    'mission.streak_continued','mission.daily_claimed',
    'mission.quiz_answered',
    -- Games (granular, v17)
    'games.wheel_spin_started','games.wheel_spin_result',
    'games.shootout_shot_taken','games.shootout_goal',
    'games.shootout_save',
    -- Store / IAP
    'iap.checkout_opened','iap.purchase_succeeded','iap.purchase_failed',
    'iap.purchase_cancelled','iap.restore_attempted','iap.restore_succeeded',
    -- Notifications
    'notif.permission_prompted','notif.permission_denied',
    'notif.permission_granted','notif.permission_provisional',
    'notif.tapped','push.tapped','push.banner_shown',
    -- Lifecycle
    'app.session_started','app.foregrounded','app.backgrounded',
    -- Profile (added v18.0.6 — was missing from 0052)
    'profile.viewed','profile.wallet_opened',
    'profile.settings_opened','profile.signed_out',
    -- Wallet (added v18.0.6)
    'wallet.transaction_viewed',
    -- Marketplace (added v18.0.6)
    'marketplace.opened','marketplace.trade_viewed',
    -- Power mining (added v18.0.6)
    'power.slot_claimed','power.cycle_completed','power.widget_seen'
  ]));

COMMENT ON CONSTRAINT analytics_events_event_name_check ON analytics_events IS
  'v18.0.6 - mirrors AnalyticsEvents.* in app/lib/core/analytics/analytics_events.dart. Update both sides together.';
