# Rivala — Database Schema

Last updated: 2026-04-21 (45 migrations applied)

---

## Overview

PostgreSQL 15+ via Supabase. RLS enabled on all tables. Append-only enforced on financial ledgers.

---

## Core tables

### profiles

```sql
id              uuid PRIMARY KEY REFERENCES auth.users
username        text UNIQUE NOT NULL (3-20 chars, alphanumeric + _)
display_name    text
avatar_url      text
bio             text (max 160 chars)
country_code    text (ISO 2-letter)
language_pref   text DEFAULT 'fr' (fr/ar/en)
role            user_role DEFAULT 'member'
division        division_tier DEFAULT 'rookie'
xp              bigint DEFAULT 0
coins           bigint DEFAULT 500 (CHECK >= -10000)
lifetime_coins_earned  bigint DEFAULT 500
lifetime_coins_burned  bigint DEFAULT 0
streak_days     int DEFAULT 0
last_login_at   timestamptz
trust_score     numeric(5,2) DEFAULT 50.00
is_banned       boolean DEFAULT false
is_deleted      boolean DEFAULT false
created_at / updated_at
```

**Enums:**

- `user_role`: member, premium, tipster, verified_tipster, sponsor, founder
- `division_tier`: rookie, starter, captain, ultra, elite, legend, icon

### matches

```sql
id                  uuid PRIMARY KEY
api_football_id     bigint UNIQUE (external ID)
external_id         text (string version for sync)
league_id           bigint
season              int
round               text
home_team_id        bigint
home_team_name      text
home_team_name_fr   text
home_team_name_ar   text
away_team_id        bigint
away_team_name      text
away_team_name_fr   text
away_team_name_ar   text
kickoff_at          timestamptz
status              match_status DEFAULT 'scheduled'
home_score          int
away_score          int
home_score_ht       int
away_score_ht       int
minute              int
venue               text
metadata            jsonb (odds, lineups, events)
created_at / updated_at
```

**Enum:** `match_status`: scheduled, live, ht, finished, postponed, cancelled

### predictions

```sql
id                  uuid PRIMARY KEY
user_id             uuid REFERENCES profiles
match_id            uuid REFERENCES matches
pick_type           text (1x2 | exact_score | over_under_25 | btts)
pick_value          jsonb
stake_coins         bigint CHECK > 0
potential_reward    bigint
booster_multiplier  numeric DEFAULT 1.0
difficulty_score    numeric
odds_snapshot       numeric
source_line_provider text
locked_at           timestamptz
is_public           boolean DEFAULT true
status              prediction_status DEFAULT 'pending'
settled_at          timestamptz
created_at
UNIQUE(user_id, match_id, pick_type)
```

**Enum:** `prediction_status`: pending, won, lost, void, refunded

### coin_transactions (append-only)

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
amount          bigint (negative = debit)
balance_after   bigint
reason          text (coin_tx_reason enum)
reference_id    uuid
metadata        jsonb
created_at
```

**Reason enum (17 values):** pick_stake, pick_win, pick_refund, pick_cashback, mission_reward, quiz_reward, daily_bonus, referral_reward, store_purchase, booster_purchase, wheel_win, shootout_win, pack_purchase, admin_grant, admin_deduct, iap_purchase, stand_booking

### xp_transactions (append-only)

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
amount          bigint
balance_after   bigint
reason          text (xp_tx_reason enum)
reference_id    uuid
created_at
```

---

## Chat tables

### chat_rooms

```sql
id              uuid PRIMARY KEY
type            room_type (general | country | league | match | lounge | regional)
scope           text
name_fr / name_ar / name_en  text
description_fr / description_ar / description_en  text
is_permanent    boolean DEFAULT false
is_archived     boolean DEFAULT false
archived_at     timestamptz
member_count    int DEFAULT 0
match_id        uuid REFERENCES matches (nullable)
created_at
```

27 permanent rooms seeded: 3 general, 9 country, 3 regional, 10 league, 2 transverse.

### chat_messages (partitioned by month)

```sql
id              uuid PRIMARY KEY
room_id         uuid REFERENCES chat_rooms
user_id         uuid REFERENCES profiles
content         text (max 500 chars)
type            text DEFAULT 'text'
reply_to_id     uuid (self-reference)
is_deleted      boolean DEFAULT false
deleted_at      timestamptz
metadata        jsonb (club_badge_url, division, username, display_name)
created_at
```

Rate limit: 5 messages / 10 seconds enforced via RLS policy.

### chat_reactions

```sql
id              uuid PRIMARY KEY
message_id      uuid REFERENCES chat_messages
user_id         uuid REFERENCES profiles
reaction_type   text (fire | clap | goat | skull | eyes | rocket | heart)
created_at
UNIQUE(message_id, user_id, reaction_type)
```

---

## Economy tables

### coin_packs

```sql
id              uuid PRIMARY KEY
name            text
coins           int
price_usd       numeric
stripe_price_id text
is_active       boolean DEFAULT true
badge           text (popular | best_value | limited)
sort_order      int
```

### purchases

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
pack_id         uuid REFERENCES coin_packs
amount_usd      numeric
coins_granted   int
platform        text (ios | android | web)
status          purchase_status (pending | completed | refunded | failed)
receipt_data    text
created_at
```

### store_items

```sql
id              uuid PRIMARY KEY
item_type       text (booster | cosmetic | badge_pack)
name_fr / name_ar / name_en  text
description_fr / description_ar / description_en  text
price_coins     int
rarity          text (common | rare | epic | legendary | seasonal)
metadata        jsonb (multiplier, badge_ids, etc.)
is_active       boolean DEFAULT true
```

### user_inventory

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
store_item_id   uuid REFERENCES store_items
quantity        int DEFAULT 1
acquired_at     timestamptz
```

