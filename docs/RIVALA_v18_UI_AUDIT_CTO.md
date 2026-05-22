# RIVALA v18 — UI Audit CTO Master

Date 22 mai 2026 · Source de vérité design v13 (`rivala_v13_extracted/`) · Cible Flutter app `app/lib/` (57 010 LOC, 49 widgets shared)

## 1. Verdict synthétique

**Tu as raison sur le 2/10 visuel, mais tort sur la cause.** Les tokens design (`app_colors.dart` + `app_theme.dart`) sont fidèles à v13 (les hex match: `#050E12`, `#14E7B8`, `#1FD5FF`, `#F5C518`, divisions, etc.). Seulement 2 fichiers contiennent des couleurs hors-token (`country_flag.dart` ligne 68/72, `battle_pass_screen.dart` lignes 148-149). Donc les **tokens sont OK**.

Le vrai problème est un **gap d'implémentation visuelle**: le shared code applique les bons tokens mais ne reproduit pas la **structure visuelle** des protos v13 (hero glass cards, glassmorphism, dynamic island, FAB GoalPost, primitives spécifiques type `LGTile`, `Specular`, `Crest`, `LiveBadge` à 2 anneaux, `DynamicIsland`, `Confetti`).

Et derrière ce gap visuel, des choix Flutter qui sortent de l'esthétique 2026 premium:

- Pas de glassmorphism iOS-grade (BackdropFilter mal utilisé, les cards sont opaques surface2)
- Pas de FAB GoalPost central avec ripple live
- Pas de Dynamic Island morphing (juste un AppBar plat)
- Hero match en `ArenaCard` simple, pas l'image-blur 340px de hauteur du proto
- Score en `BrandTypography.mono 34px` au lieu de Anton 80px (le wow visuel signature v13)
- Ribbon glass d'AppBar manquant (le proto a 56px top padding + glass conditionnel scrolled)
- Animations: pas de `scoreGlow`, `liveRing`, `flameDance`, `auroraDrift` qui font la signature visuelle

## 2. Diff token v13 → Flutter

| Token               | v13                    | Flutter                | Verdict                                      |
| ------------------- | ---------------------- | ---------------------- | -------------------------------------------- |
| `bg`                | #050E12                | #050E12                | ✅                                           |
| `surface2`          | #071018                | #071018                | ✅                                           |
| `surface3`          | #0D1924                | #0D1924                | ✅                                           |
| `surfaceHover`      | #131F2C                | #15242F                | ⚠️ off by 4 (mineur)                         |
| `border`            | rgba(255,255,255,.08)  | #1A2A37 (opaque)       | ❌ doit être translucide blanc               |
| `borderHi`          | rgba(255,255,255,.14)  | #243A4B (opaque)       | ❌ doit être translucide blanc               |
| `fg`                | #E6EAEE                | #E6EAEE                | ✅                                           |
| `fg2`               | #B8C2CC                | #D4DAE1 (secondaryFg)  | ⚠️ Flutter plus clair                        |
| `fgMute`            | #8B95A1                | #8B95A1                | ✅                                           |
| `fgDim`             | #5A6470                | _absent_               | ❌ manque                                    |
| `primary`           | #14E7B8                | #14E7B8                | ✅                                           |
| `primaryHi`         | #22F5C7 (button hover) | _absent dans theme_    | ❌ aliasé en jerseyTealHi mais pas utilisé   |
| `accent`            | #1FD5FF                | #1FD5FF                | ✅                                           |
| `gold` (brand)      | #D4AF37                | goldElite #D4AF37      | ✅ alias                                     |
| `goldHi`            | #F5C518                | goldBrand #F5C518      | ✅ alias                                     |
| `amber` (sponsored) | #D7972F                | warning #F5A524        | ❌ mauvais ton (Flutter plus orange)         |
| `loss`              | #E0455B                | loss #D93636           | ❌ Flutter trop rouge, pas le rose-rouge v13 |
| `live`              | #FF4757                | _absent, utilise loss_ | ❌ rouge live distinct du loss en v13        |
| `divUltra`          | #7C3AED                | #7C3AED                | ✅                                           |
| `divLegend`         | #BE123C                | #BE123C                | ✅                                           |
| `divIcon`           | #0A0A0A                | #1F1F1F                | ⚠️ Flutter plus clair                        |

**Règles critiques manquantes:**

