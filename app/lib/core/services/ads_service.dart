import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// v16 ADX-001 / ADX-003 / ADX-005 / PRC-010 — AdMob bootstrap + ATT prompt.
///
/// Centralizes AdMob SDK initialization, ATT prompt sequencing, and the
/// stable test/prod ad-unit ID resolution. UI widgets call into this
/// service rather than touching MobileAds directly so we can swap formats
/// (Rewarded vs RewardedInterstitial) and frequency caps in one place.
///
/// Lifecycle expected:
///   1. main.dart → await AdsService.bootstrap() AFTER Firebase init,
///      BEFORE runApp. This wires SDK config but DOES NOT request ads.
///   2. App shell idle (post-onboarding) → AdsService.requestAttPrompt()
///      ONCE (cached in SharedPreferences); only on iOS.
///   3. UI surfaces (rewarded_ad_banner, rival_wheel post-result, etc.)
///      → AdsService.loadRewarded(...) / loadRewardedInterstitial(...).
///
/// Test ad-unit IDs come from Google's documented universal IDs (rotated
/// inventory, no production traffic). Production IDs are injected via
/// dart-define at build time:
///   --dart-define=ADMOB_REWARDED_IOS=ca-app-pub-XXXX/YYYY
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  bool _bootstrapped = false;
  bool get isBootstrapped => _bootstrapped;

  /// Initialize the SDK and apply max-fill mediation defaults.
  /// Idempotent: subsequent calls are no-ops.
  ///
  /// v18.0.4 — Web is a no-op: google_mobile_ads has no JS implementation,
  /// so MobileAds.instance.initialize() throws MissingPluginException on
  /// Chrome. We mark bootstrapped=true to prevent retry storms but never
  /// call into the plugin.
  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    if (kIsWeb) {
      _bootstrapped = true; // ads disabled on web; widgets gate via isWebGuard
      return;
    }
    _bootstrapped = true;
    try {
      await MobileAds.instance.initialize();
      // OPTIMIZE_* flags also apply via AndroidManifest meta-data; on iOS we
      // tighten the request-config so EU/UK users get TFCD-compliant ads
      // until the UMP consent SDK is wired (ADX-006).
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.no,
          tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.no,
          maxAdContentRating: MaxAdContentRating.t,
        ),
      );
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[AdsService] bootstrap failed: $e');
      _bootstrapped = false;
    }
  }

  /// Request the iOS ATT prompt. No-op on Android, web, and when the user
  /// has already responded (status != notDetermined).
  ///
  /// MUST be called from a context that's been visible at least 1s; Apple
  /// rejects apps that pop ATT immediately on cold start.
  Future<TrackingStatus> requestAttPrompt() async {
    if (kIsWeb || !Platform.isIOS) {
      return TrackingStatus.authorized; // no-op on non-iOS
    }
    final current = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (current != TrackingStatus.notDetermined) {
      return current;
    }
    return AppTrackingTransparency.requestTrackingAuthorization();
  }

  /// Returns the rewarded ad-unit ID for the current platform.
  /// Reads --dart-define ADMOB_REWARDED_{IOS|ANDROID}; falls back to
  /// Google's public test IDs in debug or when no override is provided.
  String get rewardedAdUnitId {
    if (kIsWeb) return _testRewardedIos;
    if (Platform.isIOS) {
      const prod = String.fromEnvironment('ADMOB_REWARDED_IOS');
      if (prod.isNotEmpty && kReleaseMode) return prod;
      return _testRewardedIos;
    }
    if (Platform.isAndroid) {
      const prod = String.fromEnvironment('ADMOB_REWARDED_ANDROID');
      if (prod.isNotEmpty && kReleaseMode) return prod;
      return _testRewardedAndroid;
    }
    return _testRewardedAndroid;
  }

  /// Returns the rewarded-interstitial ad-unit ID for the current platform.
  String get rewardedInterstitialAdUnitId {
    if (kIsWeb) return _testRewardedInterstitialIos;
    if (Platform.isIOS) {
      const prod = String.fromEnvironment('ADMOB_REWARDED_INTERSTITIAL_IOS');
      if (prod.isNotEmpty && kReleaseMode) return prod;
      return _testRewardedInterstitialIos;
    }
    if (Platform.isAndroid) {
      const prod =
          String.fromEnvironment('ADMOB_REWARDED_INTERSTITIAL_ANDROID');
      if (prod.isNotEmpty && kReleaseMode) return prod;
      return _testRewardedInterstitialAndroid;
    }
    return _testRewardedInterstitialAndroid;
  }

  /// Loads a rewarded ad. Caller is responsible for showing it and handling
  /// the `onUserEarnedReward` callback. Returns null on load failure.
  Future<RewardedAd?> loadRewarded() async {
    final completer = Completer<RewardedAd?>();
    await RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: completer.complete,
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            debugPrint('[AdsService] rewarded load failed: ${error.message}');
          }
          completer.complete(null);
        },
      ),
    );
    return completer.future;
  }

  /// S114 (D5) — full rewarded flow: load, show, await dismissal.
  ///
  /// Returns:
  ///   • `true`  — the user EARNED the reward (watched through);
  ///   • `false` — an ad was shown but dismissed before the reward;
  ///   • `null`  — no ad could be shown at all (web, no fill, offline).
  ///
  /// This is the only honest source for a server `ad_watched` parameter.
  /// Callers must never fabricate the boolean — the server pays the full
  /// multiplier on its word (`claim_power_slot`, 0130:260).
  Future<bool?> showRewardedFlow() async {
    if (kIsWeb) return null; // google_mobile_ads has no web runtime.
    final ad = await loadRewarded();
    if (ad == null) return null;

    final dismissed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!dismissed.isCompleted) dismissed.complete();
      },
    );

    var earned = false;
    unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
    await dismissed.future;
    return earned;
  }

  /// Loads a rewarded-interstitial ad. Same shape as [loadRewarded].
  Future<RewardedInterstitialAd?> loadRewardedInterstitial() async {
    final completer = Completer<RewardedInterstitialAd?>();
    await RewardedInterstitialAd.load(
      adUnitId: rewardedInterstitialAdUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: completer.complete,
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            debugPrint(
              '[AdsService] rewardedInterstitial load failed: ${error.message}',
            );
          }
          completer.complete(null);
        },
      ),
    );
    return completer.future;
  }

  // Google universal test IDs (per https://developers.google.com/admob/flutter/test-ads)
  static const _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  static const _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedInterstitialIos =
      'ca-app-pub-3940256099942544/6978759866';
  static const _testRewardedInterstitialAndroid =
      'ca-app-pub-3940256099942544/5354046379';
}

/// Riverpod provider exposing the singleton.
final adsServiceProvider = Provider<AdsService>((ref) => AdsService.instance);
