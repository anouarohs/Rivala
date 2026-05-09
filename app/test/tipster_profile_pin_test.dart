import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/tipster_profile_pin.dart';

void main() {
  group('ProfilePinContentType', () {
    test('fromString tolerates unknown / null', () {
      expect(
        ProfilePinContentType.fromString('pick'),
        ProfilePinContentType.pick,
      );
      expect(
        ProfilePinContentType.fromString('stat'),
        ProfilePinContentType.stat,
      );
      expect(
        ProfilePinContentType.fromString('quote'),
        ProfilePinContentType.quote,
      );
      expect(
        ProfilePinContentType.fromString(null),
        ProfilePinContentType.pick,
      );
      expect(
        ProfilePinContentType.fromString('unknown'),
        ProfilePinContentType.pick,
      );
    });

    test('wire matches the SQL CHECK list', () {
      expect(ProfilePinContentType.pick.wire, 'pick');
      expect(ProfilePinContentType.stat.wire, 'stat');
      expect(ProfilePinContentType.quote.wire, 'quote');
    });
  });

  group('ProfilePinStatKind', () {
    test('every kind has a stable wire value', () {
      const expected = {
        ProfilePinStatKind.winRate30d: 'win_rate_30d',
        ProfilePinStatKind.roi30d: 'roi_30d',
        ProfilePinStatKind.picksCount30d: 'picks_count_30d',
        ProfilePinStatKind.streak: 'streak',
        ProfilePinStatKind.followerCount: 'follower_count',
        ProfilePinStatKind.tipsterLevel: 'tipster_level',
      };
      expected.forEach((kind, wire) {
        expect(kind.wire, wire);
      });
    });

    test('fromString tolerates unknown / null', () {
      expect(
        ProfilePinStatKind.fromString('roi_30d'),
        ProfilePinStatKind.roi30d,
      );
      expect(ProfilePinStatKind.fromString('unknown'), isNull);
      expect(ProfilePinStatKind.fromString(null), isNull);
    });
  });

  group('ProfilePinModerationStatus', () {
    test('default is pending', () {
      expect(
        ProfilePinModerationStatus.fromString(null),
        ProfilePinModerationStatus.pending,
      );
      expect(
        ProfilePinModerationStatus.fromString('unknown'),
        ProfilePinModerationStatus.pending,
      );
    });

    test('approved/rejected roundtrip', () {
      expect(
        ProfilePinModerationStatus.fromString('approved'),
        ProfilePinModerationStatus.approved,
      );
      expect(
        ProfilePinModerationStatus.fromString('rejected'),
        ProfilePinModerationStatus.rejected,
      );
    });
  });

  group('TipsterProfilePin parsing', () {
    test('full roundtrip with quote content', () {
      final pin = TipsterProfilePin.fromJson(const {
        'id': 'p1',
        'tipster_id': 't1',
        'slot_index': 2,
        'content_type': 'quote',
        'content_data': {'text': 'Beat the bookies daily.'},
        'moderation_status': 'pending',
      });
      expect(pin.id, 'p1');
      expect(pin.slotIndex, 2);
      expect(pin.contentType, ProfilePinContentType.quote);
      expect(pin.quoteText, 'Beat the bookies daily.');
      expect(pin.statKind, isNull);
      expect(pin.isPending, isTrue);
      expect(pin.isApproved, isFalse);
    });

    test('stat pin exposes statKind + statValue', () {
      final pin = TipsterProfilePin.fromJson(const {
        'id': 'p2',
        'tipster_id': 't1',
        'slot_index': 1,
        'content_type': 'stat',
        'content_data': {'kind': 'roi_30d', 'value': '+340%'},
        'moderation_status': 'approved',
      });
      expect(pin.statKind, ProfilePinStatKind.roi30d);
      expect(pin.statValue, '+340%');
      expect(pin.quoteText, isNull);
      expect(pin.isApproved, isTrue);
    });

    test('pick pin carries contentId', () {
      final pin = TipsterProfilePin.fromJson(const {
        'id': 'p3',
        'tipster_id': 't1',
        'slot_index': 3,
        'content_type': 'pick',
        'content_id': 'pred-9',
        'content_data': <String, dynamic>{},
        'moderation_status': 'approved',
      });
      expect(pin.contentType, ProfilePinContentType.pick);
      expect(pin.contentId, 'pred-9');
    });

    test('missing content_data falls back to empty map', () {
      final pin = TipsterProfilePin.fromJson(const {
        'id': 'p4',
        'tipster_id': 't1',
        'slot_index': 1,
        'content_type': 'pick',
      });
      expect(pin.contentData, const <String, dynamic>{});
    });
  });

  group('ProfilePinResult.fromJson', () {
    test('success — fresh insert', () {
      final r = ProfilePinResult.fromJson(const {
        'success': true,
        'pin_id': 'p1',
        'slot_index': 1,
        'content_type': 'pick',
        'moderation_status': 'approved',
        'replaced': false,
      });
      expect(r.success, isTrue);
      expect(r.replaced, isFalse);
      expect(r.contentType, ProfilePinContentType.pick);
      expect(r.moderationStatus, ProfilePinModerationStatus.approved);
    });

    test('success — replace', () {
      final r = ProfilePinResult.fromJson(const {
        'success': true,
        'pin_id': 'p1',
        'slot_index': 2,
        'content_type': 'quote',
        'moderation_status': 'pending',
        'replaced': true,
      });
      expect(r.replaced, isTrue);
      expect(r.moderationStatus, ProfilePinModerationStatus.pending);
    });

    test('error QUOTE_TOO_LONG carries max', () {
      final r = ProfilePinResult.fromJson(const {
        'success': false,
        'code': 'QUOTE_TOO_LONG',
        'max': 80,
      });
      expect(r.success, isFalse);
      expect(r.errorCode, 'QUOTE_TOO_LONG');
      expect(r.maxLength, 80);
    });

    test('every documented error code roundtrips', () {
      for (final code in const [
        'NOT_AUTHENTICATED',
        'INVALID_SLOT',
        'INVALID_CONTENT_TYPE',
        'NOT_A_TIPSTER',
        'TIPSTER_INACTIVE',
        'PICK_ID_REQUIRED',
        'PICK_NOT_FOUND',
        'PICK_NOT_OWNER',
        'PICK_NOT_WON',
        'STAT_KIND_REQUIRED',
        'STAT_KIND_INVALID',
        'QUOTE_EMPTY',
        'INVALID_ORDER_LENGTH',
        'INVALID_ORDER_VALUE',
        'DUPLICATE_ORDER_VALUES',
      ]) {
        final r = ProfilePinResult.fromJson({'success': false, 'code': code});
        expect(r.success, isFalse, reason: '$code should fail');
        expect(r.errorCode, code);
      }
    });
  });
}