- Borders v13 = blanc translucide (cohérent en hover/focus, additif sur backdrop-filter)
- `live` ≠ `loss` en v13 (deux rouges sémantiques distincts)
- `amber` (sponsored) ≠ `warning` (jaune)

## 3. Diff typo

| Style v13                          | Flutter              | Verdict                                      |
| ---------------------------------- | -------------------- | -------------------------------------------- |
| `display1` Anton uppercase, lh 0.9 | absent dans theme    | ❌ critique (manque la signature score 80px) |
| `display2` Space Grotesk 700/36    | headlineLarge 32     | ⚠️ pas la même fonte/taille                  |
| `mono` JetBrains Mono tabular      | BrandTypography.mono | ✅ probable mais à vérifier                  |
| `monoXl` 54px Anton                | absent               | ❌                                           |

**Le coup de grâce visuel c'est le score en Anton 80px** (`fontFamily Anton, fontSize 80, lh 0.9, scoreGlow 3s`). En Flutter: `BrandTypography.mono fontSize 34`. C'est 2.4x plus petit, sans glow, sans la fonte Anton. Cause directe du "presque tt buggé".

Note: `Anton` n'est pas dans pubspec.yaml. Le proto utilise Anton pour les scores et hero numbers — c'est un manque structurel.

## 4. Diff primitives

| Primitive v13                             | Flutter equiv                      | Status                          |
| ----------------------------------------- | ---------------------------------- | ------------------------------- |
| `LogoR` SVG R + ball                      | `RivalaLogo` (auth widget)         | ⚠️ check si SVG identique       |
| `Wordmark` Anton italic + glow            | absent                             | ❌                              |
| `CoinIcon` SVG R gold                     | `Icons.bolt_rounded` warning color | ❌ MAJEUR — c'est pas la R-coin |
| `StreakChip` flame + amber                | `StreakMultiplierBadge`            | ⚠️ check                        |
| `LiveBadge` dot+ring+anim+min             | `_LiveBadge` simple dot fade       | ⚠️ pas de ring expansif         |
| `Crest` gradient + inset shadows          | absent                             | ❌ MAJEUR visual                |
| `DivBadge` pill + glow                    | absent                             | ❌                              |
| `Avatar` ring division + check            | `RivalaAvatar`                     | ⚠️ check ring                   |
| `LGTile` glass 4 niveaux                  | `ArenaCard`                        | ⚠️ 1 niveau seulement           |
| `Specular` glass top-light                | absent                             | ❌ signature glass              |
| `StadiumBg` aurora drift                  | absent                             | ❌                              |
| `TabBar` 4 + FAB                          | `_RivalaAppBar` no FAB             | ❌ MAJEUR navigation            |
| `DynamicIsland` morphing                  | static AppBar                      | ❌ MAJEUR signature             |
| `Btn` 7 variants pill                     | `ElevatedButton` Material          | ⚠️ pas pill 46px                |
| `MatchCard` photo bg + glass + dual stats | `MatchCard`                        | ⚠️ check si image hero          |
| `Toast` glass border accent               | snackBar Material                  | ⚠️ pas le glass v13             |
| `Confetti` 24 particles                   | absent                             | ❌                              |

## 5. Top régressions visibles écran-par-écran

### Home (impact max)

- `_HomeHero` n'a pas l'image stade en background (proto utilise `m.img` cover scale 1.06 + blur 2px)
- Pas de glass `BackdropFilter blur(14) saturate(140)` sur le hero
- Score teams `BrandTypography.mono 34px` au lieu de Anton 80px
- Pas de countdown `02:14:54` Anton 50px pour les upcoming
- CTA "Verrouiller" est un ElevatedButton standard, pas le pill teal 52px avec glow `0 8px 24px rgba(20,231,184,.32)`
- AppBar en glass solid 0.85 alpha au lieu du linear-gradient transparent → solid au scroll
- `Specular` glass top-light absent partout

### TabBar (signature manquée)

- Le proto v12/v13 utilise le **TabBarV12** (5 slots avec FAB GoalPost central)
- Flutter n'a pas de FAB central à ce qu'il semble dans home_screen
- Proto: GoalPost SVG `64×64`, ripple red quand live, halo teal quand idle, label "ARENA" sous le FAB

### Cards & Glass

