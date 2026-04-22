# RIVALA - Database Schema

Last synced: 2026-04-23
Schema basis: `49` committed migrations in `supabase/migrations`

This document only describes fields and tables confirmed by committed migrations.

## Core tables

### `profiles`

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
- `coins_balance`
- `lifetime_coins_earned`
- `lifetime_coins_burned`
- `streak_days`
- `last_login_at`
- `trust_score`
- `is_banned`
- `is_deleted`
- `wc_points`
- `recent_form`
- `created_at`
- `updated_at`

Notes:

- `coins_balance` is the repo-truth wallet balance column.
- `recent_form` is confirmed by `0047_recent_form.sql`.
- active runtime wallet RPCs were re-normalized on `coins_balance` in `0049_repo_truth_hardening.sql`.

### `matches`

Confirmed match fields include the core fixture identity plus later extensions:

- `id`
- `api_football_id`
- `league_id`
- `season`
- `round`
- `home_team_id`
- `away_team_id`
- `home_team_name`
- `away_team_name`
- translated team name fields
- logo fields
- `kickoff_at`
- `status`
- `home_score`
- `away_score`
- half-time score fields
- `metadata`
- `created_at`
- `updated_at`

### `predictions`

Confirmed fields include:

- `id`
- `user_id`
- `match_id`
- `pick_type`
- `pick_value`
- `stake_coins`
- `potential_reward`
- `status`
- `outcome`
- `created_at`
- `settled_at`
- `locked_at`

Confirmed constraints and related indexes include:

- uniqueness on `(user_id, match_id, pick_type)`
- rate-limit support through `prediction_rate_limits`
- user history/perf indexes from `0048_indexes.sql`

### `coin_transactions`

Append-only wallet ledger with:

- `id`
- `user_id`
- `amount`
- `balance_after`
- `reason`
- `reference_id`
- `metadata`
- `created_at`

### `prediction_rate_limits`

Confirmed by `0046_rate_limits.sql`.

Fields:

- `user_id`
- `window_start`
- `count`

### `notifications`

Stores in-app notification rows and read state.

### `feature_flags`

Stores runtime string values for app and ops features.

Known active keys referenced in code/docs include:

- `wc2026_mode`
- `xp_multiplier_wc`
- `tournament_end_date`
- `maintenance_mode`

Legacy uppercase WC2026 flag rows are considered stale and were canonicalized in `0049_repo_truth_hardening.sql`.

## Social and community

Confirmed table families:

- `chat_rooms`
- `chat_messages`
- `chat_reactions`
- `tipster_profiles`
- `tipster_follows`
- `leaderboard_snapshots`
- `activity_events`

## Economy and commerce

Confirmed table families:

- `coin_packs`
- `purchases`
- `iap_refunds`
- `store_items`
- `user_inventory`
- `stand_slots`
- `stand_bookings`
- `stand_impressions`
- `stand_clicks`

## Missions and mini-games

Confirmed table families:

- `missions`
- `user_mission_progress`
- `quizzes`
- `quiz_answers`
- shootout-related stats
- wheel-related stats
- avatars and unlockables

## Repo-truth reminders

- if code and this file disagree, code wins and this file must be updated in the same work cycle
- documents that still describe `profiles.coins` as the balance field are stale
