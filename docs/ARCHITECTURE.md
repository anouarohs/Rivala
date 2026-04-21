# Rivala — Architecture

Last updated: 2026-04-21 (S67 state)

---

## Overview

Rivala is a monorepo with three layers:

```
rivala/
├── app/          Flutter mobile (iOS + Android)
├── web/          Next.js companion (landing + tipster checkout)
├── supabase/     Backend as code (Postgres + Edge Functions)
├── shared/       Design tokens
└── docs/         Architecture + specs
```

---

## Flutter App

### Entry point

`app/lib/main.dart` — initializes Firebase, Supabase (PKCE), EasyLocalization, SharedPreferences, then mounts `ProviderScope` → `RivalaApp`.

### Router

`app/lib/core/router/app_router.dart` — GoRouter v14 with auth redirect guard.

**Auth flow:**

1. `/splash` → `ArenaSplashScreen` (health check + 3s delay)
2. No session → `/login` → `/login/otp` → onboarding check
3. No username → `/onboarding` (4 steps: language, country, club, username)
4. Authenticated + onboarded → `/` (shell with bottom nav)

**Shell routes (IndexedStack bottom nav):**

- `0` → `/` — `HomeScreen`
- `1` → `/explore` — `TipstersScreen`
- `2` → `/missions` — `MissionsScreen`
- `3` → `/chat` — `RoomsScreen`
- `4` → `/profile` — `ProfileScreen`

**Deep routes (push on top of shell):**

- `/match/:id` — `MatchDetailScreen`
- `/chat/room/:id` — `ChatRoomScreen`
- `/explore/tipster/:id` — `TipsterProfileScreen`
- `/profile/store` — `StoreScreen`
- `/profile/inventory` — `InventoryScreen`
- `/profile/badges` — `BadgesScreen`
- `/profile/divisions` — `DivisionsScreen`
- `/profile/settings` — `SettingsScreen`
- `/profile/avatar-shop` — `AvatarShopScreen`
- `/missions/shootout` — `ShootoutScreen`
- `/missions/wheel` — `RivalWheelScreen`
- `/missions/quiz/:id` — `QuizPlayScreen`
- `/leaderboard` — `LeaderboardScreen`
- `/tournament-hub` — `TournamentHubScreen`
- `/hall-of-fame` — `HallOfFameScreen`
- `/global-activity` — `GlobalActivityScreen`
- `/marketplace/match` — `MatchMarketplaceScreen`
- `/marketplace/match/history` — `TradingHistoryScreen`
- `/marketplace/match/:id` — `MatchTradeDetailScreen` (`state.extra` carries `RivalaMatch`)
- `/chat/room/:id/voice` — `VoiceRoomScreen`
- `/admin` — `AdminDashboardScreen`

### State management

Riverpod 2.x. All providers in `app/lib/core/providers/` and feature `data/` layers.

**Global providers (`supabase_provider.dart`):**

- `supabaseClientProvider` — `SupabaseClient` singleton
- `currentUserProvider` — `User?` from auth state
- `currentUserIdProvider` — `String?` user ID
- `isAuthenticatedProvider` — `bool`
- `supabaseSessionProvider` — `StreamProvider<Session?>`
- `coinBalanceProvider` — `StreamProvider<int>` (realtime stream on `profiles.coins`)
- `watchCoinBalanceProvider` — alias for `coinBalanceProvider`
- `featureFlagProvider` — `FutureProvider.family<String?, String>` (reads `feature_flags` table)
- `currentProfileStreamProvider` — `StreamProvider<Map?>` (realtime profile)
- `livePicksCountProvider` — `FutureProvider<int>` (24h prediction count for HUD)

### Feature modules

| Module        | Data layer                                                                                  | Key screens                                                              |
| ------------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `auth`        | `auth_repository.dart`, `auth_notifier.dart`                                                | `LoginScreen`, `OtpVerifyScreen`                                         |
| `onboarding`  | `onboarding_repository.dart`                                                                | 4 step screens + `ArenaSplashScreen`                                     |
| `home`        | `matches_repository.dart`                                                                   | `HomeScreen`                                                             |
| `live`        | `match_stats_repository.dart`, `match_events_repository.dart`, `ia_analyst_repository.dart` | `MatchDetailScreen`                                                      |
| `predict`     | `prediction_repository.dart`                                                                | `PredictionSheet` (bottom sheet)                                         |
| `chat`        | `chat_repository.dart`                                                                      | `RoomsScreen`, `ChatRoomScreen`                                          |
| `tipsters`    | `tipster_repository.dart`                                                                   | `TipstersScreen`, `TipsterProfileScreen`                                 |
| `leaderboard` | —                                                                                           | `LeaderboardScreen`, `TournamentBanner`, `HallOfFameScreen`              |
| `missions`    | `missions_repository.dart`                                                                  | `MissionsScreen`, `ShootoutScreen`, `RivalWheelScreen`, `QuizPlayScreen` |
| `store`       | `store_repository.dart`                                                                     | `StoreScreen`                                                            |
| `inventory`   | —                                                                                           | `InventoryScreen`                                                        |
| `profile`     | `profile_repository.dart`, `economy_repository.dart`                                        | `ProfileScreen`, `BadgesScreen`, `DivisionsScreen`, `AvatarShopScreen`   |
| `stands`      | `stand_repository.dart`                                                                     | `StandHeroBanner`, `StandFeedCard`, `StandChatPin`                       |
| `marketplace` | `marketplace_repository.dart`                                                               | `MatchMarketplaceScreen`, `MatchTradeDetailScreen`                       |
| `admin`       | —                                                                                           | `AdminDashboardScreen`                                                   |

