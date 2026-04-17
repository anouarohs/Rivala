# Next Steps — Post S0 Bootstrap

## Immediate Actions (Before Starting S1)

### 1. Install Dependencies

```bash
# Flutter
cd app
flutter pub get
cd ..

# Next.js
cd web
npm install
cd ..

# Supabase CLI (if not installed)
npm install -g supabase
```

### 2. Initialize Supabase Local

```bash
cd supabase
supabase init  # If not already done
supabase start
cd ..
```

This will:
- Start local PostgreSQL on port 54322
- Start Supabase Studio on http://localhost:54323
- Apply migrations from supabase/migrations/
- Create local .env with connection strings

### 3. Test Local Environment

```bash
# Run all services
./scripts/launch_local.sh

# Or manually:
# Terminal 1: Supabase
cd supabase && supabase start

# Terminal 2: Next.js
cd web && npm run dev

# Terminal 3: Flutter
cd app && flutter run
```

### 4. Verify Setup

- [ ] Flutter app runs on iOS simulator
- [ ] Flutter app runs on Android emulator
- [ ] Next.js runs on http://localhost:3000
- [ ] Supabase Studio accessible at http://localhost:54323
- [ ] Can connect to local Postgres
- [ ] Migrations applied successfully

## S1 — Auth & Onboarding (Next Sprint)

### Objectives

1. Implement Supabase Auth (magic link + OAuth)
2. Create onboarding flow (country, club, username)
3. Profile creation with initial 500 coins
4. Basic navigation structure

### Tasks Breakdown

#### Backend (Supabase)

- [ ] Configure Auth providers in Supabase dashboard
- [ ] Create Edge Function: `create-profile` (triggered on signup)
- [ ] Create Edge Function: `grant-signup-bonus` (500 coins)
- [ ] Add clubs table + seed data
- [ ] Add leagues table + seed data

#### Mobile (Flutter)

- [ ] Create auth feature folder structure
- [ ] Implement magic link login screen
- [ ] Implement Google OAuth button
- [ ] Implement Apple OAuth button (iOS only)
- [ ] Create onboarding screens:
  - Welcome screen
  - Country selection
  - Club selection
  - Username input
  - Profile creation
- [ ] Setup go_router with auth guards
- [ ] Create home screen skeleton
- [ ] Implement logout flow

#### Web (Next.js)

- [ ] Create auth pages (login, callback)
- [ ] Implement Supabase Auth helpers
- [ ] Create waitlist form on landing
- [ ] Add email collection to Supabase

#### Testing

- [ ] Test magic link flow end-to-end
- [ ] Test OAuth flows (Google, Apple)
- [ ] Test profile creation
- [ ] Test initial coins grant
- [ ] Test username uniqueness validation

### Success Criteria

- User can sign up with email magic link
- User can sign up with Google OAuth
- User can sign up with Apple OAuth (iOS)
- User completes onboarding (country, club, username)
- User receives 500 initial coins
- User lands on home screen
- User can logout and login again

## S2 — Live Scores (After S1)

### Objectives

1. Integrate API-Football
2. Sync fixtures to database
3. Display live scores
4. Match detail screen
5. Follow matches feature

### Key Files to Create

- `supabase/functions/sync-fixtures/index.ts`
- `supabase/functions/sync-live-scores/index.ts`
- `app/lib/features/live/`
- `app/lib/features/match/`
- `web/src/app/scores/page.tsx`
- `web/src/app/match/[id]/page.tsx`

## Technical Debt to Address

None yet — S0 is clean.

## Questions to Resolve

1. Which API-Football plan to start with? (Free tier for dev, Pro $19/mo for launch)
2. Which Supabase region? (EU Frankfurt or Paris for MENA+Europe)
3. Which payment processor for stands? (Stripe only, or add PayPal?)
4. Which push notification service? (FCM only, or add OneSignal?)

## Resources Needed

- [ ] API-Football API key (free tier for now)
- [ ] Supabase project (free tier for dev)
- [ ] Google OAuth credentials
- [ ] Apple Developer account (for Apple OAuth)
- [ ] Test devices (iOS + Android)

## Blockers

None currently.

## Notes

- All non-negotiables from RIVALA_CLAUDE.md are respected
- No secrets in repo (verified)
- RLS enabled on all tables
- Design tokens system in place
- Documentation complete for S0
- CI/CD pipelines configured

---

**Last Updated**: 2026-04-17  
**Current Sprint**: S0 (Complete)  
**Next Sprint**: S1 — Auth & Onboarding  
**Version**: 0.1.0-alpha
