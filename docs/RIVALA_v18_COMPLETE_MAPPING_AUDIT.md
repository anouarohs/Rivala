# RIVALA v18 — COMPLETE REAL MAPPING AUDIT

> Date: 2026-05-23 · HEAD: `94fb31a` · Method: direct code + DB + 50 commits cross-ref
> Scope: 278 Dart files · 61,965 lines · 49 screens · 27 EFs · 120 tables · 85 flags · 722 assets

---

## 0 · STACK SNAPSHOT (verified live)

```
Flutter 3.22 · Dart 3.5 · Riverpod 2 · GoRouter 14 · easy_localization
278 Dart files · 61,965 lines · 49 screens · 19 features
27 Edge Functions (+_shared) · 118 migrations applied · 120 tables
85 feature_flags · 919 i18n keys × 3 locales (EN/FR/AR parity 100%)
722 bundled assets (366 crests + 261 flags + 36 badges + 59 misc)
1009 Provider references · 16 core services · 25 models · 39 shared widgets
```

---

## 1 · LAST 50 COMMITS (newest first)

| #   | Hash    | Message                                                         |
| --- | ------- | --------------------------------------------------------------- |
| 1   | 94fb31a | fix(v18.0.7.analytics): sync analytics_events check constraint  |
| 2   | 1ed505b | feat(v18.0.7.badges): wire BadgeFrame into /profile/badges grid |
| 3   | e261dbc | fix(v18.0.7.power): countdown ticker server-anchored            |
| 4   | 9ccd058 | docs(v18.0.6): master CTO + USER POV audit                      |
| 5   | a1965f7 | fix(v18.0.6.i18n): mojibake + power keys + tipsters CTA         |
| 6   | 912f2bc | feat(v18.0.6.power.ui): HomePowerChip replaces HomeFarmChip     |
| 7   | 41d23f7 | feat(v18.0.6.power): rebrand farming to POWER 8h×3 + dev seed   |
| 8   | 9f55950 | feat(v18.0.5): minimalist premium UI pass                       |
| 9   | 6e6e527 | fix(v18.0.4): web stability hotfixes                            |
| 10  | a0dd0e1 | docs(v18.0.3): visual upgrade rationale                         |
| 11  | e33f89f | feat(v18.0.3.brand): TeamCrest cascade + RivalaLogo             |
| 12  | c5b8950 | feat(v18.0.3.assets): promote Claude Design masters             |
| 13  | 16b5e78 | docs(v18.0.2): RUN_LOCAL.md                                     |
| 14  | 8657e84 | feat(v18.0.2.crests): 366 uniform-style SVG crests              |
| 15  | 586d6ec | ci(v18.0.2): apk-debug build job                                |
| 16  | 1c2b7d4 | feat(v18.0.2.web): dynamic OG images                            |
| 17  | b09ffc3 | feat(v18.0.2.web): SVG store badges + Flag + Glyph              |
| 18  | 2c489d2 | feat(v18.0.2.brand): real club brand colors                     |
| 19  | 157b3d6 | fix(web.brand): align landing tagline                           |
| 20  | 0ed6cf9 | feat(v18.designer): badge rail premium rewire                   |
| 21  | c796649 | docs(v18): CTO designer audit AAA+                              |
| 22  | be4e8a7 | feat(v18.consistency): migration 0115 mining ledger             |
| 23  | 779c11f | docs(v18): audit matrix 300 QA + verified delta                 |
| 24  | 74e7272 | docs(v18): sprint final recap                                   |
| 25  | f1efde7 | feat(v18.primitives): ArenaTabBar + Wordmark + AuroraBg         |
| 26  | bd0c590 | fix(v18.notifs): wire denied branches + wallet pagination       |
| 27  | 259f25d | docs(v18): TODO + Human Blockers final                          |
| 28  | 9078d0b | docs(v18): badge strategy AAA+                                  |
| 29  | def3920 | feat(v18.badge): 23 SVG glyphs + launcher icon                  |
| 30  | c8ef25a | feat(v18.badge): atomic BadgeFrame + 38-code registry           |
| 31  | 06360cb | docs(v18): massive QA cross-ref                                 |
| 32  | a710093 | feat(v18.tokens): C18 extended tokens                           |
| 33  | af9ca8a | feat(v18.assets): import 42 Claude Design hero PNGs             |
| 34  | 4caf9bd | chore(v18): sync script for Claude Design assets                |
| 35  | 1544219 | chore(v18): gitignore heavy Claude Design folders               |
| 36  | 7b95861 | docs(v18): exhaustive asset inventory (339 assets)              |
| 37  | d9b0b7a | docs(v18): master prompt for Claude Design handoff              |
| 38  | e10d2a8 | docs(v18): UI audit CTO + dev launcher script                   |
| 39  | 5a82031 | feat(v18.primitives): glass system + crest + coin + live badge  |
| 40  | 0282869 | feat(v18.tokens): align design tokens v13 + Anton font          |
| 41  | afcedd9 | fix(chat): type rooms_screen list literals                      |
| 42  | 7bb9183 | chore(supabase): remap dev ports 64xxx                          |
| 43  | 1d85f79 | fix(supabase): repair 9 migrations + seed.sql                   |
| 44  | 64b1788 | chore(infra): static audit script migrations                    |
| 45  | b326767 | feat(v17.dopamine): daily tasks 5/5 progress ring               |
| 46  | 954d12a | feat(v17.badge): wire BadgeRail into profile header             |
| 47  | b63a444 | docs(v17): execution log Phase 2                                |
| 48  | a264b58 | feat(v17.iap): premium weekly tier $1.49                        |
| 49  | b23fa25 | feat(v17.retention): reactivation push cron                     |
| 50  | d523221 | feat(v17.econ): wheel EV rebalance + ASL tighten                |

