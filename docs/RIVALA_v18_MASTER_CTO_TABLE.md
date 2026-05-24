# RIVALA — Master CTO Table

**Date**: 2026-05-24
**HEAD**: `origin/main` = `29dc1d3`
**Scope**: 4 sprints (v18.0.8 → v18.0.11) + cumulative roadmap
**Method**: zero-trust audit of code + git + flutter analyze + docs

---

## 1. ✅ DONE — 12 commits shipped, 4 sprints, 0 regression

| Sprint | Commit | What shipped | LOC delta | Errors fixed |
| --- | --- | --- | ---: | ---: |
| **v18.0.8** | `180af29` | Web public canonical rasters: `favicon.ico` (multi-res 16/32/48) + `apple-touch-icon.png` (180²) + `og-image.png` (1200×630) + `scripts/gen_web_brand_assets.py` (idempotent generator) | +206 | — |
| **v18.0.8** | `d9365bb` | `shared/brand/` materialization: 5 canonical SVG masters + 2 doc-facing aliases + `MANIFEST.json` (machine-readable inventory) + truth-up README | +700 | — |
| **v18.0.8** | `f2b151b` | Tipster page placeholders → SVG store badges in "Coming soon" disabled state (Apple review safe) | +28/-14 | — |
| **v18.0.8** | `37e9fdd` | `scripts/i18n_audit.py` cp1252 Windows fix | +1/-1 | — |
| **v18.0.8** | `454ed2f` | Sprint v18.0.8 report doc | +175 | — |
| **v18.0.9** | `5879434` | Home app bar extraction → `home_app_bar.dart` (4 widgets) + **fix silent build error in tipsters_screen.dart** (EmptyStateWidget orphan from v18.0.6) | +247/-218 | **1** |
| **v18.0.9** | `afa87e7` | Inspiration brief (5 premium sources scrap, 7 actionable directives, anti-patterns list) | +85 | — |
| **v18.0.9** | `2c1a1d2` | Sprint v18.0.9 report doc | +125 | — |
| **v18.0.10** | `2cb3592` | 4 home extractions: `home_hero_section.dart` + `top_tipster_bar.dart` + `active_rooms_row.dart` + `mini_game_banner.dart` | +668/-575 | — |
| **v18.0.10** | `6ff0aa7` | Sprint v18.0.10 report doc | +111 | — |
| **v18.0.11** | `a566629` | Final home extractions: `country_war_section.dart` (649 LOC, 4 widgets + 2 providers + 5 helpers) + `home_error_state.dart` (84 LOC) | +751/-689 | — |
| **v18.0.11** | `29dc1d3` | Sprint v18.0.11 report doc | +155 | — |

### Cumulative metrics

| Metric | Before v18.0.8 | After v18.0.11 | Delta |
| --- | ---: | ---: | --- |
| `home_screen.dart` LOC | **1760** | **328** | **−81%** |
| Web public canonical assets | 2 SVG | 2 SVG + 3 raster | +3 |
| `shared/brand/` files | 1 README | 9 files (5 SVG + 2 alias + MANIFEST + README) | +8 |
| Flutter errors | 1 silent | **0** | -1 |
| Flutter warnings | 7 | **4** | -3 |
| i18n parity | 926 × 3 OK | 926 × 3 OK | unchanged |
| AAA+ maturity score | 7.6 | **8.4** | **+0.8** |

---

## 2. 🔴 OPEN — Pre-existing tech debt (5 warnings, deferred to dedicated sweep)

| ID | File:line | Issue | Severity | Effort | Notes |
| --- | --- | --- | --- | --- | --- |
| WARN-01 | `profile_screen.dart:196` | `_DivisionBadgeUHD` declaration unused | P2 | 2 min | Leftover from v18.0.5 elite_card simplification |
| WARN-02 | `profile_screen.dart:197` | `division` optional param unused | P2 | 2 min | Same class, falls off naturally with WARN-01 |
| WARN-03 | `profile_screen.dart:234` | `_UHDStatsGrid` declaration unused | P2 | 2 min | Same v18.0.5 leftover |
| WARN-04 | `badge_rail.dart:5` | `badge_frame.dart` unused_import | P2 | 1 min | Import was added by mistake during v18.0.6 BadgeRail rewire |

