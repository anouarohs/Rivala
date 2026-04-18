# Changelog

All notable changes to Rivala will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### P15 — Launch Prep & Production Verification (2026-04-18)

#### P15 Added

- **Empty States**: Localized "No Data" views for Home, Chat, Missions, and Quizzes to ensure a smooth user experience.
- **Rivala Cleanup**: Implemented automated prediction refund logic for matches stalled >24h to maintain ecosystem integrity.
- **Hero Verification**: Confirmed cinematic hero banners for Home, Store, and Quizzes (AI-generated).

#### P15 Updated

- **Security Audit**: Verified Row Level Security (RLS) for all 43 tables. Defensive policies are active for `profiles`, `coin_transactions`, and `xp_transactions`.
- **Localization**: Externalized and localized all remaining hardcoded strings in `RoomsScreen` and `MissionsScreen`.
- **Consistency**: Verified RTL support for Arabic in Leaderboards and Mission dashboards.

### P14 — Push Notifications (FCM) (2026-04-18)

#### P14 Added

- **FCM Client**: Created `NotificationService` for managing device tokens, handling foreground/background messages, and requesting permissions.
- **Token Registration**: Automated upsert of FCM tokens to the Supabase `fcm_tokens` table for cross-platform delivery (Android/iOS).
- **Server Dispatch**: Created `send-push-notification` Supabase Edge Function with localization support and notification auditing.
- **Automated Alerts**: Integrated notification triggers in the `settle-predictions` function. Users now receive alerts for Won/Lost predictions.

#### P14 Updated

- `main.dart` — Initialized Firebase and the `NotificationService` within the main app shell.
- `pubspec.yaml` — Confirmed `firebase_core` and `firebase_messaging` dependencies.

### P13 — Localization Deep-Dive (AR/FR/EN) (2026-04-18)

#### P13 Added

- **Infrastructure**: Integrated `easy_localization` with support for FR, AR, and EN.
- **Multilingual Content**: Added translation assets in `assets/translations/` covering the entire MVP surface.
- **Data Layer Localization**: Migration `0031_localization_support.sql` adding localized columns to Match, League, Quiz, and Mission tables.
- **Local Context**: `LocalizationContext` extensions for seamless model field translation.

#### P13 Updated

- `sync-fixtures` Edge Function — Now populates localized names for core leagues and teams.
- `MatchCard`, `PredictionSheet`, `DivisionsScreen`, `LeaderboardScreen` — Fully localized UI strings and data fields.
- **RTL Support**: Fixed non-directional layout issues in profile and leaderboard screens.

### P12 — Final Polish & Production Prep (2026-04-18)

#### P12 Added

- Premium cinematic assets for Home, Store, and Quizzes (AI-generated).
- Integrated `_HomeHero`, `_StoreHero`, and `_QuizHero` components.
- **Rivala Protect**: 10% coin cashback for lost predictions (Settlement v3).
- **Ambassadeur Mission**: Daily "Share prediction" mission with automated tracking.
- **Auto-Refunds**: Logic to refund abandoned or stalled matches after 24 hours.

#### P12 Updated

- `HomeScreen`, `StoreScreen`, `ProfileScreen` — Real-time wallet balance integration via live streams.
- `PredictionSheet` — Added cashback preview and post-prediction sharing dialog.
- Refined UI spacing and premium theme consistency across all core screens.

### P11 — Store Revamp (Bundles + Items + Packs) (2026-04-18)

#### P11 Added

- `supabase/migrations/0028_store_revamp_logic.sql` — Store items catalog, user inventory, and purchase/booster RPCs.
- `lib/features/store/` — Redesigned store UI and data repository.
- `lib/features/inventory/` — New inventory management view.
- `lib/features/predict/presentation/widgets/booster_selector.dart` — Real-time booster application from inventory.

#### P11 Updated

- `supabase/functions/submit-prediction/` — Now consumes boosters from the user's virtual inventory.

### P10 — Community & Social (Referrals + Advanced Feed) (2026-04-18)

#### P10 Added

- `supabase/migrations/0027_social_referral_logic.sql` — Secure referral system with auto-generated codes and milestone-based rewards.
- `lib/features/home/presentation/widgets/activity_feed.dart` — Real-time social feed displaying global accomplishments.
- `lib/features/profile/presentation/widgets/referral_card.dart` — Sharing and code entry UI for profiles.

### P9 — Quizzes + Daily Mission System (2026-04-18)

#### P9 Added

- `supabase/migrations/0024_quiz_logic.sql` — Secure quiz submission with server-side validation.
- `supabase/migrations/0025_mission_logic.sql` — Automated activity tracking (Predictions, Chat, Follows) and reward claims.
- `supabase/migrations/0026_seed_engagement.sql` — Initial football quizzes and mission catalog.
- `lib/features/missions/` — Full feature implementation: Missions/Quizzes dashboard and interactive player.

### P8 — Virtual Currency Loop + Pick Validation (2026-04-18)

#### P8 Added

- `supabase/migrations/0023_settlement_logic.sql` — Transaction-safe `settle_prediction` RPC and refined division progression (Win Rate + Wins).
- `supabase/functions/settle-predictions/index.ts` — Edge function for automated prediction resolution (1x2, score, BTTS, O/U).
- `lib/features/profile/presentation/screens/profile_screen.dart` — Integrated **Win Rate** card in the user profile.

### P7 — Leaderboards + Divisions + Badges (2026-04-18)

#### P7 Added

