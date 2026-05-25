import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/profile/data/referrals_repository.dart';

void main() {
  group('ReferralStats', () {
    test('totalSignups sums confirmed and pending', () {
      const stats = ReferralStats(
        confirmedCount: 7,
        pendingCount: 3,
        lifetimeEarned: 3500,
      );
      expect(stats.totalSignups, 10);
    });

    test('zero stats compose cleanly', () {
      const zero = ReferralStats(
        confirmedCount: 0,
        pendingCount: 0,
        lifetimeEarned: 0,
      );
      expect(zero.totalSignups, 0);
      expect(zero.lifetimeEarned, 0);
    });

    test('large numbers do not overflow int math', () {
      const big = ReferralStats(
        confirmedCount: 1000000,
        pendingCount: 500000,
        lifetimeEarned: 500000000,
      );
      expect(big.totalSignups, 1500000);
      expect(big.lifetimeEarned, 500000000);
    });
  });

  group('TopReferrerRow', () {
    test('display name fallback to username happens at the row level', () {
      const row = TopReferrerRow(
        userId: 'u1',
        username: 'mehdi',
        displayName: '',
        avatarUrl: null,
        confirmedCount: 12,
        totalEarned: 6000,
      );
      // The widget does its own display-name-or-username fallback; the
      // model just carries both fields. Make sure neither is mutated.
      expect(row.username, 'mehdi');
      expect(row.displayName, '');
    });

    test('avatarUrl is nullable and propagates', () {
      const a = TopReferrerRow(
        userId: 'u1',
        username: 'a',
        confirmedCount: 1,
        totalEarned: 500,
      );
      expect(a.avatarUrl, isNull);

      const b = TopReferrerRow(
        userId: 'u2',
        username: 'b',
        avatarUrl: 'https://cdn.example.com/avatars/u2.webp',
        confirmedCount: 2,
        totalEarned: 1000,
      );
      expect(b.avatarUrl, 'https://cdn.example.com/avatars/u2.webp');
    });
  });
}
