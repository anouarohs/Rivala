import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/tipster_profile.dart';
import '../../../core/providers/supabase_provider.dart';

class TipsterRepository {
  TipsterRepository(this._client);

  final SupabaseClient _client;

  /// Fetch tipsters based on various filters.
  /// [filter] can be 'verified', 'top_7d', 'top_30d', 'trending'.
  Future<List<TipsterProfile>> getTipsters({
    required String filter,
    int limit = 20,
  }) async {
    final myId = _client.auth.currentUser?.id;

    dynamic query = _client.from('tipster_profiles').select('''
          *,
          profiles:user_id (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division,
            xp
          )
        ''').eq('is_active', true);

    switch (filter) {
      case 'verified':
        query = query.eq('is_verified', true).order('win_rate_lifetime', ascending: false);
        break;
      case 'top_7d':
        query = query.order('roi_7d', ascending: false);
        break;
      case 'top_30d':
        query = query.order('roi_30d', ascending: false);
        break;
      case 'trending':
        query = query.order('followers_count', ascending: false);
        break;
      default:
        query = query.order('win_rate_lifetime', ascending: false);
    }

    final response = await query.limit(limit);

    // Fetch my follows to compute isFollowedByMe locally
    final myFollows = await _getMyFollowIds();

    return (response as List<dynamic>).map((r) {
      final json = r as Map<String, dynamic>;
      final userId = json['user_id'] as String;
      return TipsterProfile.fromJson(
        json,
        isFollowedByMe: myFollows.contains(userId),
      );
    }).toList();
  }

  /// Fetch leaderboard entries for a specific scope and period.
  Future<List<LeaderboardEntry>> getLeaderboard({
    required String scope,
    String category = 'tipsters',
    int limit = 50,
  }) async {
    final response = await _client
        .from('leaderboard_snapshots')
        .select('''
          rank,
          points,
          win_rate,
          picks_count,
          user_id,
          profiles!inner (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division
          )
        ''')
        .eq('scope', scope)
        .eq('category', category)
        .order('rank', ascending: true)
        .limit(limit);

    return (response as List<dynamic>).map((r) {
      final json = r as Map<String, dynamic>;
      final profile = json['profiles'] as Map<String, dynamic>;
      return LeaderboardEntry.fromJson(
        {
          ...json,
          ...profile,
        },
        json['rank'] as int,
      );
    }).toList();
  }

  /// Follow a tipster using atomic RPC.
  Future<void> followTipster(String tipsterId) async {
    await _client.rpc('follow_tipster', params: {'p_tipster_id': tipsterId});
  }

  /// Unfollow a tipster using atomic RPC.
  Future<void> unfollowTipster(String tipsterId) async {
    await _client.rpc('unfollow_tipster', params: {'p_tipster_id': tipsterId});
  }

  /// Helper to get IDs of tipsters I follow.
  Future<Set<String>> _getMyFollowIds() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return {};

    final response = await _client
        .from('tipster_follows')
        .select('tipster_id')
        .eq('follower_id', userId);

    return (response as List<dynamic>)
        .map((r) => (r as Map<String, dynamic>)['tipster_id'] as String)
        .toSet();
  }

  /// Fetch a specific tipster profile by userId.
  Future<TipsterProfile?> getTipsterProfile(String userId) async {
    final response = await _client
        .from('tipster_profiles')
        .select('''
          *,
          profiles:user_id (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division,
            xp
          )
        ''')
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) return null;

    final myFollows = await _getMyFollowIds();
    return TipsterProfile.fromJson(
      response as Map<String, dynamic>,
      isFollowedByMe: myFollows.contains(userId),
    );
  }
  /// Fetch historical tournament snapshots.
  Future<List<Map<String, dynamic>>> getPastTournaments() async {
    // In a real app, we'd query a table of tournament seasons. 
    // For Beta, we query distinct scopes from snapshots.
    final response = await _client
        .from('leaderboard_snapshots')
        .select('scope, created_at')
        .neq('scope', 'weekly')
        .neq('scope', 'global')
        .order('created_at', ascending: false);

    return (response as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
  }
}

// ─── Providers ────────────────────────────────────────────────────────────────

final tipsterRepositoryProvider = Provider<TipsterRepository>((ref) {
  return TipsterRepository(ref.watch(supabaseClientProvider));
});

final verifiedTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getTipsters(filter: 'verified');
});

final top7dTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getTipsters(filter: 'top_7d');
});

final top30dTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getTipsters(filter: 'top_30d');
});

final trendingTipstersProvider = FutureProvider<List<TipsterProfile>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getTipsters(filter: 'trending');
});

final leaderboardProvider = FutureProvider.family<List<LeaderboardEntry>, String>((ref, scope) {
  return ref.watch(tipsterRepositoryProvider).getLeaderboard(scope: scope);
});

final pastTournamentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(tipsterRepositoryProvider).getPastTournaments();
});
