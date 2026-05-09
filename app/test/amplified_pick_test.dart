import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/amplified_pick.dart';

void main() {
  group('AmplifyDuration — server constants mirror', () {
    test('costs match migration 0062', () {
      expect(AmplifyDuration.oneHour.costCoins, 200);
      expect(AmplifyDuration.sixHours.costCoins, 800);
      expect(AmplifyDuration.twentyFourHours.costCoins, 2500);
    });

    test('hours match migration 0062', () {
      expect(AmplifyDuration.oneHour.hours, 1);
      expect(AmplifyDuration.sixHours.hours, 6);
      expect(AmplifyDuration.twentyFourHours.hours, 24);
    });

    test('pushEligible only for 6h+', () {
      expect(AmplifyDuration.oneHour.pushEligible, isFalse);
      expect(AmplifyDuration.sixHours.pushEligible, isTrue);
      expect(AmplifyDuration.twentyFourHours.pushEligible, isTrue);
    });

    test('fromHours tolerates unknown values', () {
      expect(AmplifyDuration.fromHours(1), AmplifyDuration.oneHour);
      expect(AmplifyDuration.fromHours(6), AmplifyDuration.sixHours);
      expect(AmplifyDuration.fromHours(24), AmplifyDuration.twentyFourHours);
      expect(AmplifyDuration.fromHours(2), isNull);
      expect(AmplifyDuration.fromHours(null), isNull);
    });

    test('i18n suffix maps to the SQL CHECK list', () {
      expect(AmplifyDuration.oneHour.i18nSuffix, '1h');
      expect(AmplifyDuration.sixHours.i18nSuffix, '6h');
      expect(AmplifyDuration.twentyFourHours.i18nSuffix, '24h');
    });
  });

  group('AmplifiedPick parsing & helpers', () {
    Map<String, dynamic> sampleRow({
      String duration = '6',
      String? expiresAt,
    }) {
      final until = expiresAt ??
          DateTime.now().add(const Duration(hours: 5)).toUtc().toIso8601String();
      return {
        'amplification_id': 'amp-1',
        'prediction_id': 'pred-1',
        'tipster_id': 'tip-1',
        'tipster_username': 'rachid_picks',
        'tipster_display_name': 'Rachid B.',
        'tipster_avatar_url': null,
        'tipster_country_code': 'MA',
        'tipster_xp': 8200,
        'tipster_level': 10,
        'match_id': 'm-1',
        'match_kickoff_at':
            DateTime.now().add(const Duration(hours: 2)).toUtc().toIso8601String(),
        'match_home_team_name': 'PSG',
        'match_away_team_name': 'Real Madrid',
        'pick_type': '1x2',
        'pick_value': {'value': 'home'},
        'stake_coins': 200,
        'potential_return': 380,
        'duration_hours': int.parse(duration),
        'expires_at': until,
        'push_eligible': true,
      };
    }

    test('full parse roundtrip', () {
      final pick = AmplifiedPick.fromRpc(sampleRow());
      expect(pick.tipsterUsername, 'rachid_picks');
      expect(pick.tipsterDisplayName, 'Rachid B.');
      expect(pick.tipsterCountryCode, 'MA');
      expect(pick.tipsterLevel, 10);
      expect(pick.matchHomeTeamName, 'PSG');
      expect(pick.durationHours, 6);
      expect(pick.pushEligible, isTrue);
    });

    test('missing display_name falls back to username', () {
      final row = sampleRow();
      row['tipster_display_name'] = null;
      final pick = AmplifiedPick.fromRpc(row);
      expect(pick.tipsterDisplayName, 'rachid_picks');
    });

    test('isHotTier only on 24h duration', () {
      final hot =
          AmplifiedPick.fromRpc(sampleRow(duration: '24'));
      expect(hot.isHotTier, isTrue);
      expect(AmplifiedPick.fromRpc(sampleRow()).isHotTier, isFalse);
      expect(AmplifiedPick.fromRpc(sampleRow(duration: '1')).isHotTier, isFalse);
    });

    test('minutesRemaining clamps non-negative and within 24h cap', () {
      final past = AmplifiedPick.fromRpc(
        sampleRow(
          expiresAt: DateTime.now()
              .subtract(const Duration(minutes: 10))
              .toUtc()
              .toIso8601String(),
        ),
      );
      expect(past.minutesRemaining, 0);
      expect(past.isExpiringSoon, isFalse);

      final future = AmplifiedPick.fromRpc(
        sampleRow(
          expiresAt: DateTime.now()
              .add(const Duration(hours: 50))
              .toUtc()
              .toIso8601String(),
        ),
      );
      expect(future.minutesRemaining, lessThanOrEqualTo(24 * 60));
    });

    test('isExpiringSoon true within 5 minutes', () {
      final soon = AmplifiedPick.fromRpc(
        sampleRow(
          expiresAt: DateTime.now()
              .add(const Duration(minutes: 3))
              .toUtc()
              .toIso8601String(),
        ),
      );
      expect(soon.isExpiringSoon, isTrue);
    });
  });

  group('AmplifyPickResult.fromJson', () {
    test('success — fresh window', () {
      final r = AmplifyPickResult.fromJson(const {
        'success': true,
        'amplification_id': 'amp-9',
        'duration_hours': 1,
        'cost': 200,
        'balance_after': 1500,
        'extends': false,
        'push_eligible': false,
      });
      expect(r.success, isTrue);
      expect(r.cost, 200);
      expect(r.durationHours, 1);
      expect(r.extends_, isFalse);
      expect(r.pushEligible, isFalse);
      expect(r.errorCode, isNull);
    });

    test('success — extension of an active window', () {
      final r = AmplifyPickResult.fromJson(const {
        'success': true,
        'amplification_id': 'amp-9',
        'duration_hours': 6,
        'cost': 800,
        'balance_after': 700,
        'extends': true,
        'push_eligible': true,
      });
      expect(r.extends_, isTrue);
      expect(r.pushEligible, isTrue);
    });

    test('error — INSUFFICIENT_COINS carries missing amount', () {
      final r = AmplifyPickResult.fromJson(const {
        'success': false,
        'code': 'INSUFFICIENT_COINS',
        'missing': 80,
        'cost': 200,
      });
      expect(r.success, isFalse);
      expect(r.errorCode, 'INSUFFICIENT_COINS');
      expect(r.missingCoins, 80);
      expect(r.cost, 200);
    });

    test('error — TOO_LATE carries the kickoff timestamp', () {
      final kickoff =
          DateTime.now().add(const Duration(minutes: 4)).toIso8601String();
      final r = AmplifyPickResult.fromJson({
        'success': false,
        'code': 'TOO_LATE',
        'kickoff_at': kickoff,
      });
      expect(r.success, isFalse);
      expect(r.errorCode, 'TOO_LATE');
      expect(r.kickoffAt, isNotNull);
    });

    test('error — NOT_OWNER / NOT_PUBLIC / NOT_PENDING / NOT_A_TIPSTER', () {
      for (final code in [
        'NOT_OWNER',
        'NOT_PUBLIC',
        'PREDICTION_NOT_PENDING',
        'NOT_A_TIPSTER',
        'PREDICTION_NOT_FOUND',
        'NOT_AUTHENTICATED',
        'INVALID_DURATION',
      ]) {
        final r = AmplifyPickResult.fromJson({'success': false, 'code': code});
        expect(r.success, isFalse, reason: '$code should not be success');
        expect(r.errorCode, code, reason: '$code roundtrip');
      }
    });
  });
}
