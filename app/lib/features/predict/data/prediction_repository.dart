import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/models/amplified_pick.dart';
import 'package:rivala/core/models/prediction.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Repository ───────────────────────────────────────────────────────────────

class PredictionRepository {
  PredictionRepository(this._client);

  final SupabaseClient _client;

  /// Submit a pick via Edge Function (atomic coin debit + UNIQUE guard).
  /// Throws [PredictionException] on business rule violations.
  ///
  /// Error envelope contract (server → client):
  ///   { "error": { "code": "INSUFFICIENT_COINS", "details": { ... } } }
  /// Legacy shape is also tolerated:
  ///   { "error": "some string" }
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
      final Object? errField = data['error'];
      if (errField != null) {
        throw PredictionException.fromServerError(errField);
      }
      return Prediction.fromJson(data['prediction'] as Map<String, dynamic>);
    } on FunctionException catch (e) {
      final body = e.details;
      if (body is Map<String, dynamic>) {
        final Object? errField = body['error'];
        if (errField != null) {
          throw PredictionException.fromServerError(errField);
        }
      }
      throw PredictionException.fromCode('INTERNAL_ERROR');
    }
  }

  /// S120 R2 — rétracte un prono qui vient d'être engagé.
  ///
  /// SPECS §6 : « ENGAGER → check popIn + **Annuler 5 s** → toast ». L'app
  /// n'avait aucun chemin d'annulation : ni RPC, ni fonction Edge, ni
  /// politique DELETE. Le bouton aurait été décoratif.
  ///
  /// Toutes les règles vivent dans `cancel_prediction` (migration 0165) :
  /// propriétaire seul, `pending` seul, fenêtre mesurée sur l'horloge
  /// SERVEUR, match non commencé, aucun booster consommé, remboursement
  /// exact via `credit_coins`. Le client ne fait qu'appeler — il ne
  /// re-vérifie rien, parce qu'une règle d'économie vérifiée côté client
  /// n'est pas une règle.
  ///
  /// Retourne le nombre de coins rendus. Lève [PredictionException] avec le
  /// code renvoyé par le serveur (`UNDO_WINDOW_CLOSED`, `MATCH_STARTED`,
  /// `ALREADY_SETTLED`, `BOOSTER_CONSUMED`…), dont la copie utilisateur vit
  /// sous `errors.prediction.<CODE>`.
  Future<int> cancelPrediction(String predictionId) async {
    final result = await _client.rpc<dynamic>(
      'cancel_prediction',
      params: <String, dynamic>{'p_prediction_id': predictionId},
    );
    if (result is! Map) {
      throw PredictionException.fromCode('INTERNAL_ERROR');
    }
    final map = Map<String, dynamic>.from(result);
    final Object? errField = map['error'];
    if (errField != null) {
      throw PredictionException.fromServerError(errField);
    }
    return (map['refunded'] as num?)?.toInt() ?? 0;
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

  /// Recent pick history for the authenticated user, enriched with match data.
  Future<List<Map<String, dynamic>>> getMyPredictionHistory({
    int limit = 50,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const <Map<String, dynamic>>[];

    final response = await _client.from('predictions').select('''
          id,
          user_id,
          match_id,
          pick_type,
          pick_value,
          stake_coins,
          potential_reward,
          created_at,
          settled_at,
          outcome,
          status,
          matches (
            id,
            kickoff_at,
            status,
            home_team_name,
            away_team_name,
            home_team_name_ar,
            home_team_name_fr,
            home_team_name_en,
            away_team_name_ar,
            away_team_name_fr,
            away_team_name_en,
            home_team_logo,
            away_team_logo,
            home_score,
            away_score
          )
        ''').eq('user_id', userId).order('created_at', ascending: false).limit(limit);

    return (response as List<dynamic>)
        .map((row) => Map<String, dynamic>.from(row as Map))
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

    return ((response?['coins_balance'] as num?) ?? 0).toInt();
  }

  /// Realtime stream for coin balance.
  Stream<int> watchCoinBalance() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Stream.value(0);

    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map(
          (rows) => rows.isEmpty
              ? 0
              : ((rows.first['coins_balance'] as num?) ?? 0).toInt(),
        );
  }

  /// [P12] Trigger social sharing activity in backend
  Future<void> trackShareActivity() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.rpc<dynamic>(
      'track_share_activity',
      params: {'p_user_id': userId},
    );
  }

  // ── S73.4 — Sponsored pick amplification ──────────────────────────────

  /// Amplify a public pending prediction for `duration` (LAW-26: server is
  /// the truth on cost / push eligibility). Returns the structured payload
  /// regardless of success — the caller branches on `errorCode` to render
  /// localized snackbars.
  Future<AmplifyPickResult> amplifyPick({
    required String predictionId,
    required AmplifyDuration duration,
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'amplify_pick_v1',
        params: {
          'p_prediction_id': predictionId,
          'p_duration_hours': duration.hours,
        },
      );
      if (raw is Map<String, dynamic>) {
        return AmplifyPickResult.fromJson(raw);
      }
      if (raw is Map) {
        return AmplifyPickResult.fromJson(raw.cast<String, dynamic>());
      }
      return const AmplifyPickResult(
        success: false,
        cost: 0,
        errorCode: 'UNEXPECTED_PAYLOAD',
      );
    } on Object {
      return const AmplifyPickResult(
        success: false,
        cost: 0,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// Fetch the active amplified picks targeting `countryCode` (or
  /// unrestricted) for the Home Featured rail. Returns an empty list on
  /// any failure so the rail simply hides instead of crashing.
  Future<List<AmplifiedPick>> getActiveAmplifiedPicks({
    String? countryCode,
    int limit = 8,
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'get_active_amplified_picks_v1',
        params: {
          'p_country_code': countryCode,
          'p_limit': limit,
        },
      );
      if (raw is List) {
        return raw
            .whereType<Map<dynamic, dynamic>>()
            .map((row) => AmplifiedPick.fromRpc(row.cast<String, dynamic>()))
            .toList(growable: false);
      }
      return const <AmplifiedPick>[];
    } on Object {
      return const <AmplifiedPick>[];
    }
  }

  /// Fire-and-forget impression counter. Errors swallowed.
  Future<void> trackAmplifiedPickImpression(String amplificationId) async {
    try {
      await _client.rpc<dynamic>(
        'track_amplified_pick_impression',
        params: {'p_amplification_id': amplificationId},
      );
    } on Object {
      // Telemetry must never break the rail.
    }
  }

  /// Fire-and-forget tap counter. Errors swallowed.
  Future<void> trackAmplifiedPickTap(String amplificationId) async {
    try {
      await _client.rpc<dynamic>(
        'track_amplified_pick_tap',
        params: {'p_amplification_id': amplificationId},
      );
    } on Object {
      // Telemetry must never break navigation.
    }
  }
}

