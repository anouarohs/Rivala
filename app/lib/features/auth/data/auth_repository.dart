import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Auth repository — wraps Supabase Auth calls
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  /// Send a magic link / OTP to email
  Future<void> sendOtp({required String email}) async {
    await _client.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true,
    );
  }

  /// Verify OTP code entered by user
  Future<AuthResponse> verifyOtp({
    required String email,
    required String token,
  }) async {
    return _client.auth.verifyOTP(
      type: OtpType.email,
      email: email,
      token: token,
    );
  }

  /// Sign in with Google (OAuth)
  Future<bool> signInWithGoogle() async {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'rivala://auth/callback',
    );
  }

  /// Sign in with Apple via identity token + raw nonce (replay-protected).
  ///
  /// The caller hashes [rawNonce] with SHA-256 and passes the hash to Apple's
  /// `getAppleIDCredential(nonce: …)`. Apple embeds that hash in the JWT.
  /// Supabase compares the embedded hash to `sha256(rawNonce)` and rejects
  /// any token whose nonce doesn't match — defeats replay attacks.
  Future<void> signInWithApple({
    required String idToken,
    required String rawNonce,
  }) async {
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Check if user has completed onboarding (has username set)
  Future<bool> hasCompletedOnboarding(String userId) async {
    final response = await _client
        .from('profiles')
        .select('username')
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return false;
    final username = response['username'] as String?;
    return username != null && username.isNotEmpty;
  }

  /// Check if a username is available (case-insensitive)
  Future<bool> isUsernameAvailable(String username) async {
    final response = await _client
        .from('profiles')
        .select('id')
        .ilike('username', username)
        .maybeSingle();
    return response == null;
  }

  /// Complete onboarding — update profile with username + preferences
  Future<void> completeOnboarding({
    required String userId,
    required String username,
    required String displayName,
    required String language,
    required String country,
    String? favoriteClubExternalId,
    String? favoriteLeagueId,
  }) async {
    // Resolve club_id from external_id if provided
    String? clubId;
    if (favoriteClubExternalId != null) {
      final clubRes = await _client
          .from('clubs')
          .select('id')
          .eq('external_id', favoriteClubExternalId)
          .maybeSingle();
      clubId = clubRes?['id'] as String?;
    }

    await _client.from('profiles').upsert({
      'id': userId,
      'username': username,
      'display_name': displayName,
      'language_pref': language,
      'country_code': country,
      if (clubId != null) 'club_id': clubId,
      if (favoriteLeagueId != null) 'favorite_league_id': favoriteLeagueId,
      // v18.3.49 (S114 D1) — `coins_balance` n'est plus écrivable par le
      // client (GRANT au niveau colonne, migration 0156) : le client frappait
      // sa propre monnaie, hors credit_coins donc hors chaîne mining_blocks.
      // Le bonus d'inscription n'est PAS déplacé côté serveur, il est
      // supprimé (décision founder S114) — payer l'existence d'un compte est
      // un faucet farmable. Le compte démarre à 0 et gagne ses premiers coins
      // par la boucle gratuite ; l'accueil deviendra une échelle payée sur des
      // signaux vérifiables (voir RIVALA_S114_ONBOARDING_ECONOMY_BRAINSTORM).
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}

/// Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});