- v13 utilise 4 niveaux de glass (`subtle`, `tile`, `heavy`, `accent`, `gold`) avec `Specular` overlay
- Flutter `ArenaCard` est mono-niveau avec `borderColor` et `glowColor` mais pas le specular highlight 135° en `mix-blend overlay`
- Conséquence: tout paraît plat (le "presque tt bugé")

### Live indicators

- v13: dot pulsant + **ring SVG expansif** `liveRing 2s ease-out infinite` (un cercle qui s'élargit et fade)
- Flutter: dot fade simple `flutter_animate.fade(0.4→1, 900ms)`
- Le ring est la signature live qui donne la sensation "en direct"

### Score animation

- v13: `scoreGlow 3s ease-in-out infinite alternate` (filter drop-shadow pulse)
- Flutter: pas d'animation
- C'est le 2e plus visible des manques

## 6. Plan CTO — App Store-grade en 5 phases

### Phase 1 — Design tokens fix (1 jour)

1. Ajouter `live` (#FF4757) distinct de `loss` (#E0455B)
2. Ajouter `amber` (#D7972F) distinct de `warning`
3. Ajouter `fgDim` (#5A6470)
4. Migrer `border`/`borderHi` en `Colors.white.withValues(alpha: 0.08/0.14)` partout (déjà partiellement fait dans card theme)
5. Ajouter font `Anton` (display + scores) + `Bebas Neue` (caps tags) au pubspec
6. Étendre `BrandTypography` avec `display1` (Anton 0.9 lh) et `monoXl` (Anton 54px tabular)

### Phase 2 — Primitives manquantes (2-3 jours)

Créer dans `app/lib/shared/primitives/`:

1. `glass_tile.dart` (4 levels + Specular overlay) → remplace ArenaCard usage
2. `crest.dart` (SVG gradient + inset shadows pour les codes équipe)
3. `coin_icon.dart` (R-coin SVG gold radial gradient + R glyph)
4. `live_badge.dart` (dot + expanding ring SVG anim + minute)
5. `division_badge.dart` (pill + grad dot + caption)
6. `dynamic_island.dart` (morphing notch state machine: idle/live/streak/coin)
7. `goal_post_fab.dart` (SVG goal post + ripple live)
8. `arena_tab_bar.dart` (5 slots + FAB GoalPost centré, indicator slide-bar)
9. `streak_flame.dart` (emoji + glow + dance anim 1.6s)
10. `stadium_bg.dart` (radial aurora drift 24s)
11. `wordmark.dart` (Anton italic + linear-gradient text + glow)

### Phase 3 — Réécriture home + match (3 jours)

1. `home_screen.dart`: refaire le hero match avec image-stade + glass blur 14 + score Anton 80px + countdown si upcoming
2. AppBar transparent → glass au scroll (avec linear-gradient initial)
3. Active picks rail v13 (cards 240px, snap, accent left-border 3px par status)
4. Country War row v13 (cards 130px snap, ranking, your=primary border)
5. Tipsters row v13 (cards 180px avec division artifact corner)
6. TOTW gold glass banner (déjà fait? à vérifier)
7. Activity feed v13 (avatars + division ring + action verbs)
8. `match_detail_screen.dart`: dynamic island live state + ticker events + crowd split bar + xG visu

### Phase 4 — Animations signature (2 jours)

Patterns Flutter à coder dans `shared/animations/`:

1. `score_glow.dart` (filter drop-shadow pulse 3s alternate via AnimationController)
2. `live_ring.dart` (Container expanding scale 1→2.5 + fade 1→0 sur 2s loop)
3. `flame_dance.dart` (transform skew/rotate 1.6s)
4. `aurora_drift.dart` (RadialGradient transform 24s alternate)
5. `confetti.dart` (24 particles top-down avec random spread + rotation, 1.5s)
6. `pop_in.dart` (scale 0.85→1 + opacity, cubic-bezier(.34,1.56,.64,1))

Toutes en `AnimatedBuilder` + `Curves.easeInOut`/`Curves.elasticOut` pour rester perf 60fps.

### Phase 5 — App Store polish (2 jours)

1. **Haptic feedback** sur chaque tap CTA (`HapticFeedback.lightImpact`)
2. **iOS-style scroll physics** déjà partiellement (`PP-024`) — vérifier global
3. **Safe area** complet sur tabBar + status bar (Dynamic Island compatible iPhone 14+)
4. **Reduced motion** respect: désactiver auroraDrift, scoreGlow, liveRing, confetti si `MediaQuery.disableAnimations`
5. **Dark mode forcé** (déjà): vérifier que le contrast ratio AAA sur fg/bg = 14.7:1
6. **A11y labels** sur Crest/LiveBadge/DynamicIsland/CoinIcon (semantics)
7. **App icon** vérifier qu'on a bien le logo R + ball (proto v13 a un design précis dans `LogoR`)
8. **Splash native** sur iOS (`Runner/Assets.xcassets/LaunchImage`) + Android (`res/drawable/launch_background.xml`)
9. **Dynamic Type** support: `MediaQuery.of(context).textScaleFactor` clamp 0.85-1.15 (déjà fait?)
10. **Icon set**: tous les icons Lucide (Material `Icons.*` est trop chunky pour un design sportif premium)

## 7. Briefing brainstorm CTO — choix structurants

### A. Glassmorphism strategy

**Recommandé**: limit à **4 glass max par écran** (règle v13). Tout le reste = `surface2` flat avec border 1px translucide. Raison: `BackdropFilter` coûte cher (50ms/frame iPhone 12, 80ms Android mid-range). 4 = budget perf safe.

Implémentation:

```dart
class GlassTile extends StatelessWidget {
  final GlassLevel level; // subtle | tile | heavy | accent | gold
  final double radius;
  final EdgeInsets padding;
  final Widget child;
  // ...
  // ClipRRect + BackdropFilter(blur sigma based on level)
  //   + Container with surface tint + border translucide blanc
  //   + Stack: child + Specular overlay (LinearGradient 135° transparent)
}
```

### B. Anton font strategy

2 options:

1. Bundle Anton local (~30KB) dans assets/fonts → ajouter au pubspec
2. Google Fonts package → runtime download

**Recommandation**: option 1 (offline-first, comme déjà fait pour Inter/SpaceGrotesk/JetBrainsMono). LAW-04 strict.

### C. Dynamic Island

La Dynamic Island morphing visible sur iPhone 14 Pro+ uniquement. Sur les autres devices + Android: fallback **floating chip top-center** avec même API.

```dart
class DynamicIslandHost extends StatelessWidget {
  final IslandState state; // idle, live, streak, coin
  // detect MediaQuery.padding.top > 50 (iPhone Pro) → render in safe area
  // else: render as overlay 32px below status bar
}
```

### D. Live ring anim

2 anneaux en cascade décalés de 0.9s pour effet "battement". Implémentation `AnimationController` repeat + 2 layers `Positioned.fill`.

### E. Hero match score

- iPhone 14 Pro: Anton 80px
- iPhone SE: Anton 64px (taille adaptative via `LayoutBuilder`)
- Tablet: Anton 96px

### F. App Store ASO ready

- Screenshots iPhone 6.7" requis: home + match live + arena + tipster profile + leaderboard
- Préparer 5 captures avec Apple Frame en juin
- App Privacy nutrition labels (BH-13 noté)
- TestFlight beta après Phase 3

## 8. Estimation effort

| Phase                  | Effort solo founder | Risque                                              |
| ---------------------- | ------------------- | --------------------------------------------------- |
| 1 — Tokens             | 1 j                 | Faible (additif)                                    |
| 2 — Primitives         | 3 j                 | Moyen (SVG custom + animations)                     |
| 3 — Home/Match rewrite | 3 j                 | Élevé (regression risque, tests E2E indispensables) |
| 4 — Animations         | 2 j                 | Moyen (perf budget à respecter)                     |
| 5 — App Store polish   | 2 j                 | Faible (liste finie)                                |
| **Total**              | **11 j**            | OK avant hard launch 10 juin (D-19)                 |

## 9. Prochaine action concrète recommandée

Phase 1 + Phase 2.1 (glass_tile + crest + coin_icon + live_badge) → permet de refaire **Home Hero** seul en 2 jours et tu vois la transformation visuelle immédiate. C'est le ROI max sur un test perception.

---

Source: comparaison `rivala_v13_extracted/v11-tokens.jsx`, `v12-primitives.jsx`, `v13-home.jsx` ↔ `app/lib/core/theme/app_colors.dart`, `app/lib/core/theme/app_theme.dart`, `app/lib/features/home/presentation/screens/home_screen.dart`. Audit non-exhaustif, focus sur le top 80% des régressions visuelles perceptibles.
