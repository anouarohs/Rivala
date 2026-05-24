# Rivala — Brand Asset Library

**Status**: Source of truth. Don't ship a logo, color, or font reference that isn't sourced from this directory.
**Sibling**: `shared/tokens.json` (color tokens, machine-readable), `shared/copy/` (translation masters), `shared/brand/MANIFEST.json` (machine-readable inventory)
**Last reconciled**: v18.0.8 P09, 2026-05-24 — five SVG masters + two doc-facing aliases shipped.

---

## Inventory

```
shared/brand/
├── README.md                          ← this file
├── MANIFEST.json                      ← machine-readable inventory + aliases + raster derivatives map
├── logo.svg                           ← alias → logo/rivala-logotype-full.svg
├── logo-mono.svg                      ← alias → logo/rivala-wordmark.svg
└── logo/
    ├── rivala-logotype-full.svg       ← splash, login hero, marketing
    ├── rivala-wordmark.svg            ← tight horizontal slots
    ├── rivala-mark-compact.svg        ← app icon, nav, social avatar (256×256)
    ├── rivala-mark-mono-white.svg     ← mark on dark photographic bg
    └── rivala-mark-mono-black.svg     ← mark for light-mode marketing only
```

Raster derivatives (PNG / ICO) live under `web/public/` (web shares) and `app/assets/icon/` (launcher icons). All are reproducible via `scripts/gen_web_brand_assets.py` (web) or `flutter_launcher_icons` (app). See `MANIFEST.json` for the full source → derivative map.

---

## Logo variants

Rivala ships in **five canonical SVGs**. Mixing them is a brand hygiene violation; if a surface needs something none of the five covers, this list grows by one entry — it does not get hand-tweaked at the callsite.

| Variant         | File                                       | Use case                                              | Min size      |
| --------------- | ------------------------------------------ | ----------------------------------------------------- | ------------- |
| Full logotype   | `logo/rivala-logotype-full.svg`            | Splash, login hero, marketing pages                   | 320 px wide   |
| Compact mark    | `logo/rivala-mark-compact.svg`             | App icon, navigation, social profile photo            | 64 px square  |
| Wordmark only   | `logo/rivala-wordmark.svg`                 | Tight horizontal slots (footer, headers)              | 200 px wide   |
| Mark mono white | `logo/rivala-mark-mono-white.svg`          | Photographic dark-bg overlays                         | 64 px square  |
| Mark mono black | `logo/rivala-mark-mono-black.svg`          | Light-mode marketing (press kit, App Store screenshots)| 64 px square  |

**Doc-facing aliases**: `logo.svg` and `logo-mono.svg` exist at the root of `shared/brand/` so external consumers (`docs/BRAND.md`, partner decks, web `<link rel>` tags) can point to a stable URL without knowing about the `logo/` subfolder. They mirror `rivala-logotype-full.svg` and `rivala-wordmark.svg` byte-for-byte and must be updated together.

**Source of the visual contract**: `app/lib/features/auth/presentation/widgets/rivala_logo.dart` — the Flutter widget version is the runtime source of truth. The SVGs here are the static export equivalent (Anton italic 900, letter-spacing -0.04em, white→teal gradient on "AL" suffix for the accent variant, optional teal underbar).

### Color rules

- The canonical logo is rendered in **AppColors.foreground** (`#E6EAEE`) on **AppColors.background** (`#050E12`).
- A **monochrome white** variant exists for use on photographic backgrounds where contrast is uncertain.
- A **monochrome black** variant exists for light-mode marketing surfaces (Apple Connect screenshots, press kit). The app itself is dark-mode-only — no light-mode logo ships in the runtime bundle.

### Clear space

Minimum padding around the logo equals the **height of the lowercase 'r'** in the wordmark. Anything tighter is a brand hygiene violation.

---

## Icons

| Path                                  | Size       | Use case                                         |
| ------------------------------------- | ---------- | ------------------------------------------------ |
| `app/assets/icon/icon_1024.png`       | 1024×1024  | iOS App Store + Play Store hi-res app icon       |
| `app/assets/icon/icon_512.png`        | 512×512    | Play Store icon (legacy upload size)             |
| `app/assets/icon/icon_foreground.png` | 432×432    | Android adaptive icon foreground layer            |

These are wired into `flutter_launcher_icons` via `app/pubspec.yaml`. To regenerate the per-platform launcher icons after a master update:

```sh
cd app && dart run flutter_launcher_icons
```

The `flutter_launcher_icons` block lives at the bottom of `pubspec.yaml`. Don't rename the master files — the plugin reads them by exact path.

