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
