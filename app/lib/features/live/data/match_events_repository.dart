import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MatchEventsRepository {
  MatchEventsRepository(this._client);

  final SupabaseClient _client;

  /// Returns the persisted timeline for a specific match.
  Future<List<MatchEvent>> getMatchEvents(String matchId) async {
    final match = await _fetchMatchTeamIds(matchId);
    final response = await _client
        .from('match_events')
        .select()
        .eq('match_id', matchId)
        .order('minute', ascending: false)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map(
          (row) => MatchEvent.fromJson(
            row as Map<String, dynamic>,
            homeTeamId: match.$1,
            awayTeamId: match.$2,
          ),
        )
        .toList();
  }

  /// Realtime stream of newly inserted goal events for the match detail hub.
  Stream<MatchEvent> watchGoalEvents(RivalaMatch match) {
    // ignore: close_sinks - closed in onCancel after removing the realtime channel.
    final controller = StreamController<MatchEvent>.broadcast();
    final channel = _client
        .channel('match-goals:${match.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'match_events',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'match_id',
            value: match.id,
          ),
          callback: (payload) {
            final row = payload.newRecord;
            if (row['type'] != 'goal') return;
            controller.add(
              MatchEvent.fromJson(
                row,
                homeTeamId: match.homeTeamId,
                awayTeamId: match.awayTeamId,
              ),
            );
          },
        )
        .subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  /// Realtime stream of EVERY new match event (S74.1 LiveTickerBar).
  /// Unlike `watchGoalEvents`, this does NOT filter by type — the
  /// ticker surfaces yellow / red cards, substitutions, VAR checks,
  /// penalties, and goals so a viewer who opens the hub mid-game gets
  /// the same urgency signal a stadium fan does.
  ///
  /// Channel name is distinct from `match-goals:` so the goal-cam
  /// subscription and the ticker subscription coexist on the same
  /// match without colliding on Supabase Realtime.
  Stream<MatchEvent> watchAllEvents(RivalaMatch match) {
    // ignore: close_sinks - closed in onCancel after removing the realtime channel.
    final controller = StreamController<MatchEvent>.broadcast();
    final channel = _client
        .channel('match-ticker:${match.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'match_events',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'match_id',
            value: match.id,
          ),
          callback: (payload) {
            controller.add(
              MatchEvent.fromJson(
                payload.newRecord,
                homeTeamId: match.homeTeamId,
                awayTeamId: match.awayTeamId,
              ),
            );
          },
        )
        .subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<void> touchMatchRoomPresence(
    String matchId, {
    required bool isActive,
  }) async {
    await _client.rpc<void>(
      'touch_match_room_presence_v1',
      params: {
        'p_match_id': matchId,
        'p_is_active': isActive,
      },
    );
  }

  Future<(int?, int?)> _fetchMatchTeamIds(String matchId) async {
    final row = await _client
        .from('matches')
        .select('home_team_id, away_team_id')
        .eq('id', matchId)
        .maybeSingle();

    return (
      (row?['home_team_id'] as num?)?.toInt(),
      (row?['away_team_id'] as num?)?.toInt(),
    );
  }
}

final matchEventsRepositoryProvider = Provider<MatchEventsRepository>((ref) {
  return MatchEventsRepository(ref.watch(supabaseClientProvider));
});

final matchEventsProvider =
    FutureProvider.family<List<MatchEvent>, String>((ref, matchId) {
  return ref.watch(matchEventsRepositoryProvider).getMatchEvents(matchId);
});

/// Realtime stream of every match event for the LiveTickerBar (S74.1)
/// AND the full Timeline (S74.4).
///
/// Merges the initial persisted timeline with new events that arrive
/// via Supabase Realtime so the UI is always up to date without
/// requiring a pull-to-refresh.
final liveMatchEventsProvider =
    StreamProvider.family.autoDispose<List<MatchEvent>, RivalaMatch>((ref, match) {
  final repo = ref.watch(matchEventsRepositoryProvider);

  // ignore: close_sinks - stream closed by autoDispose.
  final controller = StreamController<List<MatchEvent>>();
  final events = <MatchEvent>[];
  final seenIds = <String>{};

  void addEvents(List<MatchEvent> newEvents) {
    var changed = false;
    for (final e in newEvents) {
      if (seenIds.add(e.id)) {
        events.add(e);
        changed = true;
      }
    }
    if (changed) {
      // Sort: newest first (standard for match timeline/ticker)
      events.sort((a, b) {
        final minuteCmp = b.minute.compareTo(a.minute);
        if (minuteCmp != 0) return minuteCmp;
        return b.id.compareTo(a.id); // Tie-breaker
      });
      controller.add(List.from(events));
    }
  }

  // 1. Initial hydration
  repo.getMatchEvents(match.id).then(addEvents);

  // 2. Realtime subscription
  final sub = repo.watchAllEvents(match).listen((event) {
    addEvents([event]);
  });

  ref.onDispose(() {
    sub.cancel();
    controller.close();
  });

  return controller.stream;
});

/// Realtime stream of every match event for the LiveTickerBar (S74.1).
/// autoDispose so leaving the match-detail screen tears down the
/// Supabase channel — Realtime channels are a finite resource on the
/// pool, leaking them would eat into the live-match concurrency budget.
final liveMatchEventsStreamProvider =
    StreamProvider.family.autoDispose<MatchEvent, RivalaMatch>((ref, match) {
  return ref.watch(matchEventsRepositoryProvider).watchAllEvents(match);
});

/// Consolidates static and live match events into a single provider.
/// Uses static data as fallback while the live stream is connecting/hydrating.
final matchEventsEffectiveProvider =
    Provider.family.autoDispose<AsyncValue<List<MatchEvent>>, RivalaMatch>((ref, match) {
  final live = ref.watch(liveMatchEventsProvider(match));
  final base = ref.watch(matchEventsProvider(match.id));

  return live.when(
    data: AsyncValue.data,
    loading: () => base,
    error: (err, stack) => base,
  );
});
