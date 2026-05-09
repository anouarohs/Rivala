import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match_picks_split.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads the community pick split + the viewer's own side for a given
/// match via `get_match_picks_split_v1`. Errors are swallowed at the
/// boundary — the UI shows an empty state on any failure so a stale
/// env can't crash the match-detail screen.
class MatchPicksSplitRepository {
  MatchPicksSplitRepository(this._client);

  final SupabaseClient _client;

  Future<MatchPicksSplit?> getSplit(
    String matchId, {
    String pickType = '1x2',
  }) async {
    if (matchId.isEmpty) return null;
    try {
      final raw = await _client.rpc<dynamic>(
        'get_match_picks_split_v1',
        params: {
          'p_match_id': matchId,
          'p_pick_type': pickType,
        },
      );
      if (raw is List && raw.isNotEmpty) {
        final first = raw.first;
        if (first is Map<String, dynamic>) {
          return MatchPicksSplit.fromJson(first);
        }
        if (first is Map) {
          return MatchPicksSplit.fromJson(first.cast<String, dynamic>());
        }
      }
      return null;
    } on Object {
      return null;
    }
  }
}

final matchPicksSplitRepositoryProvider =
    Provider<MatchPicksSplitRepository>((ref) {
  return MatchPicksSplitRepository(ref.watch(supabaseClientProvider));
});

/// Community split + viewer's pick for the given match. autoDispose so
/// leaving the screen frees the row state and a refresh re-hits the
/// RPC.
final matchPicksSplitProvider = FutureProvider.family
    .autoDispose<MatchPicksSplit?, String>((ref, matchId) {
  return ref.watch(matchPicksSplitRepositoryProvider).getSplit(matchId);
});
