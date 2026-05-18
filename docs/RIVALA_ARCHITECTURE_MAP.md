# RIVALA — Architecture Map & Full-Stack Audit

**Generated**: 2026-05-19 · **Branch**: `main` · **Commit**: `202fb87`
**flutter analyze**: 0 errors · 0 warnings · 803 info lints
**Migrations**: 98 (0001 → 0098) · **Edge Functions**: 25 · **Screens**: 46
**i18n**: 3 locales (fr/en/ar) · **Models**: 25 · **Repositories**: 26

---

## 1. HIGH-LEVEL ARCHITECTURE

```
┌─────────────────────────────────────────────────────────────────┐
│                    FLUTTER APP (app/lib/)                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ Features │  │  Shared  │  │   Core   │  │  Domain  │       │
│  │ 19 mods  │  │ Widgets  │  │ Services │  │  Models  │       │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘       │
│       │              │              │              │             │
│       └──────────────┴──────────────┴──────────────┘             │
│                           │                                      │
│                    Riverpod Providers                             │
│                           │                                      │
└───────────────────────────┼──────────────────────────────────────┘
                            │ Supabase Client (REST + Realtime)
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SUPABASE BACKEND                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │  PostgreSQL  │  │Edge Functions│  │   Realtime   │         │
│  │  98 migr.    │  │  25 EFs      │  │  Broadcasts  │         │
│  │  RLS + RPC   │  │  Deno/TS     │  │  Presence    │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                    EXTERNAL SERVICES                             │
│  Firebase (FCM/Auth) · Sentry · AdMob · API-Football · Apple    │
│  StoreKit · Google Play Billing · Mistral AI (moderation)       │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. FEATURE MODULES (app/lib/features/)

### 2.1 AUTH — Authentication

| Layer   | Files                                             |
| ------- | ------------------------------------------------- |
| Screens | `login_screen.dart` · `otp_verify_screen.dart`    |
| Data    | `auth_repository.dart` · `auth_notifier.dart`     |
| Backend | Supabase Auth (email + Apple + Google OAuth)      |
| Tables  | `auth.users` · `profiles`                         |
| Flow    | Login → OTP verify → Age gate → Onboarding → Home |

### 2.2 ONBOARDING — First-time user flow

| Layer   | Files                                                                                                                                                                                     |
| ------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Screens | `age_gate_screen` · `arena_splash_screen` · `onboarding_language_screen` · `onboarding_country_screen` · `onboarding_club_screen` · `onboarding_username_screen` · `tutorial_pick_screen` |
| Data    | `onboarding_repository.dart`                                                                                                                                                              |
| Backend | `profiles` table (country, club, username)                                                                                                                                                |
| Guards  | `age_gate.dart` (preferences) · `eula_check.dart`                                                                                                                                         |

### 2.3 HOME — Main dashboard

| Layer   | Files                                                                                        |
| ------- | -------------------------------------------------------------------------------------------- |
| Screens | `home_screen.dart` · `global_activity_screen.dart`                                           |
| Data    | `matches_repository.dart`                                                                    |
| Widgets | `featured_match_hero_card` · `active_predictions_rail` · `underdog_banner` · `activity_feed` |
| Backend | `matches` · `predictions` · `profiles` tables                                                |

### 2.4 PREDICT — Match predictions

| Layer      | Files                                                              |
| ---------- | ------------------------------------------------------------------ |
| Widgets    | `prediction_sheet.dart` · `prediction_viz_rail.dart`               |
| Data       | `prediction_repository.dart` · `match_picks_split_repository.dart` |
| Backend EF | `submit-prediction` (rate-limited, atomic debit + insert)          |
| Tables     | `predictions` · `prediction_rate_limits` · `coin_transactions`     |
| Flow       | Match card → Prediction sheet → Lock pick → Settle (EF)            |

### 2.5 LIVE — Match detail & real-time

| Layer       | Files                                                                                                       |
| ----------- | ----------------------------------------------------------------------------------------------------------- |
| Screens     | `match_detail_screen.dart` · `global_activity_screen.dart`                                                  |
| Data        | `ia_analyst_repository` · `match_events_repository` · `match_lineups_repository` · `match_stats_repository` |
| Widgets     | `match_timeline_widget` · `match_h2h_widget` · `arena_stats_viz` · `ia_analyst_card`                        |
| Backend EFs | `sync-live-scores` · `match-goal-broadcast` · `ia-analyst`                                                  |
| Tables      | `matches` · `match_events` · `match_lineups` · `match_stats`                                                |

### 2.6 CHAT — Real-time messaging

| Layer       | Files                                                                                                                                                                                                               |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Screens     | `chat_room_screen.dart` · `rooms_screen.dart` · `voice_room_screen.dart`                                                                                                                                            |
| Widgets     | `coin_drop_banner` · `emoji_rain_effect` · `pin_message_sheet` · `pinned_messages_strip` · `reaction_boost_banner` · `shared_content_bubble` · `voice_room_action` · `chat_cooldown_chip` · `bypass_cooldown_sheet` |
| Data        | `chat_repository.dart` (ChatRepository + ChatRoomNotifier StateNotifier)                                                                                                                                            |
| Backend EFs | `create-match-room` · `archive-match-room` · `moderate-message` · `coin-drop-broadcast` · `award-reaction-boost` · `chat-bypass-purchase`                                                                           |
| Tables      | `chat_rooms` · `chat_messages` · `chat_message_pins` · `chat_blocks` · `chat_rate_limit_state` · `chat_cooldown_bypasses`                                                                                           |
| Rate limit  | DB trigger `enforce_chat_rate_limit()` (0098) — tiered cooldown                                                                                                                                                     |
| Realtime    | Supabase Realtime channel per room (messages + presence)                                                                                                                                                            |

### 2.7 MISSIONS — Gamification mini-games

| Layer       | Files                                                                                                                                            |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| Screens     | `missions_screen.dart` · `rival_wheel_screen.dart` · `scratch_card_screen.dart` · `shootout_screen.dart` · `quiz_play_screen.dart`               |
| Data        | `missions_repository` · `wheel_repository` · `scratch_repository` · `shootout_repository`                                                        |
| Backend EFs | `wheel-engine` · `scratch-card-engine` · `shootout-engine`                                                                                       |
| Tables      | `user_mission_progress` · `wheel_stats` · `wheel_logs` · `scratch_cards` · `scratch_stats` · `shootout_stats` · `shootout_logs` · `quiz_answers` |
| Ads         | RewardedInterstitial after wheel result (50% gate)                                                                                               |

### 2.8 TIPSTERS — Social prediction experts

| Layer       | Files                                                                                                              |
| ----------- | ------------------------------------------------------------------------------------------------------------------ |
| Screens     | `tipsters_screen.dart` · `tipster_profile_screen.dart` · `tipster_dashboard_screen.dart` · `totw_vote_screen.dart` |
| Data        | `tipster_repository.dart`                                                                                          |
| Backend EFs | `totw-cron` · `expire-follow-tiers`                                                                                |
| Tables      | `tipster_profiles` · `tipster_follows` · `tipster_xp_transactions` · `tipster_of_the_week`                         |
| Widgets     | `tipster_stat_card` · `tipster_level_badge` · `follow_button`                                                      |

### 2.9 LEADERBOARD — Rankings & tournaments

| Layer   | Files                                                                                 |
| ------- | ------------------------------------------------------------------------------------- |
| Screens | `leaderboard_screen.dart` · `hall_of_fame_screen.dart` · `tournament_hub_screen.dart` |
| Tables  | `leaderboard_entries` · `tournaments` · `user_badges`                                 |

### 2.10 STORE — IAP & virtual economy

| Layer       | Files                                                                        |
| ----------- | ---------------------------------------------------------------------------- |
| Screens     | `store_screen.dart` · `premium_paywall_screen.dart`                          |
| Data        | `store_repository.dart` · `iap_repository.dart` · `iap_catalog.dart`         |
| Backend EFs | `verify-receipt` · `stripe-webhook`                                          |
| Tables      | `coin_packs` · `user_inventory` · `user_subscriptions` · `coin_transactions` |
| SKUs        | Coins (5 tiers) · Premium (monthly/yearly) · Stand (day/week/month)          |

### 2.11 WALLET — Coin balance & transactions

| Layer     | Files                                                                               |
| --------- | ----------------------------------------------------------------------------------- |
| Screens   | (embedded in profile/store)                                                         |
| Data      | `economy_repository.dart`                                                           |
| Providers | `coinBalanceProvider` · `resolvedCoinBalanceProvider` · `cachedCoinBalanceProvider` |
| Tables    | `coin_transactions` · `profiles.coins_balance`                                      |

### 2.12 MARKETPLACE — Prediction markets

| Layer   | Files                                                                                              |
| ------- | -------------------------------------------------------------------------------------------------- |
| Screens | `match_marketplace_screen.dart` · `match_trade_detail_screen.dart` · `trading_history_screen.dart` |
| Data    | `marketplace_repository.dart`                                                                      |
| Tables  | `match_trading_positions` · `trade_history`                                                        |

### 2.13 PROFILE — User profile & settings

| Layer       | Files                                                                                                                                                                                                                                                             |
| ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Screens     | `profile_screen.dart` · `settings_screen.dart` · `badges_screen.dart` · `divisions_screen.dart` · `prediction_history_screen.dart` · `avatar_showcase_screen.dart` · `avatar_shop_screen.dart` · `arena_marketplace_screen.dart` · `responsible_play_screen.dart` |
| Data        | `avatar_repository` · `badges_repository` · `profile_local_repository`                                                                                                                                                                                            |
| Backend EFs | `delete-account` · `export-user-data`                                                                                                                                                                                                                             |
| Tables      | `profiles` · `user_badges` · `avatar_inventory`                                                                                                                                                                                                                   |

### 2.14 NOTIFICATIONS — Push & in-app

| Layer      | Files                                                             |
| ---------- | ----------------------------------------------------------------- |
| Screens    | `notifications_screen.dart` · `notification_settings_screen.dart` |
| Service    | `notification_service.dart` (FCM init + token + foreground)       |
| Backend EF | `send-push-notification` · `compute-rival-alerts`                 |
| Tables     | `notifications` · `fcm_tokens`                                    |

### 2.15 ADS — Monetization via AdMob

| Layer       | Files                                                                  |
| ----------- | ---------------------------------------------------------------------- |
| Widgets     | `rewarded_ad_banner.dart`                                              |
| Service     | `ads_service.dart` (bootstrap + load rewarded/interstitial)            |
| Backend     | AdMob SDK (google_mobile_ads ^5.1.0) + ATT (app_tracking_transparency) |
| Integration | Tab-change interstitial in `app_router.dart` MainAppShell              |

### 2.16 ADMIN — Moderation dashboard

| Layer   | Files                                                  |
| ------- | ------------------------------------------------------ |
| Screens | `admin_dashboard_screen.dart`                          |
| Data    | `admin_repository.dart` · `moderation_repository.dart` |
| Tables  | `moderation_reports` · `mod_actions` · `audit_logs`    |

### 2.17 SEARCH — Global search

| Layer   | Files                                                             |
| ------- | ----------------------------------------------------------------- |
| Screens | `search_screen.dart`                                              |
| Data    | `search_repository.dart`                                          |
| Tables  | GIN index on `profiles.username` + `chat_messages.content` (0078) |

### 2.18 STANDS — Tipster visibility marketplace

| Layer   | Files                                                         |
| ------- | ------------------------------------------------------------- |
| Widgets | `stand_visibility_card.dart` + stand_widgets                  |
| Data    | `stand_repository.dart`                                       |
| Tables  | `stand_bookings` · `stand_slots` · `stand_visibility_metrics` |

### 2.19 INVENTORY — User items

| Layer   | Files                               |
| ------- | ----------------------------------- |
| Screens | `inventory_screen.dart`             |
| Tables  | `user_inventory` · `item_usage_log` |

---

## 3. CORE SERVICES (app/lib/core/services/)

| Service                         | Purpose                                                        |
| ------------------------------- | -------------------------------------------------------------- |
| `ads_service.dart`              | AdMob SDK bootstrap + rewarded/interstitial loading + ATT      |
| `api_football_client.dart`      | API-Football REST client with SharedPreferences cache          |
| `app_health_service.dart`       | App lifecycle health checks                                    |
| `audio_haptic_service.dart`     | Unified audio + haptic feedback (6-level taxonomy)             |
| `audio_service.dart`            | Low-level audio playback                                       |
| `chat_rate_limit_service.dart`  | Client-side mirror of chat_rate_limit_state (cooldown ticker)  |
| `connectivity_service.dart`     | Network reachability via connectivity_plus                     |
| `eula_check.dart`               | EULA version check + re-acceptance modal                       |
| `iap_service.dart`              | StoreKit/Google Play Billing wrapper                           |
| `ia_service.dart`               | AI analyst predictions (Mistral/OpenAI)                        |
| `notification_service.dart`     | FCM init + token management + foreground handling              |
| `push_template.dart`            | Push notification templates (match_start, pick_settle, streak) |
| `responsible_play_service.dart` | Session cap + spending limit + self-exclusion                  |
| `sound_service.dart`            | Sound effect playback                                          |

---

## 4. CORE PROVIDERS (app/lib/core/providers/)

| Provider                           | Type                  | Purpose                          |
| ---------------------------------- | --------------------- | -------------------------------- |
| `supabaseClientProvider`           | Provider              | Supabase client singleton        |
| `currentUserProvider`              | Provider              | Current auth.users record        |
| `currentUserIdProvider`            | Provider              | Current user UUID                |
| `currentProfileStreamProvider`     | StreamProvider        | Profile row realtime             |
| `coinBalanceProvider`              | StreamProvider        | Live coin balance stream         |
| `resolvedCoinBalanceProvider`      | Provider              | Balance with cache fallback      |
| `cachedCoinBalanceProvider`        | Provider              | SharedPreferences cached balance |
| `sharedPreferencesProvider`        | Provider              | SharedPreferences instance       |
| `isPremiumProvider`                | Provider              | Premium entitlement check        |
| `premiumFeatureProvider`           | Provider.family       | Per-feature premium gate         |
| `profileProvider`                  | FutureProvider        | Full profile fetch               |
| `streakFreezeProvider`             | Provider              | Streak freeze state              |
| `watchCoinBalanceProvider`         | StreamProvider        | Alias for coin stream            |
| `livePicksCountProvider`           | FutureProvider        | Active picks count (HUD)         |
| `notificationsStreamProvider`      | StreamProvider        | Notifications list               |
| `unreadNotificationsCountProvider` | Provider              | Unread badge count               |
| `featureFlagProvider`              | FutureProvider.family | Remote feature flags             |

---

## 5. EDGE FUNCTIONS (supabase/functions/)

| EF                       | Method | Purpose                                                                                               | Tables touched                                                           |
| ------------------------ | ------ | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `apply-referral`         | POST   | Link referee to referrer code                                                                         | `referrals` · `profiles`                                                 |
| `archive-match-room`     | POST   | Archive chat room post-match                                                                          | `chat_rooms`                                                             |
| `award-reaction-boost`   | POST   | Award coins for early reactions                                                                       | `reaction_boost_awards` · `coin_transactions`                            |
| `chat-bypass-purchase`   | POST   | R-Coin/ad bypass cooldown                                                                             | `chat_cooldown_bypasses` · `chat_rate_limit_state` · `coin_transactions` |
| `coin-drop-broadcast`    | POST   | Claim coin drop in chat                                                                               | `coin_drop_claims` · `coin_transactions`                                 |
| `compute-rival-alerts`   | CRON   | Compute rivalry notifications                                                                         | `notifications`                                                          |
| `create-match-room`      | POST   | Create chat room for match                                                                            | `chat_rooms`                                                             |
| `delete-account`         | POST   | GDPR account deletion cascade                                                                         | `auth.users` · all user tables                                           |
| `expire-follow-tiers`    | CRON   | Downgrade expired follow tiers                                                                        | `tipster_follows`                                                        |
| `export-user-data`       | POST   | GDPR data export ZIP                                                                                  | `user_export_requests`                                                   |
| `ia-analyst`             | POST   | AI match analysis (Mistral)                                                                           | `matches`                                                                |
| `match-goal-broadcast`   | POST   | Goal event → push + realtime                                                                          | `match_events` · `notifications`                                         |
| `moderate-message`       | POST   | AI content moderation                                                                                 | `chat_messages` · `moderation_reports`                                   |
| `scratch-card-engine`    | POST   | Scratch card reveal + reward                                                                          | `scratch_cards` · `coin_transactions`                                    |
| `send-push-notification` | POST   | FCM push dispatch                                                                                     | `fcm_tokens` · `notifications`                                           |
| `settle-predictions`     | POST   | Settle match predictions                                                                              | `predictions` · `coin_transactions`                                      |
| `shootout-engine`        | POST   | Penalty shootout logic                                                                                | `shootout_logs` · `coin_transactions`                                    |
| `stripe-webhook`         | POST   | Stripe payment events (web)                                                                           | `user_subscriptions`                                                     |
| `submit-prediction`      | POST   | Lock a prediction (atomic)                                                                            | `predictions` · `coin_transactions` · `prediction_rate_limits`           |
| `sync-fixtures`          | CRON   | Sync API-Football fixtures                                                                            | `matches`                                                                |
| `sync-live-scores`       | CRON   | Sync live match scores                                                                                | `matches` · `match_events`                                               |
| `totw-cron`              | CRON   | Compute Tipster of the Week                                                                           | `tipster_of_the_week`                                                    |
| `verify-receipt`         | POST   | IAP receipt verification                                                                              | `coin_transactions` · `user_subscriptions` · `chat_cooldown_bypasses`    |
| `wheel-engine`           | POST   | Wheel spin logic + reward                                                                             | `wheel_logs` · `coin_transactions`                                       |
| `_shared/`               | —      | Shared helpers: `cors.ts` · `auth.ts` · `error.ts` · `logger.ts` · `idempotency.ts` · `rate_limit.ts` |

---

## 6. DATABASE SCHEMA (grouped by domain)

### Auth & Identity

`auth.users` · `profiles` · `eula_acceptances` · `audit_logs` · `user_export_requests`

### Economy

`coin_transactions` · `coin_packs` · `user_subscriptions` · `idempotency_keys` · `prediction_rate_limits`

### Predictions

`predictions` · `matches` · `match_events` · `match_lineups` · `match_stats` · `match_trading_positions` · `trade_history`

### Chat

`chat_rooms` · `chat_messages` · `chat_message_pins` · `chat_blocks` · `chat_rate_limit_state` · `chat_cooldown_bypasses` · `match_room_presence`

### Tipsters

`tipster_profiles` · `tipster_follows` · `tipster_xp_transactions` · `tipster_of_the_week` · `tipster_profile_pins`

### Gamification

`user_mission_progress` · `wheel_stats` · `wheel_logs` · `scratch_cards` · `scratch_stats` · `shootout_stats` · `shootout_logs` · `quiz_answers` · `user_badges` · `streak_multipliers_log`

### Social

`referrals` · `moderation_reports` · `mod_actions` · `reaction_boost_awards` · `coin_drop_claims` · `country_war_entries`

### Store & Inventory

`user_inventory` · `item_usage_log` · `avatar_inventory` · `stand_bookings` · `stand_slots` · `stand_visibility_metrics`

### Notifications

`notifications` · `fcm_tokens`

### Analytics & Ops

`analytics_events` · `feature_flags` · `ef_rate_limit_state`

---

## 7. ROUTER (app/lib/core/router/app_router.dart)

### Shell routes (bottom nav)

| Tab         | Index | Route          | Screen              |
| ----------- | ----- | -------------- | ------------------- |
| Home        | 0     | `/`            | `HomeScreen`        |
| Chat        | 1     | `/chat`        | `RoomsScreen`       |
| (FAB)       | 2     | —              | Coin FAB action     |
| Leaderboard | 3     | `/leaderboard` | `LeaderboardScreen` |
| Profile     | 4     | `/profile`     | `ProfileScreen`     |

### Deep routes (push)

`/match/:id` · `/tipster/:id` · `/paywall` · `/store` · `/settings` · `/badges` · `/divisions` · `/history` · `/inventory` · `/search` · `/missions` · `/wheel` · `/scratch` · `/shootout` · `/quiz/:id` · `/chat/:roomId` · `/voice/:roomId` · `/marketplace` · `/trade/:matchId` · `/trade-history` · `/hall-of-fame` · `/tournament` · `/admin` · `/notifications` · `/notification-settings` · `/responsible-play` · `/avatar-shop` · `/avatar-showcase` · `/global-activity`

### Auth routes (no shell)

`/login` · `/otp` · `/age-gate` · `/onboarding/*` (language/country/club/username/tutorial)

---

## 8. DESIGN SYSTEM PRIMITIVES (app/lib/shared/)

### Tokens

| Token      | File                    | Values                                                                         |
| ---------- | ----------------------- | ------------------------------------------------------------------------------ |
| Colors     | `app_colors.dart`       | 28 named tokens (navy/teal/gold/surface/danger/warn/success/muted/divider/...) |
| Spacing    | `app_spacing.dart`      | x0..x24 (0/4/8/12/16/20/24/28/32/40/48/56/64/80/96)                            |
| Radius     | `app_spacing.dart`      | xs/sm/md/lg/xl/xxl/full (8/12/16/20/24/32/999)                                 |
| Elevation  | `app_spacing.dart`      | flat/raised/lifted/floating (4 BoxShadow presets)                              |
| Curves     | `rivala_curves.dart`    | bounce/snap/flow (320/220/380ms)                                               |
| Typography | `brand_typography.dart` | display/body/mono factories + monoLarge/Medium/Small constants                 |

### Widgets

| Widget                  | Purpose                                                 |
| ----------------------- | ------------------------------------------------------- |
| `RivalaGlass`           | Frosted glass container (chip/card/sheet/modal presets) |
| `RivalaSheet`           | Premium bottom sheet (radius 32, glass, handle)         |
| `RivalaDialog`          | Confirm/destructive dialog                              |
| `RivalaSnackbar`        | Glass snackbar (info/success/warning/error)             |
| `ArenaCard`             | Base card with border + padding                         |
| `ArenaScaffold`         | Screen scaffold with back button                        |
| `EmptyStateWidget`      | Empty list placeholder                                  |
| `ErrorStateWidget`      | Error display (danger/warning/muted)                    |
| `ShimmerCard`           | Teal-tinted loading shimmer                             |
| `MinTouchTarget`        | 44×44 minimum tap area                                  |
| `AnimatedCheck`         | Draw-on checkmark 400ms                                 |
| `ErrorShake`            | Horizontal shake 320ms                                  |
| `OfflineBanner`         | Connectivity lost banner                                |
| `CoinBalanceChip`       | Animated coin counter                                   |
| `CountryFlag`           | SVG flag from submodule                                 |
| `RivalaAvatar`          | User avatar with premium gold border                    |
| `PulseRipple`           | Live dot ripple animation                               |
| `GlowPulse`             | Ambient glow animation                                  |
| `FloatingRewardOverlay` | Coin/XP gain celebration                                |
| `FootballFieldPattern`  | Hexagonal field background                              |
| `DivisionBadgeWidget`   | League division badge                                   |
| `StreakMultiplierBadge` | x2/x3 streak indicator                                  |
| `TipsterLevelBadge`     | XP level badge                                          |

---

## 9. EXTERNAL INTEGRATIONS

| Service       | Package/SDK                            | Purpose                              |
| ------------- | -------------------------------------- | ------------------------------------ |
| Supabase      | `supabase_flutter`                     | Auth + DB + Realtime + Storage + EFs |
| Firebase      | `firebase_core` + `firebase_messaging` | Push notifications (FCM)             |
| AdMob         | `google_mobile_ads`                    | Rewarded + RewardedInterstitial ads  |
| ATT           | `app_tracking_transparency`            | iOS IDFA consent                     |
| Apple Sign In | `sign_in_with_apple`                   | iOS authentication                   |
| Sentry        | `sentry_flutter`                       | Error tracking + performance         |
| API-Football  | REST (via `api_football_client.dart`)  | Match fixtures + live scores         |
| Mistral AI    | REST (via `moderate-message` EF)       | Chat content moderation              |
| Stripe        | Webhook EF                             | Web payment processing               |

---

## 10. COMPLIANCE RAILS

| Requirement                | Implementation                                                | Status |
| -------------------------- | ------------------------------------------------------------- | ------ |
| Apple 5.3.4 (no gambling)  | Virtual coins only, banned-words audit, age gate 18+          | ✅     |
| Apple 3.1.1 (IAP only)     | StoreKit for all digital goods, no third-party billing in-app | ✅     |
| GDPR Art. 17 (deletion)    | `delete-account` EF cascade + audit_logs                      | ✅     |
| GDPR Art. 20 (portability) | `export-user-data` EF ZIP export                              | ✅     |
| EULA consent               | Versioned acceptance + re-acceptance modal                    | ✅     |
| ATT (iOS 14.5+)            | `app_tracking_transparency` prompt before ad load             | ✅     |
| Responsible play           | Session cap + spending limit + self-exclusion                 | ✅     |
| RLS audit                  | All tables have row-level security policies                   | ✅     |
| No cashout                 | DB trigger blocks any real-money withdrawal                   | ✅     |

---

## 11. BLOCKERS HUMAIN (cannot ship without Anouar)

| Item                  | Action                                     |
| --------------------- | ------------------------------------------ |
| AdMob prod IDs        | Create AdMob account + 4 ad units          |
| Stand Pack SKUs       | Create in App Store Connect + Play Console |
| Tagline lock          | Pick trinôme or current                    |
| Rive vs Lottie        | Decision for cinematic onboarding          |
| Impeller QA           | 30min device session                       |
| Production submission | ASC + Play Console builds 10 juin          |
| Supabase DPA          | Legal counter-sign                         |

---

_End of Architecture Map · 2026-05-19 · Kiro CTO Master_