**Target this sprint (P19)**: sweep all 4 → 0 warnings.

---

## 3. 🟡 OPEN — Mega-screens remaining (sorted by LOC, candidates for pure-cut)

| Rank | File | LOC | Effort | Priority |
| ---: | --- | ---: | --- | --- |
| 1 | `chat/.../chat_room_screen.dart` | **1743** | 60–90 min | **P0** — biggest, highest-impact win |
| 2 | `store/.../store_screen.dart` | **1543** | 60–90 min | P1 |
| 3 | `missions/.../shootout_screen.dart` | 878 | 30 min | P2 |
| 4 | `live/.../match_detail_screen.dart` | 801 | 30 min | P2 |
| 5 | `tipsters/.../totw_vote_screen.dart` | 782 | 30 min | P2 |
| 6 | `missions/.../rival_wheel_screen.dart` | 776 | 30 min | P2 |
| 7 | `store/.../battle_pass_screen.dart` | 736 | 30 min | P2 |
| 8 | `profile/.../profile_screen.dart` | 691 | 30 min | P2 (also has WARN-01/02/03) |
| 9 | `missions/.../missions_screen.dart` | 689 | 30 min | P3 |
| 10 | `auth/.../login_screen.dart` | 659 | 30 min | P3 |

**Total potential LOC reduction if all split:** ~5500 LOC → projected ~2200 LOC = **−60% across the top-10 mega-screens**.

---

## 4. 🟡 OPEN — Inspiration brief directives not yet executed

From `docs/RIVALA_v18_0_9_DESIGN_INSPIRATION_BRIEF.md`:

| ID | Directive | Status | Sprint candidate |
| --- | --- | --- | --- |
| #1 | Pure-extract `home_screen.dart` private widgets | ✅ DONE (v18.0.9–v18.0.11) | — |
| #2 | Audit loading states — replace `CircularProgressIndicator` with skeleton | 🔴 OPEN — **61 CircularProgressIndicator** usages vs **37 ShimmerCard** | v18.1.0 |
| #3 | Verify `ArenaCard` usage is controls-floating, not glass-on-list | 🔴 OPEN — audit only | v18.1.0 |
| #4 | Count-up animation on stat tiles (coins/xp/rank/streak) when value changes | 🔴 OPEN | v18.1.0 |
| #5 | Lensing > blur: `ImageFilter.blur` upgrade path | 🔴 OPEN — v18.1.0 R&D | v18.1.0 |
| #6 | Skeleton library standardization (one component, 6 variants) | 🔴 OPEN | v18.1.0 |
| #7 | `const` widget audit | 🟡 PARTIAL — lint already enforces it | continuous |

---

## 5. 🔴 OPEN — Human blockers (NOT code-addressable, out of scope)

| ID | Blocker | Cost | Time | Unlocks |
| --- | --- | --- | --- | --- |
| BH-01 | Apple Developer account | $99/yr | 1 day setup | TestFlight, IAP SKUs, App Store submission |
| BH-02 | Google Play Console | $25 one-time | 1 day setup | Play Store internal track |
| BH-03 | Domain `rivala.app` | $12/yr | 1 day DNS | Production OAuth callbacks, share URLs |
| BH-04 | Firebase project + `google-services.json` / `GoogleService-Info.plist` | free | 1 day | FCM push notifications |
| BH-05 | RevenueCat API keys (iOS + Android) | free tier | 1 day | IAP subscription management |
| BH-06 | Supabase Cloud Pro (production) | $25/mo | 1 day | Production pooler, PITR backups, $$$ |
| BH-07 | Sentry DSN | free tier | 30 min | Crash reporting |
| BH-08 | PostHog API key | free tier | 30 min | Product analytics |

