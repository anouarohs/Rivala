# RIVALA v18.0.3 — Visual upgrade after first local launch

> User feedback after launching `flutter run` locally for the first time:
> "les visu les assets les svg c trop du bas de gamme... le logo est mauvais
> ... le logo icon est mauvais aussi". Action: ship the cross-platform fixes
> in 1 commit with the official-grade asset cascade.

## What was wrong

| Issue                                                                          | Root cause                                                                                                                                         | Verdict                                                                                                                                     |
| ------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Match cards show generic gradient discs with monogram letters ("RM", "FCB")    | `TeamCrest` only had bundled SVG + CustomPainter paths. No remote logo URL was consumed even though `match.homeTeamLogo` exists in the data model. | The 277-club bundled SVG library is intentionally synthetic (uniform monogram style) — it should be the **fallback**, not the primary path. |
| App icon felt off                                                              | `flutter_launcher_icons` was wired to `icon_1024_v18.png` (1MB Anton wordmark over teal block) — fine but generic                                  | Claude Design shipped a better master at `RIVALA_Final_Design_v18/assets/app_icon.png` (786KB ray-traced 3D crest) that was sitting unused  |
| `RivalaLogo` widget renders "RIVALA" + a hand-painted football dot above the R | The football dot is a CustomPainter circle + 5-patch pentagon trying to evoke a real ball — reads as indie game, not premium sport platform        | The brand is the wordmark itself. The football dot adds noise.                                                                              |
| Splash screen used `icon_1024.png` (legacy 117KB raster)                       | Was never updated when the v18 assets came in                                                                                                      | Claude Design shipped `splash_identity.png` (800KB editorial composition) explicitly for splash                                             |

## What v18.0.3 ships

### 1. TeamCrest cascade — remote logo > bundled SVG > monogram

`app/lib/shared/primitives/team_crest.dart` rewritten with 3-tier resolution:

```
logoUrl != null?  → Image.network(api-sports CDN, cacheWidth=2x)
                    ↓ on error / loading
clubCrestAsset(name) != null? → SvgPicture.asset(bundled crest)
                    ↓ on miss
                  → CustomPaint monogram (legacy, last resort)
```

Wrapped by a uniform halo ring (1.4px translucent white border + 18% primary
color glow shadow) so a row of crests reads as a coherent rhythm regardless
of which source rendered each one. Disable via `showHalo: false` for dense
chat-avatar rows where it would clip.

`HeroMatchCard` updated to pass `match.homeTeamLogo` / `match.awayTeamLogo`
(api-sports CDN PNG URLs already stored in DB) into the cascade. So the home
hero now shows the **real** Real Madrid crest, the **real** Bayern Munich
crest, etc. — not a teal disc with "RM" in Anton.

### 2. RivalaLogo — drop the football-dot toy, ship editorial wordmark

`app/lib/features/auth/presentation/widgets/rivala_logo.dart` rewritten:

- Anton **italic 900** at full size (was non-italic 700)
- Tight letter-spacing `-0.02em` for editorial weight (StatMuse vibe)
- Optional **shader-mask gradient**: white → teal on the "AL" suffix when
  `accent: true` (default). Reads as wordmark + integrated brand stamp.
- Optional **underbar accent**: 4px tall, gradient teal → transparent over
  120% of the type width. Frames the wordmark like a SofaScore subtitle.
- **No more football dot.** The brand letter form is the logo.

### 3. App icon + splash → Claude Design masters

| Surface                             | Before                                            | After                                                                                                                            |
| ----------------------------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `flutter_launcher_icons.image_path` | `assets/icon/icon_1024_v18.png` (1MB Anton block) | `assets/icon/icon_1024_v18_claude.png` (786KB ray-traced 3D, from `RIVALA_Final_Design_v18/assets/app_icon.png`)                 |
| `flutter_native_splash.image`       | `assets/icon/icon_1024.png` (117KB legacy)        | `assets/onboarding/splash_identity.png` (800KB editorial composition, from `RIVALA_Final_Design_v18/assets/splash_identity.png`) |

Re-run after pulling:

```sh
cd app
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## What's NOT changed (intentional)

- The 366 bundled SVG crests stay (`app/assets/clubs/svg/`). They're now the
  **second tier** of the cascade, kicked in when the api-sports CDN URL is
  missing OR the network request fails. Solo-founder safety net.
- `club_brand_colors.dart` map stays — colors still drive the painter
  fallback monogram + the `_accentColor()` rim of HeroMatchCard.
- The `_kClubBrand` 542-entry map is wired to no DB join — pure const
  lookup, sub-microsecond.

## Verification checklist

After `flutter run -d chrome --dart-define=...`:

- [ ] Login screen wordmark shows white "RIV" → teal "ALA" with underbar
- [ ] Home hero shows real club logos when matches have api-sports URLs
- [ ] When DB has no `home_team_logo` URL (seeded WC2026 fixtures often
      don't), hero falls back to bundled SVG with brand colors gradient
- [ ] App icon on Android home screen shows the ray-traced 3D crest (after
      `flutter pub run flutter_launcher_icons`)
- [ ] Splash on cold start shows the editorial composition (after
      `flutter native_splash`)
- [ ] No emoji or hash-derived random teal disc anywhere in the match flow

## Roadmap to v18.0.4 (post-TestFlight)

1. **Cache the api-sports CDN** server-side via Supabase storage proxy so
   first-launch latency drops + we own the asset chain (current build
   depends on api-sports.io being up).
2. **Live ticker bar** SofaScore pattern at top of home (1-2 live matches
   scrolling horizontally).
3. **OG dynamic images** for `/match/[id]` and `/tipster/[u]` — use the
   real club logos in the og:image render too.
4. **App Store screenshots** generation via `flutter_screenshots` + Fastlane
   so the listing shows the editorial wordmark on iPhone 15 Pro frames.