---

## 2 · ROUTE MAP (GoRouter tree — what user can navigate to)

| Route                        | Screen                     | Feature       | Status                         |
| ---------------------------- | -------------------------- | ------------- | ------------------------------ |
| `/splash`                    | ArenaSplashScreen          | onboarding    | ✅ renders                     |
| `/age-gate`                  | AgeGateScreen              | onboarding    | ✅ renders                     |
| `/login`                     | LoginScreen                | auth          | ✅ renders                     |
| `/login/otp`                 | OtpVerifyScreen            | auth          | ✅ renders                     |
| `/onboarding`                | OnboardingLanguageScreen   | onboarding    | ✅ renders                     |
| `/onboarding/country`        | OnboardingCountryScreen    | onboarding    | ✅ renders                     |
| `/onboarding/club`           | OnboardingClubScreen       | onboarding    | ✅ renders                     |
| `/onboarding/username`       | OnboardingUsernameScreen   | onboarding    | ✅ renders                     |
| `/onboarding/tutorial`       | TutorialPickScreen         | onboarding    | ✅ renders                     |
| `/` (Home)                   | HomeScreen                 | home          | ✅ renders (27 slivers)        |
| `/explore`                   | TipstersScreen             | tipsters      | ✅ renders (6 tipsters seeded) |
| `/explore/tipster/:id`       | TipsterProfileScreen       | tipsters      | ✅ renders                     |
| `/explore/dashboard`         | TipsterDashboardScreen     | tipsters      | ✅ renders                     |
| `/chat`                      | RoomsScreen                | chat          | ✅ renders (30 rooms)          |
| `/chat/room/:id`             | ChatRoomScreen             | chat          | ✅ renders                     |
| `/chat/voice`                | VoiceRoomScreen            | chat          | ⚠️ WebRTC not tested           |
| `/profile`                   | ProfileScreen              | profile       | ✅ renders                     |
| `/profile/badges`            | BadgesScreen               | profile       | ✅ renders (BadgeFrame wired)  |
| `/profile/divisions`         | DivisionsScreen            | profile       | ✅ renders                     |
| `/profile/picks`             | PredictionHistoryScreen    | profile       | ✅ renders                     |
| `/profile/wallet`            | WalletScreen               | wallet        | ✅ renders                     |
| `/profile/settings`          | SettingsScreen             | profile       | ✅ renders                     |
| `/profile/responsible-play`  | ResponsiblePlayScreen      | profile       | ✅ renders                     |
| `/profile/avatar-shop`       | AvatarShopScreen           | profile       | ✅ renders                     |
| `/profile/inventory`         | InventoryScreen            | inventory     | ✅ renders                     |
| `/profile/store`             | StoreScreen                | store         | ✅ renders (50KB mega)         |
| `/missions`                  | MissionsScreen             | missions      | ✅ renders                     |
| `/missions/shootout`         | ShootoutScreen             | missions      | ✅ renders                     |
| `/missions/scratch`          | ScratchCardScreen          | missions      | ✅ renders                     |
| `/missions/quiz/:id`         | QuizPlayScreen             | missions      | ✅ renders                     |
| `/battle-pass`               | BattlePassScreen           | store         | ✅ renders                     |
| `/paywall`                   | PremiumPaywallScreen       | store         | ✅ renders                     |
| `/leaderboard`               | LeaderboardScreen          | leaderboard   | ✅ renders (11 entries)        |
| `/hall-of-fame`              | HallOfFameScreen           | leaderboard   | ✅ renders                     |
| `/tournament-hub`            | TournamentHubScreen        | leaderboard   | ✅ renders                     |
| `/notifications`             | NotificationsScreen        | notifications | ✅ renders                     |
| `/notifications/settings`    | NotificationSettingsScreen | notifications | ✅ renders                     |
| `/search`                    | SearchScreen               | search        | ✅ renders                     |
| `/global-activity`           | GlobalActivityScreen       | home          | ✅ renders                     |
| `/marketplace/match`         | MatchMarketplaceScreen     | marketplace   | ✅ renders                     |
| `/marketplace/match/:id`     | MatchTradeDetailScreen     | marketplace   | ✅ renders                     |
| `/marketplace/match/history` | TradingHistoryScreen       | marketplace   | ✅ renders                     |
| `/totw`                      | TotwVoteScreen             | tipsters      | ✅ renders                     |
| `/admin`                     | AdminDashboardScreen       | admin         | ✅ renders (role-gated)        |
| `match/:id` (nested)         | MatchDetailScreen          | live          | ✅ renders                     |

---

## 3 · HOME SCREEN SLIVER ORDER (what user sees top→bottom)

| #   | Widget                   | Data source              | Renders if...          |
| --- | ------------------------ | ------------------------ | ---------------------- |
| 1   | \_RivalaAppBar           | static                   | Always                 |
| 2   | \_HomeHero (conditional) | liveMatchesProvider      | Live match exists      |
| 3   | TotwBanner               | currentTotwWeekProvider  | TOTW week active       |
| 4   | HomePowerChip            | powerStateProvider (RPC) | Always (3 states)      |
| 5   | FeaturedMatchHeroCard    | upcomingMatchesProvider  | Next match exists      |
| 6   | ActivePredictionsRail    | userActivePicksProvider  | User has pending picks |
| 7   | \_CountryWarSection      | countryWarProvider       | Country war active     |
| 8   | \_UpcomingMatchesSliver  | upcomingMatchesProvider  | Matches exist          |
| 9   | UnderdogBanner           | underdogProvider         | Underdog active        |
| 10  | \_TopTipsterBar          | verifiedTipstersProvider | Tipsters exist         |
| 11  | FeaturedPicksRail        | featuredPicksProvider    | Featured picks exist   |
| 12  | \_ActiveRoomsRow         | activeRoomsProvider      | Rooms with activity    |
| 13  | \_MiniGameBanner         | static                   | Always                 |
| 14  | ActivityFeed             | activityFeedProvider     | Activity exists        |
| 15  | StandHeroBanner          | activeStandsProvider     | Stand active           |

