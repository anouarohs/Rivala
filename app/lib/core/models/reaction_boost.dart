class ReactionBoost {
  const ReactionBoost({
    required this.id,
    required this.roomId,
    required this.reaction,
    required this.firstRewardCoins,
    required this.regularRewardCoins,
    required this.maxAwards,
    required this.endsAt,
  });

  factory ReactionBoost.fromJson(Map<String, dynamic> json) {
    return ReactionBoost(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      reaction: json['reaction'] as String? ?? 'fire',
      firstRewardCoins:
          (json['first_reward_coins'] as num?)?.toInt() ?? 20,
      regularRewardCoins:
          (json['regular_reward_coins'] as num?)?.toInt() ?? 5,
      maxAwards: (json['max_awards'] as num?)?.toInt() ?? 50,
      endsAt: DateTime.parse(json['ends_at'] as String),
    );
  }

  final String id;
  final String roomId;
  final String reaction;
  final int firstRewardCoins;
  final int regularRewardCoins;
  final int maxAwards;
  final DateTime endsAt;
}

class ReactionBoostAwardResult {
  const ReactionBoostAwardResult({
    required this.awarded,
    required this.coinsAwarded,
    required this.position,
    this.reason,
  });

  factory ReactionBoostAwardResult.fromJson(Map<String, dynamic> json) {
    return ReactionBoostAwardResult(
      awarded: json['awarded'] == true,
      coinsAwarded: (json['coins_awarded'] as num?)?.toInt() ?? 0,
      position: (json['position'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String?,
    );
  }

  final bool awarded;
  final int coinsAwarded;
  final int position;
  final String? reason;

  String get positionBucket {
    if (position <= 1) return '1';
    if (position <= 10) return '2-10';
    return '11-50';
  }
}
