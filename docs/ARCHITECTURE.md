# Rivala Architecture

## Overview

Rivala is built as a monorepo with three main components:

1. **Flutter Mobile App** — iOS + Android native
2. **Next.js Web Companion** — Landing + public pages
3. **Supabase Backend** — Postgres + Edge Functions + Realtime

## Architecture Principles

1. **Mobile-first** — Flutter app is the primary experience
2. **Backend as code** — All Supabase config in repo
3. **Design tokens** — Single source of truth in `shared/tokens.json`
4. **Type safety** — TypeScript strict, Dart null-safety
5. **Security by default** — RLS on all tables, no secrets in repo
6. **Realtime-first** — WebSocket for live scores, chat, notifications
7. **Offline-capable** — Hive cache for critical data

## Tech Stack

### Mobile (Flutter)

- **Framework**: Flutter 3.22+
- **State**: Riverpod 2.x
- **Navigation**: go_router v14+
- **HTTP**: dio + retrofit
- **Realtime**: supabase_flutter WebSocket
- **Local DB**: hive_ce
- **Push**: firebase_messaging
- **IAP**: in_app_purchase
- **Analytics**: PostHog + Sentry

### Web (Next.js)

- **Framework**: Next.js 14 App Router
- **Language**: TypeScript 5.x strict
- **Styling**: Tailwind CSS 3.4 + shadcn/ui
- **State**: TanStack Query 5.x
- **Auth**: @supabase/auth-helpers-nextjs
- **i18n**: next-intl (FR/AR/EN)
- **Hosting**: Vercel

### Backend (Supabase)

- **Database**: PostgreSQL 15+
- **Auth**: Supabase Auth (magic link, OAuth)
- **Storage**: Supabase Storage (avatars, badges, etc.)
- **Realtime**: Postgres changes via WebSocket
- **Functions**: Deno Edge Functions
- **Region**: EU (Frankfurt or Paris)

### External Services

- **API-Football**: Fixtures, live scores, odds
- **Stripe**: Stand payments (web)
- **Apple IAP**: Coins + Premium (iOS)
- **Google Play Billing**: Coins + Premium (Android)
- **FCM**: Push notifications
- **Mistral**: Chat moderation
- **Sentry**: Error tracking
- **PostHog**: Product analytics

## Data Flow

### Live Scores

```
API-Football → Edge Function (cron 30s) → Postgres → Realtime → Flutter/Web
```

### Predictions

```
User → Flutter → Supabase RPC → Postgres (with RLS) → coin_transactions ledger
```

### Chat

```
User → Flutter → Supabase Realtime → Postgres chat_messages → All room members
```

### Tipster Marketplace

```
Tipster → Web → Stripe → Edge Function webhook → Postgres stand_bookings → Flutter display
```

## Security Model

### Row Level Security (RLS)

All tables have RLS policies:

- `profiles`: Users can read all, update only their own
- `predictions`: Users can read own + public tipsters, insert own only
- `chat_messages`: Users can read room messages if member, insert if not banned
- `coin_transactions`: Users can read own only, insert via RPC only
- `stand_bookings`: Tipsters can read own, admins can read all

### Authentication

- Magic link email (primary)
- Google OAuth (secondary)
- Apple OAuth (iOS)
- Phone OTP (future)

### Secrets Management

- All secrets in `.env` (never committed)
- Supabase Vault for API keys in Edge Functions
- Stripe webhook signature verification
- IAP receipt validation server-side

## Performance

### Mobile

- Shimmer loading on all lists
- Cached network images
- Hive for offline data
- Lazy loading infinite scroll
- Optimistic UI updates

### Web

- Static generation for landing
- ISR for match pages (revalidate 30s)
- Edge caching for tipster profiles
- Image optimization via Next.js
- Code splitting per route

### Database

- Indexes on all foreign keys
- Composite indexes for leaderboards
- Materialized views for aggregates
- Partitioning for chat_messages (by month)
- VACUUM scheduled weekly

## Scalability

### Current Limits (MVP)

- 10K DAU
- 100 concurrent live matches
- 1K messages/minute chat
- 100 tipsters

### Scale Plan (Post-Launch)

- Read replicas for leaderboards
- Redis for hot data (live scores cache)
- CDN for static assets
- Edge Functions auto-scale
- Postgres connection pooling

## Monitoring

- Sentry for crashes
- PostHog for funnels
- Custom Edge Function healthcheck
- Supabase dashboard metrics
- Stripe dashboard for payments

## Deployment

### Environments

- **dev**: Local (Supabase CLI + localhost)
- **staging**: Supabase cloud + Vercel preview
- **prod**: Supabase cloud + Vercel + App Stores

### CI/CD

- GitHub Actions for lint + build
- Automated Supabase migrations on push
- Vercel auto-deploy on merge to master
- Manual App Store releases (Shorebird OTA for hotfixes)

## Folder Structure

See `RIVALA_CLAUDE.md` section 2.1 for complete monorepo layout.

## Next Steps

1. Complete S0 bootstrap
2. Implement auth flow (S1)
3. Build live scores (S2)
4. Add predictions (S3)
5. Launch chat (S4)
