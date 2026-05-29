import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';

void main() {
  group('MiningDashboard computed getters', () {
    test('halvingProgress = completed / period, clamped 0..1', () {
      const d = MiningDashboard(
        networkBoost: 1,
        confirmedReferrals: 0,
        currentEpoch: 0,
        blocksToNextHalving: 250000,
        halvingPeriod: 1000000,
        currentGenesisReward: 50,
        nextGenesisReward: 25,
        totalBlocksMined: 750000,
      );
      // 1_000_000 - 250_000 = 750_000 completed / 1_000_000 = 0.75
      expect(d.halvingProgress, closeTo(0.75, 1e-9));
    });

    test('halvingProgress clamps to 0 when period is 0 (guard)', () {
      const d = MiningDashboard(
        networkBoost: 1,
        confirmedReferrals: 0,
        currentEpoch: 0,
        blocksToNextHalving: 0,
        halvingPeriod: 0,
        currentGenesisReward: 50,
        nextGenesisReward: 25,
        totalBlocksMined: 0,
      );
      expect(d.halvingProgress, 0);
    });

    test('hasNetworkBoost true only above 1.000', () {
      const noBoost = MiningDashboard(
        networkBoost: 1,
        confirmedReferrals: 0,
        currentEpoch: 0,
        blocksToNextHalving: 1,
        halvingPeriod: 1,
        currentGenesisReward: 1,
        nextGenesisReward: 1,
        totalBlocksMined: 0,
      );
      const boosted = MiningDashboard(
        networkBoost: 1.3,
        confirmedReferrals: 10,
        currentEpoch: 0,
        blocksToNextHalving: 1,
        halvingPeriod: 1,
        currentGenesisReward: 1,
        nextGenesisReward: 1,
        totalBlocksMined: 0,
      );
      expect(noBoost.hasNetworkBoost, isFalse);
      expect(boosted.hasNetworkBoost, isTrue);
    });

    test('boostPercent rounds the multiplier delta to int percent', () {
      const d = MiningDashboard(
        networkBoost: 1.6, // +60%
        confirmedReferrals: 20,
        currentEpoch: 0,
        blocksToNextHalving: 1,
        halvingPeriod: 1,
        currentGenesisReward: 1,
        nextGenesisReward: 1,
        totalBlocksMined: 0,
      );
      expect(d.boostPercent, 60);
    });

    test('boostPercent handles +3% single referral correctly', () {
      const d = MiningDashboard(
        networkBoost: 1.03,
        confirmedReferrals: 1,
        currentEpoch: 0,
        blocksToNextHalving: 1,
        halvingPeriod: 1,
        currentGenesisReward: 1,
        nextGenesisReward: 1,
        totalBlocksMined: 0,
      );
      expect(d.boostPercent, 3);
    });

    test('empty dashboard is a safe zero-state', () {
      expect(MiningDashboard.empty.networkBoost, 1.0);
      expect(MiningDashboard.empty.hasNetworkBoost, isFalse);
      expect(MiningDashboard.empty.boostPercent, 0);
      expect(MiningDashboard.empty.totalBlocksMined, 0);
    });
  });
}
