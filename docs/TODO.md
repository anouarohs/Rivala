# TODO List — Current State 2026-04-18

## ✅ DONE

### S0 — Bootstrap ✅

- [x] Monorepo structure, Next.js, Flutter skeleton, Supabase init

### P1 — Data Layer + Auth ✅

- [x] 43 tables (0003–0017), RLS on all, append-only enforced
- [x] 5 Edge Functions (cors, auth, api-football, sync-fixtures, sync-live-scores)
- [x] Flutter auth (OTP + Google), 4 onboarding screens

### P2 — Home + Live Feed ✅

- [x] Bottom nav (IndexedStack, 5 tabs)
- [x] Home screen, match cards, live section, blinking badge
- [x] Match detail with Realtime subscription

### P3 — Predictions + Coin Economy ✅

- [x] `debit_coins_for_prediction` PL/pgSQL RPC (SELECT FOR UPDATE)
- [x] `submit-prediction` Edge Function (lock check, atomic debit, UNIQUE guard)
- [x] Prediction sheet (4 types, stake 10-1000, booster ×1/×2/×3)
- [x] Coin balance Realtime stream in _CoinBadge
- [x] Disclaimer: coins are virtual, no cash-out

### P4 — Chat System ✅

- [x] Migration 0019: 27 permanent rooms seeded
- [x] ChatRoom + ChatMessage models
- [x] ChatRepository + ChatRoomNotifier (realtime, presence, reactions, optimistic delete)
- [x] RoomsScreen (grouped by category)
- [x] ChatRoomScreen (virtualized, reply, reactions bar, long-press menu, soft delete 2min, input 500 chars)
- [x] `moderate-message` Edge Function (Mistral + banned_keywords from DB + auto-mute + shadow ban)
- [x] `create-match-room` + `archive-match-room` Edge Functions

### P5 — Tipsters + Leaderboard ✅

- [x] Migration 0020: RLS + follow/unfollow RPC
- [x] TipsterProfile + LeaderboardEntry models
- [x] TipsterRepository with filters + leaderboard
- [x] TipsterCard widget (win rate, ROI, streak, follow button)
- [x] TipstersScreen (Discovery: Vérifiés / Top 7j / Top 30j / Tendances)
- [x] LeaderboardScreen (Weekly / Global rankings with Podium)
- [x] ProfileScreen (User overview, stats, actions)
- [x] Wire all tabs in main.dart

### P6 — Stands Marketplace + Stripe ✅

- [x] Migration 0021: Telemetry & Stand fetching RPCs
- [x] Edge Function `stripe-webhook` (booking activation)
- [x] Web `/boost` dashboard + Stripe integration
- [x] Flutter `StandsRepository` + Telemetry tracking
- [x] `StandHeroBanner` & `StandChatPin` widgets
- [x] Integrated stands into Home and Chat screens

### P8 — Virtual Currency Loop + Pick Validation ✅

- [x] Migration 0023: Settlement RPC + Win Rate logic
- [x] Edge Function `settle-predictions` (1x2, score, BTTS, O/U)
- [x] Automated payout (Stake * Odds * Booster) + XP
- [x] Profile integration (Win Rate card)

### P9 — Quizzes + Daily Mission System ✅

- [x] Migration 0024: Secure quiz submission RPC
- [x] Migration 0025: Mission tracking engine + Claim RPC
- [x] Migration 0026: Seed Quizzes and Missions
- [x] MissionsScreen (Missions & Quizzes tabs)
- [x] QuizPlayScreen (Interactive player)

### P10 — Community & Social ✅

- [x] Migration 0027: Referral logic & milestone rewards
- [x] ActivityFeed widget (Real-time milestones)
- [x] ReferralCard widget (Sharing & Code entry)
- [x] Home & Profile integration

### P11 — Store Revamp ✅

- [x] Migration 0028: Item inventory & store logic
- [x] Prediction sheet booster selector
- [x] Store screen & categorized items

### P12 — Final Polish & Production Ready ✅

