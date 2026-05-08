# Design v10 Audit - S72 ingestion gate

This audit covers the extracted prototype in `design/` and maps it to the
current Flutter/Supabase runtime. The prototype is a visual and motion source,
not a runtime authority. Routing, data shape, payments, moderation, and
coin-ledger behavior stay owned by the Flutter app, Supabase RPCs, Edge
Functions, and RLS.

## Section 1 - Token deltas

| v10 token | Current runtime | Delta | Recommendation |
|---|---|---|---|
| `C.bg #020A0D` (`v10-tokens.jsx:6`) | `AppColors.background #050E12` | VALUE_DIFF | DEFER; keep runtime background for S72.0, consider deeper splash-only ramp in S76. |
| `C.bg2 #050E12` (`v10-tokens.jsx:6`) | `AppColors.surface1/background #050E12` | SAME | No action. |
| `C.bg3 #08131A`, `bg4 #0B1A22`, `bg5 #10222C` (`v10-tokens.jsx:6`) | `surface2 #071018`, `surface3 #0D1924`, `surfaceHover #15242F` | VALUE_DIFF | ADAPT during screen polish; do not churn theme in S72.0. |
| `C.border rgba(255,255,255,.08)` (`v10-tokens.jsx:7`) | `AppColors.border #1A2A37`, `borderVariant #243A4B` | VALUE_DIFF | ADAPT as opacity over existing surfaces. |
| `C.ink #F2F5F8` (`v10-tokens.jsx:8`) | `foreground #E6EAEE` | VALUE_DIFF | DEFER; current copy contrast is already stable. |
| `C.ink2 #C8D1DA` (`v10-tokens.jsx:8`) | `secondaryForeground #D4DAE1` | VALUE_DIFF | DEFER. |
| `C.ink3 #8B95A1` (`v10-tokens.jsx:8`) | `mutedForeground #8B95A1` | SAME | No action. |
| `C.teal #14E7B8` (`v10-tokens.jsx:9`) | `primary #14E7B8` | SAME | No action. |
| `C.tealHi #22F5C7`, `tealDim #0FAE8A` (`v10-tokens.jsx:9`) | None | NEW | DEFER as interaction-state tokens. |
| `C.cyan #1FD5FF` (`v10-tokens.jsx:10`) | `accent/secondary #1FD5FF` | SAME | No action. |
| `C.cyanHi #5BE0FF` (`v10-tokens.jsx:10`) | None | NEW | DEFER as hover/highlight token. |
| `C.gold #F5C518` (`v10-tokens.jsx:11`) | `divElite/roleTipster #D4AF37`, `warning #F5A524` | VALUE_DIFF | ADAPT carefully; v10 gold is livelier but affects division semantics. |
| `C.purple #A46EF0` (`v10-tokens.jsx:12`) | `neonPurple #A46EF0` | SAME | No action. |
| `C.acid #CFFF3D` (`v10-tokens.jsx:13`) | None | NEW | SKIP for core UI; possible one-off celebration accent. |
| `C.hot #FF9E2C`, `hotHi #FFB347` (`v10-tokens.jsx:14`) | `warning #F5A524`, `roleSponsor #F59E0B` | VALUE_DIFF | ADAPT for coin-drop/boost surfaces only. |
| `C.red/loss #FF4757` (`v10-tokens.jsx:15-16`) | `loss/destructive #D93636` | VALUE_DIFF | DEFER; avoid changing semantic red late. |
| `GRAD.primary`, `primaryHi`, `gold`, `hot`, `bgHero` (`v10-tokens.jsx:19-23`) | Mostly callsite-specific gradients | NEW | PORT selectively into widgets, not `AppColors` yet. |
| `T.hero Anton`, `T.bebas Bebas Neue` (`v10-tokens.jsx:26-27`) | `BrandTypography` uses SpaceGrotesk/Inter/JetBrainsMono | NEW | DEFER to brand review; adding fonts changes bundle and typography law. |
| `T.arabic IBM Plex Sans Arabic` (`v10-tokens.jsx:41`) | Inter fallback for body | NEW | DEFER to native AR QA; strong candidate for S76/G.2. |
| `SP` spacing 4-64 (`v10-tokens.jsx:43`) | Ad hoc plus shared widgets | SAME-ish | Use as audit reference only. |
| `R` radii 8-999 (`v10-tokens.jsx:44`) | Existing cards often 12-24 | VALUE_DIFF | ADAPT; keep cards <=8 only where product UI density requires it. |
| `DIV.elite #F5C518`, `icon #E5E4E2` (`v10-tokens.jsx:47-54`) | `divElite #D4AF37`, `divIcon #1F1F1F` | VALUE_DIFF | DEFER; division color ladder is runtime identity, not prototype copy. |

