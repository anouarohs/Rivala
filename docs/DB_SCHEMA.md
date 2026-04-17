# Database Schema

## Overview

Rivala uses PostgreSQL 15+ via Supabase with Row Level Security (RLS) enabled on all tables.

## Core Tables

### profiles

User profiles with XP, coins, division, and trust score.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key, references auth.users |
| username | text | Unique, 3-20 chars, alphanumeric + underscore |
| display_name | text | Optional display name |
| avatar_url | text | Supabase Storage URL |
| bio | text | Max 160 chars |
| country_code | text | ISO 2-letter code |
| language_pref | text | fr/ar/en |
| role | user_role | member/premium/tipster/verified_tipster/sponsor/founder |
| division | division_tier | rookie/starter/captain/ultra/elite/legend/icon |
| xp | bigint | Experience points |
| coins | bigint | Virtual currency balance |
| lifetime_coins_earned | bigint | Total coins earned |
| lifetime_coins_burned | bigint | Total coins spent |
| streak_days | int | Current daily login streak |
| last_login_at | timestamptz | Last login timestamp |
| trust_score | numeric(5,2) | 0-100, fraud detection |
| is_banned | boolean | Account banned |
| is_deleted | boolean | Soft delete |
| created_at | timestamptz | Account creation |
| updated_at | timestamptz | Last update |

### matches

Football matches from API-Football.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| api_football_id | bigint | Unique, API-Football fixture ID |
| league_id | bigint | API-Football league ID |
| season | int | Year (e.g., 2026) |
| round | text | Round name |
| home_team_id | bigint | API-Football team ID |
| home_team_name | text | Team name |
| away_team_id | bigint | API-Football team ID |
| away_team_name | text | Team name |
| kickoff_at | timestamptz | Match start time |
| status | match_status | scheduled/live/ht/finished/postponed/cancelled |
| home_score | int | Final or current score |
| away_score | int | Final or current score |
| metadata | jsonb | Odds, lineups, events |
| created_at | timestamptz | Record creation |
| updated_at | timestamptz | Last sync |

### predictions

User predictions on matches.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | References profiles |
| match_id | uuid | References matches |
| pick_type | text | 1x2/exact_score/first_scorer/over_under_25/btts |
| pick_value | jsonb | Prediction details |
| stake_coins | bigint | Coins staked |
| potential_return | bigint | Coins if won |
| status | prediction_status | pending/won/lost/void/refunded |
| settled_at | timestamptz | Settlement timestamp |
| created_at | timestamptz | Prediction time |

Unique constraint: (user_id, match_id, pick_type)

### coin_transactions

Append-only ledger for all coin movements.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | References profiles |
| amount | bigint | Positive = earn, negative = burn |
| balance_after | bigint | Balance after transaction |
| reason | text | signup_bonus/prediction_win/pick_stake/etc. |
| reference_id | uuid | Related entity (prediction, purchase, etc.) |
| metadata | jsonb | Additional context |
| created_at | timestamptz | Transaction time |

## Enums

### user_role

- member (default)
- premium (paid subscription)
- tipster (marketplace seller)
- verified_tipster (verified track record)
- sponsor (brand account)
- founder (early supporter)

### division_tier

- rookie (0-999 XP)
- starter (1000-2999 XP)
- captain (3000-6999 XP)
- ultra (7000-14999 XP)
- elite (15000-29999 XP)
- legend (30000-59999 XP)
- icon (60000+ XP)

### match_status

- scheduled (not started)
- live (in progress)
- ht (half-time)
- finished (completed)
- postponed (rescheduled)
- cancelled (void)

### prediction_status

- pending (match not finished)
- won (correct prediction)
- lost (incorrect prediction)
- void (match cancelled)
- refunded (coins returned)

## Row Level Security (RLS)

All tables have RLS enabled. Key policies:

- profiles: Public read (except deleted), users can update own
- matches: Public read
- predictions: Users can read/insert own only
- coin_transactions: Users can read own only, insert via RPC

## Indexes

Performance indexes on:
- profiles: username (lower), country_code, division
- matches: kickoff_at, status, league_id+season
- predictions: user_id+created_at, match_id, status
- coin_transactions: user_id+created_at

## Migrations

All migrations are in `supabase/migrations/` and are append-only.

Current migrations:
- 0001_initial_schema.sql — Core tables
- 0002_rls_policies.sql — Security policies

## Future Tables (Post-MVP)

- chat_rooms
- chat_messages
- tipster_profiles
- stand_bookings
- badges
- user_badges
- quizzes
- missions
- referrals
- notifications

See RIVALA_CLAUDE.md section 6 for complete schema.
