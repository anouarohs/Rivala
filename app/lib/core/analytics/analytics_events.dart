/// Typed event-name constants. Mirrors the CHECK list in
/// `supabase/migrations/0052_analytics_events.sql`. Adding a new event
/// requires updating BOTH this file and the migration's CHECK clause —
/// the server-side check is the authoritative gate.
///
/// Naming convention: `<domain>.<verb>_<noun>?` lower_snake. Domains are
/// stable; `event` constants are SCREAMING_SNAKE Dart-side so callers
/// can't typo. We never depend on the literal value at the callsite —
/// always go through the constant.
library analytics_events;

/// All allowed event names. New events MUST be added here AND in the
/// `analytics_events_event_name_check` CHECK clause in migration 0052.
class AnalyticsEvents {
  AnalyticsEvents._();

  // ── Auth / onboarding ────────────────────────────────────────────────
  static const authSignupStarted = 'auth.signup_started';
  static const authOtpSent = 'auth.otp_sent';
  static const authOtpVerified = 'auth.otp_verified';
  static const authSigninApple = 'auth.signin_apple';
  static const authSigninGoogle = 'auth.signin_google';
  static const authSignout = 'auth.signout';
  static const onboardingLanguageSelected = 'onboarding.language_selected';
  static const onboardingCountrySelected = 'onboarding.country_selected';
  static const onboardingClubSelected = 'onboarding.club_selected';
  static const onboardingUsernameSet = 'onboarding.username_set';
  static const onboardingCompleted = 'onboarding.completed';
  static const onboardingWelcomeSeen = 'onboarding.welcome_seen';
  static const onboardingTutorialSeen = 'onboarding.tutorial_seen';
  static const onboardingTutorialSkipped = 'onboarding.tutorial_skipped';
  static const onboardingFirstWinSeen = 'onboarding.first_win_seen';

  // ── Predictions ──────────────────────────────────────────────────────
  static const predictionSheetOpened = 'prediction.sheet_opened';
  static const predictionLocked = 'prediction.locked';
  static const predictionShared = 'prediction.shared';
  static const predictionSettled = 'prediction.settled';

  // ── Chat / UGC ───────────────────────────────────────────────────────
  static const chatRoomOpened = 'chat.room_opened';
  static const chatMessageSent = 'chat.message_sent';
  static const chatMessageReported = 'chat.message_reported';
  static const chatUserBlocked = 'chat.user_blocked';
  static const chatUserUnblocked = 'chat.user_unblocked';
  static const chatPinSheetOpened = 'chat.pin.sheet_opened';
  static const chatPinTierSelected = 'chat.pin.tier_selected';
  static const chatPinPurchased = 'chat.pin.purchased';
  static const chatPinPurchaseFailed = 'chat.pin.purchase_failed';
  static const chatPinEarlyUnpin = 'chat.pin.early_unpin';
  static const chatPinNotifySubscribed = 'chat.pin.notify_subscribed';
  static const chatPinnedMessageTapped = 'chat.pinned_message_tapped';

  // ── Match / live ─────────────────────────────────────────────────────
  static const matchGoalReceived = 'match.goal.received';
  static const matchGoalOverlayDismissed = 'match.goal.overlay_dismissed';
  static const matchGoalNotifTapped = 'match.goal.notif_tapped';
  static const matchTickerEventSeen = 'match.ticker_event_seen';
  static const matchLineupViewed = 'match.lineup_viewed';
  static const matchPickVizSeen = 'match.pick_viz_seen';
  static const matchChatPreviewSeen = 'match.chat_preview_seen';
  static const matchChatPreviewTapped = 'match.chat_preview_tapped';
  static const matchStatsLiveSeen = 'match.stats_live_seen';

  // ── Boosts ───────────────────────────────────────────────────────────
  static const boostReactionAwarded = 'boost.reaction_awarded';
  static const boostPosition = 'boost.position';
  static const boostCoinDropAnnounced = 'boost.coin_drop_announced';
  static const boostCoinDropClaimed = 'boost.coin_drop_claimed';
  static const boostCoinDropFull = 'boost.coin_drop_full';

  // ── Streaks ──────────────────────────────────────────────────────────
  static const streakMultiplierBadgeTapped = 'streak.multiplier_badge_tapped';

