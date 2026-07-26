# Master Prompt — Claude Design Handoff (Rivala v18)

Copier ce document complet dans une nouvelle conversation Claude Design. Date: 22 mai 2026. Hard launch: 10 juin 2026 11h Casablanca (D-19).

---

## 0. Mission en une phrase

Refondre tout l'UI Flutter du projet Rivala (app de pronostics football live, marché Maghreb + diaspora) pour atteindre un grade visuel App Store / Play Store **AAA+** comparable aux références premium de l'industrie (Apple Sports, Sofascore, OneFootball, Forza Football), en s'appuyant sur la dernière source de vérité design (`rivala_v13_extracted/`) et sur des techniques scrapées dans des projets Flutter open source de référence.

L'utilisateur a noté l'UI actuelle **2/10**. Les écrans-clés cités explicitement comme "tellement mal faits": **badges, cards, coins, tir au but (penalty), carte à gratter (scratch), roue (wheel/roulette)**. Aucun ne respecte le thème.

---

## 1. Contexte produit

### 1.1 Pitch

Rivala est une app football social/prédiction multi-locale (FR, EN, AR avec RTL) où les utilisateurs verrouillent des prédictions sur des matchs live, montent dans des divisions (Rookie → Starter → Captain → Ultra → Elite → Legend → Icon), gagnent des R-Coins virtuels (jamais convertibles en cash, conformité Apple 5.3.3 + Google Play), suivent des tipsters vérifiés, chattent dans des salons par pays / ligue / match, et jouent à des mini-jeux quotidiens (penalty, wheel, scratch).

### 1.2 Identité de marque

- **Tagline locked**: `Join the rivalry.` / `Entre dans la rivalité.` / `ادخل المنافسة.`
- **Theme**: dark-first (jamais de mode clair en v1)
- **Mood**: stadium nocturne, néon teal/cyan, gold premium, sport intense
- **Inspiration directe**: dynamic island iOS, glassmorphism iOS 26, Apple Sports app, Sofascore live cards, prono-bet apps premium

### 1.3 Stack technique

- **Mobile**: Flutter 3.27 (Material 3, dark only), Riverpod 2 state, GoRouter, easy_localization, supabase_flutter, sentry, in_app_purchase, google_mobile_ads
- **Backend**: Supabase Postgres + 27 Edge Functions Deno + 113 migrations
- **Cibles**: iOS 17+ (iPhone 14 Pro / 15 / 16 prioritaire), Android 8.0+ (Pixel 6+, Samsung S22+ prioritaire)
- **CI**: GitHub Actions (`flutter-ci.yml`, `nextjs-ci.yml`, `supabase-ci.yml`)

### 1.4 Repo

- **GitHub**: `https://github.com/anouarohs/Rivala`
- **Branche**: `main`
- **HEAD**: `e10d2a8` (synchronisé origin)
- **Path local**: `C:\Users\Anouar Ohsain\Rivala` (workspace), bypass dir junction `C:\RivalaNoSpace` (path sans espaces pour CLI bouchant sur les espaces)
- **Local Supabase**: `http://127.0.0.1:64321` (ports remappés depuis 543xx pour contourner la plage exclue Windows)
- **Flutter web dev**: `http://127.0.0.1:5173`

---

## 2. Source de vérité design v13

Le dossier `rivala_v13_extracted/` contient les prototypes HTML/JSX (React) qui sont la **single source of truth** pour le design. Ne jamais inventer un nouveau token sans le vérifier ici d'abord.

### 2.1 Fichiers à lire impérativement

- `v11-tokens.jsx` — palette, typo, spacing, radius, divisions, i18n strings
- `v11-primitives.jsx` — TabBar, TopBar, MatchCard, LGTile (glass 4 niveaux), Specular, LogoR, Wordmark, CoinIcon, CoinChip, StreakChip, LiveBadge, Crest, DivBadge, Avatar, Chip, SectionHeader, Toast, Confetti
- `v12-primitives.jsx` — GoalPostIcon (FAB), PulseRipple, TabBarV12 (5 slots + FAB centré), DynamicIslandV12 (morphing notch), StatusBarV12, FlatCard
- `v12-tokens-ext.jsx` — strings underdog, stand hero, mini-game, live ticker, picks split data
- `v13-tokens-ext.jsx` — division ribbons (vertical gradients), halo colors, surface2Top/Bot, premium strings, wallet strings, badges
- `v13-home.jsx` — Home complet écran par écran avec hierarchy: AppBar / StreakBanner / HeroMatch / ActivePicksRail / LeaderboardMini / UnderdogRow / CountryWarRow / LiveNowRow / TipstersRow / SponsoredHero / MiniGameRow / TOTWBanner / ActivityFeed
- `v13-glyphs.jsx` — RGlyph, StreakFlame, CoinIconV13, ShieldVerified, TrophySvg, WheelSvg, TargetSvg
- `v13-division-artifacts.jsx` — DivisionArtifact (corner badges sur tipster cards)
- `v13-leaderboard.jsx` — leaderboard layout complet
- `v13-store.jsx` — store + battle pass layout
- `v13-wallet.jsx` — wallet layout

