import 'package:flutter_riverpod/flutter_riverpod.dart';

class MatchStats {

  MatchStats({
    required this.homePossession,
    required this.awayPossession,
    required this.homeShots,
    required this.awayShots,
    required this.homeShotsOnTarget,
    required this.awayShotsOnTarget,
    required this.homeAttacks,
    required this.awayAttacks,
    required this.homeDangerousAttacks,
    required this.awayDangerousAttacks,
  });
  final int homePossession;
  final int awayPossession;
  final int homeShots;
  final int awayShots;
  final int homeShotsOnTarget;
  final int awayShotsOnTarget;
  final int homeAttacks;
  final int awayAttacks;
  final int homeDangerousAttacks;
  final int awayDangerousAttacks;
}

class MatchStatsRepository {
  /// Returns detailed stats for a specific match
  Future<MatchStats> getMatchStats(String matchId) async {
    // Mock simulation based on matchId
    final seed = matchId.hashCode;
    return MatchStats(
      homePossession: 50 + (seed % 15) - 7,
      awayPossession: 100 - (50 + (seed % 15) - 7),
      homeShots: 12 + (seed % 5),
      awayShots: 8 + (seed % 7),
      homeShotsOnTarget: 5,
      awayShotsOnTarget: 3,
      homeAttacks: 88,
      awayAttacks: 74,
      homeDangerousAttacks: 42,
      awayDangerousAttacks: 31,
    );
  }
}

final matchStatsRepositoryProvider = Provider<MatchStatsRepository>((ref) {
  return MatchStatsRepository();
});

final matchStatsProvider = FutureProvider.family<MatchStats, String>((ref, matchId) {
  return ref.watch(matchStatsRepositoryProvider).getMatchStats(matchId);
});

