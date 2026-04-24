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

### `verify-receipt`

Server-side IAP receipt verification for Apple App Store and Google Play. Introduced in S70 Pass D.2. The client NEVER credits coins directly — it hands the platform-issued transaction id / purchase token to this Edge Function, which verifies the receipt with the platform store API and only then calls the `credit_iap_purchase_v1` SECURITY DEFINER RPC.

Purpose:

- validate auth (user id comes from JWT `sub`, never the body)
- look up the claimed SKU in `coin_packs` (must be `is_active = true`)
- verify the receipt server-side
  - **Apple**: JWT-authed GET to App Store Server API v2 `/inApps/v1/transactions/{transactionId}` (ES256 signed with P8 private key; production or sandbox host per `APPLE_STORE_ENV`; bundleId + environment + `inAppOwnershipType=PURCHASED` gated)
  - **Google**: RS256 service-account assertion → OAuth2 access token → GET `/androidpublisher/v3/applications/{packageName}/purchases/products/{productId}/tokens/{purchaseToken}` (`purchaseState=0` / Purchased required)
- enforce that the product id the store returns equals the SKU the client claimed (defeats "bought starter, told server it was legend")
- call `credit_iap_purchase_v1(p_user_id, p_product_sku, p_platform, p_transaction_id, p_receipt_hash)` — the RPC is SECURITY DEFINER, `service_role` only, and idempotent via the existing `purchases.transaction_id UNIQUE` index (LAW-12)

Request body:

```json
{
  "platform": "apple",            // or "google"
  "product_id": "rivala.coins.popular",
  "transaction_id": "2000000123456789",
  "purchase_token": "opaque-google-only",
  "receipt_data": "optional-opaque-receipt-blob"
}
```

- `purchase_token` is REQUIRED when `platform=google`, ignored otherwise.
- `receipt_data` is optional; when supplied it is SHA-256-hashed server-side and stored on `purchases.receipt_data` for audit — the raw receipt is never persisted.

Success response (HTTP 200):

```json
{
  "success": true,
  "already_processed": false,
  "coins_credited": 550,
  "balance_after": 1240,
  "pack": { "sku": "rivala.coins.popular", "coins": 500, "bonus_coins": 50 },
  "platform": "apple",
  "verified_transaction_id": "2000000123456789",
  "pack_id": "uuid"
}
```

When a duplicate `transaction_id` is submitted, the RPC short-circuits and returns `already_processed=true` with the current balance — the second call does NOT double-credit (LAW-12 idempotency). Client should suppress the "+N coins" celebration when `already_processed=true`.

Error codes (server → client maps fine-grained codes to coarser `errors.iap.*` buckets):

| Code | HTTP | When |
| --- | --- | --- |
| `METHOD_NOT_ALLOWED` | 405 | verb not POST |
| `UNAUTHORIZED` | 401 | missing / invalid JWT |
| `INVALID_JSON` | 400 | body not valid JSON |
| `PLATFORM_REQUIRED` | 400 | `platform` missing |
| `PLATFORM_UNSUPPORTED` | 400 | `platform` not in `apple`,`google` |
| `PRODUCT_ID_REQUIRED` | 400 | `product_id` missing |
| `TRANSACTION_ID_REQUIRED` | 400 | `transaction_id` missing |
| `PURCHASE_TOKEN_REQUIRED` | 400 | `platform=google` and `purchase_token` missing |
| `PRODUCT_NOT_FOUND` | 404 | SKU not in `coin_packs` or not active |
| `PRODUCT_MISMATCH` | 400 | store-verified product_id ≠ claimed product_id |
| `PROFILE_NOT_FOUND` | 404 | `profiles` row for user missing (defensive) |
| `TRANSACTION_ID_COLLISION` | 409 | transaction_id already exists but against a different platform (should not happen) |
| `LEDGER_WRITE_FAILED` | 500 | credit RPC failed |
| `INTERNAL_ERROR` | 500 | unexpected server error |
| `APPLE_CONFIG_MISSING` | 500 | server misconfig — Apple env vars missing |
| `APPLE_AUTH_FAILED` | 502 | Apple rejected our ES256 JWT |
| `APPLE_STORE_UNREACHABLE` | 502 | network error talking to Apple |
| `APPLE_STORE_ERROR` | 502 | Apple returned non-2xx/401/403/404 |
| `APPLE_TRANSACTION_NOT_FOUND` | 404 | Apple returned 404 for transactionId |
| `APPLE_RESPONSE_MALFORMED` | 502 | Apple response could not be parsed |
| `APPLE_BUNDLE_ID_MISMATCH` | 400 | signed transaction bundleId ≠ `APPLE_BUNDLE_ID` |
| `APPLE_SANDBOX_RECEIPT_IN_PROD` | 400 | sandbox receipt sent when `APPLE_STORE_ENV=production` |
| `APPLE_ENVIRONMENT_MISMATCH` | 400 | environment in JWS payload does not match expected |
| `APPLE_OWNERSHIP_INVALID` | 400 | `inAppOwnershipType` not `PURCHASED` |
| `GOOGLE_CONFIG_MISSING` | 500 | server misconfig — Google env vars missing |
| `GOOGLE_CONFIG_MALFORMED` | 500 | `GOOGLE_SERVICE_ACCOUNT_JSON` malformed |
| `GOOGLE_TOKEN_UNREACHABLE` | 502 | network error talking to Google token endpoint |
| `GOOGLE_TOKEN_FAILED` | 502 | OAuth2 token exchange returned non-2xx |
| `GOOGLE_AUTH_FAILED` | 502 | Google rejected our access token |
| `GOOGLE_STORE_UNREACHABLE` | 502 | network error talking to Play Developer API |
| `GOOGLE_STORE_ERROR` | 502 | Play returned non-2xx/401/403/404 |
| `GOOGLE_PURCHASE_NOT_FOUND` | 404 | Play returned 404 for purchase token |
| `GOOGLE_PURCHASE_STATE_INVALID` | 400 | `purchaseState` ≠ 0 (Cancelled or Pending) |
| `GOOGLE_RESPONSE_MALFORMED` | 502 | Play response could not be parsed |

Required Edge Function env vars:

| Name | Scope | Notes |
| --- | --- | --- |
| `APPLE_PRIVATE_KEY_P8` | Apple | P8 private key from App Store Connect (full `-----BEGIN PRIVATE KEY-----` block) |
| `APPLE_ISSUER_ID` | Apple | `iss` claim — App Store Connect Team's issuer id |
| `APPLE_KEY_ID` | Apple | JWT `kid` — App Store Connect Key id |
| `APPLE_BUNDLE_ID` | Apple | e.g. `com.rivala.app` |
| `APPLE_STORE_ENV` | Apple | `production` (default) or `sandbox` |
| `GOOGLE_SERVICE_ACCOUNT_JSON` | Google | Full JSON blob of a service account with `androidpublisher` scope |
| `GOOGLE_PACKAGE_NAME` | Google | e.g. `com.rivala.app` |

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