- [x] Premium cinematic assets (cinematic banners)
- [x] Real-time data integrity (Wallet/XP Streams)
- [x] **Rivala Protect**: 10% coin cashback for lost predictions
- [x] **Engagement**: 5 XP participation reward for all picks
- [x] **Match Integrity**: Automated refund for stalled/abandoned matches (>24h)
- [x] **Viral Hook**: "Ambassadeur" Social Mission (Share-to-Earn)
- [x] Methodical Technical Audit (Zero IDE warnings in edge functions)
- [x] Documentation wrap-up (CHANGELOG, SPRINT, TODO, CLAUDE.md)

### P13 — Localization Deep-Dive (AR/FR/EN) ✅

- [x] Create `fr.json`, `ar.json`, `en.json` assets
- [x] Configure `easy_localization` in `pubspec.yaml`
- [x] Implement UI String abstraction layer
- [x] Localize Club and League names (Database migration 0031)
- [x] Arabic RTL support verification

### P14 — Push Notifications (FCM) ✅

- [x] Firebase Project & FlutterFire logic setup
- [x] FCM token registration flow
- [x] Notification dispatch Edge Function
- [x] Automated triggers: Prediction Win/Loss alerts

---

### P15 — Launch Prep ✅

- [x] Security Audit (RLS double-check)
- [x] Final UI/UX Sweep (Empty states, Localization)
- [x] Production environment verification (Stripe/Firebase infrastructure)

### P17 — Tipster Hub & High-Fidelity UX ✅

- [x] Standing TipsterProfileScreen with full stats context
- [x] Unified router integration for tipster deep-links
- [x] Hero/Avatar role-based styling

### P18 — Social Retention & Dopamine ✅

- [x] Country War: Weekly competition leaderboard by flag
- [x] Rank Overtake detection (Psychological RETENTION)
- [x] "Streak Danger" 4h alerts (Loss Aversion triggers)
- [x] Division Promotion animations & Haptics

### P19 — Anti-Casino Branding & Localization ✅

- [x] **Lexical Purge**: Removed Stake, Bet, Mise from all EN/FR/AR assets
- [x] Language standardization: **Challenge (Défi)** and **Pick (Prono)**
- [x] Localized BoosterSelector headers

### P20 — Final Launch Audit ✅

- [x] **Startup Hardening**: Font asset stubs to prevent build crashes
- [x] **DB Alignment**: `coins_balance` naming consistency
- [x] **Final Logic**: `get_recent_rank_overtakes` RPC for social engine

### P21 — Termination & Stabilization ✅

- [x] Edge Function Deno namespace hardening
- [x] Schema fix for `send-push-notification` (`language_pref`)
- [x] Final Documentation Audit (Sync with RIVALA_CLAUDE.md)
- [x] **LAUNCH READY — MVP V1.0**

### P27 — UHD Visual Overhaul & Arena Branding ✅
- [x] **Branding DNA**: Double-R Mirror Logo & custom FootballFieldPattern
- [x] **Arena Nav**: Custom Glassmorphic Navigation with central Goal Post
- [x] **Luxury Finish**: Epuré "Luxury Tech" aesthetics (Titanium/Crystal)
- [x] **UI Trackers**: Color-coded WLD on FUT Cards and Profile
- [x] **Terminology**: Global purge of gambling terms (EN/FR/AR)

---

## 🚀 Post-Launch Roadmap

### P28 — The Social Pulse (Next Phase)
- [ ] **FUT Inventory**: High-fidelity 3D transformation of Badges, Avatars and Shop Items.
- [ ] **Live Nav Pulse**: Visual feedback on the bottom nav for goal events.
- [ ] **Advanced Analytics**: ROI Sparklines and Tipster Heatmaps.
- [ ] **Weekly Arena Cup**: Elimation tournament logic (Experimental).

### Future Iterations
- [ ] Admin Ops Dashboard (Web control plane)
- [ ] Subscription Tiers (Stripe Recurring)
- [ ] Voice Chat (Elite Tipsters only)

---

## Technical Debt

- `_repo._client` access in `ChatRoomNotifier.dispose()` — expose a `removeChannel` method on repo instead of accessing private field
- `_OnlinePill` shows chevron only (full presence not wired in list to avoid 30+ channels — acceptable for MVP)

---

## Bugs

- None known. Stable for production launch.
