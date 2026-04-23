# RIVALA ROADMAP

Last updated: 2026-04-23 (S70 Pass A reconciliation — delivery statuses corrected)

## Sprint S67 — Public web + release pipeline (DELIVERED 2026-04-21)

- public web credibility surface shipped: landing, privacy, terms, support
- `docs/STORE_SUBMISSION_RC1.md` shipped
- app icon master + iOS/Android/web icon sets refreshed from the master
- several `RepaintBoundary` isolations + `withValues(alpha: ...)` migration

## Sprint S68 — Critical Corrections (DELIVERED 2026-04-22)

Goal: stabilize launch blockers and restore repo-truth coherence.

| Mission | Priority | Status | Goal |
| --- | --- | --- | --- |
| M0 | P0 | delivered | docs cleanup and sync |
| M1 | P0 | delivered | iOS bundle ID set to `app.rivala.mobile` |
| M2 | P0 | delivered (keystore loader in `build.gradle.kts`) | Android release signing — keystore.properties lookup in place; **release keystore proof still required in S71** |
| M3 | P0 | delivered | widget test repair |
| M4 | P0 | delivered | `submit-prediction` rate limiting (20 picks / hour) |
| M5 | P0 | partial | Apple Sign In — `sign_in_with_apple ^6.1.2` in `pubspec.yaml`; **end-to-end Flutter usage not yet verified** |
| M6 | P1 | delivered | French translation completion |
| M7 | P1 | delivered | Arabic translation completion |
| M8 | P1 | delivered | `recent_form` persistence |
| M9 | P1 | delivered | mission double-claim guard |
| M10 | P2 | delivered | `divisionColor('icon')` fix |

## Sprint S69 — Conversion Features (PARTIALLY DELIVERED 2026-04-23)

| Mission | Status | Notes |
| --- | --- | --- |
| M11 Prediction History screen | delivered | routed at `/profile/picks`, copy localized |
| M12 Premium Membership screen and IAP | **NOT delivered** | `in_app_purchase ^3.2.0` dep present, **zero imports in `app/lib`** |
| M13 DB index migration for critical queries | delivered | `0048_indexes.sql` |
| M14 MENA-first onboarding pass | partial | onboarding start locale set to `en` for Apple review clarity (see commit `9e61f03`); MENA-country default and club search UX still to polish |
| M15 Wallet view with transaction history | **NOT delivered** | no `coin_transactions` / `/wallet` references in `app/lib` |

## Sprint S70 — Android build + runtime + Edge hardening (IN FLIGHT)

See `docs/CHANGELOG.md` S70 block for commits landed.

- Android debug build repaired on Windows (namespace, SDK 36, Kotlin plugin alignment)
- release startup requires Supabase dart-defines (no silent local fallback)
- FCM and sound services tolerate missing Firebase/assets during local dev
- defensive router redirects on detail routes dependent on `state.extra`
- cron/admin Edge Functions gated behind service-role / founder auth
- `submit-prediction` ordering corrected (boosters consumed after durable writes)
- Pass A doc reconciliation (this pass): file counts, sprint narrative, Flutter version, stale-doc annotation

## Sprint S71 — Conversion + store readiness (NEXT)

- M16 Post-prediction share card
- M17 Coin balance across all core app bars (complement to what already ships on missions / tipsters / leaderboard)
- M18 Notification bell badge polish (already shipped in S69 — promote to "polish" only)
- M19 Leaderboard podium motion pass
- M20 Dynamic referral code
- **M21 Android `POST_NOTIFICATIONS` permission + runtime request flow** (new — launch blocker for API 33+)
- **M22 iOS ATT string rewrite** (new — launch blocker; copy currently claims "ads" without an ad SDK)
- **M23 Prediction error codes + client-side i18n** (new — replace hardcoded FR error strings from `submit-prediction`)
- **M24 Wallet screen over `coin_transactions` ledger** (carry-over from S69 M15)
- **M25 Real Apple/Google IAP wiring + server-side receipt verification Edge Function** (carry-over from S69 M12)

## Sprint S72 — Store submission + launch

- screenshot capture set (all required device sizes, FR/AR/EN)
- final store listing docs (Apple + Google)
- TestFlight beta wave
- Play internal testing
- public launch + WC2026 flag sequence

## WC2026 Operational Gates

- `pack_wc_available` -> 2026-06-01
- `xp_multiplier_wc = 2` -> 2026-06-08
- `wc2026_mode = true` -> 2026-06-11
- tournament end target -> `2026-07-19T20:00:00Z`

