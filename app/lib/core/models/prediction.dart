/// Prediction domain model
class Prediction {
  const Prediction({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.pickType,
    required this.pickValue,
    required this.stakeCoins,
    required this.potentialReward,
    required this.createdAt,
    this.settledAt,
    this.outcome,
    this.isPublic = true,
    this.difficultyScore = 0.5,
    this.oddsSnapshot,
  });
  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      matchId: json['match_id'] as String,
      pickType: json['pick_type'] as String? ?? '1x2',
      pickValue: (json['pick_value'] as Map<String, dynamic>?) ?? {},
      stakeCoins: json['stake_coins'] as int? ?? 0,
      // DB column is potential_return in some tables, potential_reward in others
      potentialReward: json['potential_reward'] as int? ??
          json['potential_return'] as int? ??
          0,
      createdAt: DateTime.parse(json['created_at'] as String),
      settledAt: json['settled_at'] != null
          ? DateTime.parse(json['settled_at'] as String)
          : null,
      outcome: json['outcome'] as String?,
      isPublic: json['is_public'] as bool? ?? true,
      difficultyScore: (json['difficulty_score'] as num?)?.toDouble() ?? 0.5,
      oddsSnapshot: json['odds_snapshot'] as Map<String, dynamic>?,
    );
  }

  final String id;
  final String userId;
  final String matchId;
  final String pickType; // 1x2 | over_under_25 | btts | exact_score
  final Map<String, dynamic>
      pickValue; // {side: 'home'} | {side: 'over'} | {score: '2-1'}
  final int stakeCoins;
  final int potentialReward;
  final DateTime createdAt;
  final DateTime? settledAt;
  final String? outcome; // won | lost | void
  final bool isPublic;
  final double difficultyScore;
  final Map<String, dynamic>? oddsSnapshot;
}

/// Valid pick options for 1X2
enum Pick1X2 { home, draw, away }

extension Pick1X2Ext on Pick1X2 {
  String get value {
    switch (this) {
      case Pick1X2.home:
        return 'home';
      case Pick1X2.draw:
        return 'draw';
      case Pick1X2.away:
        return 'away';
    }
  }

  String get label {
    switch (this) {
      case Pick1X2.home:
        return '1';
      case Pick1X2.draw:
        return 'X';
      case Pick1X2.away:
        return '2';
    }
  }
}

