import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _goalOverlayEnabledKey = 'goal_overlay_enabled';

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
