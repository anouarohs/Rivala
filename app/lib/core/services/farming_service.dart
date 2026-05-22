import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// v17 DE-011 / Phase 1.1 — HomeFarmChip backend service.
///
/// Mirror of `profiles.farm_started_at` + claim/start RPCs. UI components
/// read [farmingStateProvider] which streams a [FarmingState] every second
/// while a cycle is running so the countdown stays accurate.
///
/// Lifecycle:
///   IDLE      → user taps "Start farming" → [start]
///   FARMING   → 24h countdown ticks down to 0
///   READY     → claim CTA pulses → user taps → [claim]
///   IDLE      → loop
///
/// All authoritative state lives server-side. The client only displays the
/// computed remaining seconds based on `started_at + cycle_seconds - NOW()`.
class FarmingService {
  FarmingService(this._ref);
  final Ref _ref;

  static const Duration _cycle = Duration(hours: 24);

  /// Reads the current farm_started_at timestamp from profiles.
  Future<DateTime?> loadStartedAt() async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await client
        .from('profiles')
        .select('farm_started_at')
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    final ts = row['farm_started_at'];
    if (ts is String) return DateTime.tryParse(ts)?.toLocal();
    return null;
  }

  /// Calls the start_farming RPC.
  Future<void> start() async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('not_authenticated');
    await client.rpc<void>('start_farming', params: {'p_user_id': userId});
  }

  /// Calls the claim_farming RPC. Returns the awarded reward int.
  /// Throws [FarmingException] for predictable error states.
  Future<FarmingClaim> claim() async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw StateError('not_authenticated');
    try {
      final response = await client.rpc<dynamic>(
        'claim_farming',
        params: {'p_user_id': userId},
      );
      if (response is Map) {
        final reward = (response['reward'] as num?)?.toInt() ?? 0;
        final multiplier = (response['multiplier'] as num?)?.toDouble() ?? 1.0;
        final streak = (response['streak_days'] as num?)?.toInt() ?? 0;
        return FarmingClaim(
          reward: reward,
          multiplier: multiplier,
          streakDays: streak,
        );
      }
      throw const FarmingException('unexpected_response');
    } on Object catch (e) {
      final msg = e.toString();
      if (msg.contains('FARMING_NOT_STARTED')) {
        throw const FarmingException('not_started');
      }
      if (msg.contains('FARMING_NOT_READY')) {
        throw const FarmingException('not_ready');
      }
      rethrow;
    }
  }

  /// Computes the current state from a server-loaded started_at timestamp.
  FarmingState computeState(DateTime? startedAt, [DateTime? now]) {
    final at = now ?? DateTime.now();
    if (startedAt == null) return const FarmingState.idle();
    final endsAt = startedAt.add(_cycle);
    if (endsAt.isAfter(at)) {
      final remaining = endsAt.difference(at);
      return FarmingState.farming(
        startedAt: startedAt,
        endsAt: endsAt,
        remaining: remaining,
      );
    }
    return FarmingState.ready(
      startedAt: startedAt,
      endsAt: endsAt,
    );
  }
}

class FarmingException implements Exception {
  const FarmingException(this.code);
  final String code;
  @override
  String toString() => 'FarmingException($code)';
}

class FarmingClaim {
  const FarmingClaim({
    required this.reward,
    required this.multiplier,
    required this.streakDays,
  });
  final int reward;
  final double multiplier;
  final int streakDays;
}

/// Discriminated farming state for UI consumption.
sealed class FarmingState {
  const FarmingState();
  const factory FarmingState.idle() = FarmingIdle;
  const factory FarmingState.farming({
    required DateTime startedAt,
    required DateTime endsAt,
    required Duration remaining,
  }) = FarmingFarming;
  const factory FarmingState.ready({
    required DateTime startedAt,
    required DateTime endsAt,
  }) = FarmingReady;
}

final class FarmingIdle extends FarmingState {
  const FarmingIdle();
}

final class FarmingFarming extends FarmingState {
  const FarmingFarming({
    required this.startedAt,
    required this.endsAt,
    required this.remaining,
  });
  final DateTime startedAt;
  final DateTime endsAt;
  final Duration remaining;
}

final class FarmingReady extends FarmingState {
  const FarmingReady({required this.startedAt, required this.endsAt});
  final DateTime startedAt;
  final DateTime endsAt;
}

final farmingServiceProvider = Provider<FarmingService>((ref) {
  return FarmingService(ref);
});

/// Streams the current FarmingState. Polls the DB every 60s for cross-tab
/// sync; ticks every second locally for the countdown precision.
final farmingStateProvider =
    StreamProvider.autoDispose<FarmingState>((ref) async* {
  final svc = ref.read(farmingServiceProvider);
  var startedAt = await svc.loadStartedAt();
  yield svc.computeState(startedAt);

  // Light cross-tab refresh: every 60s, re-read DB. In between, tick locally.
  var lastDbReload = DateTime.now();
  while (true) {
    await Future<void>.delayed(const Duration(seconds: 1));
    final now = DateTime.now();
    if (now.difference(lastDbReload) > const Duration(seconds: 60)) {
      startedAt = await svc.loadStartedAt();
      lastDbReload = now;
    }
    yield svc.computeState(startedAt, now);
  }
});