**Current state with dev seed**: items 4, 5, 8, 10 render. Items 2, 3, 6, 7, 9, 11, 12, 14, 15 are empty/hidden because their data providers return empty.

---

## 4 · DB STATE (tables with data > 0)

| Table                 | Rows | Purpose                        | Frontend consumer          |
| --------------------- | ---- | ------------------------------ | -------------------------- |
| feature_flags         | 85   | Hot-swap economics             | Every EF + app startup     |
| clubs                 | 84   | Team identity                  | TeamCrest, onboarding      |
| user_mission_progress | 70   | Daily tasks tracking           | MissionsScreen             |
| stand_slots           | 63   | Tipster visibility marketplace | StandWidgets               |
| battle_pass_tiers     | 60   | BP progression                 | BattlePassScreen           |
| predictions           | 50   | User picks (seeded)            | Profile, Home, Leaderboard |
| badges                | 49   | Achievement system             | BadgesScreen, BadgeRail    |
| missions              | 35   | Daily/weekly tasks             | MissionsScreen             |
| leagues               | 30   | Competition taxonomy           | Matches, Search            |
| chat_rooms            | 30   | Community spaces               | RoomsScreen                |
| matches               | 13   | WC2026 fixtures                | Home, MatchDetail, Predict |
| profiles              | 11   | Users (10 fake + 1 real)       | Everywhere                 |
| leaderboard_snapshots | 11   | Weekly rankings                | LeaderboardScreen          |
| analytics_events      | 11   | Tracking (was broken pre-0118) | Silent                     |
| user_badges           | 9    | Earned badges                  | BadgesScreen, BadgeRail    |
| coin_packs            | 7    | IAP products                   | StoreScreen                |
| tipster_profiles      | 6    | Verified tipsters              | TipstersScreen, Explore    |
| store_items           | 4    | Cosmetics shop                 | StoreScreen                |
| quizzes               | 3    | Trivia games                   | QuizPlayScreen             |
| coin_transactions     | 3    | Ledger                         | WalletScreen               |
| mining_blocks         | 1    | Hash-chained ledger            | (no UI yet)                |
| battle_passes         | 1    | Active season                  | BattlePassScreen           |
| ranking_formulas      | 1    | Score computation              | settle-predictions EF      |

**Tables with 0 rows that SHOULD have data for full UX:**

- `scratch_cards` (0) → ScratchCardScreen shows empty
- `shootout_logs` (0) → ShootoutScreen has no history
- `wheel_logs` (1) → Only 1 spin recorded
- `notifications` (0) → NotificationsScreen empty
- `referrals` (0) → ReferralCard shows 0 invites
- `match_lineups` (0) → MatchDetail lineup tab empty
- `match_stats` (1) → Only 1 match has stats

---

## 5 · EDGE FUNCTIONS MAP (27 total)

| EF                        | Trigger               | Frontend caller     | Status                          |
| ------------------------- | --------------------- | ------------------- | ------------------------------- |
| apply-referral            | On signup with code   | OnboardingUsername  | ✅ wired                        |
| archive-match-room        | Cron post-match       | Automatic           | ✅ wired                        |
| assign-leaderboard-stands | Cron weekly           | Automatic           | ⚠️ YOUR_PROJECT_REF placeholder |
| award-reaction-boost      | On reaction threshold | ChatRoom            | ✅ wired                        |
| chat-bypass-purchase      | User buys bypass      | BypassCooldownSheet | ✅ wired                        |
| coin-drop-broadcast       | Cron periodic         | Automatic           | ✅ wired                        |
| compute-rival-alerts      | On prediction settle  | Automatic           | ✅ wired                        |
| create-match-room         | On match kickoff      | Automatic           | ✅ wired                        |
| delete-account            | User request          | SettingsScreen      | ✅ wired                        |
| expire-follow-tiers       | Cron daily            | Automatic           | ✅ wired                        |
| export-user-data          | GDPR request          | SettingsScreen      | ✅ wired                        |
| ia-analyst                | AI match analysis     | MatchDetail         | ✅ wired (flag-gated)           |
| match-goal-broadcast      | On live goal          | Realtime            | ✅ wired                        |
| moderate-message          | On chat send          | ChatRoom            | ✅ wired                        |
| reactivation-push-cron    | Cron H+18/D+3         | Automatic           | ⚠️ YOUR_PROJECT_REF             |
| scratch-card-engine       | User scratches        | ScratchCardScreen   | ✅ wired                        |
| send-push-notification    | Various triggers      | Automatic           | ✅ wired                        |
| settle-predictions        | On match FT           | Automatic           | ✅ wired                        |
| shootout-engine           | User kicks            | ShootoutScreen      | ✅ wired                        |
| stripe-webhook            | Stripe events         | Web /boost          | ✅ wired                        |
| submit-prediction         | User locks pick       | PredictionSheet     | ✅ wired                        |
| sync-fixtures             | Cron 6h               | Automatic           | ✅ wired                        |
| sync-live-scores          | Cron 20s during live  | Automatic           | ✅ wired                        |
| totw-cron                 | Cron weekly           | Automatic           | ✅ wired                        |
| verify-receipt            | IAP validation        | IapService          | ⚠️ 7 env vars missing           |
| wheel-engine              | User spins            | RivalWheelScreen    | ✅ wired                        |