### 2.2 Tokens canoniques v13 (extrait)

**Palette**

```
bg              #050E12   (background absolu)
surface2        #071018   (cards niveau 1)
surface3        #0D1924   (cards niveau 2 / inputs)
surfaceHover    #131F2C
border          rgba(255,255,255,.08)
borderHi        rgba(255,255,255,.14)
fg              #E6EAEE
fg2             #B8C2CC
fgMute          #8B95A1
fgDim           #5A6470
primary         #14E7B8   (teal neon, brand principal)
primaryHi       #22F5C7   (teal hover/glow stop)
accent          #1FD5FF   (cyan)
accentHi        #5BE0FF
gold            #D4AF37   (premium / elite)
goldHi          #F5C518   (highlight gold)
amber           #D7972F   (sponsored label)
profit          #18C866
loss            #E0455B   (rose-red, pick perdu)
live            #FF4757   (rouge LIVE distinct du loss)
```

**Divisions (rank 1→7)**

```
rookie    #78848F   gradient linear-gradient(135deg,#9AA5B0,#4A5460)
starter   #3B82F6   gradient linear-gradient(135deg,#5BA1FF,#2563EB)
captain   #10B981   gradient linear-gradient(135deg,#34D399,#059669)
ultra     #7C3AED   gradient linear-gradient(135deg,#A78BFA,#7C3AED)
elite     #D4AF37   gradient linear-gradient(135deg,#F5C518,#A0801A)
legend    #BE123C   gradient linear-gradient(135deg,#FB7185,#BE123C)
icon      #E5E4E2   gradient linear-gradient(135deg,#1F1F1F,#0A0A0A) avec rim gold
```

**Gradients signatures**

```
GRAD.primary    linear-gradient(135deg, #22F5C7, #1FD5FF)
GRAD.aurora     linear-gradient(135deg, rgba(20,231,184,.10), rgba(31,213,255,.06), rgba(245,197,24,.04))
GRAD.stadium    radial-gradient(ellipse at 50% 30%, rgba(20,231,184,.12), rgba(5,14,18,1) 60%)
GRAD.gold       linear-gradient(135deg, #F5C518, #D4AF37)
GRAD.live       linear-gradient(135deg, #FF4757, #FF1744)
```

**Typographie (déjà bundlée local)**

```
Anton           display1 80px lh 0.9 letter -1.6  (HERO scores, countdowns, wordmark — JAMAIS body)
Space Grotesk   500/700  titles, CTAs
Inter           400/500/600  body, descriptions
JetBrainsMono   500/600/700 tabular  KPIs, scores small, timestamps, badges
```

**Spacing & Radius**

```
SP   1=4 / 2=8 / 3=12 / 4=16 / 5=20 / 6=24 / 8=32 / 10=40 / 12=48 / 16=64
R    xs=6  sm=8  md=12  lg=16  xl=20  xxl=28  pill=999
```

### 2.3 Glass system v13 (LGTile — 5 niveaux)

Ne jamais dépasser **4 glass simultanés** par écran (budget perf 60fps iPhone 12, validé).

```
subtle    blur 0     base surface2 alpha 0.78    border translucent  (chips, inline pills)
tile      blur 14    base surface2 alpha 0.62    border translucent  (cards default)
heavy     blur 28    base surface2 alpha 0.48    border translucent  (hero panels)
accent    blur 20    base teal      alpha 0.10   border teal 0.34    (CTA blocks)
gold      blur 28    base gold      alpha 0.10   border gold 0.34    (premium / TOTW / Elite)
```

Chaque glass a un overlay `Specular` (linear-gradient 135° du blanc 16% transparent → transparent à 32%) et un drop-shadow externe scalé selon le niveau.

### 2.4 Animations signatures

