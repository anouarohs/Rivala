# Rivala TODO

Last updated: 2026-04-24

This file tracks current remaining work only.

## Done recently

- S70 Pass B.3 submit-prediction error codes: replaced all 19 hardcoded French strings in `supabase/functions/submit-prediction/index.ts` with stable `errorCodeResponse(code, status, details?)` envelope (`{ error: { code: "SCREAMING_SNAKE", details?: {...} } }`); added `errorCodeResponse` helper to `supabase/functions/_shared/cors.ts`; restructured `validatePickValue` to return `PickValueValidationError | null` instead of a French string; evolved `PredictionException` in `app/lib/features/predict/data/prediction_repository.dart` to `code` + `details` + `rawMessage` + `localizedMessage()` with `errors.prediction.$code` i18n key lookup; added matching `errors.prediction.*` blocks in `en.json`, `fr.json`, and **proper UTF-8** `ar.json` (19 keys each, verified cross-locale parity); `flutter analyze --no-pub` on repository returns `No issues found!`
- S70 Pass B.2 iOS ATT: removed `NSUserTrackingUsageDescription` from `app/ios/Runner/Info.plist`; confirmed by grep that no ad SDK, no `ATTrackingManager` call, no IDFA reader exists in the whole repo; added explanatory XML comment in Info.plist documenting why the key was removed and when to re-add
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
- [x] ~~rewrite iOS `NSUserTrackingUsageDescription` copy to match actual app behaviour (no ad SDK in repo)~~ — shipped in S70 Pass B.2; the key was **removed** rather than rewritten because the app never calls `ATTrackingManager.requestTrackingAuthorization()`, links no ad SDK, and reads no IDFA. Keeping an ATT string when no tracking occurs is an App Review 5.1.1 risk
- [ ] **adjacent finding (B.2)**: three other iOS `NS*UsageDescription` keys describe capabilities the app does not actually exercise — `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription`. App Review 5.1.1 will flag unused permissions. Options: (a) remove all three until features that genuinely use them ship; (b) keep them as placeholders for near-term avatar-from-camera / avatar-from-library / location-based leaderboard features. Decide in a dedicated pass
- [ ] when any analytics SDK that may touch IDFA is added later (Firebase Analytics, PostHog iOS, etc.), re-add `NSUserTrackingUsageDescription` with honest copy **and** declare matching App Privacy tracking data categories
- [ ] produce Android release keystore proof and iOS provisioning/archive proof
- [ ] verify rivala.app domain registration + DNS live before store submission

### P1 — trust + coherence

- [ ] ship wallet screen with `coin_transactions` history (no `app/lib` consumer today)
- [x] ~~replace hardcoded French error strings in `submit-prediction` with stable error codes + client-side i18n~~ — shipped in S70 Pass B.3; `errorCodeResponse` envelope + `PredictionException.localizedMessage()` + 19 keys × 3 locales
- [ ] **CRITICAL launch blocker (adjacent, found during B.3)**: `app/assets/translations/ar.json` is **entirely mojibake** outside the new `errors.prediction` block — every existing Arabic value is UTF-8 bytes that were interpreted as Windows-1252 and re-saved as UTF-8 (classic double-encoding, e.g. `Ã˜Â§Ã™â€ž` where `الـ` is expected). Arabic-speaking users — the primary MENA audience — see garbage across the **entire app** (home, predict, profile, leaderboard, etc.). Scope: ≈340 lines of ar.json, full human QA pass with a native Arabic speaker, single commit. Must ship before any MENA launch pilot
- [ ] audit `supabase/functions/settle-predictions/index.ts` and other Edge Functions for the same hardcoded French pattern — submit-prediction was not the only offender when Pass A tagged this as P1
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