---

## 6 · FEATURE FLAGS (85 total — key economics)

| Flag                         | Value       | Impact                    |
| ---------------------------- | ----------- | ------------------------- |
| power_enabled                | true        | POWER widget visible      |
| power_slot_seconds           | 28800       | 8h between slots          |
| power_slot_rewards           | [25,50,100] | Per-slot base reward      |
| power_combo_bonus            | 50          | 3/3 cycle bonus           |
| power_premium_bonus          | 0.5         | +50% for subscribers      |
| wheel_spin_cost              | 100         | Coins to spin             |
| wheel_free_cooldown_hours    | 72          | 3 days between free spins |
| wheel_jackpot_value          | 1000        | Max prize                 |
| scratch_free_cooldown_hours  | 12          | Between free scratches    |
| scratch_paid_cost            | 200         | Coins to buy scratch      |
| shootout_free_cap_per_day    | 3           | Free kicks/day            |
| shootout_goal_reward         | 75          | Coins per goal            |
| signup_bonus_coins           | 500         | Welcome gift              |
| welcome_bonus_coins          | 100         | First login               |
| first_win_bonus_coins        | 500         | First prediction won      |
| daily_login_bonus            | 25          | Base daily                |
| streak_shield_cost           | 200         | Protect streak            |
| premium_monthly_price_usd    | 4.99        | Monthly sub               |
| premium_yearly_price_usd     | 39.99       | Yearly sub                |
| ad_reward_coins_base         | 75          | Rewarded ad payout        |
| marketplace_enabled          | true        | Trading active            |
| voice_rooms_enabled          | false       | Voice OFF                 |
| wc2026_mode                  | false       | WC mode OFF               |
| maintenance_mode             | false       | App accessible            |
| mining_enabled               | true        | Ledger active             |
| mining_halving_period_blocks | 1000000     | ~5 months at scale        |

---

## 7 · CORE SERVICES (16 files)

| Service                       | Purpose                    | Used by               |
| ----------------------------- | -------------------------- | --------------------- |
| ads_service.dart              | AdMob bootstrap + ATT      | Home, Wheel, Shootout |
| api_football_client.dart      | External API               | sync-fixtures EF      |
| app_health_service.dart       | Startup checks             | main.dart             |
| audio_haptic_service.dart     | Sound + vibration          | Games, Power          |
| audio_service.dart            | Background audio           | Voice rooms           |
| chat_rate_limit_service.dart  | Flood protection           | ChatRoom              |
| connectivity_service.dart     | Network state              | Global                |
| eula_check.dart               | Terms acceptance           | Splash                |
| farming_service.dart          | LEGACY (replaced by power) | None (dead code)      |
| iap_service.dart              | StoreKit/Play Billing      | Store, Paywall        |
| ia_service.dart               | AI analyst                 | MatchDetail           |
| notification_service.dart     | FCM + local notifs         | Global                |
| power_service.dart            | POWER mining RPCs          | HomePowerChip         |
| push_template.dart            | Push message formatting    | notification_service  |
| responsible_play_service.dart | Session/spend limits       | Profile               |
| sound_service.dart            | SFX playback               | Games                 |

---

## 8 · SHARED PRIMITIVES (14 files — the v18 design system)

| Primitive             | Purpose                          | Consumers                         |
| --------------------- | -------------------------------- | --------------------------------- |
| arena_tab_bar.dart    | Bottom nav v18 (NOT adopted)     | None (legacy ArenaBottomNav used) |
| aurora_bg.dart        | Animated gradient background     | Splash, Onboarding                |
| badge_frame.dart      | Hex frame + rarity halo + glyph  | BadgeRail, BadgesScreen           |
| badge_story_card.dart | Full-screen badge celebration    | Badge unlock                      |
| confetti_field.dart   | Particle celebration             | Profile, BattlePass               |
| glass_tile.dart       | Frosted glass surface            | Cards, Sheets                     |
| live_badge.dart       | Pulsing LIVE indicator           | MatchCards, Ticker                |
| rivala_badge.dart     | 39-code registry → BadgeFrame    | BadgeRail, BadgesScreen           |
| rivala_coin_icon.dart | R-Coin glyph                     | Store, Wallet, Balance            |
| rivala_logo.dart      | Wordmark (Anton italic)          | Login, Splash, AppBar             |
| score_glow.dart       | Animated score display           | MatchDetail                       |
| specular.dart         | Top-left highlight effect        | BadgeFrame, GlassTile             |
| streak_flame.dart     | Animated flame icon              | StreakBanner                      |
| team_crest.dart       | 3-tier cascade (URL>SVG>painter) | HeroMatchCard, MatchDetail        |
| wordmark.dart         | RIVALA text treatment            | AppBar                            |

---

## 9 · WHAT USER SEES vs WHAT CODE DOES (the real mapping)

### 9.1 — HOME SCREEN (first thing user sees)