| Anim            | Durée          | Curve                        | Utilité                                            |
| --------------- | -------------- | ---------------------------- | -------------------------------------------------- |
| `scoreGlow`     | 3s alternate   | easeInOut                    | Drop-shadow pulse sur scores live (teal/red)       |
| `liveRing`      | 2s loop        | easeOut                      | Anneau scale 1→2.5 + fade 1→0 derrière le dot LIVE |
| `flameDance`    | 1.6s loop      | easeInOut                    | Skew/rotate subtil de l'emoji flamme streak        |
| `auroraDrift`   | 24s alternate  | easeInOut                    | Background radial qui se déplace lentement         |
| `confettiFall`  | 1.5s once      | cubic                        | 24 particles sur win celebration                   |
| `goalAuraPulse` | 1.2s alternate | easeInOut                    | Halo rouge derrière FAB GoalPost en mode live      |
| `liveRingFAB`   | 1.8s loop      | easeOut                      | 2 anneaux décalés 0.9s sur FAB                     |
| `popIn`         | 0.3s once      | cubic-bezier(.34,1.56,.64,1) | Entrée bouncy toasts/dialogs                       |
| `diMorph`       | 0.42s          | cubic-bezier(.34,1.56,.64,1) | Dynamic Island width morph                         |

---

## 3. État actuel du code Flutter

### 3.1 Structure

```
app/
├── lib/
│   ├── core/
│   │   ├── analytics/                analytics events + service
│   │   ├── models/                   match.dart, chat_room.dart, country_war_entry.dart, tipster_profile.dart, etc.
│   │   ├── providers/                supabase_provider, profile_provider, etc.
│   │   ├── router/                   GoRouter app_router.dart
│   │   ├── services/                 ads_service, etc.
│   │   ├── theme/
│   │   │   ├── app_colors.dart       ← AppColors (V18 aligné v13)
│   │   │   └── app_theme.dart        ← AppTheme.darkTheme
│   │   └── utils/                    number_format, etc.
│   ├── features/                     19 feature folders
│   │   ├── admin/ ads/ auth/ chat/ home/ inventory/ leaderboard/
│   │   ├── live/ marketplace/ missions/ notifications/ onboarding/
│   │   ├── predict/ profile/ search/ stands/ store/ tipsters/ wallet/
│   │   └── (chaque feature: data/ + presentation/{screens,widgets})
│   ├── shared/
│   │   ├── brand/
│   │   │   ├── brand_typography.dart ← BrandTypography (V18 ajout Anton display1, displayCountdown)
│   │   │   └── README.md
│   │   ├── dopamine/                 streak_multiplier_badge, home_farm_chip, daily_tasks_ring
│   │   ├── identity/
│   │   ├── primitives/               ← V18 NEW (6 fichiers, voir §3.3)
│   │   └── widgets/                  ← 39 widgets existants (voir §3.2)
│   └── main.dart                     Riverpod ProviderScope, EasyLocalization, Supabase init, Sentry, ATT
├── assets/
│   ├── fonts/                        Anton-Regular, Inter, JetBrainsMono, SpaceGrotesk
│   ├── translations/                 fr.json, en.json, ar.json
│   ├── flags/svg/                    8 country flags
│   ├── images/, icons/, lottie/, sounds/
│   └── icon/                         app icon 1024
├── pubspec.yaml                      Flutter 3.27, dependencies pinned
└── test/                             40+ unit tests
```

### 3.2 Widgets shared existants (à réutiliser, pas réinventer)

```
animated_check.dart          arena_badge_card.dart      arena_bottom_nav.dart
arena_card.dart              arena_map_widget.dart       arena_scaffold.dart
arena_share_sheet.dart       arena_streak_banner.dart    arena_ticker.dart
badge_rail.dart              coin_balance_chip.dart      country_flag.dart
division_badge_widget.dart   dynamic_island.dart         empty_state_widget.dart
error_shake.dart             error_state_widget.dart     eula_reacceptance_listener.dart
floating_reward_overlay.dart football_field_pattern.dart global_arena_hud.dart
goal_post_icon.dart          in_app_banner.dart          min_touch_target.dart
native_ad_card.dart          notification_permission_banner.dart  offline_banner.dart
pulse_ripple.dart            report_sheet.dart            rivala_avatar.dart
rivala_dialog.dart           rivala_glass.dart            rivala_share_action.dart
rivala_sheet.dart            rivala_snackbar.dart         session_cap_listener.dart
shimmer_card.dart            stat_card.dart               verification_badge.dart
```

### 3.3 Primitives V18 fraîchement créées (à étendre, pas refaire)

