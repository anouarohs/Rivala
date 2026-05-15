import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// S75.5 — Search repository.
///
/// Wraps the `search_v1` Postgres FTS RPC. Returns 3 typed result lists.

class SearchTipsterResult {
  const SearchTipsterResult({
    required this.userId,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.countryCode,
    this.winRateLifetime,
    this.followersCount = 0,
    this.isVerified = false,
  });

  factory SearchTipsterResult.fromJson(Map<String, dynamic> json) {
    return SearchTipsterResult(
      userId: json['user_id'] as String,
      username: (json['username'] as String?) ?? '',
      displayName: (json['display_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      countryCode: json['country_code'] as String?,
      winRateLifetime: (json['win_rate_lifetime'] as num?)?.toDouble(),
      followersCount: (json['followers_count'] as num?)?.toInt() ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }

  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? countryCode;
  final double? winRateLifetime;
  final int followersCount;
  final bool isVerified;
}

class SearchMatchResult {
  const SearchMatchResult({
    required this.id,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.status,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    this.kickoffAt,
    this.leagueName,
  });

  factory SearchMatchResult.fromJson(Map<String, dynamic> json) {
    return SearchMatchResult(
      id: json['id'] as String,
      homeTeamName: (json['home_team_name'] as String?) ?? '',
      awayTeamName: (json['away_team_name'] as String?) ?? '',
      homeTeamLogo: json['home_team_logo'] as String?,
      awayTeamLogo: json['away_team_logo'] as String?,
      homeScore: (json['home_score'] as num?)?.toInt(),
      awayScore: (json['away_score'] as num?)?.toInt(),
      status: (json['status'] as String?) ?? 'scheduled',
      kickoffAt: json['kickoff_at'] != null
          ? DateTime.tryParse(json['kickoff_at'] as String)
          : null,
      leagueName: (json['league_name_fr'] as String?) ??
          (json['league_name_en'] as String?),
    );
  }

  final String id;
  final String homeTeamName;
  final String awayTeamName;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final DateTime? kickoffAt;
  final String? leagueName;

  bool get isLive => status == 'live';
}

class SearchUserResult {
  const SearchUserResult({
    required this.userId,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.countryCode,
    this.xp = 0,
    this.division,
  });

  factory SearchUserResult.fromJson(Map<String, dynamic> json) {
    return SearchUserResult(
      userId: json['user_id'] as String,
      username: (json['username'] as String?) ?? '',
      displayName: (json['display_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      countryCode: json['country_code'] as String?,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      division: json['division'] as String?,
    );
  }

  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? countryCode;
  final int xp;
  final String? division;
}

class SearchResults {
  const SearchResults({
    required this.tipsters,
    required this.matches,
    required this.users,
  });

  factory SearchResults.empty() => const SearchResults(
        tipsters: [],
        matches: [],
        users: [],
      );

  final List<SearchTipsterResult> tipsters;
  final List<SearchMatchResult> matches;
  final List<SearchUserResult> users;

  bool get isEmpty => tipsters.isEmpty && matches.isEmpty && users.isEmpty;
}

class SearchRepository {
  SearchRepository(this._client);
  final SupabaseClient _client;

  Future<SearchResults> search(String query, {int limit = 10}) async {
    if (query.trim().length < 2) return SearchResults.empty();
    try {
      final raw = await _client.rpc<dynamic>(
        'search_v1',
        params: {'p_query': query.trim(), 'p_limit': limit},
      );
      if (raw is Map<String, dynamic>) {
        return _parse(raw);
      }
      if (raw is Map) {
        return _parse(raw.cast<String, dynamic>());
      }
      return SearchResults.empty();
    } on Object {
      return SearchResults.empty();
    }
  }

  SearchResults _parse(Map<String, dynamic> json) {
    final tipsters = (json['tipsters'] as List<dynamic>? ?? [])
        .whereType<Map<dynamic, dynamic>>()
        .map((row) => SearchTipsterResult.fromJson(row.cast<String, dynamic>()))
        .toList();
    final matches = (json['matches'] as List<dynamic>? ?? [])
        .whereType<Map<dynamic, dynamic>>()
        .map((row) => SearchMatchResult.fromJson(row.cast<String, dynamic>()))
        .toList();
    final users = (json['users'] as List<dynamic>? ?? [])
        .whereType<Map<dynamic, dynamic>>()
        .map((row) => SearchUserResult.fromJson(row.cast<String, dynamic>()))
        .toList();

    return SearchResults(
      tipsters: tipsters,
      matches: matches,
      users: users,
    );
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(supabaseClientProvider));
});

final searchResultsProvider =
    FutureProvider.family.autoDispose<SearchResults, String>(
  (ref, query) {
    return ref.watch(searchRepositoryProvider).search(query);
  },
);
