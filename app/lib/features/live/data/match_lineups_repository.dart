import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match_lineup.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads the home + away starting lineups for a match from
/// `get_match_lineups_v1`. Public read only (LAW-26 server-as-truth);
/// the client never inserts into `match_lineups` — that's done by the
/// `sync-fixtures` Edge Function as part of the API-Football pull
/// ~30 minutes before kickoff.
class MatchLineupsRepository {
  MatchLineupsRepository(this._client);

  final SupabaseClient _client;

  /// Returns up to 2 lineups (home + away). Empty list when API-
  /// Football hasn't published them yet (typically until 30 min
  /// before kickoff). Never throws — the UI shows an empty state on
  /// any failure so a stale env can't crash the match-detail screen.
  Future<List<MatchLineup>> getLineups(String matchId) async {
    if (matchId.isEmpty) return const <MatchLineup>[];
    try {
      final raw = await _client.rpc<dynamic>(
        'get_match_lineups_v1',
        params: {'p_match_id': matchId},
      );
      if (raw is List) {
        final rows = raw
            .whereType<Map<dynamic, dynamic>>()
            .map((r) => r.cast<String, dynamic>())
            .toList(growable: false);
        return MatchLineup.listFromRows(rows);
      }
      return const <MatchLineup>[];
    } on Object {
      return const <MatchLineup>[];
    }
  }
}

final matchLineupsRepositoryProvider =
    Provider<MatchLineupsRepository>((ref) {
  return MatchLineupsRepository(ref.watch(supabaseClientProvider));
});

/// 0..2 lineups (home + away) for the given match. autoDispose so
/// leaving the screen frees the row state and a refresh re-hits the RPC.
final matchLineupsProvider = FutureProvider.family
    .autoDispose<List<MatchLineup>, String>((ref, matchId) {
  return ref.watch(matchLineupsRepositoryProvider).getLineups(matchId);
});
