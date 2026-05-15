import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AudioHapticService — v14 Premium Overhaul.
///
/// Unified service that bundles audio SFX + haptic patterns for the
/// 12 canonical Rivala micro-events. Both channels are toggleable
/// independently via SharedPreferences, default ON.
///
/// Inspired by Robinhood crypto reveal, Headspace meditation cues,
/// Apple Sports goal feedback. Premium feel = audio + haptic in sync.
///
/// Each method is fire-and-forget (returns void) and never throws.
/// Missing assets or platform issues are silently swallowed.
class AudioHapticService {
  AudioHapticService(this._ref);

  final Ref _ref;

  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundEnabled = prefs.getBool('sound_effects_enabled') ?? true;
      _hapticsEnabled = prefs.getBool('haptics_enabled') ?? true;
    } on Object {
      // defaults (true/true) already set
    } finally {
      _loaded = true;
    }
  }

  /// 1. Coin earn — bright ping + medium haptic.
  /// Triggered on: mission reward, daily login, prediction win, scratch reveal.
  void coinEarn() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playCoin(),
      haptic: HapticFeedback.mediumImpact,
    ));
  }

  /// 2. Coin spend — soft tonal drop + light haptic.
  /// Triggered on: pick lock, follow upgrade, amplify pick, stand booking.
  void coinSpend() {
    unawaited(_run(
      sound: null, // TODO: add coin_spend.mp3 in audio pack
      haptic: HapticFeedback.lightImpact,
    ));
  }

  /// 3. Pick lock — confident "thunk" + heavy haptic.
  /// Triggered on: prediction submit success.
  void pickLock() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playSuccess(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// 4. Goal received — crowd roar + heavy haptic.
  /// Triggered on: goal in followed match (push notif tap).
  void goalReceived() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playGoal(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// 5. Level up — triumphal chord + heavy haptic.
  /// Triggered on: tipster level promotion (S→C→U→E→L→I).
  void levelUp() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playSuccess(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// 6. Wheel tick — mechanical click + selection haptic.
  /// Triggered on: each wheel segment crossed during spin.
  void wheelTick() {
    unawaited(_run(
      sound: null, // tick is too fast for audio, haptic-only
      haptic: HapticFeedback.selectionClick,
    ));
  }

  /// 7. Wheel reveal — glissando ta-da + heavy haptic.
  /// Triggered on: wheel stops on prize.
  void wheelReveal() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playWheelSpin(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// 8. Shoot kick — ball impact + medium haptic.
  /// Triggered on: tap to shoot in shootout.
  void shootKick() {
    unawaited(_run(
      sound: null,
      haptic: HapticFeedback.mediumImpact,
    ));
  }

  /// 9. Shoot save — glove deflection + medium haptic.
  void shootSave() {
    unawaited(_run(
      sound: null,
      haptic: HapticFeedback.mediumImpact,
    ));
  }

  /// 10. Shoot goal — net swoosh + heavy haptic.
  void shootGoal() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playGoal(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// 11. Scratch swipe — soft scrape + selection haptic.
  /// Triggered on: each pan update during scratch (rate-limited every 10pts).
  void scratchSwipe() {
    unawaited(_run(
      sound: null,
      haptic: HapticFeedback.selectionClick,
    ));
  }

  /// 12. Scratch reveal — sparkle + heavy haptic.
  /// Triggered on: scratch threshold reached.
  void scratchReveal() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playSuccess(),
      haptic: HapticFeedback.heavyImpact,
    ));
  }

  /// Streak extend — light tick + light haptic. Daily login bonus claim.
  void streakExtend() {
    unawaited(_run(
      sound: () => _ref.read(soundServiceProvider).playCoin(),
      haptic: HapticFeedback.lightImpact,
    ));
  }

  /// Generic UI tap — light haptic only, no sound.
  /// Use sparingly; iOS handles button feedback natively.
  void uiTap() {
    if (!_hapticsEnabled) return;
    unawaited(_runHaptic(HapticFeedback.selectionClick));
  }

  // ── Internal ─────────────────────────────────────────────────────────────

  Future<void> _run({
    Future<void> Function()? sound,
    Future<void> Function()? haptic,
  }) async {
    await _ensureLoaded();
    if (sound != null && _soundEnabled) {
      try {
        await sound();
      } on Object catch (e) {
        if (kDebugMode) debugPrint('[AudioHaptic] sound err: $e');
      }
    }
    if (haptic != null && _hapticsEnabled) {
      try {
        await haptic();
      } on Object catch (e) {
        if (kDebugMode) debugPrint('[AudioHaptic] haptic err: $e');
      }
    }
  }

  Future<void> _runHaptic(Future<void> Function() haptic) async {
    await _ensureLoaded();
    if (!_hapticsEnabled) return;
    try {
      await haptic();
    } on Object {
      // swallow
    }
  }

  /// Force reload prefs (call after settings toggle).
  void invalidatePrefs() {
    _loaded = false;
  }
}

/// Global provider.
final audioHapticServiceProvider = Provider<AudioHapticService>((ref) {
  return AudioHapticService(ref);
});
