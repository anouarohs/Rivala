/// Match domain model — maps 1:1 to the matches table
class Match {
  const Match({
    required this.id,
    required this.externalId,
    required this.status,
    required this.kickoffAt,
    this.homeTeamName,
    this.awayTeamName,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    this.homeScoreHt,
    this.awayScoreHt,
    this.minute,
    this.venue,
    this.isLive = false,
    this.isFinished = false,
    this.isFeatured = false,
    this.isDerby = false,
    this.leagueName,
    this.leagueLogo,
    this.apiLeagueId,
  });

  final String id;
  final String externalId;
  final String status; // scheduled | live | finished | cancelled
  final DateTime kickoffAt;
  final String? homeTeamName;
  final String? awayTeamName;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final int? homeScoreHt;
  final int? awayScoreHt;
  final int? minute;
  final String? venue;
  final bool isLive;
  final bool isFinished;
  final bool isFeatured;
  final bool isDerby;
  final String? leagueName;
  final String? leagueLogo;
  final int? apiLeagueId;

  factory Match.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'scheduled';
    return Match(
      id: json['id'] as String,
      externalId: json['external_id'] as String? ?? '',
      status: status,
      kickoffAt: DateTime.parse(json['kickoff_at'] as String),
      homeTeamName: json['home_team_name'] as String?,
      awayTeamName: json['away_team_name'] as String?,
      homeTeamLogo: json['home_team_logo'] as String?,
      awayTeamLogo: json['away_team_logo'] as String?,
      homeScore: json['home_score'] as int?,
      awayScore: json['away_score'] as int?,
      homeScoreHt: json['home_score_ht'] as int?,
      awayScoreHt: json['away_score_ht'] as int?,
      minute: json['minute'] as int?,
      venue: json['venue'] as String?,
      isLive: status == 'live',
      isFinished: status == 'finished',
      isFeatured: json['is_featured'] as bool? ?? false,
      isDerby: json['is_derby'] as bool? ?? false,
      leagueName: json['league_name'] as String?,
      leagueLogo: json['league_logo'] as String?,
      apiLeagueId: json['api_league_id'] as int?,
    );
  }

  Match copyWith({
    int? homeScore,
    int? awayScore,
    int? minute,
    String? status,
  }) {
    final s = status ?? this.status;
    return Match(
      id: id,
      externalId: externalId,
      status: s,
      kickoffAt: kickoffAt,
      homeTeamName: homeTeamName,
      awayTeamName: awayTeamName,
      homeTeamLogo: homeTeamLogo,
      awayTeamLogo: awayTeamLogo,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      homeScoreHt: homeScoreHt,
      awayScoreHt: awayScoreHt,
      minute: minute ?? this.minute,
      venue: venue,
      isLive: s == 'live',
      isFinished: s == 'finished',
      isFeatured: isFeatured,
      isDerby: isDerby,
      leagueName: leagueName,
      leagueLogo: leagueLogo,
      apiLeagueId: apiLeagueId,
    );
  }
}