### Shared widgets

`app/lib/shared/widgets/`:

- `ArenaScaffold` — base scaffold with optional field pattern + bottom nav
- `ArenaCard` — glass card with 4 levels (default, subtle, elevated, glass)
- `ArenaBottomNav` — 5-tab nav with `PulseRipple` on live indicator
- `ArenaTicker` — horizontal scrolling live activity ticker
- `DivisionBadgeWidget` — colored badge for 7 division tiers
- `StatCard` — metric card (JetBrainsMono for numbers, SpaceGrotesk for labels)
- `ShimmerCard` — loading skeleton
- `EmptyStateWidget` — empty state with icon + title + subtitle
- `FloatingRewardOverlay` — animated coin/XP reward popup (heavy haptic)
- `FootballFieldPattern` — SVG hex pattern background
- `GlobalArenaHud` — live picks count HUD
- `NativeAdCard` — sponsored stand injection in feeds
- `RivalaAvatar` — avatar with division ring
- `PulseRipple` — animated live indicator dot
- `GoalPostIcon` — animated goal post icon
- `ArenaShareSheet` — share prediction card
- `ArenaBadgeCard` — badge display card
- `ArenaMapWidget` — country war map

### Theme

`AppColors` — single source of truth:

- `primary` = `#14E7B8` (teal)
- `accent` = `#1FD5FF` (cyan)
- `background` = `#050E12`
- `surface` = `#071018`
- `surface2` = `#0A1520`
- `surface3` = `#0D1C2A`
- `foreground` = `#E8F4F8`
- `mutedForeground` = `#8B95A1`
- `warning` = `#F5A524`
- `loss` = `#D93636`
- `win` = `#14E7B8`

Fonts: SpaceGrotesk (display/headings), Inter (body), JetBrainsMono (numbers/mono)

---

## Next.js Web Companion

`web/src/app/`:

| Route           | Type      | Purpose                                                |
| --------------- | --------- | ------------------------------------------------------ |
| `/`             | Client    | Landing page (hero, features, tipster B2B, WC2026 CTA) |
| `/boost`        | Client    | Tipster stand booking UI                               |
| `/privacy`      | Static    | Privacy policy (GDPR compliant)                        |
| `/terms`        | Static    | Terms of service                                       |
| `/support`      | Static    | Support center                                         |
| `/api/checkout` | API Route | Stripe checkout session creation                       |
| `/sitemap.xml`  | Auto      | Generated by `sitemap.ts`                              |

**Checkout flow:**

1. User selects slot + duration on `/boost`
2. POST `/api/checkout` → validates auth + social URL whitelist → creates `stand_bookings` (pending) → Stripe checkout session
3. Stripe redirects back → `stripe-webhook` Edge Function activates booking

**Social URL whitelist:** Telegram, X/Twitter, WhatsApp, Instagram only. No bookmaker links.

---

## Supabase Backend

### Database — 45 migrations

| Range     | Content                                                                                                                             |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| 0001–0002 | Core schema + RLS policies                                                                                                          |
| 0003–0012 | All feature tables (enums, profiles, matches, predictions, economy, chat, tipsters, stands, leaderboards, notifications/moderation) |
| 0013–0017 | Seed data (leagues, clubs, badges, stand slots, feature flags)                                                                      |
| 0018–0028 | Business logic RPCs (coin debit, settlement, gamification, quiz, missions, referrals, store)                                        |
| 0029–0033 | Refinements + critical fixes + coins column propagation                                                                             |
| 0034–0040 | Rival logic, avatars, shootout, wheel, daily rewards                                                                                |
| 0041–0045 | WC2026 missions, match trading, chat v2, admin moderation v2, launch gate controls                                                  |

**Key tables:**

- `profiles` — users (coins, xp, division, role, streak_days, trust_score)
- `matches` — fixtures from API-Football (partitioned events)
- `predictions` — picks with UNIQUE(user_id, match_id, pick_type)
- `coin_transactions` — append-only ledger
- `xp_transactions` — append-only XP ledger
- `chat_rooms` — 27 permanent rooms + match rooms
- `chat_messages` — partitioned by month, rate-limited RLS
- `stand_bookings` — Stripe-backed tipster placements
- `user_inventory` — store items owned by user
- `missions` / `user_mission_progress` — daily/weekly challenges
- `quizzes` / `quiz_answers` — football knowledge tests
- `avatars` / `user_badges` — cosmetics
- `shootout_stats` / `wheel_spins` / `daily_rewards` — mini-games
- `feature_flags` — runtime feature toggles (25 flags)
- `fcm_tokens` — push notification tokens
- `notifications` — notification audit log
- `leaderboard_snapshots` — weekly/global rankings
- `tipster_profiles` / `tipster_follows` — tipster system
- `referrals` — referral tracking

