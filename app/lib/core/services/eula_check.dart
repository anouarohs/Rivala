import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/constants/legal_versions.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// D8.032 - Re-acceptance flow when Privacy or Terms version changes.
///
/// At each cold start (post-auth) we compare the user's stored
/// eula_acceptances row to the current [LegalVersions] constants. When
/// either version differs, the consumer surfaces a re-acceptance modal
/// before the user can interact with monetized features.
///
/// Three states:
///   * [EulaCheckResult.upToDate]   - user accepted current versions
///   * [EulaCheckResult.staleVersion] - user accepted but versions changed
///   * [EulaCheckResult.missing]    - row absent (legacy users, edge cases)
enum EulaCheckResult { upToDate, staleVersion, missing }

class EulaCheck {
  EulaCheck(this._client);
  final SupabaseClient _client;

  /// Performs the version diff check for the currently authenticated user.
  /// Returns [EulaCheckResult.upToDate] when no auth session is available
  /// to keep the function safe on cold-start before sign-in.
  Future<EulaCheckResult> check() async {
    final user = _client.auth.currentUser;
    if (user == null) return EulaCheckResult.upToDate;
    try {
      final row = await _client
          .from('eula_acceptances')
          .select('privacy_version, terms_version')
          .eq('user_id', user.id)
          .maybeSingle();
      if (row == null) return EulaCheckResult.missing;
      final p = row['privacy_version'] as String?;
      final t = row['terms_version'] as String?;
      if (p == LegalVersions.privacy && t == LegalVersions.terms) {
        return EulaCheckResult.upToDate;
      }
      return EulaCheckResult.staleVersion;
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[EulaCheck] failed: $e');
      // Fail-open: don't block the app if the check itself errors.
      return EulaCheckResult.upToDate;
    }
  }

  /// Records a fresh acceptance row for the current user. Called when the
  /// re-acceptance modal succeeds.
  Future<void> recordAcceptance() async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('eula_acceptances').upsert({
      'user_id': user.id,
      'privacy_version': LegalVersions.privacy,
      'terms_version': LegalVersions.terms,
      'accepted_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}

final eulaCheckServiceProvider = Provider<EulaCheck>((ref) {
  return EulaCheck(ref.watch(supabaseClientProvider));
});

/// One-shot async provider that runs the version diff check on
/// authenticated cold-start. Consumers (MainAppShell) watch this and
/// surface the re-acceptance modal on staleVersion / missing.
final eulaCheckResultProvider = FutureProvider<EulaCheckResult>((ref) {
  // Re-runs whenever the session toggles.
  ref.watch(supabaseSessionProvider);
  return ref.read(eulaCheckServiceProvider).check();
});
