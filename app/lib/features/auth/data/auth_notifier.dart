import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

// ─── State ──────────────────────────────────────────────────────────────────

enum AuthStep { idle, sendingOtp, otpSent, verifying, success, error }

class AuthState {
  const AuthState({
    this.step = AuthStep.idle,
    this.email,
    this.error,
  });

  final AuthStep step;
  final String? email;
  final String? error;

  AuthState copyWith({
    AuthStep? step,
    String? email,
    String? error,
  }) {
    return AuthState(
      step: step ?? this.step,
      email: email ?? this.email,
      error: error ?? this.error,
    );
  }
}

// ─── Notifier ────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<void> sendOtp(String email) async {
    state = state.copyWith(step: AuthStep.sendingOtp, email: email);
    try {
      await _repo.sendOtp(email: email);
      state = state.copyWith(step: AuthStep.otpSent);
    } on Exception catch (e) {
      state = state.copyWith(step: AuthStep.error, error: e.toString());
    }
  }

  Future<void> verifyOtp(String token) async {
    if (state.email == null) {
      state = state.copyWith(step: AuthStep.error, error: 'No email set');
      return;
    }
    state = state.copyWith(step: AuthStep.verifying);
    try {
      await _repo.verifyOtp(email: state.email!, token: token);
      state = state.copyWith(step: AuthStep.success);
    } on Exception catch (_) {
      state = state.copyWith(
          step: AuthStep.error, error: 'Invalid code. Try again.',);
    }
  }

  Future<void> signInWithApple() async {
    final currentEmail = state.email;
    state = AuthState(step: AuthStep.verifying, email: currentEmail);
    try {
      // Apple Sign In replay protection (App Review 4.8 + Supabase guidance):
      // generate a cryptographically random nonce, send the SHA-256 hash to
      // Apple inside the JWT, then forward the *raw* nonce to Supabase so it
      // can compare and reject any replayed token.
      final rawNonce = _generateNonce();
      final hashedNonce =
          sha256.convert(utf8.encode(rawNonce)).toString();

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final idToken = credential.identityToken;
      if (idToken == null) {
        throw Exception('Apple ID token is null');
      }

      await _repo.signInWithApple(idToken: idToken, rawNonce: rawNonce);
      state = AuthState(step: AuthStep.success, email: currentEmail);
    } on SignInWithAppleAuthorizationException catch (e) {
      // User cancelled / Apple rejected: keep email but surface a clean error.
      state = AuthState(
        step: AuthStep.error,
        email: currentEmail,
        error: e.message,
      );
    } on Exception catch (e) {
      state = AuthState(
        step: AuthStep.error,
        email: currentEmail,
        error: e.toString(),
      );
    }
  }

  /// 32-char URL-safe nonce. `Random.secure()` is backed by the platform CSPRNG.
  static String _generateNonce([int length = 32]) {
    const charset =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
    final rng = Random.secure();
    return List.generate(length, (_) => charset[rng.nextInt(charset.length)])
        .join();
  }

  void resetToIdle() {
    state = const AuthState();
  }

  void backToEmail() {
    state = state.copyWith(step: AuthStep.idle);
  }
}

/// Provider
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});