### Edge Functions (14)

| Function                 | Trigger             | Purpose                                                    |
| ------------------------ | ------------------- | ---------------------------------------------------------- |
| `sync-fixtures`          | Hourly cron         | Sync next 7 days fixtures from API-Football                |
| `sync-live-scores`       | Every 20s           | Poll live scores, push Realtime changes                    |
| `submit-prediction`      | User POST           | Atomic coin debit + prediction insert + booster            |
| `settle-predictions`     | Cron/manual         | Settle finished matches, award coins/XP, push notification |
| `create-match-room`      | Admin POST          | Idempotent match chat room creation                        |
| `archive-match-room`     | Admin POST          | Archive finished match rooms                               |
| `moderate-message`       | Post-INSERT trigger | Mistral AI moderation (FR/AR/EN), auto-mute                |
| `send-push-notification` | Internal call       | FCM v1 real dispatch (OAuth2 JWT)                          |
| `stripe-webhook`         | Stripe POST         | Activate stand booking on payment                          |
| `compute-rival-alerts`   | Cron                | Streak danger + rank overtake notifications                |
| `shootout-engine`        | User POST           | Server-side penalty shootout logic                         |
| `wheel-engine`           | User POST           | Server-side wheel spin with cooldown                       |
| `ia-analyst`             | User GET            | LLM tactical analysis for match detail                     |
| `_shared/`               | —                   | CORS, auth helpers, API-Football client                    |

### Key RPCs

- `debit_coins_for_prediction` — SELECT FOR UPDATE, prevents negative balance
- `settle_prediction_v3` — payout + 10% loss cashback (Rivala Protect)
- `claim_mission_reward` — mission completion with idempotency
- `submit_quiz_answers_v2` — server-side validation, 1 attempt per 24h
- `follow_tipster` / `unfollow_tipster` — atomic counter updates
- `track_stand_impression` / `track_stand_click` — telemetry
- `earn_badge` — badge unlock + XP bonus
- `update_user_stats` — division tier recalculation
- `claim_daily_bonus` — daily login reward
- `open_pack` — avatar pack opening

### Security model

- RLS on all 43 tables
- `coin_transactions`, `xp_transactions`, `admin_actions` — append-only (no DELETE/UPDATE)
- All financial operations via SECURITY DEFINER RPCs (service_role only)
- Stripe webhook signature verified via `constructEvent`
- Social URL whitelist on stand checkout
- Chat rate limit: 5 messages / 10 seconds (RLS policy)
- AI moderation post-INSERT on chat_messages

---

## Data flows

### Live scores

```
API-Football → sync-live-scores (20s) → matches table → Realtime → Flutter StreamProvider
```

### Prediction submit

```
Flutter → submit-prediction Edge Fn → debit_coins RPC (SELECT FOR UPDATE) → predictions INSERT → coin_transactions ledger → response
```

### Prediction settlement

```
settle-predictions cron → finished matches → settle_prediction_v3 RPC → coin credit + XP → send-push-notification → profiles.recentForm update
```

### Chat message

```
Flutter → chat_messages INSERT (RLS check) → moderate-message trigger (async) → Realtime broadcast → all room members
```

### Tipster stand booking

```
Web /boost → /api/checkout → stand_bookings INSERT (pending) → Stripe → stripe-webhook → stand_bookings UPDATE (active)
```

### Push notification

```
settle-predictions / compute-rival-alerts → send-push-notification → FCM v1 OAuth2 → device
```

---

## External dependencies

| Service        | Purpose                | Status                                                                    |
| -------------- | ---------------------- | ------------------------------------------------------------------------- |
| API-Football   | Fixtures + live scores | Free tier (10 calls/min) — needs Pro for launch                           |
| Stripe         | Stand payments         | Test mode — needs live keys for launch                                    |
| FCM / Firebase | Push notifications     | Configured — needs FIREBASE_SERVICE_ACCOUNT + FIREBASE_PROJECT_ID secrets |
| Mistral        | Chat moderation        | Integrated in moderate-message                                            |
| Sentry         | Error tracking         | SDK integrated, needs DSN                                                 |
| Supabase       | Full backend           | Free tier — needs Pro ($25/mo) for launch                                 |

---

## CI/CD

`.github/workflows/`:

- `flutter-ci.yml` — analyze + test + build APK on push to `main`
- `nextjs-ci.yml` — lint + type-check + build on push to `main`
- `supabase-ci.yml` — migration validation + secrets check on push to `main`

Flutter version: `3.41.0` stable
Node version: `20`