```
shared/primitives/
├── glass_tile.dart           GlassTile {subtle, tile, heavy, accent, gold} + Specular overlay
├── specular.dart             linear-gradient 135deg highlight, RepaintBoundary safe
├── team_crest.dart           CustomPainter cercle gradient + rim + spec + inset shadow
├── rivala_coin_icon.dart     R-coin gold radial + Anton R debossed deep gold
├── live_badge.dart           dot + expanding ring 2s loop + minute, reduce-motion aware
└── score_glow.dart           wrapper drop-shadow pulse 3s alternate, reduce-motion aware
```

Le HeroMatchCardV18 (`features/home/presentation/widgets/hero_match_card_v18.dart`) consomme déjà les 6 primitives + Anton 80px + ScoreGlow + LiveBadge. Il est wired dans `features/home/presentation/screens/home_screen.dart` via `_HomeHero`.

### 3.4 Écrans principaux à refondre (par ordre d'impact visuel)

| Écran                 | Path                                                                                    | État                                    | Priorité                                   |
| --------------------- | --------------------------------------------------------------------------------------- | --------------------------------------- | ------------------------------------------ |
| Home                  | `features/home/presentation/screens/home_screen.dart`                                   | Hero V18 wired, reste de l'écran legacy | P0 — finir avec rails v13                  |
| Match detail          | `features/predict/presentation/screens/match_detail_screen.dart`                        | Legacy                                  | P0 — Dynamic Island + ticker + crowd split |
| Predict (lock pick)   | `features/predict/presentation/screens/predict_screen.dart`                             | Legacy                                  | P0 — wheel d'odds + booster + confetti     |
| Tipsters list/profile | `features/tipsters/presentation/screens/*.dart`                                         | Legacy                                  | P1                                         |
| Store + Battle Pass   | `features/store/presentation/screens/*.dart`                                            | Legacy                                  | P1 — packs cards 3D effect                 |
| Wallet                | `features/wallet/presentation/screens/wallet_screen.dart`                               | Legacy                                  | P1 — TX list groupée today/yest/earlier    |
| Leaderboard           | `features/leaderboard/presentation/screens/leaderboard_screen.dart`                     | Legacy                                  | P1 — podium 3D + division ribbons          |
| Profile (own)         | `features/profile/presentation/screens/profile_screen.dart`                             | Legacy                                  | P1 — UHD header avec Crest div             |
| Chat rooms            | `features/chat/presentation/screens/rooms_screen.dart`                                  | Legacy                                  | P2                                         |
| Chat room             | `features/chat/presentation/screens/chat_room_screen.dart`                              | Legacy                                  | P2                                         |
| Mini-games            | `features/missions/.../wheel_screen.dart`, `penalty_screen.dart`, `scratch_screen.dart` | **Très mauvais** (cité par user)        | P0 — refonte totale                        |
| Onboarding            | `features/onboarding/...`                                                               | Legacy                                  | P2                                         |
| Notifications         | `features/notifications/...`                                                            | Legacy                                  | P2                                         |

### 3.5 Mini-jeux (cité prioritaire par user)

**Chemins exacts**:

- Wheel: `app/lib/features/missions/presentation/screens/wheel_screen.dart` (et widgets liés)
- Penalty: `app/lib/features/missions/presentation/screens/penalty_screen.dart`
- Scratch: `app/lib/features/missions/presentation/screens/scratch_screen.dart`

**Cause root du "rien à voir avec notre theme"**: ces écrans ont été codés en Material 3 plat avec couleurs hardcodées et icons Material standard. Aucun glass, pas de Anton, pas d'animations signature. Il faut **réécrire from scratch** en réutilisant les nouvelles primitives.

Source de vérité visuelle:

- Wheel → `v13-glyphs.jsx :: WheelSvg` + cycle 8 segments + glow ring + needle
- Penalty → `v12-primitives.jsx :: GoalPostIcon` + animation tir SVG path + GOAL/MISS/SAVED labels Anton 60px
- Scratch → `v13-store.jsx` patterns + holographic foil shimmer (lib `flutter_animate` + custom shader)

---

## 4. Lois projet (LAWs immuables)

