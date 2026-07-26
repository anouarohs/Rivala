# RIVALA ROADMAP

Last updated: 2026-05-09 (S73.7 cumulative review — S73 Tipster Economy closed, S79 Marketing/SEO scheduled)

This file tracks **delivery state**, not aspirations. Anything marked
delivered must have a commit hash in `docs/CHANGELOG.md` and at least
one passing test in `app/test/`. Anything marked planned has no commit
yet.

---

## Sprint S67 — Public web + release pipeline (DELIVERED 2026-04-21)

- public web credibility surface shipped: landing, privacy, terms, support
- `docs/STORE_SUBMISSION_RC1.md` shipped
- app icon master + iOS/Android/web icon sets refreshed from the master
- several `RepaintBoundary` isolations + `withValues(alpha: ...)` migration

## Sprint S68 — Critical Corrections (DELIVERED 2026-04-22)

Goal: stabilize launch blockers and restore repo-truth coherence.

| Mission | Priority | Status                                            | Goal                                                          |
| ------- | -------- | ------------------------------------------------- | ------------------------------------------------------------- |
| M0      | P0       | delivered                                         | docs cleanup and sync                                         |
| M1      | P0       | delivered                                         | iOS bundle ID set to `app.rivala.mobile`                      |
| M2      | P0       | delivered (keystore loader in `build.gradle.kts`) | Android release signing                                       |
| M3      | P0       | delivered                                         | widget test repair                                            |
| M4      | P0       | delivered                                         | `submit-prediction` rate limiting (20 picks / hour)           |
| M5      | P0       | partial                                           | Apple Sign In — dep present, end-to-end usage verified in S70 |
| M6      | P1       | delivered                                         | French translation completion                                 |
| M7      | P1       | delivered                                         | Arabic translation completion                                 |
| M8      | P1       | delivered                                         | `recent_form` persistence                                     |
| M9      | P1       | delivered                                         | mission double-claim guard                                    |
| M10     | P2       | delivered                                         | `divisionColor('icon')` fix                                   |

## Sprint S69 — Conversion Features (DELIVERED 2026-04-23)

| Mission                                     | Status          | Notes                                                 |
| ------------------------------------------- | --------------- | ----------------------------------------------------- |
| M11 Prediction History screen               | delivered       | routed at `/profile/picks`                            |
| M12 Premium Membership IAP                  | delivered (S70) | `in_app_purchase 3.2`, `verify-receipt` EF            |
| M13 DB index migration for critical queries | delivered       | `0048_indexes.sql`                                    |
| M14 MENA-first onboarding pass              | delivered       | start locale `en` for Apple review, MENA flag set     |
| M15 Wallet view with transaction history    | delivered (S70) | `coin_transactions` ledger + `/profile/wallet` screen |

## Sprint S70 — Android build + runtime + Edge hardening (DELIVERED 2026-04-25)

- Android debug build repaired on Windows (namespace, SDK 36, Kotlin plugin alignment)
- release startup requires Supabase dart-defines (no silent local fallback)
- FCM and sound services tolerate missing Firebase/assets during local dev
- defensive router redirects on detail routes dependent on `state.extra`
- cron/admin Edge Functions gated behind service-role / founder auth
- `submit-prediction` ordering corrected (boosters consumed after durable writes)

## Sprint S71 — Conversion + store readiness (DELIVERED 2026-04-29)

- M16 Post-prediction share card · delivered
- M17 Coin balance unified across app bars · delivered
- M19 Leaderboard podium motion pass · delivered
- M20 Dynamic referral code · delivered
- M21 Android `POST_NOTIFICATIONS` permission flow · delivered
- M22 iOS ATT string rewrite · delivered (no ad SDK claim)
- M23 Prediction error codes + client-side i18n · delivered
- M24 Wallet screen over `coin_transactions` ledger · delivered
- M25 Apple/Google IAP wiring + receipt verification EF · delivered

## Sprint S72 — Goal cam + Match polish + Country War (DELIVERED 2026-05-01 → 2026-05-08)

- 8 sub-passes, all committed (range `42a9bf3..7029569`).
- Country War live rail, goal cam choreography, reaction boost, coin drops,
  streak multipliers, chat-pin paid loop, IAP overlay, push channels.

---

## Sprint S73 — Tipster Economy (DELIVERED 2026-05-09)

Goal: make the tipster role the dominant monetization + status engine.
Six paid/prestige loops landed in 6 sub-passes plus a cohérence fix and
a cumulative close. Total: 7 commits, 64 migrations, 19 EFs.