S72.0 ships motion primitives only. Token migration is deferred because the
runtime palette already supports the launch surfaces and broad color churn would
hide behavioral regressions.

## Section 2 - Component inventory

| Prototype primitive | Source | Existing Flutter equivalent | Triage | Reason |
|---|---:|---|---|---|
| `AuroraBg` | `v10-primitives.jsx:4` | `FootballFieldPattern`, page backgrounds | ADAPT | Strong atmosphere, but should be a restrained full-screen background, not every route. |
| `Spotlight` | `v10-primitives.jsx:20` | None | SKIP | Decorative blur risks becoming generic chrome. |
| `Specular` | `v10-primitives.jsx:26` | None | SKIP | Cosmetic shine only. |
| `LGTile` | `v10-primitives.jsx:33` | `ArenaCard` | ADAPT | Preserve glass layering where the card is the interaction. |
| `LGButton` | `v10-primitives.jsx:44` | Feature-local buttons | ADAPT | Good press response; must route through real actions only. |
| `Logo` | `v10-primitives.jsx:67` | `BrandAssets`, splash logo | ADAPT | Use brand assets, not CSS text logo. |
| `Crest` | `v10-primitives.jsx:87` | Club crest fallbacks in match/profile | ADAPT | Keep API-Football/cache truth; use as fallback style. |
| `DivBadge` | `v10-primitives.jsx:100` | `DivisionBadgeWidget` | ADAPT | Runtime division labels remain localized. |
| `Avatar` | `v10-primitives.jsx:114` | `RivalaAvatar` | ADAPT | Pulse ring useful for verified/live identity. |
| `CoinChip` | `v10-primitives.jsx:129` | `CoinBalanceChip` | PORT pattern | Counter/glow now lives in `shared/dopamine`. |
| `StreakFlame` | `v10-primitives.jsx:145` | `ArenaStreakBanner` | ADAPT | Use for S72.4 streak multiplier badge. |
| `LiveDot` | `v10-primitives.jsx:161` | `PulseRipple` | PORT pattern | S72.0 `GlowPulse` standardizes it. |
| `MatchBanner` | `v10-primitives.jsx:166` | Home match cards, live match detail | ADAPT | Needs real match state and cached logos. |
| `TabBar` | `v10-primitives.jsx:217` | Bottom nav, feature tabs | ADAPT | Use existing nav/router, extract motion. |
| `TopBar` | `v10-primitives.jsx:246` | `ArenaScaffold` app bars | ADAPT | RTL-flipped arrows are valuable. |
| `StatusBar` / `HomeIndicator` | `v10-primitives.jsx:260-274` | Native OS chrome | SKIP | Prototype framing only. |
| `Confetti` | `v10-primitives.jsx:279` | `confetti` package | PORT | S72.0 `ConfettiOverlay`. |
| `RingBurst` | `v10-primitives.jsx:297` | None | ADAPT | Useful for first-win/division-up overlays. |
| `CoinFly` | `v10-primitives.jsx:304` | `FloatingRewardOverlay` | ADAPT | Keep as optional future overlay; current S72.0 ships counter. |

## Section 3 - Screen inventory

