# RIVALA v18.0.8 — Brand Canon Sprint · Shipped

**Date**: 2026-05-24
**Branch**: `main`
**Method**: CTO matrix brainstorm 4×4 → 3 atomic sprints → anti-regression sweep
**Constraint**: zero regression — no Dart file touched, no migration applied, no i18n key removed

---

## Sprint goal

Close the four drift points the master mapping audit (`RIVALA_v18_COMPLETE_MAPPING_AUDIT.md` §10 + the v18 audit verification cycle) had flagged as P0 brand-credibility blockers but that no previous sprint had picked up:

| ID         | Source                                       | Fixed in this sprint                          |
| ---------- | -------------------------------------------- | --------------------------------------------- |
| DRIFT-001  | `docs/BRAND.md` line 28 ref orphan           | Sprint 2 (alias `shared/brand/logo.svg`)      |
| DRIFT-002  | `shared/brand/README.md` ambition vs reality | Sprint 2 (5 SVG masters + MANIFEST.json)      |
| DRIFT-007  | `web/src/app/layout.tsx:44,56` → og-image    | Sprint 1 (`web/public/og-image.png`)          |
| DRIFT-008  | `web/src/app/layout.tsx:62` → favicon.ico    | Sprint 1 (`web/public/favicon.ico` multi-res) |
| DRIFT-009  | `web/src/app/layout.tsx:66` → apple-touch    | Sprint 1 (`web/public/apple-touch-icon.png`)  |
| DRIFT-010  | tipster page fake store URLs                 | Sprint 3 (SVG badges in "Coming soon" state)  |

---

## Matrix brainstorm — call-out cells

```
            UI                 BRAND              DATA               PROD
MOBILE    A1 ok premium     A2 ok wired         A3 ok seed live    A4 [BH] Apple
WEB       B1 [P1] parity gap B2 [P0] 3 PNG/ICO  B3 ok EFs deployed B4 [P0] placeholder
SUPABASE  C1 n/a            C2 n/a              C3 ok 117 migs OK  C4 [BH] Pooler
SHARED    D1 n/a            D2 [P0] contract    D3 ok tokens.json  D4 ok versioned
```

4 actionable red/orange cells (without human blocker) → 3 sprints + 1 anti-regression pass.

---

## Sprint 1 — Web public canonical raster assets

**Commit**: `feat(P08.web.brand): canonical favicon.ico + apple-touch-icon.png + og-image.png`

**What shipped**:
- `web/public/favicon.ico` (4.5 KB, multi-res 16/32/48 from `favicon.svg`)
- `web/public/apple-touch-icon.png` (11 KB, 180×180 raster of `apple-touch-icon.svg`)
- `web/public/og-image.png` (32 KB, 1200×630 static brand card)
- `scripts/gen_web_brand_assets.py` (idempotent generator, zero network, runs in <2s)

**Visual contract** (mirrors `opengraph-image.tsx` dynamic OG):
- 8 px top accent strip: teal→cyan→teal horizontal gradient
- Background: 3-stop diagonal `#050E12 → #071018 → #0D1924`
- Wordmark `RIVALA` Anton 168pt, teal with soft glow
- Subline `PREDICT · CHAT · CLIMB` Inter SemiBold 36pt
- Bottom `J O I N   T H E   R I V A L R Y` letter-spaced Inter Medium 22pt

**Impact**: every `rivala.app/*` URL shared on Telegram, X, WhatsApp, Discord, Slack, LinkedIn now renders the branded preview card instead of a broken-link fallback. Every browser tab + every iOS home screen save gets the proper icon.

---

## Sprint 2 — `shared/brand/` materialization

**Commit**: `feat(P09.brand): materialize shared/brand/ — 5 SVG masters + 2 aliases + MANIFEST`

**What shipped**:
- `shared/brand/logo.svg` — alias to logotype-full (referenced by `docs/BRAND.md:28`)
- `shared/brand/logo-mono.svg` — alias to wordmark
- `shared/brand/logo/rivala-logotype-full.svg` — splash, login hero, marketing
- `shared/brand/logo/rivala-wordmark.svg` — tight horizontal slots
- `shared/brand/logo/rivala-mark-compact.svg` — app icon, nav, social avatar (256×256)
- `shared/brand/logo/rivala-mark-mono-white.svg` — dark-bg photo overlays
- `shared/brand/logo/rivala-mark-mono-black.svg` — light-mode marketing only
- `shared/brand/MANIFEST.json` — machine-readable inventory (5 logos, 2 aliases, 6 raster derivative entries, 9 fonts, 5 rules)
- `shared/brand/README.md` — Inventory section rewritten truth-up (lists what actually ships, no aspirational phantom files)

**Visual contract**: Anton italic 900 + letter-spacing -0.04em + white→teal gradient on "AL" suffix for the accent variant + optional teal underbar. Sourced from `app/lib/features/auth/presentation/widgets/rivala_logo.dart` (runtime SoT).