| Loi    | Description                                                                                                    |
| ------ | -------------------------------------------------------------------------------------------------------------- |
| LAW-01 | 1 logical change = 1 commit, conventional commits avec audit ID (ex: `feat(v18.glass): GlassTile heavy level`) |
| LAW-04 | 0 errors / 0 warnings sur `flutter analyze app/lib --no-pub` (840 info legacy acceptables)                     |
| LAW-05 | i18n parity strict fr=en=ar pour chaque clé ajoutée                                                            |
| LAW-06 | Migrations append-only, jamais éditer une migration committée et déployée                                      |
| LAW-22 | Idempotency keys sur coin_transactions, ON CONFLICT sur grant_badge, notifications.type pour cron              |
| LAW-23 | Append-only ledger sur `coin_transactions`                                                                     |
| LAW-26 | Server is truth (RPCs Postgres détiennent les valeurs canoniques, jamais le client)                            |
| LAW-27 | Push copy parité fr/en/ar sur chaque template                                                                  |
| LAW-28 | Streak banner s'affiche uniquement quand streak > 0                                                            |

---

## 5. Patterns Flutter de référence à scraper / s'inspirer

Pour chaque pattern, scraper les **best practices** sur ces repos open source (Apache/MIT/BSD licences):

### 5.1 Glassmorphism iOS-grade Flutter

- `https://github.com/material-foundation/flutter-packages` — Material 3 Frosted glass
- `https://github.com/flutter/samples` — animations folder, especially `physics_simulations`
- `https://github.com/zhouzaihang/flutter_glass_morphism` — référence visuelle (mais leur impl est lourde, prendre les ratios pas le code)
- Pattern: ClipRRect + BackdropFilter + Container alpha + Specular overlay (déjà implémenté dans GlassTile)

### 5.2 Custom painters (crests, coins, wheels, scratch foil)

- `https://github.com/2d-inc/Flare-Flutter` — exemples de painters perf
- `https://github.com/Solido/awesome-flutter#painters` — galerie curated
- `https://github.com/google/flutter.widgets` — widgets Google internal exposé
- Pattern: `CustomPainter` avec `shouldRepaint` strict, `RepaintBoundary` autour, jamais de setState dans paint()

### 5.3 Animations signatures

- `https://github.com/wasabeef/flutter-animate` — déjà installé en dep, étendre vers custom
- `https://github.com/aagarwal1012/Animated-Text-Kit` — ATK pour score reveal
- `https://github.com/letsar/flutter_staggered_animations` — list entries cascade
- Pattern: AnimationController avec `vsync: SingleTickerProviderStateMixin`, dispose impératif, respect `MediaQuery.disableAnimations`

### 5.4 Wheel of fortune

- `https://github.com/kawasin73/flutter_fortune_wheel` — base, fork et restyle
- Étendre avec: SVG segments customs + glow ring + needle ombre + haptic en synchro

### 5.5 Scratch card holographic

- `https://github.com/iampopovich/flutter_scratcher` — base mécanique scratch
- Étendre avec: SkSL shader pour foil holographic (flutter_shaders package) ou ImpellerShader iOS

### 5.6 Penalty kick anim

- Custom: trajectoire balle = `BezierPath` animée + GoalPost SVG (déjà existe `goal_post_icon.dart`)
- Référence visuelle: `Apple Sports app` + `Pesso` (App Store top sport game)

### 5.7 Live ticker / Dynamic Island

- `https://github.com/sahandevs/dynamic_island_flutter` — fork puis adapter API
- iOS 17+ uniquement détecté via `MediaQuery.padding.top > 50` + `Platform.isIOS`
- Fallback Android: floating chip top-center même API

### 5.8 Premium shaders pour packs / battle pass

- `https://github.com/CodelyTheme/flutter_shaders_pack` — shader pack ready
- Pattern: `flutter_shaders` package + `.frag` SkSL files dans `assets/shaders/`

### 5.9 Confetti + celebrations

- `https://github.com/funwithflutter/flutter_confetti` — confetti widget
- Étendre: 24 particules custom, palette teal/cyan/gold, gravity + spread random

### 5.10 Skia + Impeller best practices

- `https://docs.flutter.dev/perf/impeller` — guide officiel
- Activer Impeller iOS (`ios/Runner/Info.plist` `FLTEnableImpeller=true` déjà fait)
- Activer Impeller Android (Flutter 3.27 default sur Android 10+)
- Profiler avec `flutter run --profile --trace-skia`

---

## 6. Guidelines App Store / Play Store

### 6.1 Apple HIG sportif

- iOS 17 Dynamic Island obligatoire pour live match → `LiveActivity` via Flutter plugin `live_activities`
- Haptic feedback sur tap CTA primaire (`HapticFeedback.lightImpact` léger, `mediumImpact` lock pick, `heavyImpact` win)
- Reduced Motion: désactiver auroraDrift / scoreGlow / liveRing / confetti
- Increase Contrast: bump border alpha 0.08 → 0.20
- Dynamic Type: clamp text scale 0.85 → 1.15 (déjà fait dans `MaterialApp builder`)
- VoiceOver: Semantics labels sur Crest, LiveBadge, CoinIcon, DivisionBadge, FAB
- ATT prompt: après onboarding, pas avant (déjà géré v15)

