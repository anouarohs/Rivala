# RIVALA - DATABASE SCHEMA

Last synced: 2026-04-22
Schema basis: `45` migrations currently present in `supabase/migrations/`

## Overview

Rivala uses PostgreSQL through Supabase with:

- Auth-backed user identity
- RLS on user-facing tables
- ledger-style economy tables
- realtime chat and live match updates

This document is repo-truth. If a field is not confirmed in migrations, it is not described as shipped here.

## Core Enums

Current enum families confirmed in migrations:

- `user_role`
- `division_tier`
- `match_status`
- `prediction_status`

## Core Tables

### `profiles`

Primary user table.

Confirmed fields include:

- `id`
- `username`
- `display_name`
- `avatar_url`
- `bio`
- `country_code`
- `language_pref`
- `role`
- `division`
- `xp`
- `coins`
- `lifetime_coins_earned`
- `lifetime_coins_burned`
- `streak_days`
- `last_login_at`
- `trust_score`
- `is_banned`
- `is_deleted`
- `created_at`
- `updated_at`

Notes:

- `coins` is the repo-truth balance field.
- `recent_form` is not yet documented as a persisted shipped column in the current migration baseline.

### `matches`

Stores synced football fixtures and live status snapshots.

Confirmed fields include:

- `id`
- `api_football_id`
- `league_id`
- `season`
- `round`
- `home_team_id`
- `home_team_name`
- `away_team_id`
- `away_team_name`
- `kickoff_at`
- `status`
- `home_score`
- `away_score`
- `metadata`
- `created_at`
- `updated_at`

Later migrations extend match surfaces for translated names, score variants, venue, and live metadata.

### `predictions`

Primary prediction table.

Confirmed fields include:

- `id`
- `user_id`
- `match_id`
- `pick_type`
- `pick_value`
- `stake_coins`
- `potential_return`
- `status`
- `settled_at`
- `created_at`

Confirmed constraints:

- unique key on `(user_id, match_id, pick_type)`
- prediction status lifecycle through pending, won, lost, void, refunded

### `coin_transactions`

Append-only economy ledger.

Confirmed fields include:

- `id`
- `user_id`
- `amount`
- `balance_after`
- `reason`
- `reference_id`
- `metadata`
- `created_at`

### `xp_transactions`

XP ledger table used for rank and progression history.

### `notifications`

Holds in-app notification rows and delivery state.

### `feature_flags`

Stores runtime-configured feature values used by the app and operations.

## Social and Community Tables

### `chat_rooms`

Room registry for match and community chat spaces.

### `chat_messages`

Stores room messages, metadata, and moderation context.

### `chat_reactions`

Emoji reaction table tied to messages.

### `tipster_profiles`

Stores public tipster-facing commercial and performance metadata.

### `tipster_follows`

Join table for follow relationships.

## Economy and Commerce Tables

### `coin_packs`

Seeded purchasable coin packs with USD pricing.

### `store_items`

Cosmetic and booster catalog.

### `user_inventory`

Owned user items and quantities.

### `stand_slots`

Sponsored slot inventory and pricing windows.

### `stand_bookings`

Tipster or sponsor booking records.

## Missions and Mini-Games

Confirmed families present in migrations:

- missions
- quizzes
- daily rewards
- shootout stats
- wheel spins
- avatars and unlockables

## Trading and Later-System Additions

Later migrations introduce:

- match trading tables
- launch gate controls
- operator-level controls for launch hardening

## Known Schema Gaps Under S68

These are intentionally tracked as not-yet-confirmed shipped schema:

- no confirmed persisted `prediction_rate_limits` table in the current committed migration chain
- no confirmed persisted `profiles.recent_form` column in the current committed migration chain

If either lands during S68, this document should be updated together with the migration commit.