| Prototype screen | Source | Runtime equivalent | Effort | Triage |
|---|---:|---|---|---|
| `SplashScreen` | `v10-screens-1.jsx:3` | `arena_splash_screen.dart` | M | ADAPT in S76; keep auth/onboarding truth. |
| `OnboardingScreen` | `v10-screens-1.jsx:32` | Four onboarding screens | L | ADAPT in S76; prototype collapses real flow. |
| `HomeScreen` | `v10-screens-1.jsx:60` | `home_screen.dart` | L | ADAPT in S72.5/S76; country war and live rails need real providers. |
| `MatchScreen` | `v10-screens-1.jsx:170` | `match_detail_screen.dart` | L | ADAPT in S74; use runtime match tabs/data. |
| `PredictionScreen` | `v10-screens-2.jsx:3` | Prediction sheet / submit flow | L | ADAPT; prototype uses local stake/potential math and instant win. |
| `TipstersScreen` | `v10-screens-2.jsx:88` | `tipsters_screen.dart` | M | ADAPT in S73; filters already exist but economy surfaces grow. |
| `TipsterProfileScreen` | `v10-screens-2.jsx:139` | `tipster_profile_screen.dart` | L | ADAPT in S73; premium follow/profile pins need DB. |
| `ChatScreen` | `v10-screens-2.jsx:223` | `chat_room_screen.dart` | XL | ADAPT in S72.1; paid pins require migration/RPC/realtime. |
| `LeaderboardScreen` | `v10-screens-3.jsx:3` | `leaderboard_screen.dart` | M | ADAPT in S72.5; country war MV/realtime needed. |
| `ProfileScreen` | `v10-screens-3.jsx:90` | `profile_screen.dart` | M | ADAPT later; G.1 brand constants first. |
| `WalletScreen` | `v10-screens-3.jsx:171` | `wallet_screen.dart` | M | ADAPT after coin ledger UX grows. |
| `NotifsScreen` | `v10-screens-3.jsx:228` | `notifications_screen.dart` | M | ADAPT in S75. |
| `SettingsScreen` | `v10-screens-3.jsx:261` | `settings_screen.dart` | M | ADAPT in S75/S76; toggles must be persisted. |
| `SearchScreen` | `v10-screens-3.jsx:314` | No dedicated global search | XL | DEFER; needs search indexes and routing. |
| `GamesHubScreen` | `v10-app.jsx:114` | Missions tab | M | ADAPT after wheel/shootout runtime handlers are wired. |
| `RouletteScreen` | `v10-games.jsx:28` | `rival_wheel_screen.dart` | L | ADAPT visuals only; current random local result is invalid runtime. |
| `PenaltyScreen` | `v10-games.jsx:106` | `shootout_screen.dart` | L | ADAPT visuals only; engine truth stays Edge Function. |
| `ScratchScreen` | `v10-games.jsx:211` | None | XL | SKIP for v1 unless product approves new game/economy. |
| `AuthScreen` | `v10-games.jsx:257` | `login_screen.dart`, `otp_verify_screen.dart` | L | SKIP visual port for now; auth is already hardened. |

## Section 4 - Animations and micro-interactions

| Pattern | Source | Duration | Category | Dopamine pillar | Flutter implementation |
|---|---:|---:|---|---|---|
| Splash progress fill | `v10-screens-1.jsx:5,24` | 2200ms | entrance | P6 | Defer to S76; keep min/max splash law. |
| Onboarding image fade/progress | `v10-screens-1.jsx:39-50` | 300-400ms | entrance | P2 | `AnimatedSwitcher` + directional progress. |
| Live dot pulse | `v10-primitives.jsx:161` | 1400ms loop | continuous | P6 | S72.0 `GlowPulse`. |
| Live score glow | `v10-primitives.jsx:193`, `v10-screens-1.jsx:198` | 3000ms loop | continuous | P6 | `GlowPulse` around score row. |
| Button press | `v10-primitives.jsx:59` | 100-200ms | feedback | P1 | Existing buttons plus haptic micro. |
| Coin spin/pop | `v10-primitives.jsx:136`, `v10-games.jsx:14` | 1200ms | feedback | P1 | Use sparingly on wallet/gain only. |
| Gold text glow | `v10-screens-2.jsx:77`, `v10-screens-3.jsx:123` | 2000ms loop | continuous | P1 | `GlowPulse`/TextStyle shadow, not global. |
| Confetti fall | `v10-primitives.jsx:279-290` | 1200-2000ms | celebration | P1/P6 | S72.0 `ConfettiOverlay`. |
| Ring burst | `v10-primitives.jsx:297-299` | 1400ms | celebration | P1 | Defer to goal/first-win overlay. |
| Coin fly | `v10-primitives.jsx:304-309` | 1000ms | celebration | P1 | Defer; avoid blocking input. |
| Win counter ease-out cubic | `v10-games.jsx:5-6` | 1100ms | feedback | P1 | S72.0 `AnimatedCoinCounter` uses 600ms default. |
| Wheel spin | `v10-games.jsx:44,66` | 3400-3500ms | game | P8 | Runtime wheel-engine only; can port choreography. |
| Penalty ball travel | `v10-games.jsx:148,156` | 600-800ms | game | P8 | Runtime shootout-engine only. |
| Toggle spring | `v10-screens-3.jsx:290-291` | 200ms | feedback | P2 | Adapt in settings sweep. |
| Aurora drift | `v10-primitives.jsx:10` | 24000ms | ambient | P6 | Defer; risk of decorative overuse. |

