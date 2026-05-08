import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/reaction_boost.dart';

void main() {
  group('ReactionBoost', () {
    test('parses active boost payload with server defaults explicit', () {
      final boost = ReactionBoost.fromJson({
        'id': 'boost-1',
        'room_id': 'room-1',
        'reaction': 'fire',
        'first_reward_coins': 20,
        'regular_reward_coins': 5,
        'max_awards': 50,
        'ends_at': '2026-05-08T22:00:00.000Z',
      });

      expect(boost.id, 'boost-1');
      expect(boost.roomId, 'room-1');
      expect(boost.reaction, 'fire');
      expect(boost.firstRewardCoins, 20);
      expect(boost.regularRewardCoins, 5);
      expect(boost.maxAwards, 50);
      expect(
        boost.endsAt.toUtc().toIso8601String(),
        '2026-05-08T22:00:00.000Z',
      );
    });
  });

  group('ReactionBoostAwardResult', () {
    test('preserves declined award reason', () {
      final result = ReactionBoostAwardResult.fromJson({
        'awarded': false,
        'coins_awarded': 0,
        'position': 0,
        'reason': 'DAILY_CAP_REACHED',
      });

      expect(result.awarded, isFalse);
      expect(result.coinsAwarded, 0);
      expect(result.position, 0);
      expect(result.reason, 'DAILY_CAP_REACHED');
    });

    test('buckets reaction-rush positions for analytics', () {
      expect(
        ReactionBoostAwardResult.fromJson({
          'awarded': true,
          'coins_awarded': 20,
          'position': 1,
        }).positionBucket,
        '1',
      );
      expect(
        ReactionBoostAwardResult.fromJson({
          'awarded': true,
          'coins_awarded': 5,
          'position': 8,
        }).positionBucket,
        '2-10',
      );
      expect(
        ReactionBoostAwardResult.fromJson({
          'awarded': true,
          'coins_awarded': 5,
          'position': 37,
        }).positionBucket,
        '11-50',
      );
    });
  });
}