// ─── Exception ────────────────────────────────────────────────────────────────

/// Thrown by [PredictionRepository.submitPrediction] on any server error.
///
/// Always carries a [code] (from the server's stable enum, or `UNKNOWN` when
/// a legacy string is received) plus optional [details] for interpolation
/// into a localized message. Use [localizedMessage] to render user-facing
/// copy; [rawMessage] is kept for logs/telemetry only.
class PredictionException implements Exception {
  PredictionException({
    required this.code,
    this.details,
    this.rawMessage,
  });

  /// Build from the server's `error` field, which may be a structured
  /// { code, details } map or — for legacy endpoints — a plain string.
  factory PredictionException.fromServerError(Object errField) {
    if (errField is Map) {
      final code = errField['code'];
      final details = errField['details'];
      if (code is String && code.isNotEmpty) {
        return PredictionException(
          code: code,
          details: details is Map<String, dynamic>
              ? details
              : (details is Map ? Map<String, dynamic>.from(details) : null),
        );
      }
    }
    if (errField is String && errField.isNotEmpty) {
      return PredictionException(code: 'UNKNOWN', rawMessage: errField);
    }
    return PredictionException(code: 'UNKNOWN');
  }

  /// Convenience constructor for client-side synthetic errors.
  factory PredictionException.fromCode(
    String code, {
    Map<String, dynamic>? details,
  }) =>
      PredictionException(code: code, details: details);

  final String code;
  final Map<String, dynamic>? details;
  final String? rawMessage;

  /// Stable i18n key under which user-facing copy lives.
  String get translationKey => 'errors.prediction.$code';

  /// Localized, user-facing message. Falls back to a generic message when
  /// no translation is registered for [code].
  String localizedMessage() {
    final key = translationKey;
    final namedArgs = _stringifiedDetails();
    final translated = key.tr(namedArgs: namedArgs);
    if (translated == key) {
      return rawMessage ?? 'common.error_generic'.tr();
    }
    return translated;
  }

  /// [details] stringified so easy_localization's {var} interpolator accepts
  /// them. Null / list values are kept; easy_localization will toString() them.
  Map<String, String> _stringifiedDetails() {
    final d = details;
    if (d == null) return const {};
    return d.map(
      (k, v) => MapEntry(k, v == null ? '' : v.toString()),
    );
  }

  @override
  String toString() => 'PredictionException(code: $code, details: $details)';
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

// S118 — demo wiring: feeds the "mes pronos en cours" rail on Home and the
// full history screen. The fixture keeps the nested `matches` shape the UI
// reads directly, so a flat mock would have crashed the row builder.
final myPredictionHistoryProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.predictionHistoryRows,
    live: () => ref.watch(predictionRepositoryProvider).getMyPredictionHistory(),
  );
});

/// Coin balance (one-shot, invalidated after submit).
final predictionCoinBalanceProvider = FutureProvider<int>((ref) {
  return ref.watch(predictionRepositoryProvider).getCoinBalance();
});

/// Active amplified picks targeting an optional country, used by the Home
/// Featured rail. autoDispose so navigating away frees the row state.
final activeAmplifiedPicksProvider = FutureProvider.family
    .autoDispose<List<AmplifiedPick>, ({String? countryCode, int limit})>(
  (ref, args) {
    // S119 — sans fixtures, `FeaturedPicksRail` rendait `shrink()` : une
    // section de plus qui laissait un blanc sur l'accueil en LOCAL_VIEW.
    return ref.demoData(
      demo: () => DemoFixtures.amplifiedPicks.take(args.limit).toList(),
      live: () => ref.watch(predictionRepositoryProvider).getActiveAmplifiedPicks(
            countryCode: args.countryCode,
            limit: args.limit,
          ),
    );
  },
);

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

class PredictionSubmitNotifier extends StateNotifier<PredictionSubmitState> {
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
      state = PredictionSubmitState(error: e.localizedMessage());
      return false;
    } on Object {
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
