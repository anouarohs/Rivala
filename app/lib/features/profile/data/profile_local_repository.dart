import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for handling local persistence of user settings and profile cache
class ProfileLocalRepository {
  ProfileLocalRepository(this._prefs);
  final SharedPreferences _prefs;

  static const String _keyThemeMode = 'settings_theme_mode';
  static const String _keyNotificationsEnabled = 'settings_notifications_enabled';
  static const String _keyLastSyncTime = 'profile_last_sync_time';

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_keyThemeMode, mode);
  }

  String? getThemeMode() {
    return _prefs.getString(_keyThemeMode);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_keyNotificationsEnabled, enabled);
  }

  bool isNotificationsEnabled() {
    return _prefs.getBool(_keyNotificationsEnabled) ?? true;
  }

  Future<void> setLastSyncTime(DateTime time) async {
    await _prefs.setString(_keyLastSyncTime, time.toIso8601String());
  }

  DateTime? getLastSyncTime() {
    final val = _prefs.getString(_keyLastSyncTime);
    return val != null ? DateTime.parse(val) : null;
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize this in main.dart with a ProviderScope override');
});

final profileLocalRepositoryProvider = Provider<ProfileLocalRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProfileLocalRepository(prefs);
});
