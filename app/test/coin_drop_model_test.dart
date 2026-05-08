import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/coin_drop.dart';

void main() {
  group('CoinDrop', () {
    test('parses active drop rows and calculates remaining slots', () {
      final drop = CoinDrop.fromJson({
        'id': 'drop-1',
        'room_id': 'room-1',
        'reaction': 'fire',
        'reward_coins': 50,
        'max_claims': 100,
        'claims_count': 37,
        'ends_at': '2026-05-08T21:00:00.000Z',
      });

      expect(drop.id, 'drop-1');
      expect(drop.roomId, 'room-1');
      expect(drop.reaction, 'fire');
      expect(drop.rewardCoins, 50);
      expect(drop.remainingClaims, 63);
      expect(drop.isFull, isFalse);
    });

    test('clamps remaining claims at zero', () {
      final drop = CoinDrop.fromJson({
        'id': 'drop-2',
        'room_id': 'room-1',
        'ends_at': '2026-05-08T21:00:00.000Z',
        'max_claims': 100,
        'claims_count': 120,
      });

      expect(drop.remainingClaims, 0);
      expect(drop.isFull, isTrue);
    });
  });

  group('CoinDropClaimResult', () {
    test('parses awarded payload', () {
      final result = CoinDropClaimResult.fromJson({
        'claimed': true,
        'coins_awarded': 50,
        'position': 8,
      });

      expect(result.claimed, isTrue);
      expect(result.coinsAwarded, 50);
      expect(result.position, 8);
      expect(result.reason, isNull);
    });

    test('parses declined payload', () {
      final result = CoinDropClaimResult.fromJson({
        'claimed': false,
        'reason': 'drop_full',
      });

      expect(result.claimed, isFalse);
      expect(result.coinsAwarded, 0);
      expect(result.position, 0);
      expect(result.reason, 'drop_full');
    });
  });
}
