enum H2HResult { win, draw, loss }

class MatchH2H {
  const MatchH2H({
    required this.homeWins,
    required this.awayWins,
    required this.draws,
    required this.avgGoals,
    required this.lastHistory,
  });

  final int homeWins;
  final int awayWins;
  final int draws;
  final double avgGoals;
  final List<H2HResult> lastHistory;

  int get totalMatches => homeWins + awayWins + draws;

  double get homeWinRate => totalMatches == 0 ? 0 : homeWins / totalMatches;
  double get awayWinRate => totalMatches == 0 ? 0 : awayWins / totalMatches;
  double get drawRate => totalMatches == 0 ? 0 : draws / totalMatches;
}