| Pass    | Mission                                                                    | Commit        | Status    |
| ------- | -------------------------------------------------------------------------- | ------------- | --------- |
| S73.0   | Audit + repo cleanup                                                       | `7029569`     | delivered |
| S73.1   | Tipster XP track + 20-level prestige (`tipster_xp_level` GENERATED column) | `4a1c8f2`     | delivered |
| S73.2   | Premium follow tiers `notify` / `priority` + 30 % kickback to tipster      | `c5e93b1`     | delivered |
| S73.3   | Dynamic stand pricing (`v_effective_stand_price` view + surge modifiers)   | `8a2d471`     | delivered |
| S73.4   | Sponsored pick amplification (1h=200 / 6h=800 / 24h=2500 coins)            | `f5e24a7`     | delivered |
| S73.4.1 | Cohérence front/back/web compagnon + local-test sync                       | `8622382`     | delivered |
| S73.5   | Profile pin slots × 3 (pick / stat / quote with moderation)                | `b71cada`     | delivered |
| S73.6   | Tipster of the Week community vote + `epic` badge                          | `aebdfb9`     | delivered |
| S73.7   | Cumulative close (this pass)                                               | _this commit_ | in flight |

Cumulative deliverables (S73.0 → S73.6):

- 6 SQL migrations (`0059`-`0064`), 1 new EF (`totw-cron`)
- 14 Dart models added (XP, levels, follow tier, stand pricing, amplified pick, profile pin, totw week, etc.)
- 9 new Riverpod providers, all `autoDispose` where applicable
- 7 new screens / sheets, 12 new widgets, 1 new route (`/totw`)
- 21 typed RPC error codes mirrored in Dart
- **78 analytics events** (taxonomy stable, locked-step with `analytics_events` CHECK)
- 47 i18n leaves added × 3 locales (en/fr/ar parity 100/100)
- 36 new unit tests, total suite **150 / 150 passing**
- LAW ledger: every loop gated by SECURITY DEFINER + `auth.uid()` check (LAW-26),
  every paid action UPSERT-safe (LAW-22), kickbacks append-only (LAW-23),
  RTL-safe (LAW-27), every CTA covered or hidden (LAW-28),
  ≥1 analytics event per surface (LAW-33)

WC2026 monetization readiness: tipster XP awards + 50 % XP multiplier
during WC2026 mode + amplification + premium follow + TOTW community
vote = the closed dopamine loop ready for the 35-day tournament window.

---

## Sprint S74 — Match detail polish (DELIVERED 2026-05-09)

6 passes shipped, all committed (range `2073bc3..5db5602`). Match-detail
screen reading order: hero score → live ticker → lineups → community
picks → chat preview → IA Analyst → H2H → live stats with xG →
commentary → timeline → info cards. Full audit in
`docs/S74_MATCH_DETAIL_AUDIT.md`.

| Pass  | Mission                                                           | Commit               | Status    |
| ----- | ----------------------------------------------------------------- | -------------------- | --------- |
| S74.1 | Live ticker bar (realtime sub-events: cards, subs, VAR)           | `2073bc3`            | delivered |
| S74.2 | Lineups + formations renderer (7 formations × pitch SVG)          | `2121a21`            | delivered |
| S74.3 | Prediction visualization rail (community split + my-pick overlay) | `748bcde`            | delivered |
| S74.4 | Embedded chat preview (3 messages + CTA)                          | `1eaaa31`            | delivered |
| S74.5 | Stats live tab (xG hero + DB-backed)                              | `5db5602`            | delivered |
| S74.6 | Closing pass (audit + BOOTSTRAP refresh + Android Studio doc)     | `046166c`            | delivered |
| S74.7 | Environment stabilization + match feed contract                   | `48a7e03`..`6277f0e` | delivered |

Cumulative deliverables (S74.1 → S74.7):

- 6 SQL migrations (`0065`-`0070`)
- 4 new Flutter widgets, 1 widget upgrade (`ArenaStatsViz` + xG)
- 3 new Dart models (TickerEvent, MatchLineup, MatchPicksSplit)
- 2 new Riverpod "Effective" providers (stats + events live/static merge)
- 6 new analytics events (taxonomy: 78 → **84**)
- ~32 new i18n leaves × 3 locales (parity 615/615/615)
- 22 new unit tests (suite: 150 → **172 passing**)
- Dev seed (`supabase/seed.sql`) for local testing
- Dev auth bypass (real Supabase session in debug mode)
- Match feed contract aligned with real schema (no more 400s)
- 4 new `[HUMAN-X]` blockers added to register

## Sprint S75 — Notification choreography (PLANNED 2026-05-13 → 2026-05-14)

4 passes. Goal: turn push from a 14-template firehose into a smart
batched, localized, deferred-deeplink-aware system that respects user
focus.

| Pass  | Mission                                                                           |
| ----- | --------------------------------------------------------------------------------- |
| S75.1 | In-app banner system (top-of-screen, swipe-dismiss, 4-second auto-fade)           |
| S75.2 | 14 push templates en/fr/ar parity + smart batching (≤3 / hour outside live games) |
| S75.3 | Granular settings screen (per-domain toggles: predictions, social, marketing)     |
| S75.4 | Deferred deeplink wrapper + `notif.tapped` route resolver (cold-launch safe)      |

## Sprint S76 — Onboarding magic (PLANNED 2026-05-15 → 2026-05-17)

