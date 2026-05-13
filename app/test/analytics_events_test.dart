import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/analytics/analytics_events.dart';

/// Two invariants we never want to break:
///   (1) every event-name constant is unique — a duplicate would mean
///       two semantically different events landing under the same row,
///       and the warehouse would over-count silently
///   (2) every constant matches the documented `<domain>.<verb>` shape
///       so the CHECK clause in migration 0052 never has to special-case
void main() {
  // Mirror of the 57 constants. If you add an event to AnalyticsEvents,
  // add it here AND to the latest analytics CHECK migration.
  const allConstants = <String>[
    AnalyticsEvents.authSignupStarted,
    AnalyticsEvents.authOtpSent,
    AnalyticsEvents.authOtpVerified,
    AnalyticsEvents.authSigninApple,
    AnalyticsEvents.authSigninGoogle,
    AnalyticsEvents.authSignout,
    AnalyticsEvents.onboardingLanguageSelected,
    AnalyticsEvents.onboardingCountrySelected,
    AnalyticsEvents.onboardingClubSelected,
    AnalyticsEvents.onboardingUsernameSet,
    AnalyticsEvents.onboardingCompleted,
    AnalyticsEvents.predictionSheetOpened,
    AnalyticsEvents.predictionLocked,
    AnalyticsEvents.predictionShared,
    AnalyticsEvents.predictionSettled,
    AnalyticsEvents.chatRoomOpened,
    AnalyticsEvents.chatMessageSent,
    AnalyticsEvents.chatMessageReported,
    AnalyticsEvents.chatUserBlocked,
    AnalyticsEvents.chatUserUnblocked,
    AnalyticsEvents.chatPinSheetOpened,
    AnalyticsEvents.chatPinTierSelected,
    AnalyticsEvents.chatPinPurchased,
    AnalyticsEvents.chatPinPurchaseFailed,
    AnalyticsEvents.chatPinEarlyUnpin,
    AnalyticsEvents.chatPinNotifySubscribed,
    AnalyticsEvents.chatPinnedMessageTapped,
    AnalyticsEvents.matchGoalReceived,
    AnalyticsEvents.matchGoalOverlayDismissed,
    AnalyticsEvents.matchGoalNotifTapped,
    AnalyticsEvents.matchTickerEventSeen,
    AnalyticsEvents.matchLineupViewed,
    AnalyticsEvents.matchPickVizSeen,
    AnalyticsEvents.matchChatPreviewSeen,
    AnalyticsEvents.matchChatPreviewTapped,
    AnalyticsEvents.matchStatsLiveSeen,
    AnalyticsEvents.boostReactionAwarded,
    AnalyticsEvents.boostPosition,
    AnalyticsEvents.boostCoinDropAnnounced,
    AnalyticsEvents.boostCoinDropClaimed,
    AnalyticsEvents.boostCoinDropFull,
    AnalyticsEvents.streakMultiplierBadgeTapped,
    AnalyticsEvents.leaderboardCountryWarOpened,
    AnalyticsEvents.leaderboardCountryDrilldownOpened,
    AnalyticsEvents.tipsterXpAwarded,
    AnalyticsEvents.tipsterLevelUp,
    AnalyticsEvents.tipsterLevelBadgeTapped,
    AnalyticsEvents.tipsterFollowTiersOpened,
    AnalyticsEvents.tipsterFollowUpgraded,
    AnalyticsEvents.tipsterFollowRenewed,
    AnalyticsEvents.tipsterFollowExpired,
    AnalyticsEvents.tipsterFollowKickbackReceived,
    AnalyticsEvents.tipsterPinCreated,
    AnalyticsEvents.tipsterPinReplaced,
    AnalyticsEvents.tipsterPinDeleted,
    AnalyticsEvents.tipsterTotwBannerSeen,
    AnalyticsEvents.tipsterTotwVoted,
    AnalyticsEvents.tipsterTotwWinnerAnnounced,
    AnalyticsEvents.tipsterTotwScreenOpened,
    AnalyticsEvents.tipsterStatCardShared,
    AnalyticsEvents.standSurgeSeen,
    AnalyticsEvents.standPriceInspected,
    AnalyticsEvents.pickAmplificationSheetOpened,
    AnalyticsEvents.pickAmplified,
    AnalyticsEvents.pickAmplificationFailed,
    AnalyticsEvents.pickAmplificationTapped,
    AnalyticsEvents.missionShootoutKicked,
    AnalyticsEvents.missionWheelSpun,
    AnalyticsEvents.missionStreakContinued,
    AnalyticsEvents.missionDailyClaimed,
    AnalyticsEvents.missionQuizAnswered,
    AnalyticsEvents.gamesWheelSpinStarted,
    AnalyticsEvents.gamesWheelSpinResult,
    AnalyticsEvents.gamesShootoutShotTaken,
    AnalyticsEvents.gamesShootoutGoal,
    AnalyticsEvents.gamesShootoutSave,
    AnalyticsEvents.iapCheckoutOpened,
    AnalyticsEvents.iapPurchaseSucceeded,
    AnalyticsEvents.iapPurchaseFailed,
    AnalyticsEvents.iapPurchaseCancelled,
    AnalyticsEvents.iapRestoreAttempted,
    AnalyticsEvents.iapRestoreSucceeded,
    AnalyticsEvents.notifPermissionPrompted,
    AnalyticsEvents.notifPermissionDenied,
    AnalyticsEvents.notifPermissionGranted,
    AnalyticsEvents.notifPermissionProvisional,
    AnalyticsEvents.notifTapped,
    AnalyticsEvents.pushTapped,
    AnalyticsEvents.pushBannerShown,
    AnalyticsEvents.appSessionStarted,
    AnalyticsEvents.appForegrounded,
    AnalyticsEvents.appBackgrounded,
    AnalyticsEvents.onboardingWelcomeSeen,
    AnalyticsEvents.onboardingTutorialSeen,
    AnalyticsEvents.onboardingTutorialSkipped,
    AnalyticsEvents.onboardingFirstWinSeen,
    AnalyticsEvents.profileViewed,
    AnalyticsEvents.profileWalletOpened,
    AnalyticsEvents.profileSettingsOpened,
    AnalyticsEvents.profileSignedOut,
    AnalyticsEvents.walletTransactionViewed,
    AnalyticsEvents.marketplaceOpened,
    AnalyticsEvents.marketplaceTradeViewed,
  ];

  test('all 90 event constants are unique', () {
    final unique = allConstants.toSet();
    expect(
      unique.length,
      allConstants.length,
      reason: 'duplicate event-name constant detected',
    );
    expect(
      allConstants.length,
      103,
      reason: 'taxonomy size drifted — update migration CHECK in lockstep',
    );
  });

  test('every event matches <domain>.<lower_snake> shape', () {
    final shape = RegExp(r'^[a-z]+(?:\.[a-z][a-z_]*)+$');
    for (final name in allConstants) {
      expect(
        shape.hasMatch(name),
        isTrue,
        reason: 'event "$name" violates <domain>.<lower_snake> shape',
      );
    }
  });

  test('domains are limited to the agreed set', () {
    const allowedDomains = {
      'auth',
      'onboarding',
      'prediction',
      'pick',
      'chat',
      'match',
      'boost',
      'streak',
      'leaderboard',
      'tipster',
      'stand',
      'mission',
      'games',
      'iap',
      'notif',
      'push',
      'app',
      'profile',
      'wallet',
      'marketplace',
    };
    for (final name in allConstants) {
      final domain = name.split('.').first;
      expect(
        allowedDomains.contains(domain),
        isTrue,
        reason: 'event "$name" uses unrecognized domain "$domain"',
      );
    }
  });
}
