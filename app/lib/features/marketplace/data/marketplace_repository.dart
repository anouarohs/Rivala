import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/models/match.dart';

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) => MarketplaceRepository(ref));

class MarketplaceRepository {
  final Ref _ref;
  MarketplaceRepository(this._ref);

  /// Fetch hot matches for trading (Matches with odds)
  Future<List<RivalaMatch>> getTradeableMatches() async {
    final supabase = _ref.read(supabaseClientProvider);
    final response = await supabase
        .from('matches')
        .select()
        .eq('status', 'scheduled')
        .not('metadata->odds', 'is', null)
        .order('kickoff_at', ascending: true)
        .limit(20);
    
    return (response as List).map((m) => RivalaMatch.fromJson(m as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> buyShares({
    required String matchId,
    required String outcome,
    required int coins,
  }) async {
    final supabase = _ref.read(supabaseClientProvider);
    final response = await supabase.rpc<Map<String, dynamic>>('buy_match_shares', params: {
      'p_match_id': matchId,
      'p_outcome': outcome,
      'p_coins_to_invest': coins,
    });
    return response;
  }

  /// Execute a trade (Sell Shares)
  Future<Map<String, dynamic>> sellShares({
    required String positionId,
  }) async {
    final supabase = _ref.read(supabaseClientProvider);
    final response = await supabase.rpc<Map<String, dynamic>>('sell_match_shares', params: {
      'p_position_id': positionId,
    });
    return response;
  }

  /// Get active position for a match
  Future<Map<String, dynamic>?> getUserPosition(String matchId) async {
    final supabase = _ref.read(supabaseClientProvider);
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    final response = await supabase
        .from('match_positions')
        .select()
        .eq('user_id', user.id)
        .eq('match_id', matchId)
        .eq('is_closed', false)
        .maybeSingle();
    
    return response as Map<String, dynamic>?;
  }

  /// Get market depth (Social volume)
  Future<List<Map<String, dynamic>>> getMarketDepth(String matchId) async {
    final supabase = _ref.read(supabaseClientProvider);
    final response = await supabase
        .from('match_market_depth')
        .select()
        .eq('match_id', matchId);
    
    return List<Map<String, dynamic>>.from(response);
  }

  /// Get closed trade history for user
  Future<List<Map<String, dynamic>>> getTradeHistory() async {
    final supabase = _ref.read(supabaseClientProvider);
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final response = await supabase
        .from('match_positions')
        .select('*, matches(*)')
        .eq('user_id', user.id)
        .eq('is_closed', true)
        .order('closed_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }
}

final userPositionProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, matchId) {
  return ref.watch(marketplaceRepositoryProvider).getUserPosition(matchId);
});

final marketDepthProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, matchId) {
  return ref.watch(marketplaceRepositoryProvider).getMarketDepth(matchId);
});

final tradeHistoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(marketplaceRepositoryProvider).getTradeHistory();
});

final tradeableMatchesProvider = FutureProvider<List<RivalaMatch>>((ref) {
  return ref.watch(marketplaceRepositoryProvider).getTradeableMatches();
});

