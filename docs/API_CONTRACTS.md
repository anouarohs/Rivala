# API Contracts

Last synced: 2026-04-23

## Overview

Rivala uses three API layers:

1. Supabase table access from the mobile app and web
2. Supabase Edge Functions for business logic
3. external providers such as API-Football, Stripe, Groq, Firebase, and Mistral

## Supabase table access

### Example: get current profile

```ts
const { data, error } = await supabase
  .from('profiles')
  .select('*')
  .eq('id', userId)
  .single()
```

### Example: get prediction history

```ts
const { data, error } = await supabase
  .from('predictions')
  .select(`
    id,
    match_id,
    pick_type,
    pick_value,
    stake_coins,
    potential_reward,
    status,
    created_at
  `)
  .eq('user_id', userId)
  .order('created_at', { ascending: false })
```

## Edge Functions

Default security posture:

- client/user functions require a Supabase user JWT
- cron/admin functions require either the service-role JWT or a founder profile JWT
- `stripe-webhook` is the only function intentionally configured without Supabase JWT verification because Stripe verifies through its webhook signature

### `submit-prediction`

Purpose:

- validate auth
- validate prediction lock
- validate funds
- debit coins through RPC
- insert prediction
- append `coin_transactions`
- consume booster inventory only after debit, prediction, and ledger writes are durable

Typical response shape:

```json
{
  "prediction": {
    "id": "uuid",
    "match_id": "uuid",
    "pick_type": "1x2",
    "status": "pending"
  }
}
```

Error response shape (since S70 Pass B.3):

```json
{
  "error": {
    "code": "MATCH_LOCKED",
    "details": { "lock_minutes": 5 }
  }
}
```

The server never localizes error copy — `code` is a stable `SCREAMING_SNAKE_CASE` identifier and the client looks up `errors.prediction.$code` in the active locale bundle. `details` is an optional flat map the client interpolates into the localized string via `easy_localization` `tr(namedArgs: ...)` (`{min}`, `{max}`, `{lock_minutes}`, etc.).

Error codes + HTTP status returned by `submit-prediction`:

| Code | HTTP | When |
| --- | --- | --- |
| `METHOD_NOT_ALLOWED` | 405 | request verb not POST |
| `RATE_LIMIT_EXCEEDED` | 429 | per-user request rate exceeded; details include `retry_after` (seconds) |
| `INVALID_JSON` | 400 | body is not valid JSON |
| `MATCH_ID_REQUIRED` | 400 | `match_id` missing |
| `INVALID_PICK_TYPE` | 400 | `pick_type` not in the whitelist; details include the accepted values |
| `INVALID_STAKE` | 400 | `stake_coins` out of range; details include `min`, `max` |
| `PICK_VALUE_INVALID` | 400 | `pick_value` payload shape does not match `pick_type`; details describe the expected field |
| `BOOSTER_NOT_FOUND` | 404 | `inventory_item_id` does not belong to the caller |
| `BOOSTER_WRONG_TYPE` | 400 | inventory item is not a booster |
| `MATCH_NOT_FOUND` | 404 | match row missing |
| `MATCH_CLOSED` | 409 | match `status` is not `scheduled`/`ns` |
| `MATCH_LOCKED` | 409 | kickoff is within the lock window; details include `lock_minutes` |
| `INSUFFICIENT_COINS` | 409 | profile balance < stake + booster cost |
| `DUPLICATE_PREDICTION` | 409 | user already has a matching active pick for the match |
| `PREDICTION_WRITE_FAILED` | 500 | database write failed after debit |
| `LEDGER_WRITE_FAILED` | 500 | `coin_transactions` insert failed |
| `BOOSTER_CONSUME_FAILED` | 500 | booster quantity decrement failed |
| `INTERNAL_ERROR` | 500 | unexpected server error (generic fallback) |
| `UNKNOWN` | — | client-only fallback when the server returns a legacy plain-string error |

Legacy envelope `{ "error": "<plain string>" }` is still tolerated by the Dart client (`PredictionException.fromServerError`) so other Edge Functions that have not migrated yet continue to surface a generic message.

### `settle-predictions`

Purpose:

- require service-role/founder authorization
- settle finished pending predictions
- apply XP rewards
- update `recent_form`
- send localized push notifications
- refund abandoned predictions through RPC cleanup

Typical response shape:

```json
{
  "ok": true,
  "processed": 42,
  "refunded": 3,
  "results": [
    {
      "prediction_id": "uuid",
      "status": "won",
      "win": true
    }
  ]
}
```

### `send-push-notification`

Purpose:

- require service-role/founder authorization
- send localized FCM payloads through Firebase HTTP v1

### `sync-fixtures` / `sync-live-scores`

Purpose:

- require service-role/founder authorization
- sync fixtures/live score state from API-Football
- record quota usage and live goal events where applicable

### `compute-rival-alerts`

Purpose:

- require service-role/founder authorization
- find streak/rival alert candidates
- call `send-push-notification` through the service role

### `stripe-webhook`

Purpose:

- validate Stripe signature
- activate stand bookings after checkout completion

## External providers

### API-Football

- base URL: `https://v3.football.api-sports.io`
- used by `sync-fixtures` and `sync-live-scores`

### Stripe

- base URL: `https://api.stripe.com/v1`
- repo-truth web flow creates a Checkout Session, not a Payment Intent

Checkout path:

- `web/src/app/api/checkout/route.ts`

### Groq

- used by `supabase/functions/ia-analyst/index.ts`

### Firebase Cloud Messaging

- used by `send-push-notification`

### Mistral

- used by `moderate-message`

## Realtime contracts

### Match updates

The app subscribes to match changes through Supabase Realtime streams on `matches`.

### Notifications

The app subscribes to `notifications` rows for the current user and computes unread count locally.

### Chat

Room screens subscribe to `chat_messages` inserts and related presence/realtime events.

## Error handling

Business-rule errors from Edge Functions are surfaced as string payloads such as:

- insufficient funds
- match already locked
- duplicate prediction
- generic backend failure

The exact user-facing copy should be handled in app localization, not hardcoded in this document.
