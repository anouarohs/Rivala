import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/errors/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Failure.fromPostgrest', () {
    test('42501 insufficient_privilege maps to AuthFailure', () {
      const e = PostgrestException(
        message: 'permission denied for table foo',
        code: '42501',
      );
      final f = Failure.fromPostgrest(e);
      expect(f, isA<AuthFailure>());
      expect(f.code, '42501');
      expect(f.message, contains('permission denied'));
    });

    test('PGRST301 JWT-expired maps to AuthFailure', () {
      const e = PostgrestException(message: 'JWT expired', code: 'PGRST301');
      final f = Failure.fromPostgrest(e);
      expect(f, isA<AuthFailure>());
      expect(f.code, 'PGRST301');
    });

    test('23505 unique_violation maps to ValidationFailure', () {
      const e = PostgrestException(
        message: 'duplicate key value',
        code: '23505',
      );
      final f = Failure.fromPostgrest(e);
      expect(f, isA<ValidationFailure>());
      expect(f.code, '23505');
    });

    test('23503 fk_violation maps to ValidationFailure', () {
      const e = PostgrestException(
        message: 'foreign key violation',
        code: '23503',
      );
      final f = Failure.fromPostgrest(e);
      expect(f, isA<ValidationFailure>());
    });

    test('23502 not_null_violation maps to ValidationFailure', () {
      const e = PostgrestException(
        message: 'null value in column',
        code: '23502',
      );
      final f = Failure.fromPostgrest(e);
      expect(f, isA<ValidationFailure>());
    });

    test('unknown SQLSTATE falls through to ServerFailure', () {
      const e = PostgrestException(message: 'something else', code: 'P0001');
      final f = Failure.fromPostgrest(e);
      expect(f, isA<ServerFailure>());
      expect(f.code, 'P0001');
    });

    test('null code falls through to ServerFailure', () {
      const e = PostgrestException(message: 'no code provided');
      final f = Failure.fromPostgrest(e);
      expect(f, isA<ServerFailure>());
      expect(f.code, isNull);
    });
  });

  group('Failure.fromAny', () {
    test('PostgrestException dispatches to fromPostgrest', () {
      const e = PostgrestException(
        message: 'duplicate',
        code: '23505',
      );
      expect(Failure.fromAny(e), isA<ValidationFailure>());
    });

    test('Plain Object becomes NetworkFailure', () {
      final f = Failure.fromAny(StateError('boom'));
      expect(f, isA<NetworkFailure>());
      expect(f.message, contains('boom'));
    });

    test('String error becomes NetworkFailure', () {
      final f = Failure.fromAny('connection refused');
      expect(f, isA<NetworkFailure>());
      expect(f.message, 'connection refused');
    });
  });

  group('Failure.toString debug shape', () {
    test('includes runtimeType + code + message', () {
      const f = NetworkFailure('offline', code: 'OFFLINE');
      expect(f.toString(), 'NetworkFailure(OFFLINE): offline');
    });

    test('handles null code', () {
      const f = ServerFailure('boom');
      expect(f.toString(), 'ServerFailure(null): boom');
    });
  });
}
