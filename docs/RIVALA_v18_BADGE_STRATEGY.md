# RIVALA v18 — Badge System Strategy AAA+

Date 23 mai 2026 · Stratégie post-QA finale pour clore le chapitre badges/logos avant launch.

---

## 1. Verdict CTO

Après scrap des AI designer skills (Atomic Design Figma, SF Symbols Apple, Material Symbols Google, Discord/X verification rails, Stripe brand consistency, Linear iconography, Lucide Icons OSS) et analyse de l'inventaire actuel, **2 patterns sont retenus et intégrés**:

1. **Atomic component system** (Figma): 1 master `BadgeFrame` × 5 `BadgeRarity` × 8 `BadgeCategory` = 40 combinaisons déterministes. Chaque badge DB code mappe exactement à `(glyph, rarity, category)`.
2. **SF Symbols stroke library** (Apple HIG): glyphes mono-stroke 1.5px en `currentColor`, tinted runtime via `BlendMode.srcIn`. Pas de raster, vectoriel pur, crispé à toute densité.

**Rejeté**:

- Le mix 14 PNG hero hétérogènes Claude Design (chacun avec son style 3D, ses ombres, son éclairage, ses ratios) — incohérent visuellement et impossible à maintenir
- La proposition mascots (panther/falcon/lion) qui n'existe pas en DB et complique le mapping

---

## 2. Architecture finale

### 2.1 Fichiers clés

```
app/lib/shared/primitives/
├── badge_frame.dart          # Master component (hex frame + halo + tint)
├── rivala_badge.dart         # Registry: 38 DB codes → (glyph, rarity, category)
└── badge_storybook.dart      # Dev preview de tous les 38 badges

app/assets/badges/
├── glyphs/                   # 23 SVG mono-stroke 24×24
│   ├── bolt.svg              # streak boost, hot_streak
│   ├── brain.svg             # quiz_*
│   ├── calendar-check.svg    # quiz_regular
│   ├── check.svg             # first_win, tipster_verified
│   ├── crown.svg             # founder, top_country_month/season, div_elite
│   ├── diamond.svg           # founding_supporter, icon_reached
│   ├── flag.svg              # nation_*, wc2026_morocco_win
│   ├── flame.svg             # streak_7/30/100/365 (4 same SVG, rarity tiering)
│   ├── globe.svg             # wc2026_pioneer/participant
│   ├── handshake.svg         # partner_badge
│   ├── link.svg              # referrer_century
│   ├── medal.svg             # top_country_week, top_league_week
│   ├── rocket.svg            # div_ultra
│   ├── share.svg             # viral_share_10
│   ├── shield.svg            # div_captain, adfree_holder
│   ├── sparkle.svg           # marquee_winner, premium_holder, signup_og, season_zero
│   ├── store.svg             # stand_owner, stand_legend
│   ├── swords.svg            # derby_night
│   ├── target.svg            # first_prediction, exact_score_master
│   ├── trending-up.svg       # roi_75
│   ├── trophy.svg            # div_legend, battle_pass_holder, wc2026_finalist
│   ├── users.svg             # recruiter_5, recruiter_25
│   └── zap.svg               # div_starter
└── *.png (14 hero)           # Claude Design ultra-premium, used ONLY for unlock celebration
                              # full-screen overlay + Lottie burst. Path:
                              # app/assets/badges/badge_<code>_hero.png
```

### 2.2 Cohérence visuelle imposée

Toutes les instances `RivalaBadge` partagent:

- **Même forme**: hexagone (flat-top), w/h ratio 1:1, radius 12% du frame
- **Même border**: 1.5px gradient hi → primary selon rarity
- **Même halo**: alpha selon rarity (10% common → 45% legendary)
- **Même fill**: surface3 → surface1 gradient + radial category tint
- **Même specular**: 135° linear from top-left, blend overlay
- **Même glyph treatment**: SVG 52% size, color via `BlendMode.srcIn` selon rarity
- **Locked state**: tout monochrome dim + cadenas overlay bottom-right

→ **Visual coherence: 100%**. Aucune surprise inter-badge.

### 2.3 Reuse de glyphs (intentionnel)

