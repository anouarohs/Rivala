import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/audio_haptic_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _goalOverlayEnabledKey = 'goal_overlay_enabled';
const _soundEffectsEnabledKey = 'sound_effects_enabled';
const _hapticsEnabledKey = 'haptics_enabled';

final goalOverlayEnabledProvider =
    StateNotifierProvider<GoalOverlayEnabledController, bool>((ref) {
  return GoalOverlayEnabledController(ref.watch(sharedPreferencesProvider));
});

class GoalOverlayEnabledController extends StateNotifier<bool> {
  GoalOverlayEnabledController(this._prefs)
      : super(_prefs.getBool(_goalOverlayEnabledKey) ?? true);

  final SharedPreferences _prefs;

  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    await _prefs.setBool(_goalOverlayEnabledKey, enabled);
  }
}

/// D2.015 — sound effects toggle (SFX, coin earn, goal, wheel, scratch).
/// Default ON. Read by [AudioHapticService] on each event.
final soundEffectsEnabledProvider =
    StateNotifierProvider<SoundEffectsEnabledController, bool>((ref) {
  return SoundEffectsEnabledController(
    ref.watch(sharedPreferencesProvider),
    ref.read(audioHapticServiceProvider),
  );
});

class SoundEffectsEnabledController extends StateNotifier<bool> {
  SoundEffectsEnabledController(this._prefs, this._service)
      : super(_prefs.getBool(_soundEffectsEnabledKey) ?? true);

  final SharedPreferences _prefs;
  final AudioHapticService _service;

  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    await _prefs.setBool(_soundEffectsEnabledKey, enabled);
    _service.invalidatePrefs();
  }
}

/// D2.015 — haptic feedback toggle (independent from sound).
/// Default ON. Read by [AudioHapticService] on each event.
final hapticsEnabledProvider =
    StateNotifierProvider<HapticsEnabledController, bool>((ref) {
  return HapticsEnabledController(
    ref.watch(sharedPreferencesProvider),
    ref.read(audioHapticServiceProvider),
  );
});

class HapticsEnabledController extends StateNotifier<bool> {
  HapticsEnabledController(this._prefs, this._service)
      : super(_prefs.getBool(_hapticsEnabledKey) ?? true);

  final SharedPreferences _prefs;
  final AudioHapticService _service;

  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    await _prefs.setBool(_hapticsEnabledKey, enabled);
    _service.invalidatePrefs();
  }
}
