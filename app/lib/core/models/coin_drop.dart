class CoinDrop {
  const CoinDrop({
    required this.id,
    required this.roomId,
    required this.reaction,
    required this.rewardCoins,
    required this.maxClaims,
    required this.claimsCount,
    required this.endsAt,
  });

  factory CoinDrop.fromJson(Map<String, dynamic> json) {
    return CoinDrop(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      reaction: json['reaction'] as String? ?? 'fire',
      rewardCoins: (json['reward_coins'] as num?)?.toInt() ?? 50,
      maxClaims: (json['max_claims'] as num?)?.toInt() ?? 100,
      claimsCount: (json['claims_count'] as num?)?.toInt() ?? 0,
      endsAt: DateTime.parse(json['ends_at'] as String),
    );
  }

  final String id;
  final String roomId;
  final String reaction;
  final int rewardCoins;
  final int maxClaims;
  final int claimsCount;
  final DateTime endsAt;

  int get remainingClaims => (maxClaims - claimsCount).clamp(0, maxClaims);
  bool get isFull => remainingClaims == 0;
}

class CoinDropClaimResult {
  const CoinDropClaimResult({
    required this.claimed,
    required this.coinsAwarded,
    required this.position,
    this.reason,
  });

  factory CoinDropClaimResult.fromJson(Map<String, dynamic> json) {
    return CoinDropClaimResult(
      claimed: json['claimed'] == true,
      coinsAwarded: (json['coins_awarded'] as num?)?.toInt() ?? 0,
      position: (json['position'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String?,
    );
  }

  final bool claimed;
  final int coinsAwarded;
  final int position;
  final String? reason;
}