| Visual element                    | Code widget                        | Data source              | Current state                   |
| --------------------------------- | ---------------------------------- | ------------------------ | ------------------------------- |
| Top bar "RIVALA" + coins + bell   | \_RivalaAppBar                     | coinBalanceProvider      | ✅ Shows 2566 coins             |
| Hero match card (PSG vs Real)     | FeaturedMatchHeroCard              | upcomingMatchesProvider  | ✅ Shows with 3 odds chips      |
| POWER chip (countdown/charge)     | HomePowerChip                      | powerStateProvider RPC   | ✅ Shows cooldown 07:xx:xx      |
| Streak banner "Start your streak" | \_StreakBanner (inside \_HomeHero) | streakProvider           | ⚠️ Shows but mojibake was fixed |
| Active predictions rail           | ActivePredictionsRail              | userActivePicksProvider  | ⚠️ Empty (user has 0 pending)   |
| Country war chips                 | \_CountryWarSection                | countryWarProvider       | ❌ Hidden (no war active)       |
| Top tipsters ring                 | \_TopTipsterBar                    | verifiedTipstersProvider | ✅ Shows 6 tipsters             |
| Mini-games banner                 | \_MiniGameBanner                   | static                   | ✅ Always shows                 |
| Activity feed                     | ActivityFeed                       | activityFeedProvider     | ❌ Hidden (0 events)            |
| Upcoming matches list             | \_UpcomingMatchesSliver            | upcomingMatchesProvider  | ✅ Shows 13 matches             |

### 9.2 — PROFILE SCREEN

| Visual element                                         | Code widget             | Data source                 | Current state                      |
| ------------------------------------------------------ | ----------------------- | --------------------------- | ---------------------------------- |
| Elite member card (glass tile)                         | EliteMemberCardWidget   | profileProvider             | ✅ Shows name + division + 3 KPIs  |
| Badge rail (hex frames)                                | BadgeRail               | userBadgeRailProvider       | ⚠️ Shows IF user has earned badges |
| Division progress                                      | \_DivisionProgressPanel | profileProvider.division    | ✅ Shows "0/5 wins to STARTER"     |
| Recent form                                            | \_RecentFormPanel       | profileProvider.recent_form | ✅ Shows "WLWWD" (seeded)          |
| Referral card                                          | ReferralCard            | referralProvider            | ⚠️ Shows 0 invites                 |
| Action list (badges/divisions/history/wallet/settings) | \_ActionListUHD         | static                      | ✅ All tiles navigate              |

### 9.3 — EXPLORE / TIPSTERS SCREEN

| Visual element                                          | Code widget                 | Data source              | Current state                   |
| ------------------------------------------------------- | --------------------------- | ------------------------ | ------------------------------- |
| Filter chips (Verified/Top7D/Top30D/Trending/MyCountry) | \_TipsterFilterBar          | local state              | ✅ All 5 filters work           |
| Tipster cards list                                      | TipsterCard                 | tipstersByFilterProvider | ✅ 6 cards render               |
| Verified pill on card                                   | Container + Text "VERIFIED" | tipster.isVerified       | ✅ Gold pill shows              |
| Empty state + CTA                                       | EmptyStateWidget            | tipsters.isEmpty         | ✅ "Become a tipster" CTA wired |
| Follow button                                           | \_FollowButton              | followStateProvider      | ✅ Optimistic UI via invalidate |

### 9.4 — CHAT SCREEN

| Visual element            | Code widget                            | Data source            | Current state              |
| ------------------------- | -------------------------------------- | ---------------------- | -------------------------- |
| Rooms list (30 rooms)     | \_RoomsList                            | chatRoomsProvider      | ✅ Renders with SVG glyphs |
| Room type icons           | SvgPicture (users/target/trophy/globe) | room.type              | ✅ Fixed v18.0.4           |
| Message bubbles           | \_MessageBubble                        | chatMessagesProvider   | ✅ Renders                 |
| Badge rail next to author | BadgeRail                              | userBadgeRailProvider  | ✅ Shows max 3 badges      |
| Pin strip                 | PinnedMessagesStrip                    | pinnedMessagesProvider | ✅ Renders                 |
| Rate limit indicator      | \_RateLimitBar                         | chatRateLimitService   | ✅ Shows cooldown          |
| Bypass purchase sheet     | BypassCooldownSheet                    | coin balance           | ✅ Wired to EF             |

### 9.5 — MISSIONS SCREEN

| Visual element                           | Code widget        | Data source                 | Current state                           |
| ---------------------------------------- | ------------------ | --------------------------- | --------------------------------------- |
| Daily combo progress (0/5)               | \_DailyComboHeader | userMissionProgressProvider | ✅ Shows ring                           |
| Mission cards                            | \_MissionCard      | missionsProvider            | ⚠️ Cards render but titles may be empty |
| Streak banner                            | \_StreakSection    | streakProvider              | ✅ Shows                                |
| Mini-game tiles (Wheel/Scratch/Shootout) | \_GameTiles        | static                      | ✅ Navigate to games                    |
| Quiz tile                                | \_QuizTile         | quizzesProvider             | ✅ Shows 3 quizzes                      |

### 9.6 — MATCH DETAIL SCREEN

| Visual element                          | Code widget       | Data source                 | Current state              |
| --------------------------------------- | ----------------- | --------------------------- | -------------------------- |
| Match header (teams + score)            | \_MatchHeader     | matchDetailProvider         | ✅ Renders                 |
| Tabs (Overview/Stats/Lineup/Chat/Picks) | TabBar            | local state                 | ✅ All 5 tabs              |
| Live events timeline                    | \_EventsTimeline  | matchEventsProvider         | ⚠️ Only 4 events seeded    |
| Lineup cards                            | LineupsCard       | matchLineupsProvider        | ❌ Empty (0 lineups)       |
| Stats comparison                        | \_StatsTab        | matchStatsProvider          | ⚠️ Only 1 match has stats  |
| Chat preview                            | MatchChatPreview  | chatMessagesProvider        | ⚠️ Partitioned table issue |
| Prediction viz                          | PredictionVizRail | matchPicksAggregateProvider | ✅ Shows split             |