```
flame.svg     × 4 (streak_7/30/100/365) — rarity tiering visualise progression
target.svg    × 2 (first_prediction common, exact_score_master rare)
crown.svg     × 5 (founder common, founder_plus legend, div_elite epic, top_country_month/season legend)
trophy.svg    × 3 (div_legend, battle_pass_holder, wc2026_finalist)
sparkle.svg   × 4 (marquee_winner, premium_holder, signup_og, season_zero)
shield.svg    × 2 (div_captain, adfree_holder)
medal.svg     × 2 (top_country_week, top_league_week)
brain.svg     × 2 (first_quiz, quiz_brain)
flag.svg      × 5 (4 nation_* + wc2026_morocco_win)
globe.svg     × 2 (wc2026_pioneer, wc2026_participant)
users.svg     × 2 (recruiter_5, recruiter_25)
store.svg     × 2 (stand_owner, stand_legend)
```

C'est volontaire: chaque famille DB partage sa metaphor. La rarity du frame différencie tier (couleur + halo + glow). **Feature pas un bug**.

---

## 3. Stratégie PNG hero Claude Design

Les 14 PNG hero 3D ultra-premium livrés sont **garde-fou** mais **ne sont pas l'UI principale**.

### 3.1 Usage exclusif PNG hero

**Uniquement** pour l'écran "badge unlock celebration" full-screen:

- User vient d'unlock un badge → push `/badges/unlock/<code>` modal
- Affiche le PNG hero (512×512) animé scale 0 → 1 + halo expand + confetti
- Lottie file optionnel pour anim plus riche
- Disparaît après 2s ou tap

Path utilisé: `app/assets/badges/badge_<code>_hero.png`. Liste des 14 disponibles aujourd'hui (chacun mappable à 1 ou plusieurs DB codes via le registry).

### 3.2 Migration plan

| Surface                     | Asset utilisé                             | Statut                                              |
| --------------------------- | ----------------------------------------- | --------------------------------------------------- |
| Profile UHD header          | `RivalaBadge.fromCode()` SVG              | ✅ après Phase B                                    |
| Chat bubble pin             | `RivalaBadge.fromCode(size:24)`           | ✅ après Phase B                                    |
| Tipster card corner         | `RivalaBadge.fromCode(size:32)`           | ✅ après Phase B                                    |
| Leaderboard rail            | `RivalaBadge.fromCode(size:48)`           | ✅ après Phase B                                    |
| Showcase rail (max 6)       | `RivalaBadge.fromCode(size:64)`           | ✅ après Phase B                                    |
| Unlock modal full-screen    | `app/assets/badges/badge_<code>_hero.png` | ✅ when available, fallback to RivalaBadge size:128 |
| Push notification thumbnail | `RivalaBadge.fromCode(size:48)`           | ✅ après Phase B                                    |

### 3.3 Demande à Claude Design round 2

**Si on veut compléter la couverture hero PNG** pour les 24 badges manquants, demander à Claude Design **uniquement** la generation de 24 PNG selon ce template strict:

```
Format       : PNG 512×512 transparent background
Lighting     : 3D ray-traced, top-left light source 45°
Frame        : flat-top hexagon (NOT circle, NOT square — atomic system imposed)
Frame color  : <rarity gradient>
Glyph color  : white (common/rare/epic) or background obsidian (legendary/seasonal)
Halo         : <rarity halo color> 24px outer glow
Background   : transparent — Flutter applies Specular + glass overlay at runtime
File name    : badge_<DB_code>_hero.png  (snake_case, exactly DB code)
NO mascots, NO photo-realistic objects, NO scene composition.
ONLY the hexagonal badge shape with the prescribed glyph centered.
```

Sinon **on n'a pas besoin** des hero PNG du tout — le `RivalaBadge.fromCode()` SVG suffit pour 100% des surfaces UI en runtime, App Store grade.

---

## 4. Logo & Branding (décision finale)

### 4.1 Inventaire logos disponibles

