# RIVALA - TECHNICAL ARCHITECTURE

Last synced: 2026-04-22
Repo state: post-S67, pre-full S68 closeout

## Stack

- Mobile: Flutter 3.x, Riverpod, go_router, easy_localization
- Backend: Supabase (PostgreSQL, Auth, Realtime, Edge Functions in Deno)
- Web: Next.js 14 App Router
- CI: GitHub Actions on `main`

## Monorepo Layout

```text
rivala/
|- app/        Flutter mobile app
|- supabase/   Migrations, SQL, Edge Functions
|- web/        Public web companion and checkout flows
|- docs/       Product, release, and technical documentation
```

## Mobile App

### Entry Point

`app/lib/main.dart`

Boot sequence:

1. `WidgetsFlutterBinding.ensureInitialized()`
2. `EasyLocalization.ensureInitialized()`
3. Firebase init attempt with guarded fallback
4. `Supabase.initialize()`
5. `SharedPreferences.getInstance()`
6. `ProviderScope` + `MaterialApp.router`

### Routing

`app/lib/core/router/app_router.dart`

Primary flow:

1. `/splash`
2. `/login`
3. `/login/otp`
4. `/onboarding`
5. Shell app routes after auth

Shell tabs:

- `/` -> `HomeScreen`
- `/explore` -> `TipstersScreen`
- `/missions` -> `MissionsScreen`
- `/chat` -> `RoomsScreen`
- `/profile` -> `ProfileScreen`

Deep routes currently wired:

- `/match/:id`
- `/chat/room/:id`
- `/chat/room/:id/voice`
- `/explore/tipster/:id`
- `/leaderboard`
- `/tournament-hub`
- `/hall-of-fame`
- `/global-activity`
- `/missions/shootout`
- `/missions/wheel`
- `/missions/quiz/:id`
- `/profile/store`
- `/profile/inventory`
- `/profile/badges`
- `/profile/divisions`
- `/profile/settings`
- `/profile/avatar-shop`
- `/marketplace/match`
- `/marketplace/match/history`
- `/marketplace/match/:id`
- `/admin`

### Feature Modules

`app/lib/features/`

- `auth` -> email OTP flow, auth state, onboarding handoff
- `onboarding` -> language, country, club, username
- `home` -> live cards, activity, discovery
- `live` -> match detail, stats, commentary, IA analyst card
- `predict` -> prediction sheet and submit flow
- `chat` -> rooms, room detail, voice room, shared content bubble
- `tipsters` -> discovery, follow, profile, metrics widgets
- `leaderboard` -> rankings, tournament hub, hall of fame
- `missions` -> daily loop, shootout, wheel, quiz
- `store` -> coin packs and premium surfaces
- `inventory` -> unlocked items
- `profile` -> profile, divisions, badges, avatar shop
- `stands` -> sponsored placements and slots
- `marketplace` -> match trading surfaces
- `admin` -> moderation and operator surfaces

### Shared UI

`app/lib/shared/widgets/`

Key shared widgets:

- `ArenaScaffold`
- `ArenaCard`
- `ArenaBottomNav`
- `ArenaTicker`
- `DivisionBadgeWidget`
- `StatCard`
- `EmptyStateWidget`
- `FloatingRewardOverlay`
- `GoalPostIcon`
- `FootballFieldPattern`

## Backend

### Database

- PostgreSQL via Supabase
- `45` migration files currently present
- RLS is enabled on user-facing data tables

### Edge Functions

`13` Edge Functions plus `_shared` utilities:

- `archive-match-room`
- `compute-rival-alerts`
- `create-match-room`
- `ia-analyst`
- `moderate-message`
- `send-push-notification`
- `settle-predictions`
- `shootout-engine`
- `stripe-webhook`
- `submit-prediction`
- `sync-fixtures`
- `sync-live-scores`
- `wheel-engine`

### Core Runtime Flows

Prediction flow:

1. User opens prediction sheet
2. App calls `submit-prediction`
3. Backend validates auth, match lock, and funds
4. DB writes prediction + coin ledger
5. Settlement later runs through `settle-predictions`

Match/community flow:

1. Fixture sync writes `matches`
2. Match rooms are created or archived by Edge Functions
3. Chat and live data update through Supabase Realtime

Revenue flow:

1. Web checkout creates Stripe checkout session
2. Webhook validates signature
3. User tier or purchase effect is applied server-side

## Localization

Supported locales:

- `fr` -> primary product language
- `ar` -> RTL support
- `en` -> fallback locale

Translation assets live in:

- `app/assets/translations/fr.json`
- `app/assets/translations/ar.json`
- `app/assets/translations/en.json`

## Design Constraints

Brand constants used across app and web:

- Background: `#050E12`
- Primary: `#14E7B8`
- Secondary: `#1FD5FF`
- Surface: `#071018`
- Surface 2: `#0D1924`

Typography rules:

- `SpaceGrotesk` -> headers and CTA surfaces
- `JetBrainsMono` -> all numeric surfaces
- `Inter` -> body copy

## Known S68 Gaps

These are intentionally tracked as active work, not architecture truth:

- Apple Sign In is not fully wired yet
- Android release signing still needs final hardening
- `recent_form` persistence is not yet part of the confirmed schema
- submit-prediction rate limiting is being hardened during S68