### 9.7 — STORE SCREEN (50KB mega)

| Visual element      | Code widget           | Data source              | Current state            |
| ------------------- | --------------------- | ------------------------ | ------------------------ |
| Coin packs grid     | \_CoinPacksGrid       | coinPacksProvider        | ✅ 7 packs render        |
| Premium paywall CTA | \_PremiumBanner       | premiumProvider          | ✅ Navigates to /paywall |
| Avatar shop section | \_AvatarSection       | storeItemsProvider       | ✅ 4 items               |
| Battle Pass banner  | \_BattlePassBanner    | activeBattlePassProvider | ✅ 1 active pass         |
| Purchase flow       | IapService.purchase() | StoreKit/Play Billing    | ⚠️ Sandbox not seeded    |

### 9.8 — LEADERBOARD SCREEN

| Visual element             | Code widget       | Data source             | Current state         |
| -------------------------- | ----------------- | ----------------------- | --------------------- |
| Weekly/Monthly/Season tabs | \_LeaderboardTabs | local state             | ✅ Tabs switch        |
| Ranked list                | \_RankedList      | leaderboardProvider     | ✅ 11 entries render  |
| Podium top 3               | \_PodiumSection   | leaderboardProvider     | ✅ Gold/Silver/Bronze |
| User's own rank highlight  | \_MyRankCard      | currentUserRankProvider | ✅ Highlights         |

---

## 10 · CRITICAL INCOHERENCES (code ↔ user ↔ backend)

### 🔴 P0 — Breaks the experience

| #   | Incoherence                                                                | Evidence                                                | Impact                                  |
| --- | -------------------------------------------------------------------------- | ------------------------------------------------------- | --------------------------------------- |
| 1   | **farming_service.dart still exists** alongside power_service.dart         | 2 services, 2 providers, old HomeFarmChip still on disk | Confusion, dead code bloat              |
| 2   | **ArenaTabBar primitive shipped but NOT adopted**                          | MainAppShell uses ArenaBottomNav legacy                 | v18 design system partially applied     |
| 3   | **verify-receipt EF missing 7 env vars**                                   | APPLE_PRIVATE_KEY_P8 etc = empty                        | IAP purchases will 500                  |
| 4   | **YOUR_PROJECT_REF in 2 cron migrations**                                  | 0105 + 0113 hardcoded placeholder                       | Crons POST to invalid URL               |
| 5   | **voice_rooms_enabled = false** but VoiceRoomScreen exists and is routable | User can navigate to /chat/voice → broken               | Should hide route or show "coming soon" |
| 6   | **wc2026_mode = false** but matches are WC2026 fixtures                    | Inconsistent flag state                                 | Should be true for launch               |
| 7   | **sounds/ folder = 0 files** but audio_haptic_service references sounds    | Silent failures on every haptic call                    | Need placeholder .mp3 or remove refs    |
| 8   | **match_lineups = 0 rows** but MatchDetail has Lineup tab                  | User sees empty tab                                     | Need seed or hide tab                   |
| 9   | **notifications = 0 rows** but NotificationsScreen is routable             | Empty screen                                            | Need seed or empty state                |
| 10  | **ActivePredictionsRail hidden** because real user has 0 pending picks     | Home feels empty between hero and matches               | Need to show "Make your first pick" CTA |

### 🟡 P1 — Degrades quality

| #   | Incoherence                                                   | Evidence                                                          | Impact                                  |
| --- | ------------------------------------------------------------- | ----------------------------------------------------------------- | --------------------------------------- |
| 11  | Mission cards render without titles                           | missions.name_en/fr/ar columns exist but widget may not read them | User sees progress bars with no context |
| 12  | DynamicIsland hidden on web (kIsWeb guard) but user is ON web | The live match indicator is invisible                             | Need alternative live indicator for web |
| 13  | ArenaTicker restricted to Home only                           | Other tabs have no live pulse                                     | Acceptable but reduces engagement       |
| 14  | Profile avatar = circle teal + "R"                            | RivalaAvatar fallback when no avatar_url                          | Need generated gradient avatar          |
| 15  | Leaderboard not in bottom nav                                 | Only accessible via Profile → tile (3 taps)                       | Should be 1 tap from Home               |
| 16  | 3 mega-screens >50KB (home/chat/store)                        | Unmaintainable solo                                               | Split into sub-widgets                  |
| 17  | 14 badge hero PNGs (17MB) never referenced in code            | Dead weight in bundle                                             | Remove or wire into badge detail        |
| 18  | wheel_probability_table has 9 segments                        | Flutter wheel widget may expect 8                                 | Verify segment count match              |
| 19  | premium_until check uses device clock                         | Clock skew = bypass                                               | Server-truth via RLS is the real gate   |
| 20  | 76 EdgeInsets.fromLTRB vs 0 EdgeInsetsDirectional             | RTL (Arabic) layout broken                                        | Migrate to directional                  |

### 🟢 P2 — Polish items

| #   | Incoherence                               | Evidence                         | Impact                              |
| --- | ----------------------------------------- | -------------------------------- | ----------------------------------- |
| 21  | No 404/fallback route                     | Unknown path = GoRouter silent   | Add `path: '*' redirect: '/'`       |
| 22  | No page transitions                       | Material default instant         | Add CupertinoPageTransitionsBuilder |
| 23  | Only 12 Semantics labels in entire app    | ~100 icon-only widgets without   | a11y gap                            |
| 24  | Anton font in pubspec but not in BRAND.md | Doc drift                        | Update BRAND.md                     |
| 25  | 55 docs in docs/ folder                   | Versioning chaos v15/v16/v17/v18 | Archive old versions                |