5 passes. Goal: turn the 4-step onboarding into a 90-second, tutorial-
backed first session that lands a `prediction.locked` event before the
user closes the app.

| Pass  | Mission                                                                 |
| ----- | ----------------------------------------------------------------------- |
| S76.1 | Welcome celebration overlay (per-language warmth + first-50-coins drop) |
| S76.2 | Tutorial pick sheet (in-onboarding mock match)                          |
| S76.3 | Empty-state sweep (all 27 known empty states get a CTA + hero icon)     |
| S76.4 | First-win choreography (full-screen overlay, 8s, dismissible)           |
| S76.5 | Closing pass (analytics, gates, CHANGELOG)                              |

## Sprint S77 — Perf + crash safety (PLANNED 2026-05-18 → 2026-05-20)

6 passes. Goal: cold start < 2 s on a $200 Android, zero unhandled
exceptions on the 10-day pre-launch monitor.

| Pass  | Mission                                                                       |
| ----- | ----------------------------------------------------------------------------- |
| S77.1 | Image cache (100 MB ceiling, LRU, `cached_network_image` migration)           |
| S77.2 | List virtualization audit (every horizontal/vertical list confirmed sliver)   |
| S77.3 | Cold-start perf budget (deferred provider warm-up, < 2 s `firstFrame`)        |
| S77.4 | Sentry DSN + breadcrumb taxonomy (every analytics event becomes a breadcrumb) |
| S77.5 | `dio` retry interceptor (3 retries with exp backoff on 5xx + network)         |
| S77.6 | Closing pass (gates, CHANGELOG, perf benchmark report)                        |

## Sprint S78 — Pre-launch QA + Store gate (PLANNED 2026-05-21 → 2026-05-22)

7 passes. Goal: 50-persona QA matrix green, golden-day E2E green, store
submission package locked.

| Pass  | Mission                                                                                              |
| ----- | ---------------------------------------------------------------------------------------------------- |
| S78.1 | 50-persona QA matrix (10 personas × 5 device classes, doc + run)                                     |
| S78.2 | Golden-day E2E (full user journey from signup → first win, recorded)                                 |
| S78.3 | Screenshot capture set (96 images: iPad/iPhone/Android phone/Android tablet × en/fr/ar × 8 surfaces) |
| S78.4 | `store_readiness.dart` test (asserts every store-listing field present)                              |
| S78.5 | Apple App Privacy panel + ATT string final review                                                    |
| S78.6 | Play Data Safety form final review                                                                   |
| S78.7 | Submission package (TestFlight upload + Play internal track)                                         |

---

## Sprint S79 — Marketing & SEO Foundation (PLANNED 2026-05-23 → 2026-05-27)

The "prepare the ground for marketing" pass.

8 passes covering the web companion, share asset factory, App Store
Optimization, Play Store Optimization, Open Graph, structured data,
sitemap depth, and a content/blog scaffold. **Non-negotiable**:
zero impact on the Flutter app — every change ships in `web/`,
`docs/`, or `supabase/functions/og-image/`.

Full 250-point brainstorm + benchmark audit + execution plan in
**`docs/SPRINT_S79_MARKETING_SEO.md`**.

| Pass  | Mission                                                                                                                                  |
| ----- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| S79.1 | Web companion SEO core (Next.js metadata API, Open Graph, Twitter cards, structured data Schema.org `WebApplication` + `Organization`)   |
| S79.2 | Sitemap.xml depth (current → tipsters + leaderboards + match-detail public summaries) + `robots.txt` review + canonical URLs             |
| S79.3 | OG image factory (Edge Function `og-image` rendering per-tipster + per-match social cards on demand)                                     |
| S79.4 | Content scaffold: `/blog`, `/glossary`, `/how-it-works`, `/about`, `/press`, `/jobs` (SEO-friendly Next.js routes with MDX content)      |
| S79.5 | App Store Optimization deep pass (title + subtitle + 100-char keyword field + 4 700-char description + 3 promo text variants × en/fr/ar) |
| S79.6 | Play Store Optimization deep pass (short description × en/fr/ar + 4 000-char long × en/fr/ar + tagline + Data Safety polish)             |
| S79.7 | Marketing analytics (UTM scaffolding, GA4 + Plausible, attribution view in `analytics_events`, retention funnels)                        |
| S79.8 | Press kit + media assets (logo SVG/PNG/EPS, brand colors PDF, founder bio, 1-pager, screenshot grid, brand guidelines page)              |

---

## WC2026 Operational Gates

- `pack_wc_available` -> 2026-06-01
- `xp_multiplier_wc = 2` -> 2026-06-08
- `wc2026_mode = true` -> 2026-06-11
- tournament end target -> `2026-07-19T20:00:00Z`

## Critical-path blocker register

See `BOOTSTRAP.md §7` and `RIVALA_CLAUDE.md §8` for the full 18-blocker
list with `[HUMAN-X]` codes. The S79 pass adds `[HUMAN-R]` (GA4 / Plausible
property setup) and `[HUMAN-S]` (a verified domain for Open Graph
fetches) to the register.
