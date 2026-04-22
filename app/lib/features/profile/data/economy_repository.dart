import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// EconomyRepository: Handles financial transactions and rewards (P62 Ground Truth)
class EconomyRepository {
  EconomyRepository(this._client);
  final SupabaseClient _client;

  /// Claims the daily login bonus via Supabase RPC
  /// Returns a map with {success, amount, new_balance} or {success, message}
  Future<Map<String, dynamic>> claimDailyBonus(String userId) async {
    try {
      final response = await _client.rpc<Map<String, dynamic>>('claim_daily_bonus', params: {
        'u_id': userId,
      },);
      return Map<String, dynamic>.from(response as Map);
    } on Exception catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Purchase a Streak Shield via Supabase RPC
  /// Returns a map with {success, new_shield_count, new_balance}
  Future<Map<String, dynamic>> buyStreakShield(String userId) async {
    try {
      final response = await _client.rpc<Map<String, dynamic>>('buy_streak_shield', params: {
        'u_id': userId,
      },);
      return Map<String, dynamic>.from(response as Map);
    } on Exception catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

/// Global provider for EconomyRepository
final economyRepositoryProvider = Provider<EconomyRepository>((ref) {
  return EconomyRepository(ref.watch(supabaseClientProvider));
});