---

## 11 · PROVIDER → SCREEN → DB WIRING MAP (complete)

| Provider                       | Screen(s)           | DB table                                             | EF                      | Works?                        |
| ------------------------------ | ------------------- | ---------------------------------------------------- | ----------------------- | ----------------------------- |
| coinBalanceProvider            | ALL (HUD chip)      | profiles.coins_balance                               | -                       | ✅                            |
| powerStateProvider             | Home                | profiles.power\_\*                                   | get_power_state RPC     | ✅                            |
| powerServiceProvider           | Home                | profiles + mining_blocks                             | claim_power_slot RPC    | ✅                            |
| upcomingMatchesProvider        | Home                | matches                                              | -                       | ✅                            |
| watchLiveMatchesProvider       | Home, DynamicIsland | matches WHERE status=live                            | realtime                | ✅                            |
| userActivePicksProvider        | Home                | predictions WHERE status=pending                     | -                       | ⚠️ 0 for real user            |
| verifiedTipstersProvider       | Home, Explore       | tipster_profiles                                     | -                       | ✅                            |
| tipstersByFilterProvider       | Explore             | tipster_profiles                                     | -                       | ✅                            |
| followStateProvider            | TipsterProfile      | tipster_follows                                      | -                       | ✅                            |
| chatRoomsProvider              | Chat                | chat_rooms                                           | -                       | ✅                            |
| chatMessagesProvider           | ChatRoom            | chat_messages_2026_05                                | -                       | ✅                            |
| userBadgesProvider             | Badges              | badges + user_badges                                 | -                       | ✅                            |
| userBadgeRailProvider          | Profile, Chat       | user_badges                                          | -                       | ✅                            |
| activeBattlePassProvider       | BattlePass          | battle_passes + user_battle_pass + battle_pass_tiers | -                       | ✅                            |
| coinPacksProvider              | Store               | coin_packs                                           | -                       | ✅                            |
| storeItemsProvider             | Store               | store_items                                          | -                       | ✅                            |
| leaderboardProvider            | Leaderboard         | leaderboard_snapshots                                | -                       | ✅                            |
| profileProvider                | Profile             | profiles                                             | -                       | ✅                            |
| recentCoinTransactionsProvider | Wallet              | coin_transactions                                    | -                       | ✅                            |
| searchResultsProvider          | Search              | profiles (tsvector)                                  | -                       | ✅                            |
| matchDetailProvider            | MatchDetail         | matches                                              | -                       | ✅                            |
| matchEventsProvider            | MatchDetail         | match_events_2026_05                                 | -                       | ⚠️ 4 rows only                |
| matchLineupsProvider           | MatchDetail         | match_lineups                                        | -                       | ❌ 0 rows                     |
| matchStatsProvider             | MatchDetail         | match_stats                                          | -                       | ⚠️ 1 row                      |
| userMissionProgressProvider    | Missions            | user_mission_progress                                | -                       | ✅ 70 rows                    |
| missionsProvider               | Missions            | missions                                             | -                       | ✅ 35 rows                    |
| currentTotwWeekProvider        | Home, TOTW          | totw_weeks                                           | totw-cron               | ❌ 0 rows                     |
| countryWarProvider             | Home                | (computed)                                           | -                       | ❌ No data                    |
| activityFeedProvider           | Home                | activity_events                                      | -                       | ❌ 0 rows                     |
| underdogProvider               | Home                | underdog_daily                                       | -                       | ❌ 0 rows                     |
| activeStandsProvider           | Home                | stand_bookings                                       | -                       | ❌ 0 rows                     |
| featuredPicksProvider          | Home                | predictions WHERE is_public                          | -                       | ⚠️ Seeded but filter may miss |
| activeRoomsProvider            | Home                | chat_rooms + presence                                | -                       | ⚠️ Depends on realtime        |
| farmingStateProvider           | DEAD                | profiles.farm_started_at                             | start/claim_farming RPC | 🗑️ Replaced                   |

---

## 12 · ASSET COVERAGE AUDIT

| Asset category       | Files | Used in code?                    | Quality                                    |
| -------------------- | ----- | -------------------------------- | ------------------------------------------ |
| badges/glyphs/\*.svg | 22    | ✅ BadgeFrame                    | ✅ Uniform stroke 1.8px                    |
| badges/\*\_hero.png  | 14    | ❌ NEVER referenced              | 🗑️ Dead weight 17MB                        |
| clubs/svg/\*.svg     | 366   | ✅ TeamCrest tier 2              | ✅ Uniform generated                       |
| flags/svg/\*.svg     | 255   | ✅ Onboarding + web              | ✅ Official                                |
| divisions/\*.png     | 11    | ⚠️ Referenced in DivisionsScreen | ✅ Claude Design                           |
| battle_pass/\*.png   | 4     | ⚠️ BattlePassScreen              | ✅ Claude Design                           |
| coins/\*.png         | 3     | ⚠️ StoreScreen                   | ✅                                         |
| branding/\*.png      | 2     | ⚠️ About/marketing               | ✅                                         |
| icon/\*.png          | 5     | ✅ flutter_launcher_icons        | ✅                                         |
| fonts/\*.ttf         | 9     | ✅ pubspec                       | ✅ (Anton, SpaceGrotesk, Inter, JetBrains) |
| images/\*.png        | 11    | ⚠️ Various                       | Mixed quality                              |
| onboarding/\*.png    | 3     | ✅ Splash + onboarding           | ✅ Claude Design                           |
| sounds/              | 0     | ❌ Empty folder                  | 🔴 Referenced but missing                  |
| lottie/\*.json       | 1     | ⚠️ Confetti                      | ✅                                         |
| scratch/\*.png       | 2     | ✅ ScratchCardScreen             | ✅                                         |
| wheel/\*.png         | 1     | ✅ RivalWheelScreen              | ⚠️ Only 1 asset                            |