### 6.2 Google Material 3 Expressive

- Material 3 dynamic color **désactivé** (on garde notre palette Rivala dark-only)
- Predictive back gestures Android 14+ supportés via `PopScope`
- Edge-to-edge layout via `SystemUiMode.edgeToEdge` + `SystemUiOverlayStyle.dark`
- Haptic feedback Android: `HapticFeedback.selectionClick` sur navigation, `mediumImpact` sur lock

### 6.3 ASO ready

- Screenshots 6.7" iPhone (1290×2796): home, match live, tipster profile, leaderboard, store
- Screenshots 6.5" Android (1284×2778): mêmes 5 captures
- App Preview video 30s (TBD)
- Privacy nutrition: bloqueur humain BH-13 (à compléter par utilisateur)

---

## 7. Brief design phase par phase

Tu dois livrer en 5 phases consécutives, chacune commit séparée. Après chaque phase j'audite et je donne feu vert pour la suivante.

### Phase A (1 jour) — Tokens audit + alignment

**Lire**: `app/lib/core/theme/app_colors.dart`, `app_theme.dart`, `shared/brand/brand_typography.dart`, `rivala_v13_extracted/v11-tokens.jsx`
**Livrables**:

1. Audit table tokens v13 ↔ Flutter (déjà partiellement dans `docs/RIVALA_v18_UI_AUDIT_CTO.md`, étendre)
2. Si écart trouvé: PR avec fix tokens. Le V18 commit `0282869` a déjà aligné la majorité, vérifier qu'il manque rien.
3. Vérifier que les 3 fonts (Anton, SpaceGrotesk, Inter, JetBrainsMono) sont bien wired dans pubspec et utilisées

### Phase B (2-3 jours) — Primitives manquantes

**Lire les 6 primitives v18 existantes** (`app/lib/shared/primitives/`) **avant de coder pour ne pas redoubler**.
**À créer en plus** (priorité décroissante):

1. `arena_tab_bar.dart` — 5 slots + FAB GoalPost centré + indicator slide-bar (refer `v12-primitives.jsx :: TabBarV12`). Réutiliser `goal_post_icon.dart` + `pulse_ripple.dart` existants.
2. `dynamic_island_v18.dart` — morphing notch state machine: idle / live / streak / coin (refer `v12-primitives.jsx :: DynamicIslandV12`). Existe déjà `shared/widgets/dynamic_island.dart` à étendre.
3. `division_badge_v18.dart` — pill + grad dot + caption (refer `v11-primitives.jsx :: DivBadge`). Existe déjà `division_badge_widget.dart` à étendre/remplacer.
4. `streak_flame.dart` — emoji + glow + dance anim (refer `v13-glyphs.jsx :: StreakFlame`)
5. `wordmark.dart` — Anton italic + linear-gradient text + glow (refer `v11-primitives.jsx :: Wordmark`)
6. `r_logo.dart` — SVG R + ball geometric (refer `v11-primitives.jsx :: LogoR`)
7. `target_icon.dart`, `trophy_svg.dart`, `wheel_svg.dart`, `shield_verified.dart` (refer `v13-glyphs.jsx`)
8. `division_artifact.dart` — corner badges sur tipster cards (refer `v13-division-artifacts.jsx`)
9. `confetti.dart` — 24 particles, palette teal/cyan/gold
10. `aurora_bg.dart` — radial drift 24s
11. `crowd_split_bar.dart` — barres 3 segments (home/draw/away) + my-pick highlight

**Pattern impératif**: chaque primitive est un `StatelessWidget` ou `StatefulWidget` (animations seulement) avec `RepaintBoundary` wrap, doc inline, semanticsLabel, et doit respecter `MediaQuery.disableAnimations`.

### Phase C (3 jours) — Réécriture écrans P0

