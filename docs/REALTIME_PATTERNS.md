# Rivala — Realtime Patterns Reference (D7.024 / D7.025 / D7.026)

Generated 2026-05-16.

Supabase Realtime exposes three primitives. Each has a different cost
profile and use case; using the wrong one will either burn CPU on the
WAL or leave dropped messages on the floor. This doc is the
authoritative decision tree.

## Decision tree

```
   ┌──────────────────────────────────────┐
   │ Do we need DURABLE persistence       │
   │ (history readable on join, replay,   │
   │ moderation trail) ?                  │
   └──────────────┬───────────────────────┘
                  │
          ┌───────┴────────┐
          │ Yes            │ No
          ▼                ▼
    Pattern A        ┌─────────────────────┐
    postgres_changes │ Is it ephemeral     │
                     │ (typing, presence,  │
                     │ live counter) ?     │
                     └────────┬────────────┘
                              │
                      ┌───────┴────────┐
                      │ Yes            │ No
                      ▼                ▼
                Pattern C       Pattern B
                presence        broadcast
```

## Pattern A — `postgres_changes`

Best for: durable feeds where the row IS the message (chat history,
predictions, picks).

```dart
final channel = supabase.channel('chat:$roomId');
channel.onPostgresChanges(
  event: PostgresChangeEvent.insert,
  schema: 'public',
  table: 'chat_messages',
  filter: PostgresChangeFilter(
    type: PostgresChangeFilterType.eq,
    column: 'room_id',
    value: roomId,
  ),
  callback: (payload) => _appendMessage(payload.newRecord),
);
channel.subscribe();
```

Cost:

- Each subscriber listens to the WAL stream — broadcast happens at
  Postgres level.
- Filters apply server-side, but the matching row is shipped over the
  wire to every subscriber.
- High-fanout channels (1000+ users in a chat room) saturate the
  Realtime gateway quickly.

Use when: chat messages (with persistence), prediction inserts (audit
trail), tipster pin changes.

## Pattern B — `broadcast`

Best for: ephemeral fanout that does NOT need a DB write per event
(typing indicators, coin drops, match goal flashes when the row is
already written by an EF).

```dart
// Listener
final channel = supabase.channel('match:$matchId');
channel.onBroadcast(
  event: 'goal',
  callback: (payload) => _flashGoalCelebration(payload),
);
channel.subscribe();

// Sender (Edge Function side, after writing the durable row)
await supabase.channel('match:$matchId').send(SendEventOptions(
  type: 'broadcast',
  event: 'goal',
  payload: { 'minute': 47, 'team': 'home' },
));
```

Cost:

- Bypasses Postgres replication entirely. Pure WebSocket fanout.
- ~10x cheaper than postgres_changes at scale.
- Trade-off: on a brief reconnect the listener loses any messages
  emitted during the disconnect.

Use when: live match goals (paired with row write in EF), reactions
flash, typing indicator, presence changes.

## Pattern C — `presence`

Best for: who-is-here state. Each subscriber publishes a small JSON
state object; the server reconciles to a single shared map and sends
diffs.

```dart
final channel = supabase.channel('match:$matchId:presence');
channel.onPresenceSync((payload) {
  final state = channel.presenceState();
  setState(() => _viewers = state.values.flatten());
});
channel.subscribe((status, _) {
  if (status == RealtimeSubscribeStatus.subscribed) {
    channel.track({ 'user_id': uid, 'avatar': avatarId });
  }
});
```

Cost:

- Server holds the membership map — small, fast.
- Diff messages only.

Use when: live viewer count on match, "who is in this voice room",
typing-with-name indicators.

## Migration guidelines

1. **Audit existing `postgres_changes` listeners.** Anything where the
   payload is purely for visual-effect (chat reactions, coin drops,
   goal flashes that ALSO trigger a DB write elsewhere) should move
   to `broadcast`.
2. **Never replace a durable feed with broadcast.** Chat history,
   audit logs, picks ledger must stay on `postgres_changes` so
   reconnecting users see the missed events.
3. **One channel per scope.** `match:<id>` for match-scoped events,
   `room:<id>` for chat-scoped events. Subscribers join only the
   channels they need; cross-channel JS objects do NOT leak.

## Benchmarks (target)

Per Supabase Realtime docs:

- `broadcast` : 10k events/sec per channel sustained.
- `postgres_changes` : 1k events/sec per channel sustained.
- `presence` : 500 concurrent presences per channel.

Load test script: `scripts/loadtest/k6_realtime.js` (TBD next sprint).
Target before launch: 1000 concurrent users in a single match channel
without dropped frames.

## Verification checklist

- [ ] Every `channel.subscribe()` call is paired with a
      `channel.unsubscribe()` in the same StatefulWidget's `dispose()`.
- [ ] Riverpod `autoDispose` stream providers cancel the subscription
      on `ref.onDispose()`.
- [ ] Channel name uses a stable scope key (matchId, roomId) — never
      generated per build (would create N channels per session).
- [ ] No more than 5 active channels per device at any time
      (monitored via `channel.subscribe()` log).