---

## 13 · WHAT'S ACTUALLY BROKEN RIGHT NOW (user POV on Chrome)

After hot-restart with all v18.0.7 commits:

| Screen      | What user sees                       | Root cause                    | Fix effort               |
| ----------- | ------------------------------------ | ----------------------------- | ------------------------ |
| Home        | POWER chip shows countdown ✅        | Fixed e261dbc                 | Done                     |
| Home        | Hero card shows 3 odds chips ✅      | Fixed 9f55950                 | Done                     |
| Home        | No DynamicIsland overflow ✅         | Fixed 6e6e527                 | Done                     |
| Home        | No ArenaTicker on other tabs ✅      | Fixed 6e6e527                 | Done                     |
| Home        | ActivePredictionsRail = empty        | Real user has 0 pending picks | Make 1 prediction        |
| Home        | ActivityFeed = hidden                | 0 activity_events             | Seed or show empty state |
| Profile     | EliteMemberCard glass tile ✅        | Fixed 9f55950                 | Done                     |
| Profile     | Badges grid = BadgeFrame ✅          | Fixed 1ed505b                 | Done                     |
| Profile     | Recent form = "WLWWD" ✅             | Seeded 41d23f7                | Done                     |
| Explore     | 6 tipster cards ✅                   | Seeded 41d23f7                | Done                     |
| Chat        | SVG glyphs (no emoji) ✅             | Fixed 6e6e527                 | Done                     |
| Chat        | BadgeRail next to names ✅           | Wired 0ed6cf9                 | Done                     |
| Missions    | Cards render but titles may be blank | i18n key or DB column issue   | 30min investigate        |
| MatchDetail | Lineup tab empty                     | 0 match_lineups rows          | Seed or hide             |
| Store       | 7 coin packs render ✅               | Seeded                        | Done                     |
| Leaderboard | 11 ranked entries ✅                 | Seeded 41d23f7                | Done                     |

---

## 14 · TOP 20 ACTIONS TO REACH AAA+ (ordered by impact)

| #   | Action                                                          | Effort    | Impact               |
| --- | --------------------------------------------------------------- | --------- | -------------------- |
| 1   | Delete farming_service.dart + home_farm_chip.dart (dead code)   | 5min      | Clean                |
| 2   | Delete 14 badge\_\*\_hero.png (17MB dead weight)                | 5min      | -17MB bundle         |
| 3   | Add sounds (6 .mp3: charge, coin, win, lose, spin, scratch)     | 1h        | Audio feedback       |
| 4   | Seed match_lineups for 3 matches                                | 30min SQL | Lineup tab works     |
| 5   | Seed activity_events (20 rows)                                  | 15min SQL | ActivityFeed renders |
| 6   | Fix mission card titles (verify DB column wiring)               | 30min     | Missions readable    |
| 7   | Add "Make your first pick" CTA when ActivePredictionsRail empty | 20min     | Home less empty      |
| 8   | Hide Lineup tab when 0 data (or show skeleton)                  | 15min     | No empty tab         |
| 9   | Set wc2026_mode=true in feature_flags                           | 1min SQL  | Consistent state     |
| 10  | Hide /chat/voice route (voice_rooms_enabled=false)              | 10min     | No broken screen     |
| 11  | Add web-specific live indicator (replace DynamicIsland on web)  | 1h        | Live matches visible |
| 12  | Adopt ArenaTabBar (replace ArenaBottomNav)                      | 2h        | v18 design complete  |
| 13  | Split home_screen.dart into 7 sub-widgets                       | 3h        | Maintainable         |
| 14  | Add 404 fallback route                                          | 5min      | No silent failures   |
| 15  | Migrate 76 fromLTRB → EdgeInsetsDirectional                     | 2h        | RTL Arabic works     |
| 16  | Add page transitions (Cupertino)                                | 30min     | Premium feel         |
| 17  | Wire 14 badge hero PNGs into badge detail sheet OR delete       | 1h        | Decide               |
| 18  | Add Semantics labels to 50 icon-only widgets                    | 2h        | a11y                 |
| 19  | Archive docs/RIVALA_v15* + v16* + v17\* into docs/archive/      | 15min     | Clean                |
| 20  | Set YOUR_PROJECT_REF in 0105 + 0113 after Supabase Pro          | 1min      | Crons work           |

---

## 15 · VERDICT

**Code quality: A- (91/100)**. Architecture clean, providers well-scoped, RLS solid, i18n parity 100%, design system primitives premium-grade.

**Visual quality: B- (72/100)**. The primitives exist but aren't fully consumed. 14 hero PNGs sit unused. Sounds folder empty. 5 home sections hidden due to empty data. ArenaTabBar not adopted.

**Data quality: C+ (65/100)**. Dev seed covers profiles/tipsters/predictions/leaderboard but misses lineups/activity/notifications/TOTW/country-war/stands. Real user has 0 pending picks so Home feels sparse.

**The gap between code quality and perceived quality = data + wiring**. The code is ready. The data isn't. And 3-4 primitives (ArenaTabBar, badge hero PNGs, sounds, DynamicIsland web) are shipped but not consumed.

**To go from 72% visual to 95%**: execute the top 20 actions above (~15h total). No architecture change needed.
