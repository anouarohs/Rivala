# Rivala TODO

Last updated: 2026-04-24

This file tracks current remaining work only.

## Done recently

- S70 Pass B.1 Android push notifications: `POST_NOTIFICATIONS` permission declared in `AndroidManifest.xml`; `NotificationService.initialize()` now wired into `_MainAppShellState.initState()` via post-frame callback (previously never called — FCM token registration was non-functional); idempotent init (`??=` subscription guards); targeted `flutter analyze --no-pub` on router + notification service returned `No issues found!`
- S70 Pass A doc reconciliation: file counts recounted via `git ls-files`, sprint narrative promoted S69→S70, Flutter version synced with CI pin (`3.41.0`), `docs/SPRINT_V2.md` annotated as stale, `.codex/AGENTS.md` dangling `§1.4` reference corrected, `docs/ROADMAP.md` delivery statuses updated
- S70 stabilization: Android debug build repaired on Windows, release startup requires `SUPABASE_URL` / `SUPABASE_ANON_KEY` dart-defines, FCM/sound services tolerant of missing assets, defensive router redirects, Edge Functions cron/admin auth via `requireInternalOrAdmin`, `submit-prediction` ordering corrected
- prediction history screen shipped and routed
- notifications center and unread badge shipped
- coin balance chip surfaced across multiple app bars
- `recent_form` migration shipped
- targeted performance indexes shipped
- WC2026 XP multiplier wired in settlement
- repo-truth drift corrected in bootstrap and sprint docs
- `coins_balance` client reads and onboarding seed corrected in the current pass
- active runtime Supabase wallet/referral/reward RPCs normalized on `coins_balance`
- repo map refreshed with routes, providers, hooks, links, and full tracked file index

## Must finish before delivery

### P0 — launch blockers

- [ ] wire real mobile IAP for Apple and Google (`in_app_purchase` dep present but zero imports in `app/lib`)
- [ ] validate receipt / purchase credit flow server-side (new Edge Function required)
- [x] ~~add Android `POST_NOTIFICATIONS` permission + runtime request (API 33+)~~ — shipped in S70 Pass B.1; manual device verification on API 33+ still outstanding
- [ ] manual verification of POST_NOTIFICATIONS prompt + grant state on a real Android 13+ device (emulator verification optional)
- [ ] handle `denied` / `notDetermined` / `provisional` branches in `NotificationService.initialize()` (currently only `authorized` sets up listeners — denied users get no in-app re-prompt path)
- [ ] rewrite iOS `NSUserTrackingUsageDescription` copy to match actual app behaviour (no ad SDK in repo)
- [ ] produce Android release keystore proof and iOS provisioning/archive proof
- [ ] verify rivala.app domain registration + DNS live before store submission

### P1 — trust + coherence

- [ ] ship wallet screen with `coin_transactions` history (no `app/lib` consumer today)
- [ ] replace hardcoded French error strings in `submit-prediction` with stable error codes + client-side i18n
- [ ] finish Apple Sign In end-to-end (dep is in pubspec, usage not verified in `login_screen.dart`)
- [ ] verify store metadata and IAP catalog in external consoles
- [ ] ship report/block UI + moderation acknowledgement path for UGC surfaces (Apple 1.2 / Play UGC)
- [ ] complete Data Safety form + App Store privacy nutrition label

### P2

- [ ] clean remaining dynamic profile joins
- [ ] review historical archived docs for stale guidance (`docs/SPRINT_V2.md` now annotated; `docs/runtime/` unchanged)
- [ ] keep repo map refreshed after structural changes
- [ ] populate `shared/brand/` with the `logo.svg` / `logo-mono.svg` referenced by `docs/BRAND.md`, or retire those references

## Validation gates

- [ ] `flutter analyze` stays green after the current pass
- [ ] translation JSON files remain valid after BOM cleanup and key additions
- [ ] no stale `profiles.coins` reads or writes remain in active Flutter or active Supabase runtime paths
- [ ] public web still builds after doc/code cleanup

## Commit discipline

- [ ] commit each coherent block separately
- [ ] update docs in the same cycle as code truth changes
