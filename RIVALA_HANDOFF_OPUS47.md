# RIVALA — HANDOFF COMPLET POUR OPUS 4.7
## État exact du repo au 14 Mai 2026 · Commit `7f92ea3` · Branch `main`

---

## 1. IDENTITÉ PRODUIT

**Rivala** (app.rivala) — Super-app mobile de social prediction football.
- Marché : MENA + Francophone (Maroc, Algérie, Tunisie, Sénégal, Côte d'Ivoire, France)
- Positionnement : FotMob × Discord × FIFA Ultimate Team
- Monétisation : Coins virtuels (0 argent réel, 0 gambling)
- Hard launch target : **13 Juin 2026** (Maroc vs Brésil, WC2026)

---

## 2. MÉTRIQUES REPO EXACTES

| Métrique | Valeur |
|----------|--------|
| Dernier commit | `7f92ea3` (S75.6 Scratch Card) |
| Dart files | 206 |
| Migrations SQL | 72 (0001 → 0072) |
| Edge Functions | 20 |
| Analytics events | 103 |
| i18n locales | 3 (en/fr/ar) — parity maintained |
| Tests | 172/172 passing |
| flutter analyze | 0 errors |
| Shared widgets | 23 |
| Feature modules | 17 |
| Screens | 36 |
| Routes | 40+ |

---

## 3. ARCHITECTURE TECHNIQUE

```
┌─────────────────────────────────────────────────────────────────┐
│                     RIVALA ECOSYSTEM                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌────────────────┐  ┌──────────────┐  ┌────────────────────┐  │
│  │  FLUTTER APP   │  │  NEXT.JS 14  │  │  SUPABASE BACKEND  │  │
│  │  iOS + Android │  │  Web (SEO)   │  │  PostgreSQL + EF   │  │
│  │  206 Dart files│  │  7 pages     │  │  72 migrations     │  │
│  │  Riverpod      │  │  Tailwind    │  │  20 Edge Functions │  │
│  │  GoRouter      │  │  PostHog     │  │  Realtime channels │  │
│  │  103 analytics │  │  Stripe      │  │  RLS policies      │  │
│  └────────────────┘  └──────────────┘  └────────────────────┘  │
│         │                    │                    │              │
│         └────────────────────┴────────────────────┘              │
│                  Supabase Auth + REST + Realtime                  │
└─────────────────────────────────────────────────────────────────┘
```

### Stack Flutter
- **State** : flutter_riverpod 2.5.1
- **Navigation** : go_router 14.0.0 (StatefulShellRoute, 5 branches)
- **Backend** : supabase_flutter 2.5.0
- **Push** : firebase_messaging 15.0.0
- **IAP** : in_app_purchase 3.2.0
- **UI** : flutter_animate, confetti, cached_network_image, fl_chart
- **i18n** : easy_localization (en/fr/ar)
- **Sharing** : share_plus 9.0.0
- **Errors** : sentry_flutter 8.2.0 (DSN pending HUMAN-K)

### Stack Web
- Next.js 14.2.3, React 18, TypeScript, Tailwind CSS
- Supabase Auth + React Query + Stripe + PostHog

---

## 4. NAVIGATION MAP — 36 ÉCRANS

### Bottom Nav (5 branches)
| Tab | Route | Screen |
|-----|-------|--------|
| 🏠 HOME | `/` | HomeScreen |
| 🏠 | `/match/:id` | MatchDetailScreen |
| 🔍 EXPLORE | `/explore` | TipstersScreen |
| 🔍 | `/explore/tipster/:id` | TipsterProfileScreen |
| ⚔️ MISSIONS | `/missions` | MissionsScreen |
| ⚔️ | `/missions/shootout` | ShootoutScreen |
| ⚔️ | `/missions/wheel` | RivalWheelScreen |
| ⚔️ | `/missions/scratch` | ScratchCardScreen |
| ⚔️ | `/missions/quiz/:id` | QuizPlayScreen |
| 💬 CHAT | `/chat` | RoomsScreen |
| 💬 | `/chat/room/:id` | ChatRoomScreen |
| 💬 | `/chat/room/:id/voice` | VoiceRoomScreen |
| 👤 PROFILE | `/profile` | ProfileScreen |
| 👤 | `/profile/settings` | SettingsScreen |
| 👤 | `/profile/store` | StoreScreen |
| 👤 | `/profile/wallet` | WalletScreen |
| 👤 | `/profile/picks` | PredictionHistoryScreen |
| 👤 | `/profile/inventory` | InventoryScreen |
| 👤 | `/profile/divisions` | DivisionsScreen |
| 👤 | `/profile/avatar-shop` | AvatarShopScreen |
| 👤 | `/profile/badges` | BadgesScreen |

### Secondary Routes
| Route | Screen |
|-------|--------|
| `/splash` | ArenaSplashScreen |
| `/login` | LoginScreen |
| `/login/otp` | OtpVerifyScreen |
| `/onboarding` | OnboardingLanguageScreen |
| `/onboarding/country` | OnboardingCountryScreen |
| `/onboarding/club` | OnboardingClubScreen |
| `/onboarding/username` | OnboardingUsernameScreen |
| `/onboarding/tutorial` | TutorialPickScreen |
| `/leaderboard` | LeaderboardScreen |
| `/hall-of-fame` | HallOfFameScreen |
| `/tournament-hub` | TournamentHubScreen |
| `/global-activity` | GlobalActivityScreen |
| `/totw` | TotwVoteScreen |
| `/notifications` | NotificationsScreen |
| `/notifications/settings` | NotificationSettingsScreen |
| `/marketplace/match` | MatchMarketplaceScreen |
| `/admin` | AdminDashboardScreen |

---

## 5. ÉCONOMIE RIVALA — MAP COMPLÈTE

### 5.1 Sources de Coins (EARN)
| Source | Montant | Fréquence | EF/RPC |
|--------|---------|-----------|--------|
| Daily login bonus | 25-100 | 1x/jour | claim_daily_bonus RPC |
| Prediction win | stake × multiplier | Per pick | settle-predictions EF |
| Wheel spin (free) | 50-5000 | 1x/72h | wheel-engine EF |
| Wheel spin (paid) | 50-5000 | Unlimited (100 coins) | wheel-engine EF |
| Shootout goal | 75 | 5 free/jour | shootout-engine EF |
| Scratch card (free) | 0-5000 | 1x/4h | scratch-card-engine EF |
| Scratch card (paid) | 0-5000 | Unlimited (200 coins) | scratch-card-engine EF |
| Quiz correct | 100 | 1x/jour | quiz RPC |
| Mission complete | 30-500 | Variable | mission RPC |
| Streak bonus | 25-100 | Daily if active | streak multiplier |
| Referral reward | 500 | Per referral | referral RPC |
| Coin drop (chat) | 10-100 | Admin-triggered | coin-drop-broadcast EF |
| Reaction boost (chat) | 10-50 | Per boost event | award-reaction-boost EF |
| Welcome bonus | 50 | 1x lifetime | WelcomeCelebrationOverlay |
| First win bonus | 200 | 1x lifetime | FirstWinOverlay |
| IAP purchase | 500-20000 | Unlimited | verify-receipt EF |

### 5.2 Dépenses de Coins (SPEND)
| Dépense | Coût | Destination | EF/RPC |
|---------|------|-------------|--------|
| Prediction stake | 10-1000 | Locked until settle | submit-prediction EF |
| Wheel re-spin | 100 | Consumed | wheel-engine EF |
| Shootout extra shot | 50 | Consumed | shootout-engine EF |
| Scratch card paid | 200 | Consumed | scratch-card-engine EF |
| Premium follow (Notify) | 1500/30j | Tipster follow | follow tier RPC |
| Premium follow (Priority) | 4500/30j | Tipster follow | follow tier RPC |
| Pick amplification (1h) | 200 | Visibility boost | amplify-pick EF |
| Pick amplification (6h) | 800 | Visibility boost | amplify-pick EF |
| Pick amplification (24h) | 2500 | Visibility boost | amplify-pick EF |
| Chat pin (15min) | 50 | Message pinned | pin-message RPC |
| Chat pin (1h) | 150 | Message pinned | pin-message RPC |
| Chat pin (24h) | 500 | Message pinned | pin-message RPC |
| Stand booking | Dynamic | Arena visibility | compute-stand-price EF |
| Badge purchase | Variable | Cosmetic | store RPC |
| Booster purchase | Variable | Pick multiplier | store RPC |

### 5.3 IAP Coin Packs
| SKU | Coins | Prix USD | Status |
|-----|-------|----------|--------|
| rivala_starter | 500 | $0.99 | Active |
| rivala_explorer | 1500 | $2.99 | Active |
| rivala_rival | 3500 | $5.99 | Active |
| rivala_elite | 8000 | $9.99 | Active |
| rivala_icon | 20000 | $19.99 | Active |
| rivala_wc2026 | 5000 | $7.99 | Inactive (flag) |
| rivala_season_pass | 15000 | $14.99 | Active |

### 5.4 Ledger Architecture
- Table `coin_transactions` : APPEND-ONLY (LAW-23)
- Chaque opération = 1 row avec `amount`, `balance_after`, `reason`, `reference_id`
- Reasons : signup_bonus, daily_login, prediction_win, pick_stake, pick_refund, quiz_reward, mission_reward, referral_reward, iap_purchase, stand_purchase, badge_purchase, booster_purchase, pin_purchase, cosmetic_purchase, admin_adjust, iap_refund, streak_bonus, coin_drop, buy_shield, booster_open
- Idempotency : `debit_coins_for_prediction` RPC avec lock + check

---

## 6. EDGE FUNCTIONS — MAP DÉTAILLÉE

| # | Function | Purpose | errorCodeResponse | Status |
|---|----------|---------|-------------------|--------|
| 1 | submit-prediction | Lock user picks | ✅ | PROD-READY |
| 2 | settle-predictions | Resolve outcomes | ✅ | PROD-READY |
| 3 | wheel-engine | Wheel spin game | ✅ (S76.6) | PROD-READY |
| 4 | shootout-engine | Penalty game | ✅ (S76.6) | PROD-READY |
| 5 | scratch-card-engine | Scratch card game | ✅ (S75.6) | PROD-READY |
| 6 | verify-receipt | IAP validation | ✅ | PROD-READY |
| 7 | send-push-notification | Push delivery | Legacy | PROD-READY |
| 8 | match-goal-broadcast | Goal events | Legacy | PROD-READY |
| 9 | coin-drop-broadcast | Coin drops | Legacy | PROD-READY |
| 10 | award-reaction-boost | Boost rewards | Legacy | PROD-READY |
| 11 | create-match-room | Chat rooms | Legacy | PROD-READY |
| 12 | archive-match-room | Room cleanup | Legacy | PROD-READY |
| 13 | sync-fixtures | Match sync | Legacy | NEEDS API KEY |
| 14 | sync-live-scores | Live scores | Legacy | NEEDS API KEY |
| 15 | moderate-message | Chat moderation | Legacy | PROD-READY |
| 16 | compute-rival-alerts | Rival notifs | Legacy | PROD-READY |
| 17 | totw-cron | TOTW weekly | Legacy | PROD-READY |
| 18 | expire-follow-tiers | Tier expiry | Legacy | PROD-READY |
| 19 | ia-analyst | AI insights | Legacy | BETA |
| 20 | stripe-webhook | Web payments | Legacy | PROD-READY |

---

## 7. ANALYTICS TAXONOMY — 103 EVENTS

| Domain | Events | Coverage |
|--------|--------|----------|
| auth | 6 | signup, otp, signin_apple/google, signout |
| onboarding | 9 | language, country, club, username, completed, welcome, tutorial, first_win |
| prediction | 4 | sheet_opened, locked, shared, settled |
| pick | 4 | amplification_sheet, amplified, failed, tapped |
| chat | 7 | room_opened, message_sent, reported, blocked, pin_*, boost_* |
| match | 8 | goal, overlay, ticker, lineup, pickviz, chat_preview, stats |
| boost | 5 | reaction_awarded, position, coin_drop_* |
| streak | 1 | multiplier_badge_tapped |
| leaderboard | 2 | country_war_opened, drilldown |
| tipster | 15 | xp, level_up, follow_*, pin_*, totw_*, stat_card_shared |
| stand | 2 | surge_seen, price_inspected |
| mission | 5 | shootout_kicked, wheel_spun, streak, daily, quiz |
| games | 5 | wheel_spin_started/result, shootout_shot/goal/save |
| iap | 6 | checkout, purchase_*, restore_* |
| notif | 4 | permission_* |
| push | 2 | tapped, banner_shown |
| app | 3 | session_started, foregrounded, backgrounded |
| profile | 4 | viewed, wallet_opened, settings_opened, signed_out |
| wallet | 1 | transaction_viewed |
| marketplace | 2 | opened, trade_viewed |

---

## 8. FEATURE MODULES — 17 MODULES

| Module | Screens | Key Widgets | Data Layer |
|--------|---------|-------------|------------|
| **auth** | 2 | LoginScreen, OtpVerify | Supabase Auth |
| **onboarding** | 6 | Splash, Language, Country, Club, Username, Tutorial | Profiles |
| **home** | 2 | FeaturedMatchHeroCard, ActivePredictionsRail, CountryWar, MiniGameBanner, FeaturedPicksRail, ActivityFeed | Matches, Tipsters |
| **live** | 1 | MatchDetail (5 tabs: Ticker, Predictions, Stats, Lineups, Chat) | Realtime |
| **predict** | 0 (modal) | PredictionSheet, AmplifyPickSheet | submit-prediction EF |
| **chat** | 3 | RoomsScreen (v11 filter chips), ChatRoom, VoiceRoom | Realtime |
| **missions** | 4 | MissionsScreen, ShootoutScreen, RivalWheelScreen, ScratchCardScreen | 3 EFs |
| **leaderboard** | 3 | Leaderboard, HallOfFame, TournamentHub | Snapshots |
| **tipsters** | 3 | TipstersScreen, TipsterProfile, TotwVote | XP/Follow/TOTW |
| **profile** | 8 | Profile, Settings, Badges, Divisions, History, AvatarShop, Wallet | Economy |
| **marketplace** | 3 | MatchMarketplace, TradeDetail, TradingHistory | Trading |
| **inventory** | 1 | InventoryScreen | Items |
| **store** | 1 | StoreScreen (3 tabs: Coins, Badges, Boosters) | IAP |
| **wallet** | 1 | WalletScreen | coin_transactions |
| **notifications** | 2 | NotificationsScreen, NotificationSettings | FCM |
| **stands** | 0 (widgets) | StandHeroBanner, StandSurgeBadge | Dynamic pricing |
| **admin** | 1 | AdminDashboard | Admin RPC |

---

## 9. SHARED WIDGETS — 23 COMPOSANTS

| Widget | Purpose | Used In |
|--------|---------|---------|
| ArenaCard | Glassmorphism card (3 levels: subtle/standard/heavy) + liquid glass | Everywhere |
| ArenaScaffold | Main scaffold + football field pattern 3% | All screens |
| ArenaBottomNav | 5-tab nav + ARENA center FAB + PulseRipple live | MainAppShell |
| ArenaStreakBanner | Streak display + multiplier | Home |
| ArenaTicker | Live activity ticker | MainAppShell |
| FloatingRewardOverlay | Coins fly-up animation | Wins, bonuses |
| FootballFieldPattern | Hexagonal background pattern | ArenaScaffold |
| InAppBanner | Top notification banner (5 types) | Foreground push |
| EmptyStateWidget | Standardized empty state | 4+ screens |
| DynamicIsland | iOS 26 morphing notch (live/streak/coin) | Ready for MainAppShell |
| PulseRipple | Animated pulse for live indicators | Navbar, cards |
| RivalaAvatar | User avatar with division frame | Profile, chat, tipsters |
| ShimmerCard | Loading placeholder | Lists |
| CoinBalanceChip | Coin display chip | TopBar |
| DivisionBadgeWidget | Division badge colored | Profile, leaderboard |
| GlobalArenaHud | Global activity indicator | Home |
| GoalPostIcon | Custom goal post SVG icon | Navbar center |
| NativeAdCard | Ad placeholder | Home (deferred) |
| NotificationPermissionBanner | Push permission CTA | Home |
| StatCard | Statistics display card | Profile |
| ArenaShareSheet | Share functionality | Predictions |
| ArenaMapWidget | Stadium/field map | Home |
| TipsterStatCard | 9:16 shareable card (RepaintBoundary → PNG) | Tipster profile |

---

## 10. DOPAMINE ARCHITECTURE

| Mechanic | Implementation | Trigger |
|----------|---------------|---------|
| Variable Reward (Wheel) | 8-segment weighted, server-computed | 1x/72h free |
| Variable Reward (Scratch) | 5-tier probabilistic, server-computed | 1x/4h free |
| Variable Reward (Shootout) | goal/save/miss, server-computed | 5x/day free |
| Anticipatory Dopamine | FeaturedMatchHeroCard countdown | Every home visit |
| Social Comparison | Leaderboard + Division badges | Always visible |
| Streak Mechanics | ArenaStreakBanner + multiplier | Daily |
| Confetti Celebration | Welcome, FirstWin, Jackpot, Large wins | On event |
| Haptic Feedback | Wheel ticks, shootout outcomes, scratch cells | On action |
| Floating Coins | FloatingRewardOverlay | On earn |
| Live Pulse | PulseRipple on navbar + cards | When match live |
| Liquid Glass | ArenaCard multi-stop gradient + teal glow | All cards |
| Dynamic Island | Morphing notch (live score, streak, coins) | Ready |

---

## 11. SEED DATA (LOCAL TESTING)

| Type | Count | Details |
|------|-------|---------|
| Matches | 5 | PSG-Real (live 2-1), City-Bayern (tomorrow), Wydad-Raja (derby), Maroc-Brésil (WC2026), Al Ahly-Espérance (live 1-1) |
| Chat rooms | 27 | 3 general, 9 country, 3 regional, 10 league, 2 transverse |
| Missions | 4 | daily_3_picks, daily_chat, permanent_first_win, permanent_streak_5 |
| Quizzes | 1 | Daily Football IQ (3 questions, 100 coins) |
| Match events | 4 | 2 goals + 1 goal + 1 yellow card (PSG-Real) |
| Match stats | 1 | PSG-Real (possession, shots, xG) |
| Feature flags | 10+ | wheel/shootout/scratch costs, cooldowns, WC2026 pack |

---

## 12. SPRINTS LIVRÉS (S74.7 → S75.6)

| Sprint | Commits | Deliverables |
|--------|---------|-------------|
| S74.7 | 4 | Env stabilization, match feed contract, seed, avatars |
| S75.1-4 | 4 | InAppBanner, 14 push templates, NotifSettings, Deeplink resolver |
| S76.1-5 | 5 | Welcome overlay, Tutorial pick, Empty-state sweep, FirstWin, Analytics closing |
| S76.6 | 2 | errorCodeResponse (wheel+shootout) + UI/UX refonte complète |
| S74.7bis | 3 | FeaturedMatchHeroCard, ActivePredictionsRail, 3-tile games, Navbar icons |
| S76.7 | 1 | TipsterStatCard shareable + WC2026 packs + share_plus |
| S77 | 3 | Image cache 100MB, Dio retry, Cold start timeout, Analytics sweep |
| S79.1 | 1 | Web /tipsters/:username SEO page |
| S75.v11 | 3 | Chat rooms v11, Dynamic Island, Liquid glass, Seed enrichment |
| S75.6 | 1 | Scratch Card game (full stack) |

---

## 13. CE QUI RESTE À FAIRE

### 🔴 Priorité 1 — Fonctionnel
| Tâche | Sprint | Effort | Bloquant |
|-------|--------|--------|----------|
| StatMuse-style Search screen | S75.5 | 2h | — |
| Tipster Telegram verification | S76.1 | 2h | HUMAN-O (BotFather) |
| Tipster WhatsApp verification | S76.2 | 1h | HUMAN-F (Twilio) |
| Verification badges display | S76.3 | 30min | — |
| Anti-scam reporting | S76.4 | 1h | — |

### 🟡 Priorité 2 — Performance & Infra
| Tâche | Sprint | Effort | Bloquant |
|-------|--------|--------|----------|
| Sentry integration | S77.4 | 30min | HUMAN-K (DSN) |
| Wire analytics into profile/wallet/marketplace screens | S77.6b | 1h | — |
| Dynamic Island integration in MainAppShell | S75.v11b | 30min | — |

### 🟢 Priorité 3 — Store Readiness
| Tâche | Sprint | Effort | Bloquant |
|-------|--------|--------|----------|
| store_readiness.dart script | T-1.0 | 1h | — |
| APK signed release | T-1.1 | 30min | HUMAN-B (keystore) |
| IPA TestFlight upload | T-1.2 | 30min | HUMAN-A (Apple Dev) |
| 96 screenshots (4 devices × 3 langues × 8 surfaces) | T-1.3 | 3h | HUMAN-M |
| ASO metadata (title, description, keywords) | S79.2 | 1h | — |

---

## 14. BLOQUANTS HUMAIN

| Code | Action | Urgence | Impact |
|------|--------|---------|--------|
| HUMAN-A | Apple Developer Program ($99) | 🔴 URGENT | Store submission |
| HUMAN-B | Google Play Console ($25) | 🔴 URGENT | Store submission |
| HUMAN-F | Twilio account + WhatsApp Business | 🟡 | Tipster verify |
| HUMAN-H | Apple IAP products (5 SKUs) | 🔴 | Revenue |
| HUMAN-I | Google Play IAP products (5 SKUs) | 🔴 | Revenue |
| HUMAN-J | Firebase project + FCM config | 🟡 | Push prod |
| HUMAN-K | Sentry project + DSN | 🟡 | Crash reporting |
| HUMAN-O | Telegram @RivalaVerifyBot (BotFather) | 🟡 | Tipster verify |
| HUMAN-V | API-Football API key | 🟡 | Real match data |

---

## 15. DESIGN SYSTEM — TOKENS

### Couleurs (app_colors.dart)
```dart
background  = #050E12  // Deep Dark Navy
surface1    = #050E12  // Cards niveau 1
surface2    = #071018  // Cards niveau 2
surface3    = #0D1924  // Cards niveau 3
primary     = #14E7B8  // Teal néon — accent #1
accent      = #1FD5FF  // Cyan — live
profit      = #18C866  // Vert — win
loss        = #D93636  // Rouge — perte
warning     = #F5A524  // Amber — streak/gold
neonPurple  = #A46EF0  // Violet — Ultra division
```

### Typographie
- **SpaceGrotesk Bold** → Headers, section titles, noms d'équipes
- **JetBrainsMono** → Scores, coins, countdowns, stats numériques
- **Inter** → Body text, labels

### Composants signature
- ArenaCard (3 niveaux de glassmorphism + liquid glass gradient)
- FootballFieldPattern (hexagonal 3% opacity sur tous les écrans)
- PulseRipple (animation live)
- FloatingRewardOverlay (coins fly-up)
- ConfettiOverlay (celebrations)

---

## 16. LOIS ABSOLUES (RÉSUMÉ)

| LAW | Règle |
|-----|-------|
| LAW-01 | One scope, one commit |
| LAW-12 | Idempotency (ON CONFLICT) |
| LAW-13 | JAMAIS gambling language |
| LAW-22 | Idempotency keys sur actions payantes |
| LAW-23 | coin_transactions APPEND-ONLY |
| LAW-27 | RTL first-class (EdgeInsetsDirectional) |
| LAW-28 | CTA works or is hidden (SizedBox.shrink) |
| LAW-31 | Animations non-bloquantes |
| LAW-32 | 4 quality gates avant chaque commit |
| LAW-33 | Every feature ≥ 1 analytics event |
| LAW-39 | Scratch/games = probabilistic SERVER-COMPUTED |
| LAW-withOpacity | .withOpacity() INTERDIT → .withValues(alpha:) |
| LAW-JetBrains | Tous les chiffres en JetBrains Mono |

---

## 17. COMMANDES DE VÉRIFICATION

```powershell
# Depuis C:\RivalaNoSpace (junction sans espaces)
cd C:\RivalaNoSpace

# Git status
git log --oneline -5
git status --short

# Flutter quality gates
cd app
C:\RivalaNoSpace\flutter\bin\flutter.bat analyze --no-pub 2>&1 | Select-Object -Last 5
C:\RivalaNoSpace\flutter\bin\flutter.bat test --reporter compact 2>&1 | Select-Object -Last 2

# Supabase (si running)
Push-Location C:\RivalaNoSpace; supabase status -o env 2>&1 | Select-String "ANON_KEY"; Pop-Location
```

---

## 18. FICHIERS CLÉS À LIRE EN PREMIER

| Fichier | Pourquoi |
|---------|----------|
| `app/lib/core/router/app_router.dart` | Toutes les routes + navigation |
| `app/lib/core/theme/app_colors.dart` | Design tokens |
| `app/lib/core/analytics/analytics_events.dart` | 103 events taxonomy |
| `app/lib/shared/widgets/arena_card.dart` | Composant glassmorphism principal |
| `app/lib/features/home/presentation/screens/home_screen.dart` | Home layout order |
| `supabase/seed.sql` | Données de test local |
| `supabase/functions/_shared/cors.ts` | errorCodeResponse pattern |
| `app/pubspec.yaml` | Dépendances |
| `.gitignore` | Ce qui est exclu (design/, claude_design_v11/) |

---

*Document généré le 14 Mai 2026 — Commit `7f92ea3` — Branch `main`*
*Pour Opus 4.7 : lire ce document intégralement avant de toucher le code.*