---

## Tipster tables

### tipster_profiles

```sql
id              uuid PRIMARY KEY REFERENCES profiles
bio             text
social_links    jsonb
is_verified     boolean DEFAULT false
win_rate_7d     numeric
win_rate_30d    numeric
total_picks     int DEFAULT 0
total_wins      int DEFAULT 0
follower_count  int DEFAULT 0
created_at
```

### tipster_follows

```sql
id              uuid PRIMARY KEY
follower_id     uuid REFERENCES profiles
followed_id     uuid REFERENCES profiles
created_at
UNIQUE(follower_id, followed_id)
```

---

## Stands tables

### stand_slots

```sql
id              uuid PRIMARY KEY
placement       text (homepage_hero | tipsters_feed | chat_pin | leaderboard | wc2026_package)
name            text
price_usd       numeric
duration_days   int[]
is_active       boolean DEFAULT true
```

22 slots seeded.

### stand_bookings

```sql
id              uuid PRIMARY KEY
tipster_id      uuid REFERENCES profiles
slot_id         uuid REFERENCES stand_slots
status          stand_status (pending | active | expired | cancelled)
starts_at       timestamptz
ends_at         timestamptz
stripe_session_id  text
stripe_payment_intent_id  text
creative        jsonb (title, headline, cta_text, cta_url, avatar_url)
created_at
```

### stand_impressions / stand_clicks (partitioned)

```sql
id              uuid PRIMARY KEY
booking_id      uuid REFERENCES stand_bookings
user_id         uuid REFERENCES profiles
source          text
created_at
```

---

## Gamification tables

### badges

```sql
id              uuid PRIMARY KEY
slug            text UNIQUE
name_fr / name_ar / name_en  text
description_fr / description_ar / description_en  text
rarity          text (common | rare | epic | legendary | seasonal)
xp_bonus        int DEFAULT 0
image_url       text
is_active       boolean DEFAULT true
```

### user_badges

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
badge_id        uuid REFERENCES badges
earned_at       timestamptz
is_equipped     boolean DEFAULT false
```

### missions

```sql
id              uuid PRIMARY KEY
slug            text UNIQUE
type            text (daily | weekly | seasonal)
name_fr / name_ar / name_en  text
description_fr / description_ar / description_en  text
target_count    int
reward_coins    int
reward_xp       int
is_active       boolean DEFAULT true
feature_flag    text (nullable — gates mission behind flag)
```

### user_mission_progress

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
mission_id      uuid REFERENCES missions
progress        int DEFAULT 0
is_completed    boolean DEFAULT false
claimed_at      timestamptz
reset_at        timestamptz
```

### quizzes

```sql
id              uuid PRIMARY KEY
title_fr / title_ar / title_en  text
questions       jsonb
reward_coins    int
reward_xp       int
difficulty      text (easy | medium | hard)
is_active       boolean DEFAULT true
```

### leaderboard_snapshots

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
scope           text (weekly | global)
rank            int
points          numeric
wins            int
total_picks     int
win_rate        numeric
division        division_tier
week_start      date
created_at
```

---

## Notifications / Moderation

### fcm_tokens

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
token           text
platform        text (ios | android | web)
is_active       boolean DEFAULT true
last_used_at    timestamptz
UNIQUE(user_id, token)
```

### notifications

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
type            text
title_fr / title_ar / title_en  text
body_fr / body_ar / body_en  text
data            jsonb
is_read         boolean DEFAULT false
sent_at         timestamptz
```

### feature_flags

```sql
key             text PRIMARY KEY
value           text
description     text
updated_at      timestamptz
```

25 flags seeded including: `wc2026_mode`, `pack_wc_available`, `xp_multiplier_wc`, `tournament_end_date`, `ia_analyst_real`, `voice_rooms_enabled`, `match_trading_enabled`, `banned_keywords`, etc.

---

## Mini-games

### shootout_stats

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
shots_taken     int DEFAULT 0
goals_scored    int DEFAULT 0
coins_earned    int DEFAULT 0
last_played_at  timestamptz
```

### wheel_spins

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
result_coins    int
is_free         boolean
next_free_at    timestamptz
created_at
```

### daily_rewards

```sql
id              uuid PRIMARY KEY
user_id         uuid REFERENCES profiles
streak_day      int
coins_awarded   int
xp_awarded      int
claimed_at      timestamptz
```

---

## Key RPCs

| RPC                             | Purpose                                                    |
| ------------------------------- | ---------------------------------------------------------- |
| `debit_coins_for_prediction`    | SELECT FOR UPDATE, prevents negative balance, UNIQUE guard |
| `credit_coins`                  | Refund helper                                              |
| `settle_prediction_v3`          | Payout + 10% loss cashback (Rivala Protect)                |
| `claim_mission_reward`          | Idempotent mission completion                              |
| `submit_quiz_answers_v2`        | Server-side validation, 1 attempt/24h                      |
| `follow_tipster`                | Atomic follow + counter increment                          |
| `unfollow_tipster`              | Atomic unfollow + counter decrement                        |
| `track_stand_impression`        | Telemetry (SECURITY DEFINER)                               |
| `track_stand_click`             | Telemetry (SECURITY DEFINER)                               |
| `earn_badge`                    | Badge unlock + XP bonus                                    |
| `update_user_stats`             | Division tier recalculation                                |
| `claim_daily_bonus`             | Daily login reward                                         |
| `open_pack`                     | Avatar pack opening                                        |
| `apply_referral_code`           | Anti-fraud referral with milestone rewards                 |
| `get_recent_rank_overtakes`     | Rival alert data                                           |
| `refresh_leaderboard_snapshots` | Top 500 aggregation                                        |
