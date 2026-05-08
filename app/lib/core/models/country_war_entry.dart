class CountryWarEntry {
  const CountryWarEntry({
    required this.rank,
    required this.countryCode,
    required this.points24h,
    required this.delta24h,
    required this.activeUsers,
    this.refreshedAt,
  });

  factory CountryWarEntry.fromJson(Map<String, dynamic> json) {
    return CountryWarEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      countryCode: (json['country_code'] as String? ?? '').toUpperCase(),
      points24h: (json['points_24h'] as num?)?.toInt() ??
          (json['points'] as num?)?.toInt() ??
          0,
      delta24h: (json['delta_24h'] as num?)?.toInt() ?? 0,
      activeUsers: (json['active_users'] as num?)?.toInt() ?? 0,
      refreshedAt: json['refreshed_at'] is String
          ? DateTime.tryParse(json['refreshed_at'] as String)
          : null,
    );
  }

  final int rank;
  final String countryCode;
  final int points24h;
  final int delta24h;
  final int activeUsers;
  final DateTime? refreshedAt;

  String get flag {
    if (countryCode.length != 2) return '';
    return countryCode.replaceAllMapped(
      RegExp('[A-Z]'),
      (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) + 127397),
    );
  }

  bool get isRising => delta24h > 0;
}
