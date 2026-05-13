import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live match stats. Mirrors the columns in `match_stats` (migration
/// 0069). xG is stored as a `double` (numeric(4,2) on the wire) so a
/// 0.42 expected-goal half-time figure renders as "0.4 xG".
@immutable
class MatchStats {
  const MatchStats({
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
    this.homeXg = 0,
    this.awayXg = 0,
    this.hasData = true,
    this.updatedAt,
  });

  factory MatchStats.fromJson(Map<String, dynamic> json) {
    return MatchStats(
      homePossession: (json['home_possession'] as num?)?.toInt() ?? 50,
      awayPossession: (json['away_possession'] as num?)?.toInt() ?? 50,
      homeShots: (json['home_shots'] as num?)?.toInt() ?? 0,
      awayShots: (json['away_shots'] as num?)?.toInt() ?? 0,
      homeShotsOnTarget:
          (json['home_shots_on_target'] as num?)?.toInt() ?? 0,
      awayShotsOnTarget:
          (json['away_shots_on_target'] as num?)?.toInt() ?? 0,
      homeAttacks: (json['home_attacks'] as num?)?.toInt() ?? 0,
      awayAttacks: (json['away_attacks'] as num?)?.toInt() ?? 0,
      homeDangerousAttacks:
          (json['home_dangerous_attacks'] as num?)?.toInt() ?? 0,
      awayDangerousAttacks:
          (json['away_dangerous_attacks'] as num?)?.toInt() ?? 0,
      homeXg: ((json['home_xg'] as num?) ?? 0).toDouble(),
      awayXg: ((json['away_xg'] as num?) ?? 0).toDouble(),
      hasData: json['has_data'] != false,
      updatedAt: _tryDate(json['updated_at']),
    );
  }

  /// Deterministic mock used as fallback when the DB has no row yet —
  /// pre-launch, sandbox, golden tests. Same seed-based shape as the
  /// pre-S74.5 implementation so visual regressions stay zero.
  factory MatchStats.mock(String matchId) {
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
      // xG shown as 0.0 in mock so the empty state hint reads as
      // "no live xG yet" rather than a fabricated figure.
      hasData: false,
    );
  }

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
  final double homeXg;
  final double awayXg;

  /// True when the DB had a real row for the match. False when we
  /// fell back to the mock — drives the "Stats arrive at kickoff"
  /// empty-state hint on the widget.
  final bool hasData;
  final DateTime? updatedAt;

  bool get hasXgData => hasData && (homeXg > 0 || awayXg > 0);

  static DateTime? _tryDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is DateTime) return raw.toUtc();
    return null;
  }
}

class MatchStatsRepository {
  MatchStatsRepository(this._client);

  final SupabaseClient _client;

  /// Returns the live match stats. Calls `get_match_stats_v1`; on
  /// any failure / missing row, returns `MatchStats.mock(matchId)`
  /// so the UI can render the visual without a null check at the
  /// callsite.
  Future<MatchStats> getMatchStats(String matchId) async {
    if (matchId.isEmpty) return MatchStats.mock(matchId);
    try {
      final raw = await _client.rpc<dynamic>(
        'get_match_stats_v1',
        params: {'p_match_id': matchId},
      );
      if (raw is List && raw.isNotEmpty) {
        final first = raw.first;
        if (first is Map<String, dynamic>) {
          return MatchStats.fromJson(first);
        }
        if (first is Map) {
          return MatchStats.fromJson(first.cast<String, dynamic>());
        }
      }
      return MatchStats.mock(matchId);
    } on Object {
      return MatchStats.mock(matchId);
    }
  }

  /// Realtime stream of match stats. Useful for updating possession
  /// and xG bars without a pull-to-refresh.
  Stream<MatchStats> watchMatchStats(String matchId) {
    return _client
        .from('match_stats')
        .stream(primaryKey: ['match_id'])
        .eq('match_id', matchId)
        .map((rows) {
          if (rows.isEmpty) return MatchStats.mock(matchId);
          return MatchStats.fromJson(rows.first);
        });
  }
}

final matchStatsRepositoryProvider = Provider<MatchStatsRepository>((ref) {
  return MatchStatsRepository(ref.watch(supabaseClientProvider));
});

final matchStatsProvider =
    FutureProvider.family<MatchStats, String>((ref, matchId) {
  return ref.watch(matchStatsRepositoryProvider).getMatchStats(matchId);
});

final liveMatchStatsProvider =
    StreamProvider.family.autoDispose<MatchStats, String>((ref, matchId) {
  return ref.watch(matchStatsRepositoryProvider).watchMatchStats(matchId);
});

/// Consolidates static and live match stats into a single provider.
/// Uses static data as fallback while the live stream is connecting.
final matchStatsEffectiveProvider =
    Provider.family.autoDispose<AsyncValue<MatchStats>, String>((ref, matchId) {
  final live = ref.watch(liveMatchStatsProvider(matchId));
  final base = ref.watch(matchStatsProvider(matchId));

  return live.when(
    data: AsyncValue.data,
    loading: () => base,
    error: (err, stack) => base,
  );
});
