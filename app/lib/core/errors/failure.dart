import 'package:supabase_flutter/supabase_flutter.dart';

/// Sealed Failure hierarchy for the v18.1.9 fpdart pilot.
///
/// Goal: replace `throw Exception(...)` + `try { … } on Exception catch`
/// at repository boundaries with `Either<Failure, T>` so call sites
/// pattern-match the failure type instead of stringly-typing it.
///
/// Why the sealed pattern (skills scrap §5.1):
///   • Exhaustive switch — the compiler enforces every failure variant
///     is handled, so adding a new variant lights up every UI call site.
///   • Localised messages — UIs map `NetworkFailure` to a retry banner,
///     `AuthFailure` to a sign-in CTA, `ValidationFailure` to inline
///     red text — without parsing exception strings.
///   • Backend-error fidelity — `ServerFailure.code` carries the
///     Postgrest code (23505 unique violation, 42501 RLS, …) so the
///     UI can show the exact server-side reason.
///
/// Pilot scope: only `tipster_repository.followTipster` and
/// `unfollowTipster`. Broader adoption is deferred until the FollowButton
/// proves the pattern is a net DX win.
sealed class Failure {
  const Failure(this.message, {this.code});

  /// Human-readable English fallback. UIs should prefer their localised
  /// strings, but logs and crash reports use this directly.
  final String message;

  /// Optional machine-readable code. For `ServerFailure`, this is the
  /// underlying Postgres / Postgrest error code (e.g. `23505`).
  final String? code;

  @override
  String toString() => '$runtimeType($code): $message';

  /// Map a Postgrest exception to the appropriate Failure subtype.
  ///
  /// This is the single conversion point so every repository that
  /// catches `PostgrestException` produces the same shape.
  ///
  /// Mapping table (Supabase RLS docs + Postgres SQLSTATE):
  ///   • `42501` insufficient_privilege → AuthFailure (RLS denial)
  ///   • `23505` unique_violation → ValidationFailure (already exists)
  ///   • `23503` foreign_key_violation → ValidationFailure (bad input)
  ///   • `23502` not_null_violation → ValidationFailure
  ///   • `PGRST301` JWT expired → AuthFailure
  ///   • anything else → ServerFailure
  static Failure fromPostgrest(PostgrestException e) {
    switch (e.code) {
      case '42501':
      case 'PGRST301':
        return AuthFailure(e.message, code: e.code);
      case '23505':
      case '23503':
      case '23502':
        return ValidationFailure(e.message, code: e.code);
      default:
        return ServerFailure(e.message, code: e.code);
    }
  }

  /// Catch-all: any non-Postgrest throwable becomes a NetworkFailure if
  /// we can't classify it more precisely. Used at the boundary.
  static Failure fromAny(Object e) {
    if (e is PostgrestException) return fromPostgrest(e);
    if (e is AuthException) {
      return AuthFailure(e.message, code: e.statusCode);
    }
    return NetworkFailure(e.toString());
  }
}

/// Connectivity, timeout, or any unclassified throwable at the
/// repository boundary. UI: "Pas de connexion — réessaie".
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

/// Authentication-related — auth.uid() null, RLS policy denial, JWT
/// expired. UI: route to sign-in or surface a "re-authentifie-toi" CTA.
final class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

/// Client-side input violation or server-side constraint failure
/// (unique, FK, NOT NULL). UI: inline red text under the offending field.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

/// Anything the server returned that isn't classified above —
/// 5xx, unknown SQLSTATE, RPC raise. UI: "Erreur serveur, on regarde".
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}
