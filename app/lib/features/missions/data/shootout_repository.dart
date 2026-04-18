import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class ShootoutResult {
  ShootoutResult({
    required this.outcome,
    required this.gkZone,
    required this.coinsWon,
    required this.isPaid,
    required this.remainingFree,
  });

  final String outcome; // 'goal', 'save', 'miss'
  final int gkZone;
  final int coinsWon;
  final bool isPaid;
  final int remainingFree;

  factory ShootoutResult.fromJson(Map<String, dynamic> json) {
    return ShootoutResult(
      outcome: json['outcome'] as String,
      gkZone: json['gk_zone'] as int,
      coinsWon: json['coins_won'] as int,
      isPaid: json['is_paid'] as bool,
      remainingFree: json['remaining_free'] as int,
    );
  }
}

class ShootoutStats {
  ShootoutStats({
    required this.freeShotsToday,
    required this.totalShotsLifetime,
    required this.totalGoalsLifetime,
  });

  final int freeShotsToday;
  final int totalShotsLifetime;
  final int totalGoalsLifetime;

  factory ShootoutStats.fromJson(Map<String, dynamic> json) {
    return ShootoutStats(
      freeShotsToday: json['free_shots_today'] as int? ?? 0,
      totalShotsLifetime: json['total_shots_lifetime'] as int? ?? 0,
      totalGoalsLifetime: json['total_goals_lifetime'] as int? ?? 0,
    );
  }
}

class ShootoutRepository {
  ShootoutRepository(this._client);
  final SupabaseClient _client;

  Future<ShootoutStats> getStats(String userId) async {
    final response = await _client
        .from('shootout_stats')
        .select('*')
        .eq('user_id', userId)
        .maybeSingle();
    
    if (response == null) return ShootoutStats(freeShotsToday: 5, totalShotsLifetime: 0, totalGoalsLifetime: 0);
    return ShootoutStats.fromJson(response);
  }

  Future<ShootoutResult> kick(int targetZone) async {
    final response = await _client.functions.invoke('shootout-engine', body: {
      'target_zone': targetZone,
    });

    if (response.status != 200) {
      throw Exception('Erreur serveur: ${response.data}');
    }

    return ShootoutResult.fromJson(response.data as Map<String, dynamic>);
  }
}

final shootoutRepositoryProvider = Provider<ShootoutRepository>((ref) {
  return ShootoutRepository(ref.watch(supabaseClientProvider));
});

final shootoutStatsProvider = FutureProvider.family<ShootoutStats, String>((ref, userId) {
  return ref.watch(shootoutRepositoryProvider).getStats(userId);
});
