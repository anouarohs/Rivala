import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D8.008 — Age gate 18+ persistence.
///
/// Apple App Review Guideline 5.3 (Gambling-related, contests) and Google
/// Play Policy require an age confirmation screen for apps that touch
/// virtual currency tied to predictive outcomes. The user MUST self-attest
/// to being 18 or older on first launch; refusal exits the app.
///
/// Storage: SharedPreferences only - this is a self-attestation, not a
/// verifiable credential. Persists across cold starts; can be invalidated
/// by clearing app data.
///
/// Two flags are stored:
///
///   * `age_confirmed`           : bool, true once the user attested
///   * `age_confirmed_at`        : ISO 8601 timestamp of attestation
///   * `age_confirmed_remote_synced` : bool, false until we POST it to
///     the server post-auth (TBD - see TODO in EF later sprint).
const String _kAgeConfirmedKey = 'age_confirmed';
const String _kAgeConfirmedAtKey = 'age_confirmed_at';
const String _kAgeConfirmedSyncedKey = 'age_confirmed_remote_synced';

class AgeGateState {
  const AgeGateState({
    required this.confirmed,
    this.confirmedAt,
    this.remoteSynced = false,
  });

  /// True when the user has confirmed 18+.
  final bool confirmed;

  /// Timestamp of attestation. Null when [confirmed] is false.
  final DateTime? confirmedAt;

  /// True when the attestation has been written server-side via the
  /// [updateAgeAttestation] EF (TBD next sprint).
  final bool remoteSynced;

  AgeGateState copyWith({
    bool? confirmed,
    DateTime? confirmedAt,
    bool? remoteSynced,
  }) =>
      AgeGateState(
        confirmed: confirmed ?? this.confirmed,
        confirmedAt: confirmedAt ?? this.confirmedAt,
        remoteSynced: remoteSynced ?? this.remoteSynced,
      );
}

class AgeGateController extends StateNotifier<AgeGateState> {
  AgeGateController(this._prefs)
      : super(AgeGateState(
          confirmed: _prefs.getBool(_kAgeConfirmedKey) ?? false,
          confirmedAt: _readDate(_prefs.getString(_kAgeConfirmedAtKey)),
          remoteSynced: _prefs.getBool(_kAgeConfirmedSyncedKey) ?? false,
        ));

  final SharedPreferences _prefs;

  /// Marks the age gate as confirmed. Idempotent; calling twice does not
  /// overwrite the original timestamp.
  Future<void> confirm() async {
    if (state.confirmed) return;
    final now = DateTime.now().toUtc();
    state = AgeGateState(
      confirmed: true,
      confirmedAt: now,
      remoteSynced: false,
    );
    await _prefs.setBool(_kAgeConfirmedKey, true);
    await _prefs.setString(_kAgeConfirmedAtKey, now.toIso8601String());
    await _prefs.setBool(_kAgeConfirmedSyncedKey, false);
  }

  /// Marks the attestation as synced server-side. Called by the auth
  /// post-login hook after a successful POST to the EF.
  Future<void> markRemoteSynced() async {
    if (!state.confirmed) return;
    state = state.copyWith(remoteSynced: true);
    await _prefs.setBool(_kAgeConfirmedSyncedKey, true);
  }

  /// Hard reset for testing only.
  Future<void> reset() async {
    state = const AgeGateState(confirmed: false);
    await _prefs.remove(_kAgeConfirmedKey);
    await _prefs.remove(_kAgeConfirmedAtKey);
    await _prefs.remove(_kAgeConfirmedSyncedKey);
  }

  static DateTime? _readDate(String? raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }
}

/// D8.008 — provider exposing the age gate state.
final ageGateProvider =
    StateNotifierProvider<AgeGateController, AgeGateState>((ref) {
  return AgeGateController(ref.watch(sharedPreferencesProvider));
});

/// Convenience: true when the user has cleared the age gate.
final ageGateClearedProvider = Provider<bool>((ref) {
  return ref.watch(ageGateProvider).confirmed;
});
