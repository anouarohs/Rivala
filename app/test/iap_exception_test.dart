import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/iap_exception.dart';

/// Pure unit test for the wire-code → bucket fold.
///
/// Hard contract: every wire code we promise to handle must land in the
/// expected bucket. A regression here means the UI starts showing
/// "errors.iap.unknown" for what should be a specific actionable error,
/// which silently degrades the IAP UX.
void main() {
  group('IapException.fromServerError', () {
    final fixtures = <String, IapErrorCode>{
      // Auth / authz
      'UNAUTHORIZED': IapErrorCode.unauthorized,
      'MISSING_AUTH': IapErrorCode.unauthorized,
      'INVALID_TOKEN': IapErrorCode.unauthorized,

      // Request shape
      'INVALID_REQUEST': IapErrorCode.invalidRequest,
      'MISSING_FIELD': IapErrorCode.invalidRequest,
      'INVALID_PLATFORM': IapErrorCode.invalidRequest,
      'INVALID_PAYLOAD': IapErrorCode.invalidRequest,

      // Platform availability
      'PLATFORM_UNSUPPORTED': IapErrorCode.platformUnsupported,
      'PLATFORM_DISABLED': IapErrorCode.platformUnsupported,

      // Product catalog
      'PRODUCT_NOT_FOUND': IapErrorCode.productNotFound,
      'SKU_INACTIVE': IapErrorCode.productNotFound,
      'SKU_UNKNOWN': IapErrorCode.productNotFound,
      'PRODUCT_MISMATCH': IapErrorCode.productMismatch,
      'SKU_MISMATCH': IapErrorCode.productMismatch,
      'BUNDLE_MISMATCH': IapErrorCode.productMismatch,

      // Receipt validation
      'RECEIPT_INVALID': IapErrorCode.receiptInvalid,
      'RECEIPT_EXPIRED': IapErrorCode.receiptInvalid,
      'RECEIPT_SIGNATURE_INVALID': IapErrorCode.receiptInvalid,
      'RECEIPT_ENVIRONMENT_MISMATCH': IapErrorCode.receiptInvalid,
      'RECEIPT_OWNERSHIP_INVALID': IapErrorCode.receiptInvalid,
      'RECEIPT_NOT_PURCHASED': IapErrorCode.receiptInvalid,

      // Store reachability
      'STORE_UNREACHABLE': IapErrorCode.storeUnreachable,
      'STORE_TIMEOUT': IapErrorCode.storeUnreachable,
      'STORE_5XX': IapErrorCode.storeUnreachable,
      'STORE_AUTH_FAILED': IapErrorCode.storeAuthFailed,
      'STORE_CREDENTIALS_INVALID': IapErrorCode.storeAuthFailed,
      'STORE_JWT_FAILED': IapErrorCode.storeAuthFailed,

      // Ledger
      'ALREADY_PROCESSED': IapErrorCode.alreadyProcessed,
      'DUPLICATE_TRANSACTION': IapErrorCode.alreadyProcessed,
      'LEDGER_WRITE_FAILED': IapErrorCode.ledgerWriteFailed,
      'RPC_FAILED': IapErrorCode.ledgerWriteFailed,
      'PROFILE_NOT_FOUND': IapErrorCode.ledgerWriteFailed,

      // Server-side
      'INTERNAL_ERROR': IapErrorCode.internalError,
      'UNEXPECTED': IapErrorCode.internalError,
    };

    fixtures.forEach((wire, expected) {
      test('$wire -> ${expected.name}', () {
        final ex = IapException.fromServerError({
          'error': {'code': wire},
        });
        expect(ex.code, expected, reason: 'wire $wire mis-bucketed');
        expect(ex.wireCode, wire);
      });
    });

    test('unknown wire falls back to IapErrorCode.unknown', () {
      final ex = IapException.fromServerError({
        'error': {'code': 'SOMETHING_NEW_FROM_THE_SERVER'},
      });
      expect(ex.code, IapErrorCode.unknown);
      expect(ex.wireCode, 'SOMETHING_NEW_FROM_THE_SERVER');
    });

    test('malformed envelope (no error key) falls back to unknown', () {
      final ex = IapException.fromServerError({});
      expect(ex.code, IapErrorCode.unknown);
      expect(ex.wireCode, isNull);
    });

    test('details payload is preserved', () {
      final ex = IapException.fromServerError({
        'error': {
          'code': 'RECEIPT_INVALID',
          'details': {'reason': 'expired_signature'},
        },
      });
      expect(ex.code, IapErrorCode.receiptInvalid);
      expect(ex.details, {'reason': 'expired_signature'});
    });

    test('IapException.client carries no wire code', () {
      const ex = IapException.client(IapErrorCode.storeUnreachable);
      expect(ex.code, IapErrorCode.storeUnreachable);
      expect(ex.wireCode, isNull);
    });
  });
}
