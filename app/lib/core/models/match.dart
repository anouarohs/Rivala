/// Match domain model — maps 1:1 to the matches table
class RivalaMatch {
  const RivalaMatch({
    required this.id,
    required this.externalId,
    required this.status,
    required this.kickoffAt,
    this.homeTeamNameAr,
    this.homeTeamNameFr,
    this.homeTeamNameEn,
    this.homeTeamId,
    this.awayTeamNameAr,
    this.awayTeamNameFr,
    this.awayTeamNameEn,
    this.awayTeamId,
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
    this.leagueNameAr,
    this.leagueNameFr,
    this.leagueNameEn,
    this.leagueLogo,
    this.apiLeagueId,
    this.metadata,
  });
  factory RivalaMatch.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'scheduled';
    return RivalaMatch(
      id: json['id'] as String,
      externalId: (json['external_id'] ?? '').toString(),
      status: status,
      kickoffAt: DateTime.parse(json['kickoff_at'] as String),
      homeTeamNameAr: json['home_team_name_ar'] as String?,
      homeTeamNameFr: json['home_team_name_fr'] as String?,
      homeTeamNameEn: json['home_team_name_en'] as String?,
      homeTeamId: (json['home_team_id'] as num?)?.toInt(),
      awayTeamNameAr: json['away_team_name_ar'] as String?,
      awayTeamNameFr: json['away_team_name_fr'] as String?,
      awayTeamNameEn: json['away_team_name_en'] as String?,
      awayTeamId: (json['away_team_id'] as num?)?.toInt(),
      homeTeamLogo: json['home_team_logo'] as String?,
      awayTeamLogo: json['away_team_logo'] as String?,
      homeScore: (json['home_score'] as num?)?.toInt(),
      awayScore: (json['away_score'] as num?)?.toInt(),
      homeScoreHt: (json['home_score_ht'] as num?)?.toInt(),
      awayScoreHt: (json['away_score_ht'] as num?)?.toInt(),
      minute: (json['minute'] as num?)?.toInt(),
      venue: json['venue'] as String?,
      isLive: status == 'live',
      isFinished: status == 'finished',
      isFeatured: json['is_featured'] as bool? ?? false,
      isDerby: json['is_derby'] as bool? ?? false,
      leagueNameAr: json['league_name_ar'] as String?,
      leagueNameFr: json['league_name_fr'] as String?,
      leagueNameEn: json['league_name_en'] as String?,
      leagueLogo: json['league_logo'] as String?,
      apiLeagueId: (json['api_league_id'] as num?)?.toInt(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  final String id;
  final String externalId;
  final String status; // scheduled | live | finished | cancelled
  final DateTime kickoffAt;
  final String? homeTeamNameAr;
  final String? homeTeamNameFr;
  final String? homeTeamNameEn;
  final int? homeTeamId;
  final String? awayTeamNameAr;
  final String? awayTeamNameFr;
  final String? awayTeamNameEn;
  final int? awayTeamId;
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
  final String? leagueNameAr;
  final String? leagueNameFr;
  final String? leagueNameEn;
  final String? leagueLogo;
  final int? apiLeagueId;
  final Map<String, dynamic>? metadata;

  // Convenience Getters for UHD UI
  String get homeTeamName =>
      homeTeamNameEn ?? homeTeamNameFr ?? homeTeamNameAr ?? 'Unknown';
  String get awayTeamName =>
      awayTeamNameEn ?? awayTeamNameFr ?? awayTeamNameAr ?? 'Unknown';
  String get leagueName =>
      leagueNameEn ?? leagueNameFr ?? leagueNameAr ?? 'Unknown';

  RivalaMatch copyWith({
    int? homeScore,
    int? awayScore,
    int? minute,
    String? status,
  }) {
    final s = status ?? this.status;
    return RivalaMatch(
      id: id,
      externalId: externalId,
      status: s,
      kickoffAt: kickoffAt,
      homeTeamNameAr: homeTeamNameAr,
      homeTeamNameFr: homeTeamNameFr,
      homeTeamNameEn: homeTeamNameEn,
      homeTeamId: homeTeamId,
      awayTeamNameAr: awayTeamNameAr,
      awayTeamNameFr: awayTeamNameFr,
      awayTeamNameEn: awayTeamNameEn,
      awayTeamId: awayTeamId,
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
      leagueNameAr: leagueNameAr,
      leagueNameFr: leagueNameFr,
      leagueNameEn: leagueNameEn,
      leagueLogo: leagueLogo,
      apiLeagueId: apiLeagueId,
    );
  }
}

