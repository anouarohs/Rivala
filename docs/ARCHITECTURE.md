# RIVALA - Technical Architecture

Last synced: 2026-04-23
Repo state: S69 repo-truth hardening

## Stack

- Mobile: Flutter 3.x, Riverpod, go_router, easy_localization
- Backend: Supabase PostgreSQL, Auth, Realtime, Storage, Edge Functions in Deno
- Web: Next.js 14 App Router
- CI: GitHub Actions on `main`

## Monorepo layout

```text
rivala/
|- app/        Flutter mobile app
|- web/        public web companion and checkout surface
|- supabase/   migrations, SQL, Edge Functions
|- docs/       technical, release, and product docs
|- scripts/    bootstrap and validation helpers
|- shared/     design tokens
```

## Mobile architecture

### Entry and boot

Primary entry point: `app/lib/main.dart`

Boot sequence includes:

1. Flutter bindings
2. localization init
3. guarded Firebase init
4. Supabase init
5. shared preferences init
6. `ProviderScope`
7. `MaterialApp.router`

### Routing

Router source: `app/lib/core/router/app_router.dart`

Primary top-level routes:

- `/splash`
- `/login`
- `/login/otp`
- `/onboarding`
- `/hall-of-fame`
- `/tournament-hub`
- `/global-activity`
- `/notifications`
- `/admin`
- `/marketplace/match`

Shell tabs:

- `/` -> Home
- `/explore` -> Tipsters
- `/missions` -> Missions
- `/chat` -> Rooms
- `/profile` -> Profile

Important nested routes:

- `/match/:id`
- `/explore/tipster/:id`
- `/missions/quiz/:id`
- `/missions/shootout`
- `/missions/wheel`
- `/chat/room/:id`
- `/chat/room/:id/voice`
- `/profile/settings`
- `/profile/badges`
- `/profile/store`
- `/profile/picks`
- `/profile/inventory`
- `/profile/divisions`
- `/profile/avatar-shop`

### State model

The app does not use `flutter_hooks`.
State is primarily driven by Riverpod providers, not hook widgets.

Active provider families include:

- auth/session providers
- profile and coin-balance streams
- notifications stream and unread count
- matches and live match streams
- prediction submit notifier and history provider
- chat room notifiers and realtime streams
- tipster discovery and leaderboard providers
- missions, quizzes, wheel, and shootout providers

## Backend architecture

### Database

- `49` committed migrations
- `coins_balance` is the repo-truth profile wallet column
- `recent_form` is present via `0047_recent_form.sql`
- `prediction_rate_limits` exists via `0046_rate_limits.sql`

### Edge Functions

Confirmed runtime functions:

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

### Core flows

Prediction flow:

1. app opens prediction sheet
2. app calls `submit-prediction`
3. backend validates auth, lock window, and funds
4. database writes prediction and ledger side effects
5. `settle-predictions` later settles completed matches

Commerce flow:

1. public web `/boost` creates a checkout session via `/api/checkout`
2. Stripe webhook validates signature
3. server-side booking activation occurs after checkout completion

Notification flow:

1. app stores FCM tokens
2. backend sends localized payloads via `send-push-notification`
3. app stores and renders in-app notifications via realtime

## Web architecture

App Router entries currently present:

- `/`
- `/boost`
- `/privacy`
- `/terms`
- `/support`
- `/api/checkout`
- `layout.tsx`
- `sitemap.ts`

The only active React hook-heavy page in the public web app is `/boost`.
The landing and legal pages are mostly static content plus motion.

## Known open gaps

- real mobile IAP flow is not wired yet
- wallet / transaction history UI is still missing
- some historical archived docs still describe old sprint or schema truth
