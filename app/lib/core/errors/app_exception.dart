/// Base exception class for Rivala app
abstract class AppException implements Exception {
  const AppException(this.message, [this.code]);

  final String message;
  final String? code;

  @override
  String toString() => code != null ? '[$code] $message' : message;
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException(super.message, [super.code]);
}

/// Authentication exceptions
class AuthException extends AppException {
  const AuthException(super.message, [super.code]);
}

/// Validation exceptions
class ValidationException extends AppException {
  const ValidationException(super.message, [super.code]);
}

/// Insufficient coins exception
class InsufficientCoinsException extends AppException {
  const InsufficientCoinsException(int required, int available)
      : super(
          'Pas assez de coins. Requis: $required, Disponible: $available',
          'INSUFFICIENT_COINS',
        );
}

/// Match already started exception
class MatchStartedException extends AppException {
  const MatchStartedException()
      : super(
          'Le match a déjà commencé',
          'MATCH_STARTED',
        );
}

/// User banned exception
class UserBannedException extends AppException {
  const UserBannedException()
      : super(
          'Votre compte a été banni',
          'USER_BANNED',
        );
}

/// Rate limit exception
class RateLimitException extends AppException {
  const RateLimitException()
      : super(
          'Trop de requêtes. Réessayez plus tard',
          'RATE_LIMIT',
        );
}