  // ── Tipster economy ──────────────────────────────────────────────────
  static const tipsterXpAwarded = 'tipster.xp_awarded';
  static const tipsterLevelUp = 'tipster.level_up';
  static const tipsterLevelBadgeTapped = 'tipster.level_badge_tapped';
  static const tipsterFollowTiersOpened = 'tipster.follow_tiers_opened';
  static const tipsterFollowUpgraded = 'tipster.follow_upgraded';
  static const tipsterFollowRenewed = 'tipster.follow_renewed';
  static const tipsterFollowExpired = 'tipster.follow_expired';
  static const tipsterFollowKickbackReceived =
      'tipster.follow_kickback_received';
  static const tipsterPinCreated = 'tipster.pin_created';
  static const tipsterPinReplaced = 'tipster.pin_replaced';
  static const tipsterPinDeleted = 'tipster.pin_deleted';

  // ── Tipster of the Week (S73.6) ──────────────────────────────────────
  static const tipsterTotwBannerSeen = 'tipster.totw_banner_seen';
  static const tipsterTotwVoted = 'tipster.totw_voted';
  static const tipsterTotwWinnerAnnounced = 'tipster.totw_winner_announced';
  static const tipsterTotwScreenOpened = 'tipster.totw_screen_opened';
  static const tipsterStatCardShared = 'tipster.stat_card_shared';

  // ── Stands (paid visibility) ─────────────────────────────────────────
  static const standSurgeSeen = 'stand.surge_seen';
  static const standPriceInspected = 'stand.price_inspected';

  // ── Pick amplification (S73.4) ───────────────────────────────────────
  static const pickAmplificationSheetOpened = 'pick.amplification_sheet_opened';
  static const pickAmplified = 'pick.amplified';
  static const pickAmplificationFailed = 'pick.amplification_failed';
  static const pickAmplificationTapped = 'pick.amplification_tapped';

  // ── Leaderboard ──────────────────────────────────────────────────────
  static const leaderboardCountryWarOpened = 'leaderboard.country_war_opened';
  static const leaderboardCountryDrilldownOpened =
      'leaderboard.country_drilldown_opened';

  // ── Missions ─────────────────────────────────────────────────────────
  static const missionShootoutKicked = 'mission.shootout_kicked';
  static const missionWheelSpun = 'mission.wheel_spun';
  static const missionStreakContinued = 'mission.streak_continued';
  static const missionDailyClaimed = 'mission.daily_claimed';
  static const missionQuizAnswered = 'mission.quiz_answered';

  // ── Games (granular) ─────────────────────────────────────────────────
  static const gamesWheelSpinStarted = 'games.wheel_spin_started';
  static const gamesWheelSpinResult = 'games.wheel_spin_result';
  static const gamesShootoutShotTaken = 'games.shootout_shot_taken';
  static const gamesShootoutGoal = 'games.shootout_goal';
  static const gamesShootoutSave = 'games.shootout_save';

  // ── Store / IAP ──────────────────────────────────────────────────────
  static const iapCheckoutOpened = 'iap.checkout_opened';
  static const iapPurchaseSucceeded = 'iap.purchase_succeeded';
  static const iapPurchaseFailed = 'iap.purchase_failed';
  static const iapPurchaseCancelled = 'iap.purchase_cancelled';
  static const iapRestoreAttempted = 'iap.restore_attempted';
  static const iapRestoreSucceeded = 'iap.restore_succeeded';

  // ── Notifications ────────────────────────────────────────────────────
  static const notifPermissionPrompted = 'notif.permission_prompted';
  static const notifPermissionDenied = 'notif.permission_denied';
  static const notifPermissionGranted = 'notif.permission_granted';
  static const notifPermissionProvisional = 'notif.permission_provisional';
  static const notifTapped = 'notif.tapped';
  static const pushTapped = 'push.tapped';
  static const pushBannerShown = 'push.banner_shown';

  // ── Lifecycle ────────────────────────────────────────────────────────
  static const appSessionStarted = 'app.session_started';
  static const appForegrounded = 'app.foregrounded';
  static const appBackgrounded = 'app.backgrounded';

  // ── Profile ──────────────────────────────────────────────────────────
  static const profileViewed = 'profile.viewed';
  static const profileWalletOpened = 'profile.wallet_opened';
  static const profileSettingsOpened = 'profile.settings_opened';
  static const profileSignedOut = 'profile.signed_out';

  // ── Wallet ───────────────────────────────────────────────────────────
  static const walletTransactionViewed = 'wallet.transaction_viewed';

  // ── Marketplace ──────────────────────────────────────────────────────
  static const marketplaceOpened = 'marketplace.opened';
  static const marketplaceTradeViewed = 'marketplace.trade_viewed';

  // ── Power mining (v18.0.6) ───────────────────────────────────────────
  static const powerSlotClaimed = 'power.slot_claimed';
  static const powerCycleCompleted = 'power.cycle_completed';
  static const powerWidgetSeen = 'power.widget_seen';
}
