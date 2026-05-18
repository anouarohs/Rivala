import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

/// v16 CDC-001 / PRC-008 — Client-side mirror of `chat_rate_limit_state`.
///
/// Reads the user's row to expose:
///   - [cooldownEndsAt] : when the next message can be sent
///   - [bypassEndsAt]   : when the active R-Coin bypass window ends
///   - [tier]           : computed cooldown tier (L0/L1/L2/Premium/Stand)
///
/// The Edge Function `send-chat-message` is the single source of truth that
/// updates the table. This service keeps a periodic timer (1s) running while
/// a cooldown or bypass is active so the UI countdown stays accurate without
/// hammering Supabase.
///
/// UI consumes the [chatRateLimitTickerProvider] which emits [ChatRateLimitState]
/// every second when there is something to display, and pauses otherwise.
class ChatRateLimitService {
  ChatRateLimitService(this._ref);
  final Ref _ref;

  /// Loads the current row from Supabase (server clock truth).
  Future<ChatRateLimitState> load() async {
    final client = _ref.read(supabaseClientProvider);
    final userId = client.auth.currentUser?.id;
    if (userId == null) return ChatRateLimitState.empty();

    final row = await client
        .from('chat_rate_limit_state')
        .select('cooldown_until, bypass_until, last_message_at')
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) return ChatRateLimitState.empty();
    return ChatRateLimitState(
      cooldownEndsAt: _parseTs(row['cooldown_until']),
      bypassEndsAt: _parseTs(row['bypass_until']),
      lastMessageAt: _parseTs(row['last_message_at']),
    );
  }

  static DateTime? _parseTs(Object? value) {
    if (value is String) return DateTime.tryParse(value)?.toLocal();
    return null;
  }
}

/// Immutable snapshot of the user's chat cooldown + bypass state.
class ChatRateLimitState {
  const ChatRateLimitState({
    this.cooldownEndsAt,
    this.bypassEndsAt,
    this.lastMessageAt,
  });

  factory ChatRateLimitState.empty() => const ChatRateLimitState();

  final DateTime? cooldownEndsAt;
  final DateTime? bypassEndsAt;
  final DateTime? lastMessageAt;

  /// True when an R-Coin bypass window is currently active.
  bool isBypassActive([DateTime? now]) {
    final at = now ?? DateTime.now();
    return bypassEndsAt != null && bypassEndsAt!.isAfter(at);
  }

  /// True when the user must wait before sending another message.
  /// Bypass overrides cooldown.
  bool isCoolingDown([DateTime? now]) {
    final at = now ?? DateTime.now();
    if (isBypassActive(at)) return false;
    return cooldownEndsAt != null && cooldownEndsAt!.isAfter(at);
  }

  /// Seconds remaining in the active cooldown (0 if not cooling down).
  int cooldownSecondsRemaining([DateTime? now]) {
    final at = now ?? DateTime.now();
    if (!isCoolingDown(at)) return 0;
    return cooldownEndsAt!.difference(at).inSeconds.clamp(0, 86400);
  }

  /// Seconds remaining in the bypass window (0 if no bypass).
  int bypassSecondsRemaining([DateTime? now]) {
    final at = now ?? DateTime.now();
    if (!isBypassActive(at)) return 0;
    return bypassEndsAt!.difference(at).inSeconds.clamp(0, 86400);
  }

  /// True when there is anything for the UI to render (countdown chip).
  bool get hasActiveWindow => isBypassActive() || isCoolingDown();
}

/// Provides the singleton service.
final chatRateLimitServiceProvider = Provider<ChatRateLimitService>((ref) {
  return ChatRateLimitService(ref);
});

/// Streams the current rate-limit state once per second while a window
/// is active. Pauses (yields a single empty state) otherwise to avoid
/// any background work.
///
/// The provider auto-disposes; re-subscribing reloads from Supabase.
final chatRateLimitTickerProvider =
    StreamProvider.autoDispose<ChatRateLimitState>((ref) async* {
  final svc = ref.read(chatRateLimitServiceProvider);
  // Initial load from server clock.
  var snapshot = await svc.load();
  yield snapshot;

  // If neither cooldown nor bypass active, just hold the snapshot.
  while (true) {
    if (!snapshot.hasActiveWindow) {
      // Re-poll Supabase every 30s in case server-side updates happened
      // (e.g. another tab purchased a bypass). Cheap query, single row.
      await Future<void>.delayed(const Duration(seconds: 30));
      snapshot = await svc.load();
      yield snapshot;
      continue;
    }
    // Active window: tick every second so the UI countdown stays precise.
    await Future<void>.delayed(const Duration(seconds: 1));
    yield snapshot; // same snapshot; UI re-renders countdown via DateTime.now().
    if (!snapshot.hasActiveWindow) {
      // Window expired → reload fresh data once.
      snapshot = await svc.load();
      yield snapshot;
    }
  }
});
