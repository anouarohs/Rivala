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

  /// 0174 — évalue l'échelle d'accueil et crédite les paliers désormais dus.
  ///
  /// Répond à la promesse de la migration `0156`, qui avait supprimé le bonus
  /// d'inscription (« un bonus d'inscription paie l'EXISTENCE d'un compte »)
  /// en annonçant une échelle payée sur des signaux VÉRIFIABLES. Quatre
  /// paliers : profil complété, première prédiction, première victoire, série
  /// de trois jours.
  ///
  /// Sûr à appeler à chaque démarrage : l'idempotence est garantie par la clé
  /// primaire de `onboarding_grants`, côté serveur. Le client ne vérifie rien
  /// et n'a pas à le faire — une règle d'économie vérifiée par le client n'est
  /// pas une règle.
  ///
  /// Retourne `{granted_now, balance, enabled, steps}`. En cas d'échec, rend
  /// `{granted_now: 0}` plutôt que de lever : une échelle indisponible ne doit
  /// jamais empêcher l'app de démarrer.
  Future<Map<String, dynamic>> claimOnboardingSteps() async {
    try {
      final response = await _client.rpc<dynamic>('claim_onboarding_steps');
      if (response is Map) {
        return Map<String, dynamic>.from(response);
      }
      return const <String, dynamic>{'granted_now': 0};
    } on Exception {
      return const <String, dynamic>{'granted_now': 0};
    }
  }

  /// v18.3.25 B11 — doubles today's claimed daily bonus after a watched ad.
  /// Server-capped by ad_daily_bonus_double_cap. Returns
  /// {success, amount, new_balance, total_today} or {success:false, message}.
  Future<Map<String, dynamic>> doubleDailyBonusWithAd(String userId) async {
    try {
      final response = await _client.rpc<Map<String, dynamic>>(
        'double_daily_bonus_with_ad',
        params: {'u_id': userId},
      );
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

