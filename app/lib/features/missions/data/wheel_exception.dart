import 'package:easy_localization/easy_localization.dart';

/// Error codes returned by the wheel-engine Edge Function.
///
/// Each code maps to an i18n key under `errors.wheel.<camelCase>`.
/// The server returns SCREAMING_SNAKE_CASE; [fromServerCode] normalizes.
enum WheelErrorCode {
  eligibilityError,
  insufficientCoins,
  debitFailed,
  internalError,
  spinLimit;

  /// Parse a SCREAMING_SNAKE_CASE code from the server response.
  static WheelErrorCode fromServerCode(String raw) {
    // Strip the "WHEEL_" prefix if present
    final normalized = raw.startsWith('WHEEL_')
        ? raw.substring(6)
        : raw;
    final camel = _toCamelCase(normalized);
    return WheelErrorCode.values.firstWhere(
      (e) => e.name == camel,
      orElse: () => WheelErrorCode.internalError,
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

/// Exception thrown when the wheel-engine returns an error.
///
/// Mirrors [PredictionException] pattern: stable code + optional details
/// for client-side localization.
class WheelException implements Exception {
  const WheelException({
    required this.code,
    this.details,
    this.rawMessage,
  });

  /// Build from the server's `error` field (structured or legacy string).
  factory WheelException.fromServerError(Object errField) {
    if (errField is Map) {
      final code = errField['code'];
      final details = errField['details'];
      if (code is String && code.isNotEmpty) {
        return WheelException(
          code: WheelErrorCode.fromServerCode(code),
          details: details is Map<String, dynamic>
              ? details
              : (details is Map ? Map<String, dynamic>.from(details) : null),
        );
      }
    }
    if (errField is String && errField.isNotEmpty) {
      return WheelException(
        code: WheelErrorCode.internalError,
        rawMessage: errField,
      );
    }
    return const WheelException(code: WheelErrorCode.internalError);
  }

  final WheelErrorCode code;
  final Map<String, dynamic>? details;
  final String? rawMessage;

  /// i18n key for user-facing message.
  String get translationKey => 'errors.wheel.${code.name}';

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
  String toString() => 'WheelException($code, $rawMessage)';
}
