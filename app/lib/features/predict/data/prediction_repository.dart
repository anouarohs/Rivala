import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rivala/core/models/prediction.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

// ─── Repository ───────────────────────────────────────────────────────────────

class PredictionRepository {
  PredictionRepository(this._client);

  final SupabaseClient _client;

  /// Submit a pick via Edge Function (atomic coin debit + UNIQUE guard).
  /// Throws [PredictionException] on business rule violations.
  Future<Prediction> submitPrediction({
    required String matchId,
    required String pickType,
    required Map<String, dynamic> pickValue,
    required int stakeCoins,
    String? inventoryItemId, // [P11] Optional: item from user inventory
  }) async {
    try {
      final result = await _client.functions.invoke(
        'submit-prediction',
        body: {
          'match_id': matchId,
          'pick_type': pickType,
          'pick_value': pickValue,
          'stake_coins': stakeCoins,
          'inventory_item_id': inventoryItemId,
        },
      );

      final data = result.data as Map<String, dynamic>;
      if (data['error'] != null) {
        throw PredictionException(data['error'] as String);
      }
      return Prediction.fromJson(data['prediction'] as Map<String, dynamic>);
    } on FunctionException catch (e) {
      final body = e.details as Map<String, dynamic>?;
      throw PredictionException(
          body?['error'] as String? ?? 'Erreur lors de la prédiction');
    }
  }

  /// All picks by current user for a given match.
  Future<List<Prediction>> getMyPicksForMatch(String matchId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _client
        .from('predictions')
        .select()
        .eq('match_id', matchId)
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((r) => Prediction.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Coin wallet balance for current user.
  Future<int> getCoinBalance() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return 0;

    final response = await _client
        .from('profiles')
        .select('coins_balance')
        .eq('id', userId)
        .maybeSingle();

    return (response?['coins_balance'] as int?) ?? 0;
  }

  /// Realtime stream for coin balance.
  Stream<int> watchCoinBalance() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Stream.value(0);

    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((rows) => (rows as List).isEmpty ? 0 : ((rows as List).first['coins_balance'] as int? ?? 0));
  }

  /// [P12] Trigger social sharing activity in backend
  Future<void> trackShareActivity() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    
    await _client.rpc('track_share_activity', params: {'p_user_id': userId});
  }
}

// ─── Exception ────────────────────────────────────────────────────────────────

class PredictionException implements Exception {
  PredictionException(this.message);
  final String message;

  @override
  String toString() => message;
}

// ─── Providers ────────────────────────────────────────────────────────────────

final predictionRepositoryProvider = Provider<PredictionRepository>((ref) {
  return PredictionRepository(ref.watch(supabaseClientProvider));
});

/// My picks for a match (one-shot, invalidated after submit).
final myPicksForMatchProvider =
    FutureProvider.family<List<Prediction>, String>((ref, matchId) {
  return ref.watch(predictionRepositoryProvider).getMyPicksForMatch(matchId);
});

/// Coin balance (one-shot, invalidated after submit).
final coinBalanceProvider = FutureProvider<int>((ref) {
  return ref.watch(predictionRepositoryProvider).getCoinBalance();
});

/// Realtime coin balance stream.
final watchCoinBalanceProvider = StreamProvider<int>((ref) {
  return ref.watch(predictionRepositoryProvider).watchCoinBalance();
});

// ─── Submit notifier ──────────────────────────────────────────────────────────

/// State for the prediction submission.
class PredictionSubmitState {
  const PredictionSubmitState({
    this.isLoading = false,
    this.error,
    this.submitted,
  });

  final bool isLoading;
  final String? error;
  final Prediction? submitted;

  bool get hasError => error != null;
  bool get isSuccess => submitted != null;

  PredictionSubmitState copyWith({
    bool? isLoading,
    String? error,
    Prediction? submitted,
  }) {
    return PredictionSubmitState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      submitted: submitted ?? this.submitted,
    );
  }
}

class PredictionSubmitNotifier
    extends StateNotifier<PredictionSubmitState> {
  PredictionSubmitNotifier(this._repo) : super(const PredictionSubmitState());

  final PredictionRepository _repo;

  Future<bool> submit({
    required String matchId,
    required String pickType,
    required Map<String, dynamic> pickValue,
    required int stakeCoins,
    String? inventoryItemId,
  }) async {
    state = const PredictionSubmitState(isLoading: true);
    try {
      final prediction = await _repo.submitPrediction(
        matchId: matchId,
        pickType: pickType,
        pickValue: pickValue,
        stakeCoins: stakeCoins,
        inventoryItemId: inventoryItemId,
      );
      state = PredictionSubmitState(submitted: prediction);
      return true;
    } on PredictionException catch (e) {
      state = PredictionSubmitState(error: e.message);
      return false;
    } catch (e) {
      state = PredictionSubmitState(error: 'common.error_generic'.tr());
      return false;
    }
  }

  void reset() => state = const PredictionSubmitState();
}

final predictionSubmitProvider = StateNotifierProvider.autoDispose<
    PredictionSubmitNotifier, PredictionSubmitState>((ref) {
  return PredictionSubmitNotifier(ref.watch(predictionRepositoryProvider));
});