1. **Home complet** — finir le scroll: rails Active Picks, Country War, Live Now, Tipsters, Mini-Games, Activity Feed, TOTW gold glass. Refer `v13-home.jsx` 1:1.
2. **Match detail** — Dynamic Island actif + LiveTicker + crowd split bar + xG visu + lineups grass background. Refer `v12-primitives.jsx` + `v13-home.jsx`.
3. **Predict screen** — wheel d'odds 1·X·2 + stake slider Anton + booster pickers + lock-in CTA + confetti reveal. Refer `v13-home.jsx :: HeroMatchV13` + invent.
4. **Mini-games trio** (cité prioritaire user):
   - Wheel: 8 segments custom paint + needle ombre + glow ring + vitesse cubic-out + haptic + reveal Anton 60px
   - Penalty: GoalPost SVG plein écran + ball trajectoire bezier + 5 zones cibles + GOAL/MISS/SAVED Anton 60px + ScoreGlow vert/rouge
   - Scratch: holographic foil shader + thumb scratch path + reveal Anton 60px + confetti

### Phase D (2 jours) — Animations signature en lib

Créer `shared/animations/`:

- `aurora_drift.dart` (24s radial transform)
- `flame_dance.dart` (1.6s skew/rotate)
- `pop_in.dart` (cubic-bezier(.34,1.56,.64,1))
- `ring_burst.dart` (utilisable hors LiveBadge)
- `goal_aura_pulse.dart`
- `confetti_field.dart` (24 particles)

### Phase E (2 jours) — Polish App Store

1. Haptic systématique sur CTA + nav
2. Reduce-motion full audit (chaque animation contrôlée par MediaQuery)
3. Increase-contrast audit (border alpha bump)
4. VoiceOver sweep: chaque widget custom expose `Semantics`
5. Live Activity iOS via `live_activities` Flutter plugin (match live + score)
6. App icon final review (existe `assets/icon/icon_1024.png`)
7. 5 screenshots iPhone 6.7" + 5 Android 6.5" via `flutter screenshot` + Apple Frame + Pixel Frame

---

## 8. Régressions visuelles déjà identifiées (à fixer en priorité)

Tirées de `docs/RIVALA_v18_UI_AUDIT_CTO.md`:

1. **Hero match card** sans image stade en background — Phase C
2. **Score JetBrainsMono 34px au lieu d'Anton 80px** — partiellement fixé V18 commit `5a82031`
3. **Pas de FAB GoalPost central** dans tab bar — Phase B/C
4. **Pas de Dynamic Island morphing** — Phase B
5. **Glass système absent** (1 niveau au lieu de 5) — fixé V18 commit `5a82031` (GlassTile), reste à propager
6. **Animations signature manquantes** (scoreGlow, liveRing fixés V18, reste auroraDrift, flameDance, confetti, goalAuraPulse) — Phase D
7. **CoinIcon = Icons.bolt_rounded** thématiquement faux — fixé V18 commit `5a82031` (RivalaCoinIcon), reste à propager partout
8. **Mini-games (wheel, penalty, scratch) hors thème** — Phase C
9. **Country flags rendering incohérent** entre écrans — utiliser `country_flag.dart` partout
10. **TabBar bottom nav mal designée** — Phase B/C avec ArenaTabBarV18

---

## 9. Tooling et workflow

### 9.1 Lancer Flutter web local

```cmd
cd C:\RivalaNoSpace\app
C:\RivalaNoSpace\flutter\bin\flutter.bat run -d chrome --web-port 5173 --web-hostname 127.0.0.1 --dart-define=SUPABASE_URL=http://127.0.0.1:64321 --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0
```

Ou simplement `scripts\run_web.cmd` (déjà créé).

**Important Windows**: lancer toujours depuis `C:\RivalaNoSpace\app` (junction sans espaces). Le path workspace `C:\Users\Anouar Ohsain\Rivala` casse `objective_c` hooks_runner. Hot restart (R) requis si ajout de font.

### 9.2 Lancer Supabase local

```
supabase start --workdir C:\RivalaNoSpace
```

URLs: API 64321, DB 64322, Studio 64323, Mailpit 64324. Migrations 0001-0114 + seed.sql appliquent clean (verifié V18).

### 9.3 Lint impératif avant chaque commit

```
flutter analyze app/lib --no-pub
```

Doit retourner 0 errors / 0 warnings (LAW-04). 840 info legacy sont tolérées.

### 9.4 Conventions commit

```
feat(v18.<scope>): <imperative summary <70 chars>

<paragraph 1: what + why>

<paragraph 2: how + tradeoffs>
```

Scopes valides: `tokens`, `primitives`, `home`, `match`, `predict`, `tipsters`, `chat`, `wallet`, `store`, `leaderboard`, `profile`, `wheel`, `penalty`, `scratch`, `onboarding`, `notifications`, `settings`, `a11y`, `perf`.

### 9.5 Git push

```
git push origin main
```

Toujours commit séparé par changement logique (LAW-01). Toujours pull avant push.