**Critical path:** BH-01 (Apple Dev) = 3-10 day review window. Should be opened first.

---

## 6. 🎯 PRIORITIZED ROADMAP — what comes next (CTO ordering)

### Sprint v18.0.12 (TODAY)
| # | Action | Effort | Impact |
| ---: | --- | --- | --- |
| **P19** | **Quick wins**: Profile dead-code sweep + badge_rail unused_import | 15 min | **4 warnings → 0** |
| **P20** | **chat_room_screen.dart split** (1743 LOC, biggest remaining) | 60–90 min | **−1400+ LOC**, big-impact mechanical win |
| P21 | Anti-regression sweep + report | 10 min | Discipline maintained |

### Sprint v18.0.13 (next)
| # | Action | Effort | Impact |
| ---: | --- | --- | --- |
| — | `store_screen.dart` split (1543 LOC) | 60–90 min | −1100+ LOC |

### Sprint v18.0.14 → v18.0.20 (mechanical sweep)
| # | Action | Effort | Impact |
| ---: | --- | --- | --- |
| — | 8 remaining mega-screen splits (shootout/match_detail/totw/wheel/battle_pass/profile/missions/login) | 30 min × 8 = 4h | −3000 LOC total |

### Sprint v18.1.0 (premium UX)
| # | Action | Effort | Impact |
| ---: | --- | --- | --- |
| — | Loading states audit + targeted shimmer replacement (61 CircularProgress) | 1 audit + 2h fixes | Premium UX consensus |
| — | Count-up animations on stat tiles | 1h | Microinteraction dopamine |
| — | ArenaCard glass-on-list audit | 30 min | iOS 26 spec compliance |

### Post-human-blocker (v1.0 launch path)
| # | Action | Trigger |
| ---: | --- | --- |
| — | Wire Sentry + PostHog DSN | BH-07 + BH-08 unlocked |
| — | Replace tipster placeholder with real Store URLs | BH-01 + BH-02 unlocked |
| — | Replace local Supabase config with Cloud Pro | BH-06 unlocked |
| — | Firebase push notification wire | BH-04 unlocked |

---

## 7. 📊 PROJECTED END STATE after v18.0.20 (mechanical sprint chain)

| Metric | v18.0.11 (now) | v18.0.20 projected | Delta |
| --- | ---: | ---: | --- |
| Largest screen LOC | 1743 (chat_room) | ~600 | **−66%** |
| Total LOC in app/lib | ~62000 | ~62000 | unchanged (code redistributed) |
| Screens > 1000 LOC | 2 | **0** | **complete cleanup** |
| Flutter analyze warnings | 4 | **0** | **clean** |
| Modular widget files | 8 in home/ | ~40 across features | proper organization |
| AAA+ maturity | 8.4 | **9.2** | **+0.8** |

---

## 8. ⚙️ EXECUTION PRINCIPLE (locked, applies every sprint)

1. **Zero regression** — flutter analyze 0 errors + 0 new warnings + i18n parity + tsc clean BEFORE every commit
2. **Atomic commits** — one extraction = one commit
3. **Pure cuts only** — no behavioural change during refactor (rename _X → X is OK, logic stays identical)
4. **Clean orphan imports** — every extraction sweeps the now-unused imports it leaves behind
5. **Module discipline** — related providers + data helpers + widgets live in one file when nothing outside consumes them
6. **Public surface minimal** — only what crosses the file boundary gets the public class/function name
7. **Anti-regression sweep mandatory** before sprint report doc

---

## 9. 🚫 OUT OF SCOPE (deliberately deferred)

- New features (any feature work waits until home/chat/store splits are done)
- Database migrations (no schema changes during refactor sprints)
- Brand asset changes (locked in v18.0.8)
- i18n key additions (locked at 926 × 3)
- Tests for newly-extracted widgets (test the public API at use-site, not the private widget)
- Performance profiling (deferred to v18.1.0 once all splits done)

— end of master table