- `supabase/migrations/0022_gamification_logic.sql` — Automated division progression logic, badge awarding helpers, and leaderboard snapshot aggregation.
- `lib/features/profile/data/badges_repository.dart` — Repository for fetching badges and user earned status.
- `lib/features/profile/presentation/screens/badges_screen.dart` — Premium UI for viewing earned and locked badges.
- `lib/features/profile/presentation/screens/divisions_screen.dart` — Detailed road view of tiered divisions (Rookie to Icon).
- `lib/features/profile/presentation/screens/profile_screen.dart` — Integrated division badges and quick navigation to gamification screens.
- `lib/features/leaderboard/presentation/screens/leaderboard_screen.dart` — Added division icons to user entries and a persistent "Your Rank" footer.

### P6 — Stands Marketplace + Stripe (2026-04-18)

#### P6 Added

- `supabase/migrations/0021_stands_rpc.sql` — RPCs for fetching active stands with randomization and tracking telemetry (impressions/clicks).
- `supabase/functions/stripe-webhook/index.ts` — Edge function to handle Stripe webhooks and activate stand bookings.
- `web/src/app/boost/page.tsx` — Tipster booster dashboard with live mobile preview and Stripe integration.
- `web/src/app/api/checkout/route.ts` — Stripe Checkout API route.
- `features/stands/data/stand_repository.dart` — Flutter repository for stands and telemetry.
- `features/stands/presentation/widgets/stand_widgets.dart` — Premium `StandHeroBanner` and `StandChatPin` widgets.
- `home_screen.dart` — Integrated Hero Stands.
- `chat_room_screen.dart` — Integrated Chat Pins.
- `pubspec.yaml` — Added `visibility_detector` dependency.
- `web/package.json` — Added `stripe` and `@stripe/stripe-js` dependencies.

### P5 — Tipsters + Leaderboard (2026-04-18)

#### P5 Added

- `supabase/migrations/0020_tipster_follows_rls.sql` — RLS policies and RPC `follow_tipster`/`unfollow_tipster`.
- `core/models/tipster_profile.dart` — TipsterProfile and LeaderboardEntry models.
- `features/tipsters/data/tipster_repository.dart` — TipsterRepository with filters, leaderboard, and follow logic.
- `features/tipsters/presentation/widgets/tipster_card.dart` — Reusable premium card for tipster discovery.
- `features/tipsters/presentation/screens/tipsters_screen.dart` — Tabbed discovery (Verified/Top/Trending).
- `features/leaderboard/presentation/screens/leaderboard_screen.dart` — Rankings with Podium for Top 3.
- `features/profile/presentation/screens/profile_screen.dart` — User profile overview with stats and actions.
- Bottom navigation tabs 2, 3, 4 fully operational in `main.dart`.

### P4 — Chat System (2026-04-17)

#### P4 Added

- `supabase/migrations/0019_seed_chat_rooms.sql` — 27 permanent rooms (3 generals, 9 countries, 3 regions, 10 leagues, 2 transverses). REPLICA IDENTITY FULL on messages + reactions.
- `core/models/chat_room.dart` — ChatRoom model with type, scope, multilingual names, isLounge, isMatchRoom
- `core/models/chat_message.dart` — ChatMessage model + ChatReaction (7 types: but/rouge/masterclass/scam/hold/wtf/respect + emoji map)
- `features/chat/data/chat_repository.dart` — ChatRepository with realtime stream, presence channel, reaction toggle, optimistic soft delete. ChatRoomNotifier (autoDispose)
- `features/chat/presentation/screens/rooms_screen.dart` — Rooms grouped by category, lounge badge, refresh
- `features/chat/presentation/screens/chat_room_screen.dart` — Full chat: virtualized list, bubbles, reply, reactions bar, long-press menu, date dividers, 2-min soft delete, input (max 500 chars), presence count
- `supabase/functions/moderate-message/index.ts` — Mistral moderation API, banned_keywords from DB (feature_flags), auto-mute 24h (3 flags/1h), shadow ban for hate/harassment, 30-day ban for gambling keywords
- `supabase/functions/create-match-room/index.ts` — Idempotent match room creation 24h before kickoff
- `supabase/functions/archive-match-room/index.ts` — Read-only archive 2h after match finishes

### P3 — Predictions + Coin Economy (2026-04-17)

#### P3 Added

- `supabase/migrations/0018_debit_coins_rpc.sql` — `debit_coins_for_prediction` (SELECT FOR UPDATE, no double-spend), `credit_coins` refund helper, UNIQUE(user_id, match_id, pick_type)
- `supabase/functions/submit-prediction/index.ts` — Full prediction Edge Function with atomic debit, lock check, UNIQUE guard, best-effort refund
- `features/predict/data/prediction_repository.dart` — PredictionRepository, PredictionSubmitNotifier, coinBalanceProvider (Realtime stream)
- `features/predict/presentation/widgets/prediction_sheet.dart` — Full prediction sheet: 4 pick types, stake (10-1000), booster ×1/×2/×3, coin badge, disclaimer
- `features/live/presentation/screens/match_detail_screen.dart` — Added sticky _PredictBar

### P2 — Home + Live Feed (2026-04-17)

#### P2 Added

- Flutter bottom nav (IndexedStack — 5 tabs)
- Home screen with match cards + live section
- Match detail screen with realtime blinking badge
- Supabase Realtime subscription on `matches` table

### P1 — Data Layer + Auth (2026-04-17)

#### P1 Added

- 43 tables across 15 migrations (0003–0017)
- 5 Edge Functions: _shared/cors, _shared/auth, _shared/api-football, sync-fixtures, sync-live-scores

### S0 — Bootstrap (2026-04-17)

#### S0 Added

- Initial monorepo structure
- Design tokens system (shared/tokens.json)
- Copy files for FR/AR/EN
- Agent instructions (.kiro, .codex)
- Sprint tracking system

---

### Version History

- 0.1.0-alpha — Bootstrap (current)
- 0.1.0-beta — Closed beta (target: post-S11)
- 1.0.0 — Public launch (target: 2026-06-01)