---

## 10. Bloqueurs humains connus (BH-XX)

Ne jamais essayer de résoudre ces blockers — ils sont à charge du fondateur:

```
BH-01  ad reward final amount
BH-03  stand pricing tier
BH-04  Rive animation budget
BH-05  AdMob unit IDs
BH-06  14 IAP SKUs ASC + Play
BH-07  Apple Developer $99/yr
BH-08  DNS + Vercel deploy
BH-09  Impeller QA
BH-10  AR review
BH-11  Firebase + Sentry secrets
BH-12  Supabase DPA signature
BH-13  Privacy nutrition labels
BH-14  YOUR_PROJECT_REF replace dans 0105+0113
BH-15  Marquee curation manuelle
BH-16  Partner contract template
```

---

## 11. Premier livrable attendu

Après lecture complète de ce prompt + des fichiers v13, ton premier message doit être:

1. **Confirmation** que tu as lu et compris (1 ligne)
2. **Tableau récap** des écarts résiduels Phase A (tokens) que tu vois
3. **Plan détaillé Phase B** avec liste des 11 primitives + qui réutilise quoi des 39 widgets existants
4. **Estimation effort** en heures pour chaque phase (réaliste, pas optimiste)
5. **Question(s) bloquantes** s'il y en a (max 3)

Puis attendre feu vert utilisateur avant de coder.

---

## 12. Références bibliothèques Flutter à connaître

Déjà installées (`pubspec.yaml` à lire):

- `flutter_riverpod` 2.x state
- `go_router` 14.x routing
- `easy_localization` 3.x i18n
- `flutter_animate` 4.x animations chainable
- `flutter_svg` 2.x SVG render (à utiliser pour LogoR, GoalPost custom paths complexes)
- `shimmer` 3.x loading states
- `cached_network_image` 3.x avatars/stadium imagery
- `confetti` celebrations
- `lottie` 3.x complex anims (économiser, lourd)
- `supabase_flutter` 2.x DB + auth + realtime
- `sentry_flutter` crash reporting
- `firebase_core` + `firebase_messaging` push
- `in_app_purchase` 3.x IAP
- `google_mobile_ads` 5.x AdMob

À ajouter potentiellement (vérifier compat 3.27):

- `live_activities` ^2.0 — Dynamic Island iOS
- `flutter_shaders` ^0.1 — SkSL shaders pour holographic foil
- `flutter_fortune_wheel` ^1.3 — base wheel à styliser
- `flutter_scratcher` — base scratch à styliser

---

## 13. Pièces jointes recommandées (à coller en plus du prompt)

À copier-coller dans la nouvelle conversation Claude Design en plus de ce master prompt:

1. Contenu intégral de `app/lib/core/theme/app_colors.dart`
2. Contenu intégral de `app/lib/shared/brand/brand_typography.dart`
3. Contenu intégral de `app/lib/shared/primitives/glass_tile.dart`
4. Contenu intégral de `rivala_v13_extracted/v11-tokens.jsx`
5. Contenu intégral de `rivala_v13_extracted/v13-home.jsx`
6. Contenu intégral de `docs/RIVALA_v18_UI_AUDIT_CTO.md`

---

## 14. Engagement qualité

Tu travailles pour une app qui veut un **2026 App Store Editor's Choice**. Chaque widget doit:

- Render à 60fps minimum (90fps cible iPhone 14 Pro / iPad Pro M4)
- Respecter reduce-motion + increase-contrast
- Avoir un Semantics label
- Coûter moins de 1ms par frame en `paint()` (mesurer avec Flutter DevTools timeline)
- Être documenté inline (pourquoi, pas quoi)
- Compose avec les primitives existantes, jamais en redoubler une
- Suivre la palette v13 strict, jamais inventer une couleur sans la documenter dans `app_colors.dart` d'abord
- Compiler avec 0 warnings sur `flutter analyze`

Tu es CTO design + tech lead Flutter. Ton travail est jugé sur la **qualité perçue par un utilisateur lambda en 2026**, pas sur la complétude technique. Si un truc est complet mais paraît "moyen", il échoue.

Bonne refonte.

---

**Date prompt**: 22 mai 2026
**Auteur**: Anouar (founder) via Kiro CTO mode
**Source repo HEAD**: `e10d2a8` sur `main` à `https://github.com/anouarohs/Rivala`
**Hard launch deadline**: 10 juin 2026 11h Casablanca · D-19
**Marketing trigger**: Maroc–Brésil WC2026 14 juin · D-23
