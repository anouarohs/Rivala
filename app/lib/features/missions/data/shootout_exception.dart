import 'package:easy_localization/easy_localization.dart';

/// Error codes returned by the shootout-engine Edge Function.
///
/// Each code maps to an i18n key under `errors.shootout.<camelCase>`.
/// The server returns SCREAMING_SNAKE_CASE; [fromServerCode] normalizes.
enum ShootoutErrorCode {
  invalidZone,
  insufficientCoins,
  debitFailed,
  statsError,
  internalError,
  dailyLimit;

  /// Parse a SCREAMING_SNAKE_CASE code from the server response.
  static ShootoutErrorCode fromServerCode(String raw) {
    // Strip the "SHOOTOUT_" prefix if present
    final normalized = raw.startsWith('SHOOTOUT_')
        ? raw.substring(9)
        : raw;
    final camel = _toCamelCase(normalized);
    return ShootoutErrorCode.values.firstWhere(
      (e) => e.name == camel,
      orElse: () => ShootoutErrorCode.internalError,
    );
  }

  static String _toCamelCase(String s) {
    final lower = s.toLowerCase();
    return lower.replaceAllMapped(
      RegExp(r'_([a-z])'),
      (m) => m[1]!.toUpperCase(),
    );
  }
}

/// Exception thrown when the shootout-engine returns an error.
///
/// Mirrors [PredictionException] pattern: stable code + optional details
/// for client-side localization.
class ShootoutException implements Exception {
  const ShootoutException({
    required this.code,
    this.details,
    this.rawMessage,
  });

  /// Build from the server's `error` field (structured or legacy string).
  factory ShootoutException.fromServerError(Object errField) {
    if (errField is Map) {
      final code = errField['code'];
      final details = errField['details'];
      if (code is String && code.isNotEmpty) {
        return ShootoutException(
          code: ShootoutErrorCode.fromServerCode(code),
          details: details is Map<String, dynamic>
              ? details
              : (details is Map ? Map<String, dynamic>.from(details) : null),
        );
      }
    }
    if (errField is String && errField.isNotEmpty) {
      return ShootoutException(
        code: ShootoutErrorCode.internalError,
        rawMessage: errField,
      );
    }
    return const ShootoutException(code: ShootoutErrorCode.internalError);
  }

  final ShootoutErrorCode code;
  final Map<String, dynamic>? details;
  final String? rawMessage;

  /// i18n key for user-facing message.
  String get translationKey => 'errors.shootout.${code.name}';

  /// Localized user-facing message. Falls back to generic error.
  String localizedMessage() {
    final key = translationKey;
    final translated = key.tr();
    if (translated == key) {
      return rawMessage ?? 'common.error_generic'.tr();
    }
    return translated;
  }

  @override
  String toString() => 'ShootoutException($code, $rawMessage)';
}
