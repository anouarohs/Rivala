# RIVALA — S92 Premium Asset Strategy v2 (stop hand-drawing, pull premium sets)

> **Founder direction:** the custom SVGs/badges look "bâclé". Do it like Web3
> apps — use **consistent, premium, open-source asset sets** that render
> identically everywhere and are **downloadable via script**, instead of
> hand-drawing. This doc is the doctrine + the source-of-truth matrix.

## The doctrine
1. **Never hand-draw what a premium open-source set already nails.** Custom
   one-off SVGs drift and look amateur. Established sets are consistent + free.
2. **Consistency beats cleverness.** Emoji rendered by the OS look different on
   every device (Android shows "MA"/"DZ" boxes). Use an image set (Twemoji) or
   a real SVG (flags) so it's identical for all users.
3. **Money buys nothing visual that's pay-to-win.** Premium identity =
   expression (avatars, frames, cosmetics), never rank.
4. **Legal line is absolute:** no real club logos / no recognizable player
   faces bundled (trademark). Real *flags* are public-domain and fine. Real
   *logos* come from the licensed data API at runtime, never bundled.

## Source-of-truth matrix

| Asset class | Source (set / API) | License | How | Status |
|---|---|---|---|---|
| **Country flags** | `hampusborgos/country-flags` SVG | Public domain | Bundled `app/assets/flags/svg/`, premium-framed `CountryFlag` (iOS-26 sheen + border) | ✅ done (v18.3.9) |
| **Club logos** | api-sports.io CDN | Licensed via API-Football | Runtime `CachedNetworkImage` in `TeamCrest` → bundled SVG → painter cascade | ✅ done (v18.3.9) |
| **Avatars (per-user)** | **DiceBear** `shapes` | Code MIT; `shapes` CC0-ish (per-style) | Runtime `api.dicebear.com/9.x/shapes/png?seed=<id>` in `RivalaAvatar`, cached; deterministic per user; offline → branded initial | ✅ done (v18.3.10) |
| **Emoji in UI** | **Twemoji** (`jdecked/twemoji`) | CC-BY 4.0 | `scripts/fetch_premium_assets.py` → `app/assets/emoji/` → render via `flutter_svg` | 🔧 script ready (run + wire) |
| **UI icons** | **Material Symbols** (Flutter built-in) | Apache-2.0 | Already available; premium + consistent. Optional upgrade: `phosphor_flutter` (MIT) for a curated set | ✅ available |
| **Level / division / role badges** | Material/Phosphor glyph + **premium chip frame** | — | Replace flat tinted boxes with gradient + specular + hairline + glow + a meaningful glyph | ⏳ next (see below) |
| **Division artifacts / mascots / app icon / hero art** | bespoke 3D render (human/designer) | — | Per `Asset_Polish_Backlog`: Elite (G5) artifact MISSING, rookie/starter mascots MISSING, 3 app-icon versions to dedupe to one cinematic 3D | 🧑 human (BH) |
| **Arabic font** | IBM Plex Sans Arabic | OFL | `scripts/fetch_premium_assets.py` → 4 weights (400/500/600/700) into `app/assets/fonts/`; declared in pubspec `flutter: fonts:`; theme + `BrandTypography._arabicFallback` list it first so AR glyphs use it when bundled | ✅ wired (v18.3.10) — script fetch added, pubspec declaration live (re-comment only if .ttf ever absent), theme fallback wired |

## Why DiceBear for avatars
- **Deterministic**: same seed (user id / username) → same avatar on every
  device, forever. No "R" placeholder, no random faces.
- **Free + open**: code MIT, no API key, optional self-host for privacy.
- **Brand-safe**: `shapes` style = abstract geometric (no faces), backgrounded
  with the brand surface `#0D1924/#15242F` so it sits in the dark UI.
- **Zero bundling**: avatars are per-user/unbounded → runtime API is correct
  (same as the club-logo CDN pattern). Cached after first load.
- Wired in `RivalaAvatar`: priority = custom upload → equipped cosmetic
  (bundled PNG) → **DiceBear(seed)** → branded initial. Pass `seed: <username>`
  at call-sites (done: leaderboard, podium, country-war; sweep the rest, or
  default `avatar_url` to a DiceBear URL at signup to cover everything at once).

## Badges — the next premium pass (no new assets needed)
The flat tinted-box badges (`TipsterLevelBadge`, chat role chips, division
chips) read cheap because of the *framing*, not the glyph. The premium chip
recipe (reusable):
- gradient fill (tier color → darker) + **specular top highlight** (white 6%)
  + **hairline border** (white 10%) + soft **tier-color glow**;
- a **glyph** (medal / shield / star / flame from Material Symbols) instead of
  bare text;
- JetBrains Mono for the number, tracked-out caps for the label.
Apply once as a `PremiumChip` primitive, reuse across level/division/role/streak.

## Regenerate / extend
```bash
python scripts/fetch_premium_assets.py     # Twemoji emoji set + IBM Plex Sans Arabic .ttf
# avatars + logos + flags need no fetch (runtime API / already bundled)
```
Then declare any new bundled dir under `flutter: assets:` in `app/pubspec.yaml`.
The IBM Plex Sans Arabic family is already declared under `flutter: fonts:` —
if the `.ttf` files are ever missing, re-run the script (the Flutter build
FAILS on a font asset that points at a non-existent file).
