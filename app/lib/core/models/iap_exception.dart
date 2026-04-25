import 'package:easy_localization/easy_localization.dart';

/// Client-facing bucket of the 34 wire codes returned by the `verify-receipt`
/// Edge Function. Each bucket maps to a single i18n key under `errors.iap.*`.
///
/// The EF wire codes are intentionally granular (for logging / support); the UI
/// only needs to distinguish actionable states, so we fold them into 12.
enum IapErrorCode {
  unknown,
  unauthorized,
  invalidRequest,
  platformUnsupported,
  productNotFound,
  productMismatch,
  receiptInvalid,
  storeUnreachable,
  storeAuthFailed,
  alreadyProcessed,
  ledgerWriteFailed,
  internalError,
}

/// Exception raised by the IAP layer — either from the store plugin or from the
/// server-side verification call. Carries a stable [code] that UI can switch on,
/// and an optional [wireCode] kept only for observability.
class IapException implements Exception {
  const IapException({
    required this.code,
    this.wireCode,
    this.details,
    this.cause,
  });

  /// Convenience constructor for store-plugin failures that never reach the
  /// server (user cancelled, billing unavailable, etc.).
  const IapException.client(
    IapErrorCode code, {
    Object? cause,
  }) : this(code: code, wireCode: null, cause: cause);

  /// Parses the B.3 error envelope `{ error: { code, details? } }` returned by
  /// `verify-receipt` and buckets the 34 possible wire codes into one of the
  /// 12 [IapErrorCode] values.
  factory IapException.fromServerError(Map<String, dynamic> body) {
    final err = body['error'];
    if (err is! Map) {
      return const IapException(code: IapErrorCode.unknown);
    }
    final wire = (err['code'] as String?) ?? 'UNKNOWN';
    final details = (err['details'] as Map?)?.cast<String, dynamic>();
    return IapException(
      code: _bucket(wire),
      wireCode: wire,
      details: details,
    );
  }

  /// Bucketed, stable, client-facing code.
  final IapErrorCode code;

  /// Original server wire code (e.g. `RECEIPT_SIGNATURE_INVALID`). Never shown
  /// to the end user — only used in breadcrumbs and logs.
  final String? wireCode;

  final Map<String, dynamic>? details;
  final Object? cause;

  /// Resolve the user-facing message via `errors.iap.<bucket>`.
  String get localizedMessage => 'errors.iap.${_key(code)}'.tr();

  static String _key(IapErrorCode c) {
    switch (c) {
      case IapErrorCode.unknown:
        return 'unknown';
      case IapErrorCode.unauthorized:
        return 'unauthorized';
      case IapErrorCode.invalidRequest:
        return 'invalid_request';
      case IapErrorCode.platformUnsupported:
        return 'platform_unsupported';
      case IapErrorCode.productNotFound:
        return 'product_not_found';
      case IapErrorCode.productMismatch:
        return 'product_mismatch';
      case IapErrorCode.receiptInvalid:
        return 'receipt_invalid';
      case IapErrorCode.storeUnreachable:
        return 'store_unreachable';
      case IapErrorCode.storeAuthFailed:
        return 'store_auth_failed';
      case IapErrorCode.alreadyProcessed:
        return 'already_processed';
      case IapErrorCode.ledgerWriteFailed:
        return 'ledger_write_failed';
      case IapErrorCode.internalError:
        return 'internal_error';
    }
  }

  static IapErrorCode _bucket(String wire) {
    switch (wire) {
      case 'UNAUTHORIZED':
      case 'MISSING_AUTH':
      case 'INVALID_TOKEN':
        return IapErrorCode.unauthorized;

      case 'INVALID_REQUEST':
      case 'MISSING_FIELD':
      case 'INVALID_PLATFORM':
      case 'INVALID_PAYLOAD':
        return IapErrorCode.invalidRequest;

      case 'PLATFORM_UNSUPPORTED':
      case 'PLATFORM_DISABLED':
        return IapErrorCode.platformUnsupported;

      case 'PRODUCT_NOT_FOUND':
      case 'SKU_INACTIVE':
      case 'SKU_UNKNOWN':
        return IapErrorCode.productNotFound;

      case 'PRODUCT_MISMATCH':
      case 'SKU_MISMATCH':
      case 'BUNDLE_MISMATCH':
        return IapErrorCode.productMismatch;

      case 'RECEIPT_INVALID':
      case 'RECEIPT_EXPIRED':
      case 'RECEIPT_SIGNATURE_INVALID':
      case 'RECEIPT_ENVIRONMENT_MISMATCH':
      case 'RECEIPT_OWNERSHIP_INVALID':
      case 'RECEIPT_NOT_PURCHASED':
        return IapErrorCode.receiptInvalid;

      case 'STORE_UNREACHABLE':
      case 'STORE_TIMEOUT':
      case 'STORE_5XX':
        return IapErrorCode.storeUnreachable;

      case 'STORE_AUTH_FAILED':
      case 'STORE_CREDENTIALS_INVALID':
      case 'STORE_JWT_FAILED':
        return IapErrorCode.storeAuthFailed;

      case 'ALREADY_PROCESSED':
      case 'DUPLICATE_TRANSACTION':
        return IapErrorCode.alreadyProcessed;

      case 'LEDGER_WRITE_FAILED':
      case 'RPC_FAILED':
      case 'PROFILE_NOT_FOUND':
        return IapErrorCode.ledgerWriteFailed;

      case 'INTERNAL_ERROR':
      case 'UNEXPECTED':
        return IapErrorCode.internalError;

      default:
        return IapErrorCode.unknown;
    }
  }

  @override
  String toString() =>
      'IapException(code: $code, wire: $wireCode, details: $details)';
}
