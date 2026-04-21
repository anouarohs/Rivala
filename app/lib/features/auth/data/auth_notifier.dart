import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';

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
    } catch (e) {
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
    } catch (e) {
      state = state.copyWith(
          step: AuthStep.error, error: 'Invalid code. Try again.');
    }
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

