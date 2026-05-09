import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/follow_tier.dart';

void main() {
  group('FollowTier — server constants mirror', () {
    test('costs match migration 0060', () {
      expect(FollowTier.free.costCoins, 0);
      expect(FollowTier.notify.costCoins, 100);
      expect(FollowTier.priority.costCoins, 300);
    });

    test('paid tiers run on a 30-day window', () {
      expect(FollowTier.free.durationDays, 0);
      expect(FollowTier.notify.durationDays, 30);
      expect(FollowTier.priority.durationDays, 30);
    });

    test('rank ordering is strict', () {
      expect(FollowTier.priority.rank, greaterThan(FollowTier.notify.rank));
      expect(FollowTier.notify.rank, greaterThan(FollowTier.free.rank));
    });

    test('fromString tolerates unknown / null', () {
      expect(FollowTier.fromString('priority'), FollowTier.priority);
      expect(FollowTier.fromString('notify'), FollowTier.notify);
      expect(FollowTier.fromString('free'), FollowTier.free);
      expect(FollowTier.fromString(null), FollowTier.free);
      expect(FollowTier.fromString('unknown'), FollowTier.free);
    });

    test('wire value matches enum name (must equal the SQL CHECK)', () {
      expect(FollowTier.priority.wire, 'priority');
      expect(FollowTier.notify.wire, 'notify');
      expect(FollowTier.free.wire, 'free');
    });
  });

  group('FollowState', () {
    test('null payload returns the unfollowed baseline', () {
      final state = FollowState.fromJson(null);
      expect(state.isFollowed, isFalse);
      expect(state.tier, FollowTier.free);
      expect(state.activeUntil, isNull);
      expect(state.isPaidActive, isFalse);
      expect(state.daysRemaining, 0);
    });

    test('paid tier with future window is paidActive', () {
      final until = DateTime.now().add(const Duration(days: 12));
      final state = FollowState.fromJson({
        'tier': 'priority',
        'tier_active_until': until.toIso8601String(),
        'total_coins_paid_lifetime': 600,
      });
      expect(state.tier, FollowTier.priority);
      expect(state.isFollowed, isTrue);
      expect(state.isPaidActive, isTrue);
      expect(state.daysRemaining, inInclusiveRange(11, 12));
      expect(state.totalCoinsPaidLifetime, 600);
    });

    test('paid tier with past window is not paidActive', () {
      final until = DateTime.now().subtract(const Duration(days: 1));
      final state = FollowState.fromJson({
        'tier': 'notify',
        'tier_active_until': until.toIso8601String(),
      });
      expect(state.isPaidActive, isFalse);
      expect(state.daysRemaining, 0);
    });

    test('isRenewalOf is true only when same tier and still active', () {
      final state = FollowState(
        tier: FollowTier.priority,
        isFollowed: true,
        activeUntil: DateTime.now().add(const Duration(days: 5)),
      );
      expect(state.isRenewalOf(FollowTier.priority), isTrue);
      expect(state.isRenewalOf(FollowTier.notify), isFalse);

      final expired = FollowState(
        tier: FollowTier.priority,
        isFollowed: true,
        activeUntil: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(expired.isRenewalOf(FollowTier.priority), isFalse);
    });
  });

  group('FollowUpgradeResult.fromJson', () {
    test('success payload', () {
      final result = FollowUpgradeResult.fromJson({
        'success': true,
        'tier': 'priority',
        'tier_active_until':
            DateTime.now().add(const Duration(days: 30)).toIso8601String(),
        'previous_tier': 'free',
        'cost': 300,
        'balance_after': 1700,
        'kickback_amount': 90,
        'is_renewal': false,
      });
      expect(result.success, isTrue);
      expect(result.tier, FollowTier.priority);
      expect(result.previousTier, FollowTier.free);
      expect(result.cost, 300);
      expect(result.balanceAfter, 1700);
      expect(result.kickbackAmount, 90);
      expect(result.isRenewal, isFalse);
      expect(result.errorCode, isNull);
    });

    test('renewal payload', () {
      final result = FollowUpgradeResult.fromJson(const {
        'success': true,
        'tier': 'notify',
        'previous_tier': 'notify',
        'cost': 100,
        'balance_after': 900,
        'kickback_amount': 30,
        'is_renewal': true,
        'was_free': false,
      });
      expect(result.isRenewal, isTrue);
      expect(result.tier, FollowTier.notify);
    });

    test('insufficient coins error', () {
      final result = FollowUpgradeResult.fromJson(const {
        'success': false,
        'code': 'INSUFFICIENT_COINS',
        'missing': 50,
        'cost': 100,
      });
      expect(result.success, isFalse);
      expect(result.errorCode, 'INSUFFICIENT_COINS');
      expect(result.missingCoins, 50);
      expect(result.cost, 100);
    });

    test('cannot follow self error', () {
      final result = FollowUpgradeResult.fromJson(const {
        'success': false,
        'code': 'CANNOT_FOLLOW_SELF',
      });
      expect(result.success, isFalse);
      expect(result.errorCode, 'CANNOT_FOLLOW_SELF');
    });
  });
}