All S72.0 primitives respect LAW-31: animated overlays are `IgnorePointer`
where applicable and do not block input.

## Section 5 - Localization audit

The v10 `STR` object is in `v10-tokens.jsx:58-141`. It is prototype-local,
flat, and smaller than the runtime tree. Current runtime has 400 leaves in
each of `en`, `fr`, and `ar`.

| v10 family | Runtime coverage | Decision |
|---|---|---|
| Bottom nav labels (`home`, `live`, `tipsters`, `chat`, `profile`, `games`) | Mostly covered by `nav.*` and feature labels | ADAPT only when screens use keys. |
| Prediction copy (`lockIn`, `predict`, stake/potential concepts) | Covered under `predict.*`, but tone differs | Defer to S76 copy upgrade. |
| Tipster follow labels | Covered under `tipsters.*`, with some AR values still English | S73 localization sweep. |
| Games copy (`spin`, `shoot`, `scratch`) | Wheel/shootout covered; scratch missing | SKIP scratch v1. |
| Settings toggles (`reduce motion`, `sound`, language) | Partially covered | S75/S76 settings sweep. |
| Search placeholders | Partially present in prototype only | Defer until global search is real. |

RTL notes:

- v10 sets `document.documentElement.dir` from language (`v10-app.jsx:37`).
- Several arrows use `className="flip-rtl"` (`v10-primitives.jsx:251`,
  `v10-screens-3.jsx:321`), which maps to `Transform.flip` in Flutter.
- Prototype numerics use JS `toLocaleString()` in places (`v10-screens-3.jsx:123`);
  runtime must keep sports/coin numerics as Latin digits.

## Section 6 - Founder-flagged bugs

| Bug | Evidence | Runtime decision |
|---|---:|---|
| Navigation breaks/back-button fragility | `setScreen()` owns routes in `v10-app.jsx:4-91`; no route stack or OS back integration | SKIP prototype routing; Flutter `go_router` remains authoritative. |
| Mixed EN/FR labels | Legacy files hardcode `Voir tout`, `A venir`, `En direct` (`rivala-primitives.jsx:194`, `rivala-match.jsx:457`) | Do not port legacy literals; all runtime copy must use `tr()`. |
| Wheel/shootout placeholder handlers | Wheel uses local `Math.random()` and `setTimeout` (`v10-games.jsx:38-44`); penalty uses local chance (`v10-games.jsx:111-117`) | Visual choreography only; outcomes must call existing Edge Functions. |
| Arabic not fully proven | v10 toggles document dir but uses absolute `left` in toggles and decorative positioning (`v10-screens-3.jsx:290-291`) | Every new Flutter widget uses directional APIs or neutral axes. |
| Prototype data is mock-only | `MATCHES`, `TIPSTERS`, `CHAT_MSGS`, `TX` in `v10-tokens.jsx:165-209` | LAW-26: mock shape cannot override Supabase schema. |

## Section 7 - Dopamine extraction priority list

