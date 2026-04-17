# API Contracts

## Overview

Rivala uses three types of APIs:

1. Supabase REST API (auto-generated from schema)
2. Supabase Edge Functions (custom business logic)
3. External APIs (API-Football, Stripe, etc.)

## Supabase REST API

Auto-generated from database schema. Access via `@supabase/supabase-js`.

### Example: Get User Profile

```typescript
const { data, error } = await supabase
  .from('profiles')
  .select('*')
  .eq('id', userId)
  .single()
```

### Example: Create Prediction

```typescript
const { data, error } = await supabase
  .from('predictions')
  .insert({
    user_id: userId,
    match_id: matchId,
    pick_type: '1x2',
    pick_value: { outcome: 'home' },
    stake_coins: 100,
    potential_return: 250,
  })
```

## Supabase Edge Functions

Custom Deno functions for business logic.

### sync-fixtures

Syncs upcoming fixtures from API-Football.

**Trigger**: Cron (every 6 hours)  
**Auth**: Service role key

**Response**:
```json
{
  "synced": 42,
  "errors": 0
}
```

### sync-live-scores

Updates live match scores.

**Trigger**: Cron (every 30 seconds during live matches)  
**Auth**: Service role key

**Response**:
```json
{
  "updated": 8,
  "finished": 2
}
```

### settle-predictions

Settles predictions after match finishes.

**Trigger**: Cron (every 5 minutes)  
**Auth**: Service role key

**Input**: None (processes all pending predictions for finished matches)

**Response**:
```json
{
  "settled": 156,
  "won": 42,
  "lost": 114
}
```

## External APIs

### API-Football

**Base URL**: `https://v3.football.api-sports.io`  
**Auth**: `x-apisports-key` header

#### Get Fixtures

```
GET /fixtures?league={league_id}&season={year}&from={date}&to={date}
```

**Response**:
```json
{
  "response": [
    {
      "fixture": {
        "id": 1234567,
        "date": "2026-04-20T15:00:00+00:00",
        "status": {
          "short": "NS"
        }
      },
      "league": {
        "id": 39,
        "name": "Premier League"
      },
      "teams": {
        "home": {
          "id": 33,
          "name": "Manchester United"
        },
        "away": {
          "id": 34,
          "name": "Newcastle"
        }
      },
      "goals": {
        "home": null,
        "away": null
      }
    }
  ]
}
```

#### Get Live Scores

```
GET /fixtures?live=all
```

Returns all currently live matches with scores.

### Stripe

**Base URL**: `https://api.stripe.com/v1`  
**Auth**: Bearer token

#### Create Payment Intent (Stand Booking)

```
POST /payment_intents
```

**Body**:
```json
{
  "amount": 4900,
  "currency": "eur",
  "metadata": {
    "user_id": "uuid",
    "stand_slot_id": "uuid",
    "duration_days": 7
  }
}
```

## Realtime Subscriptions

### Match Score Updates

```typescript
const channel = supabase
  .channel('match-updates')
  .on(
    'postgres_changes',
    {
      event: 'UPDATE',
      schema: 'public',
      table: 'matches',
      filter: `id=eq.${matchId}`,
    },
    (payload) => {
      console.log('Score updated:', payload.new)
    }
  )
  .subscribe()
```

### Chat Messages

```typescript
const channel = supabase
  .channel(`room:${roomId}`)
  .on(
    'postgres_changes',
    {
      event: 'INSERT',
      schema: 'public',
      table: 'chat_messages',
      filter: `room_id=eq.${roomId}`,
    },
    (payload) => {
      console.log('New message:', payload.new)
    }
  )
  .subscribe()
```

## Error Handling

All APIs return errors in this format:

```json
{
  "error": {
    "code": "INSUFFICIENT_COINS",
    "message": "Not enough coins to place this prediction",
    "details": {
      "required": 100,
      "available": 50
    }
  }
}
```

Common error codes:
- `INSUFFICIENT_COINS` — Not enough coins
- `MATCH_STARTED` — Cannot predict after kickoff
- `DUPLICATE_PREDICTION` — Already predicted this match
- `INVALID_PICK` — Invalid prediction format
- `USER_BANNED` — Account banned
- `RATE_LIMIT` — Too many requests

## Rate Limits

- Supabase: 100 req/s (Pro plan)
- API-Football: 100 req/day (Free), 3000 req/day (Pro)
- Stripe: No hard limit, but monitor for abuse

## Versioning

APIs are versioned via URL path:
- `/v1/...` — Current stable
- `/v2/...` — Future breaking changes

Edge Functions use semantic versioning in deployment tags.