---

## Color tokens

The full color palette lives in `shared/tokens.json` as the machine-readable source. The Dart mirror is `app/lib/core/theme/app_colors.dart`. The pair must stay in sync — any color edit happens in `tokens.json` first, then `app_colors.dart` is updated to match (the file's header comment says `Source: shared/tokens.json`).

### Brand colors (cheat sheet)

| Token                  | Hex        | Use                                              |
| ---------------------- | ---------- | ------------------------------------------------ |
| `background`           | `#050E12`  | App background, splash, dark-mode marketing       |
| `surface-2`            | `#071018`  | Card backgrounds                                  |
| `surface-3`            | `#0D1924`  | Elevated card backgrounds                         |
| `foreground`           | `#E6EAEE`  | Primary text, logo on dark                        |
| `muted-foreground`     | `#8B95A1`  | Secondary text, icons                             |
| `primary`              | `#14E7B8`  | Brand teal — CTAs, accents, focus rings           |
| `accent`               | `#1FD5FF`  | Brand cyan — secondary CTAs, link highlights      |
| `profit`               | `#18C866`  | Win states, positive deltas                      |
| `loss`                 | `#D93636`  | Lose states, destructive actions                  |
| `warning`              | `#F5A524`  | Warning states (provisional notif, etc.)          |

### Division colors

The 7-tier division ladder uses dedicated colors so a user can identify rank at a glance regardless of locale:

| Division | Token      | Hex        |
| -------- | ---------- | ---------- |
| Rookie   | `divRookie`  | `#78848F`  |
| Starter  | `divStarter` | `#3B82F6`  |
| Captain  | `divCaptain` | `#10B981`  |
| Ultra    | `divUltra`   | `#7C3AED`  |
| Elite    | `divElite`   | `#D4AF37`  |
| Legend   | `divLegend`  | `#BE123C`  |
| Icon     | `divIcon`    | `#1F1F1F`  |

---

## Typography

Three families ship in the runtime bundle (`app/pubspec.yaml`):

| Family         | Weights              | Use case                                   |
| -------------- | -------------------- | ------------------------------------------ |
| Space Grotesk  | 500, 700              | Display headers, hero titles, tile labels   |
| Inter          | 400, 500, 600         | Body text, UI labels, descriptions          |
| JetBrains Mono | 500, 600, 700         | KPIs, scores, division progress, timestamps |

The font files live in `app/assets/fonts/`. They are loaded via the `flutter:` block in `pubspec.yaml`. RTL (Arabic) renders fine with these — `easy_localization`'s ar locale flips the layout direction; the fonts contain Latin glyphs only, so Arabic text renders via the platform's system Arabic font (typical: SF Arabic on iOS, Noto Sans Arabic on Android). This is intentional — we don't ship a custom Arabic display font yet.

### Typed Dart-side text styles

`app/lib/shared/brand/brand_typography.dart` exposes typed `TextStyle` constants for the three primary scales — display, body, mono. Reach for these instead of inlining `TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 32, ...)` at every callsite.

---

## Voice & tone

The brand voice is documented in detail in `docs/BRAND.md`. Three rules summarize the day-to-day:

1. **Direct over decorative.** "Predict every match. Climb every division." not "Embark on a thrilling journey of football fandom".
2. **Rivalry-positive.** The rival is a fellow fan, not an enemy. Never dehumanizing language.
3. **No gambling promises.** The "100% virtual coins, no real money" disclaimer is non-negotiable in store metadata, onboarding age gate, and any marketing surface that mentions coin balances. See `scripts/copy_audit.py` LAW-13 enforcement.

---

## Hand-off checklist for designers

When a new brand asset (logo refresh, new screenshot caption, color tweak) is ready, the hand-off looks like this:

1. PSD/AI/SVG master into `shared/brand/<category>/<name>.psd` (don't commit if > 50 MB — store in design ops drive and drop a `.txt` pointer)
2. PNG export at the canonical resolution into `shared/brand/<category>/<name>.png`
3. Update this README's inventory table
4. If the asset is consumed by the runtime app, copy/move into `app/assets/<category>/` and reference from a typed constant in `app/lib/shared/brand/brand_assets.dart`
5. If the asset is consumed by store submission, drop into `shared/brand/screenshots/<store>/<locale>/` matching the device class (6.7" / 6.5" / 5.5" iPhone, 7" / 10" Android tablet, etc.)

The single rule that prevents drift: every brand reference in code or docs goes through this directory. If something is hardcoded outside `shared/brand/` it's a bug.