```
design/logo_v1.png                      907KB  — old concept   ❌ archive
design/logo_v2.png                      878KB  — old           ❌ archive
design/logo_v3.png                     1.4MB   — old           ❌ archive
app/assets/icon/icon_1024.png           117KB  — basic raster  ⚠️ legacy
app/assets/icon/icon_1024_v18.png       1MB    — Claude Design ✅ APP ICON
app/assets/icon/icon_512.png             53KB  — small variant ✅ keep
app/assets/icon/icon_foreground.png     117KB  — Android adaptive ✅ keep
app/assets/branding/wordmark_v18.png   1.3MB   — Claude Design ✅ SPLASH
RivalaLogo (CustomPainter Dart)           ~10KB code           ✅ RUNTIME UI
```

### 4.2 Décision

| Surface                                   | Asset                               | Justification                                                                     |
| ----------------------------------------- | ----------------------------------- | --------------------------------------------------------------------------------- |
| **App icon iOS/Android**                  | `icon_1024_v18.png` (Claude Design) | Le plus premium, ray-traced 3D, lit corner top-left, parfait pour iOS Springboard |
| **Splash screen**                         | `branding/wordmark_v18.png`         | Wordmark Anton italic gold + glow, idéal pour LaunchImage natif                   |
| **Runtime UI** (AppBar, watermark, login) | `RivalaLogo` Dart CustomPainter     | Vectoriel, 0 asset overhead, animations possibles, crisp à toute densité          |
| **Marketing / Web companion**             | `wordmark_v18.png`                  | Réutiliser pour social cards Twitter/IG                                           |
| **Notification icon Android**             | À régénérer mono 96×96              | Pas encore livré, simple silhouette R                                             |

### 4.3 Légacy à retirer

- `design/logo_v1.png/v2/v3` → déplacer dans `archive/legacy_logos/` (déjà gitignored via folder rule)
- `app/assets/icon/icon_1024.png` → garder en backup mais utiliser `icon_1024_v18.png` comme master pour `flutter_launcher_icons`

### 4.4 Pubspec update for launcher

```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/icon_1024_v18.png" # ← was icon_1024.png
  min_sdk_android: 24
  adaptive_icon_background: "#050E12"
  adaptive_icon_foreground: "assets/icon/icon_foreground.png"
```

---

## 5. Cohérence end-to-end checklist

- [x] 1 master BadgeFrame component (atomic Figma pattern)
- [x] 38 DB codes mappés au registry, 0 fantôme
- [x] 23 glyphs SVG mono-stroke (Lucide-inspired, MIT)
- [x] 5 rarity tiers visuellement distincts (common→seasonal)
- [x] 8 categories tinted (rank/streak/perf/event/monetary/nation/tipster/social)
- [x] Locked state cohérent
- [x] Reduce-motion respecté
- [x] Semantics labels
- [ ] Run hot reload + screenshot des 38 RivalaBadge (Phase B test)
- [ ] Replace existing `BadgeRail` widget consumers to use `RivalaBadge.fromCode()`
- [ ] Ajouter route `/dev/badges` vers `BadgeStorybook` (build mode debug only)
- [ ] Migrate `flutter_launcher_icons` config → `icon_1024_v18.png`
- [ ] Drop legacy `design/logo_v1/2/3.png` (or move to archive/)

---

## 6. Pour Claude Design round 2 — instruction stricte

**Ne plus générer**:

- Mascots (lion, panther, falcon, etc.) — system atomic ne permet pas
- Variations stylistiques entre badges — frame hexagonal imposé
- PNG hero full-scene — uniquement glyphe centré sur fond transparent

**Générer si vraiment voulu** (optionnel):

- 24 PNG 512×512 hexagone selon §3.3 template strict pour completer les 38 unlock celebrations
- Lottie badge_unlock générique (1.5s scale + halo expand + confetti) — réutilisable pour les 38 codes via simple `valueDelegate` pour la couleur rarity

---

**Date doc**: 23 mai 2026
**HEAD repo**: à committer après ce doc
**Référence QA**: `docs/RIVALA_v18_QA_MASSIVE.md`
**Référence inventaire**: `docs/RIVALA_v18_ASSET_INVENTORY.md`
**Référence master prompt**: `docs/CLAUDE_DESIGN_MASTER_PROMPT.md`
