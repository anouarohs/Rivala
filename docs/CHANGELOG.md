# Changelog

All notable changes to Rivala will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [P22] - 2026-04-18 — Structural Stabilization

### P22 Added
- **Zero-Error State**: Resolved 100+ compilation errors across all modules to reach `flutter analyze` 0 errors.
- **RivalaMatch**: Global refactor from `Match` to `RivalaMatch` to eliminate Dart native naming conflicts.
- **Deep-Linking**: Refactored `ChatRoomScreen` and router to handle direct room IDs with fallback room objects.
- **Type Safety**: Implemented explicit casting for Supabase JSON responses and secured coin balance streams.

### Pass 1 Fixed
- **Const Violations**: Removed illegal `const` usages with `.tr()` in TabBars and Mission views.
- **Query Optimization**: Corrected Supabase/Postgrest filter orders in repository layers.

## [1.0.0] - 2026-04-18

### Rivala MVP Official Launch

The initial feature-complete release of Rivala, the football-first prediction social network for the MENA region.

#### Core Features
- **Auth**: OTP and Google Sign-in with a 4-step personalized onboarding (Language, Country, Club, Identity).
- **Match Feed**: Real-time live scores and upcoming fixtures across all major global and MENA leagues.
- **Prediction Engine**: Atomic virtual coin economy with 4 pick types and multipliers.
- **Rivala Protect**: 10% coin cashback for all lost predictions to encourage engagement.
- **Social Chat**: 27+ permanent rooms with AI-driven moderation and real-time reactions.
- **Tipster Marketplace**: Public verified profiles with track records and sponsored "Stands" for visibility.
- **Gamification**: 7-tier division system (Rookie to Icon), 50+ unique badges, and global/weekly leaderboards.
- **Engagement**: Daily missions, interactive quizzes, and a viral referral system.
- **Localization**: Native support for **Arabic (RTL)**, French, and English.
- **Push Notifications**: Real-time outcome alerts and system notifications via FCM.

---

## [P27] - 2026-04-18/19 — UHD Visual Overhaul & Arena Branding

### P27 Added
- **Branding DNA**: Implemented the custom "Double-R Mirror" logo as the new core symbol of the brand (Duel identity).
- **Football DNA Pattern**: Created a custom hexagonal/pitch-line background pattern (`FootballFieldPattern`) to skin all dark surfaces.
- **Arena Navigation**: Completely custom, glassmorphic bottom navigation bar (`ArenaBottomNav`) featuring a central "Goal Post" button for games.
- **Goal Post Icon**: Premium `CustomPainter` icon with metallic brushed-titanium finish and pulsating crystalline net.
- **UHD Match Cards**: Integrated rolling neon gradients and score-flip animations for live matches.
- **W/L/D Records**: Color-coded performance trackers (Green/Red/Amber) integrated into FUT Tipster cards and profiles.

### P27 Updated
- **Nav Structure**: Realigned the app into 5 strategic branches: Home, Explore, Missions (Arena), Chat, and Profile.
- **Luxury Aesthetic**: Refined all "aggressive" neon glows towards a sophisticated "Luxury Tech" finish (Titane + Crystal).
- **Terminology Purge**: Successfully removed all 100+ occurrences of betting-related terms (Bet, Stake, Login) in favor of the "Arena" vocabulary.
- **Hero Login**: Full overhaul of the login screen with high-fidelity player silhouettes and premium glassmorphism.

---

## [Unreleased]

### P16 — Launch Day (2026-04-18)

#### P16 Added
- **Final Sync**: Documentation alignment for the 1.0.0 release.
- **Verification**: Entry point cleanup and production environment checks.

### P15 — Launch Prep & Production Verification (2026-04-18)

#### P15 Added
- **Empty States**: Localized "No Data" views for Home, Chat, Missions, and Quizzes.
- **Rivala Cleanup**: Automated refund logic for stalled matches (>24h).
- **Hero Verification**: Confirmed cinematic visuals for Home, Store, and Quizzes.

#### P15 Updated
- **Security Audit**: Verified Row Level Security (RLS) for all 43 tables.
- **Localization Sweep**: Final string externalization for Chat and Missions.

... (previous P-phases omitted for brevity in this entry) ...

---

### Version History

- **1.0.0 — MVP Launch (current)**
- 0.1.0-alpha — Project Bootstrap
