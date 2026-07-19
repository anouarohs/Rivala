import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// v18.0.6 — POWER mining service.
///
/// Backend RPCs:
///   • get_power_state(uuid)               → current cycle/slot snapshot
///   • claim_power_slot(uuid, ad_watched)  → credit + ledger + badge
///
/// Cycle: 24h with 3 × 8h slots. Per-slot reward = base × streak × premium × ad.
/// Apple 5.3.4 compliant: virtual coins, no chance, no cashout.
enum PowerStateKind { ready, cooldown, cycleComplete }

class PowerState {
  const PowerState({
    required this.kind,
    required this.slotIndex,
    required this.slotsTotal,
    required this.nextReward,
    required this.streakDays,
    required this.cycleStartedAt,
    required this.cycleEndsAt,
    required this.lastClaimAt,
    required this.nextSlotAt,
    required this.secondsToNext,
  });

  final PowerStateKind kind;
  final int slotIndex;
  final int slotsTotal;
  final int nextReward;
  final int streakDays;
  final DateTime? cycleStartedAt;
  final DateTime cycleEndsAt;
  final DateTime? lastClaimAt;
  final DateTime nextSlotAt;
  final int secondsToNext;

  /// 0.0 → 1.0 progress through the current 8h slot cooldown.
  double cooldownProgress(int slotSeconds) {
    if (kind == PowerStateKind.ready) return 1.0;
    if (slotSeconds <= 0) return 1.0;
    final elapsed = slotSeconds - secondsToNext;
    return (elapsed / slotSeconds).clamp(0.0, 1.0);
  }

  factory PowerState.fromJson(Map<String, dynamic> json) {
    final kindStr = (json['state'] as String?) ?? 'ready';
    return PowerState(
      kind: switch (kindStr) {
        'cycle_complete' => PowerStateKind.cycleComplete,
        'cooldown' => PowerStateKind.cooldown,
        _ => PowerStateKind.ready,
      },
      slotIndex: (json['slot_index'] as num?)?.toInt() ?? 0,
      slotsTotal: (json['slots_total'] as num?)?.toInt() ?? 3,
      // Fallback mirrors the live calibration (0133:25 → [20,40,75]),
      // not the superseded 0117 values — a fallback must not over-promise.
      nextReward: (json['next_reward'] as num?)?.toInt() ?? 20,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      cycleStartedAt: _parseTs(json['cycle_started_at']),
      cycleEndsAt: _parseTs(json['cycle_ends_at']) ?? DateTime.now(),
      lastClaimAt: _parseTs(json['last_claim_at']),
      nextSlotAt: _parseTs(json['next_slot_at']) ?? DateTime.now(),
      secondsToNext: (json['seconds_to_next'] as num?)?.toInt() ?? 0,
    );
  }

  static DateTime? _parseTs(dynamic v) {
    if (v is String) return DateTime.tryParse(v)?.toLocal();
    return null;
  }
}

class PowerClaim {
  const PowerClaim({
    required this.reward,
    required this.baseReward,
    required this.multiplier,
    required this.streakMult,
    required this.premiumMult,
    required this.adMult,
    required this.slotIndex,
    required this.cycleComplete,
    required this.cycleBonus,
    required this.newBalance,
    required this.badgeEarned,
    required this.blockHash,
  });

  final int reward;
  final int baseReward;
  final double multiplier;
  final double streakMult;
  final double premiumMult;
  final double adMult;
  final int slotIndex;
  final bool cycleComplete;
  final int cycleBonus;
  final int newBalance;
  final String? badgeEarned;
  final String? blockHash;

  factory PowerClaim.fromJson(Map<String, dynamic> json) {
    double asD(dynamic v) =>
        (v is num) ? v.toDouble() : double.tryParse('$v') ?? 1.0;
    int asI(dynamic v) =>
        (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;
    return PowerClaim(
      reward: asI(json['reward']),
      baseReward: asI(json['base_reward']),
      multiplier: asD(json['multiplier']),
      streakMult: asD(json['streak_mult']),
      premiumMult: asD(json['premium_mult']),
      adMult: asD(json['ad_mult']),
      slotIndex: asI(json['slot_index']),
      cycleComplete: json['cycle_complete'] == true,
      cycleBonus: asI(json['cycle_bonus']),
      newBalance: asI(json['new_balance']),
      badgeEarned: json['badge_earned'] as String?,
      blockHash: json['block_hash'] as String?,
    );
  }
}

class PowerException implements Exception {
  const PowerException(this.code, [this.secondsRemaining]);
  final String code;
  final int? secondsRemaining;
  @override
  String toString() =>
      'PowerException($code${secondsRemaining != null ? ', $secondsRemaining s' : ''})';
}

class PowerService {
  PowerService(this._ref);
  final Ref _ref;

  Future<PowerState> loadState() async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('not_authenticated');
    final response = await client.rpc<dynamic>(
      'get_power_state',
      params: {'p_user_id': userId},
    );
    if (response is Map<String, dynamic>) {
      return PowerState.fromJson(response);
    }
    if (response is Map) {
      return PowerState.fromJson(Map<String, dynamic>.from(response));
    }
    throw const PowerException('unexpected_response');
  }

  /// Claim the next available POWER slot. [adWatched]=false applies the
  /// skip-ad penalty (~50% of the full reward).
  // S114 (D5) — the default was `true`: every caller silently self-certified
  // an ad view it never showed, and the server paid the full multiplier on
  // that word (0130:260). `false` is the only safe default — a caller must
  // PROVE the view via AdsService.showRewardedFlow() to pass `true`; without
  // it the server applies `power_skip_ad_factor` (0.5, 0117:53) as designed.
  Future<PowerClaim> claim({bool adWatched = false}) async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('not_authenticated');

    try {
      final response = await client.rpc<dynamic>(
        'claim_power_slot',
        params: {'p_user_id': userId, 'p_ad_watched': adWatched},
      );
      if (response is Map<String, dynamic>) {
        return PowerClaim.fromJson(response);
      }
      if (response is Map) {
        return PowerClaim.fromJson(Map<String, dynamic>.from(response));
      }
      throw const PowerException('unexpected_response');
    } on Object catch (e) {
      final msg = e.toString();
      if (msg.contains('POWER_DISABLED')) {
        throw const PowerException('disabled');
      }
      if (msg.contains('POWER_CYCLE_COMPLETE')) {
        throw const PowerException('cycle_complete');
      }
      if (msg.contains('POWER_COOLDOWN')) {
        // Extract remaining seconds if present (format: POWER_COOLDOWN:N seconds)
        final match = RegExp(r'POWER_COOLDOWN:(\d+)').firstMatch(msg);
        final secs = match != null ? int.tryParse(match.group(1) ?? '') : null;
        throw PowerException('cooldown', secs);
      }
      rethrow;
    }
  }
}

final powerServiceProvider = Provider<PowerService>((ref) => PowerService(ref));

/// Streams the current PowerState. Polls the DB on initial load + after each
/// claim. Local UI ticks every second for the countdown precision (handled
/// by the widget itself, not the provider).
final powerStateProvider = FutureProvider.autoDispose<PowerState>((ref) async {
  if (kIsWeb) {
    // Web works fine; this guard is a future-proof in case we add
    // platform-specific behavior here.
  }
  return ref.read(powerServiceProvider).loadState();
});