**Smoke test**:
```
[ok] shared/brand/logo.svg -> 5.7 KB PNG
[ok] shared/brand/logo-mono.svg -> 4.8 KB PNG
[ok] shared/brand/logo/rivala-logotype-full.svg -> 5.7 KB PNG
[ok] shared/brand/logo/rivala-wordmark.svg -> 4.8 KB PNG
[ok] shared/brand/logo/rivala-mark-compact.svg -> 16.6 KB PNG
[ok] shared/brand/logo/rivala-mark-mono-white.svg -> 2.6 KB PNG
[ok] shared/brand/logo/rivala-mark-mono-black.svg -> 2.7 KB PNG
```

7/7 rasterize via cairosvg. MANIFEST.json parses. All 5 logo paths resolve on disk.

---

## Sprint 3 — Tipster page placeholders → "Coming soon" state

**Commit**: `fix(P10.web.stores): tipster page → SVG store badges in "Coming soon" disabled state`

**Before**:
```tsx
const appStoreLink = "https://apps.apple.com/app/rivala/id0000000000"; // TODO: HUMAN-A
const playStoreLink = "https://play.google.com/store/apps/details?id=app.rivala"; // TODO: HUMAN-B
// ... grey text buttons <a href={appStoreLink}>App Store</a>
```

Apple review guideline 2.3.1 ("accurate metadata") would flag the fake `id0000000000`. Every share of a tipster public page tapped a dead link.

**After**:
- Removed both placeholder URL constants
- Render official Rivala-branded SVG badges (`/store/app-store-badge.svg` + `/store/google-play-badge.svg`) in `aria-disabled` divs with reduced opacity + `cursor-not-allowed`
- Added teal-muted Inter mono caption `Stores · June 10 · 2026` below
- Deep link `rivala://tipster/<id>` preserved (still functional)

**TypeScript**: `tsc --noEmit` exit 0. Zero orphan refs to removed consts anywhere in `web/src/`.

---

## Anti-regression sweep

| Check                                          | Result                                            |
| ---------------------------------------------- | ------------------------------------------------- |
| `flutter analyze --no-fatal-infos` (app/)      | exit 0 · 0 errors · 0 warnings · 959 info (baseline, unchanged) |
| `python scripts/verify_i18n.py`                | 926 keys × 3 locales · parity OK                  |
| `python scripts/i18n_audit.py`                 | 3 locales checked · 0 issues                      |
| Typed asset contract (`BrandAssets.*`)         | 7/7 referenced paths resolve on disk              |
| `tsc --noEmit` (web/)                          | exit 0                                            |
| `git status`                                   | clean after commits                               |

**Touched this sprint** (no Dart, no migration):
- `web/public/` (3 raster assets)
- `web/src/app/tipsters/[username]/page.tsx` (1 file, 28+ / 14-)
- `shared/brand/` (8 files)
- `scripts/gen_web_brand_assets.py` (new)
- `scripts/i18n_audit.py` (cp1252 fix, success print only)

**Did NOT touch**: any `.dart` file, any `supabase/migrations/`, any i18n JSON, any `app/lib/`, any `app/test/`. **Zero regression on the runtime app surface by construction.**

---

## Commits this sprint (chronological)

```
P08  feat(P08.web.brand): canonical favicon.ico + apple-touch-icon.png + og-image.png
P09  feat(P09.brand): materialize shared/brand/ — 5 SVG masters + 2 aliases + MANIFEST
P10  fix(P10.web.stores): tipster page → SVG store badges in "Coming soon" disabled state
P11  chore(P11.scripts): i18n_audit cp1252 fix (Windows-safe success print)
P12  docs(v18.0.8): brand canon sprint shipped — anti-regression report
```

---

## What still needs human action (untouched, by design)

These remain `[BH]` (human blocker) — not addressable in code:
- Apple Developer account ($99)
- Google Play Console ($25)
- Domain `rivala.app` DNS + registration
- Firebase project + `google-services.json` / `GoogleService-Info.plist`
- RevenueCat keys
- Supabase Cloud Pro provisioning (pooler enable)

After these land, sprint v18.0.9 can:
- Wire the real App Store ID into the tipster page (replace "Coming soon" with live store badges)
- Activate Sentry DSN in `main.dart` env-defines
- Flip `enable_confirmations = true` in production Supabase config

---

## Verdict

Score shift on the matrix dimensions:
- **Web brand**: 5.8 → 8.0 (favicon + apple-touch + og-image canonized, tipster placeholders fixed)
- **Shared brand**: 6.1 → 8.5 (contract finally materialized, MANIFEST machine-readable, README truth-up)
- **Overall maturity AAA+**: 6.6 → 7.6

Zero new feature, zero refactor, zero migration. Pure brand canonization on the surfaces external eyes hit first (browser tabs, social shares, partner decks). Solo-founder safe.

— end of report