| Rank | Pattern | Source | Coverage | Sprint | Effort | Pillar | Note |
|---:|---|---:|---|---|---|---|---|
| 1 | Paid pinned message strip/sheet motion | `v10-screens-2.jsx:223` + directive | NONE | S72.1 | XL | P1/P7 | Needs migration/RPC/realtime. |
| 2 | Counter tween for coins | `v10-games.jsx:5-6` | PARTIAL | S72.0 | S | P1 | Shipped as `AnimatedCoinCounter`. |
| 3 | Confetti presets | `v10-primitives.jsx:279` | PARTIAL | S72.0 | S | P1 | Shipped as `ConfettiOverlay`. |
| 4 | Glow/live pulse | `v10-primitives.jsx:161` | PARTIAL | S72.0 | S | P6 | Shipped as `GlowPulse`. |
| 5 | Goal overlay score choreography | `v10-screens-1.jsx:198` | NONE | S72.2 | L | P6 | Add realtime/push template truth. |
| 6 | Reaction boost banner | `v10-games.jsx:4-19` inspiration | NONE | S72.3 | L | P8 | Needs boost ledger and cap. |
| 7 | Streak multiplier badge | `v10-primitives.jsx:145` | PARTIAL | S72.4 | M | P2 | Tie to server-side multiplier log. |
| 8 | Country war hero | `rivala-home.jsx:157` | PARTIAL | S72.5 | L | P4 | Needs 24h materialized view. |
| 9 | Coin-drop announce | `v10-primitives.jsx:304` | NONE | S72.6 | M | P8 | Needs cron/ledger. |
| 10 | Premium tipster card border | `v10-primitives.jsx:114` | PARTIAL | S73 | M | P7 | Use CustomPaint sweep gradient. |
| 11 | Premium follow cards | `v10-screens-2.jsx:139` | NONE | S73 | L | P7 | Requires follow tiers/RPC. |
| 12 | Tipster XP stat glow | `v10-screens-2.jsx:175` | NONE | S73 | M | P7 | Server-generated level. |
| 13 | Live match ticker | `v10-screens-1.jsx:170` | PARTIAL | S74 | L | P6 | Use match_events stream. |
| 14 | Prediction visualization | `v10-screens-1.jsx:219` | NONE | S74 | M | P4 | Needs aggregate query/provider. |
| 15 | In-app banner stack | `v10-primitives.jsx:20` inspiration | NONE | S75 | M | P6 | Keep foreground events non-modal. |
| 16 | Welcome celebration | `v10-screens-1.jsx:32` | NONE | S76 | M | P1 | Must be skippable. |
| 17 | Tutorial first pick | `v10-screens-2.jsx:3` | NONE | S76 | L | P2 | No fake settle, real free reward ledger. |
| 18 | Empty state CTA polish | Current shared widget | PARTIAL | S76 | M | P2 | Sweep key empty states. |
| 19 | List entrance stagger | legacy/v10 `fadeSlideUp` refs | PARTIAL | S77 | S | P2 | Use only above fold; skip during fast scroll. |
| 20 | Reduce motion setting | `v10-app.jsx:42-44` | PARTIAL | S77 | M | P5 | Wire to app-level motion policy. |

## Section 8 - Risks and doctrine flags

- LAW-13 risk: some current/prototype copy uses gambling-adjacent wording such as
  "wagered" in runtime `predict.success.subtitle`; copy audit does not currently
  ban that exact term. Track for S76 tone sweep.
- LAW-26 risk: `PredictionScreen` computes potential wins locally
  (`v10-screens-2.jsx:9-11`) and `onWin` mutates coins client-side
  (`v10-app.jsx:78`). Runtime must never do this.
- LAW-28 risk: prototype tweak panel and demo buttons are intentionally fake.
  Do not port them into runtime.
- LAW-30 risk: prototype uses raw image URLs in mock data (`v10-tokens.jsx:156-165`).
  Runtime must keep cached-network-image fallbacks and API-Football TTLs.
- RTL risk: CSS `left` in toggles (`v10-screens-3.jsx:290-291`) must become
  directional positioning or Material switches.
- A/B candidates: ambient aurora, gold glow intensity, and scratch game are
  visually tempting but should not ship as defaults before retention data.

