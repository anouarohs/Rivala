# Rivala TODO

Last updated: 2026-04-24

This file tracks current remaining work only.

## Done recently

- S70 Pass D.2 server-side IAP verification: new `verify-receipt` Edge Function at `supabase/functions/verify-receipt/index.ts` that authenticates the user via JWT, verifies receipts with the platform store APIs (Apple ASS API v2 using ES256 JWT signed with P8 private key; Google Play Developer API using RS256 service-account assertion → OAuth2), enforces product-id match between store and claimed SKU, and calls the new `credit_iap_purchase_v1` SECURITY DEFINER RPC (`supabase/migrations/0050_credit_iap_purchase.sql`) which atomically credits `profiles.coins_balance` + appends a `coin_transactions` ledger row (reason='iap_purchase') + flips `purchases.status='completed'`. Idempotency inherits from the existing `purchases.transaction_id UNIQUE NOT NULL` constraint (LAW-12) — a replayed transaction_id short-circuits and returns `already_processed=true` with the current balance. Two new shared helpers `_shared/apple-verify.ts` and `_shared/google-verify.ts`. `[functions.verify-receipt] verify_jwt = true` wired in `supabase/config.toml`. 12 client-facing error codes added to `errors.iap.*` in en/fr/ar (all 3 locales parity-verified). Documented end-to-end in `docs/API_CONTRACTS.md` including request/response shapes, 34-code error table, and 7 required env vars. Client wiring (Flutter `in_app_purchase` integration) is D.3 scope and tracked below
- S70 Pass C ar.json mojibake full re-encoding: `app/assets/translations/ar.json` was triple-encoded (proper UTF-8 → interpreted as CP1252 → interpreted as CP1252 a second time → re-saved as UTF-8), producing 5,872 mojibake markers (`Ã˜`, `Ã™`, `Â`, etc.) across 246 of 322 leaf strings; users saw `Ã˜Â§Ã™â€žÃ˜Â±Ã˜Â¦Ã™Å Ã˜Â³Ã™Å Ã˜Â©` where `الرئيسية` was expected. Fixed via `ftfy` round-trip, preserving the proper-UTF-8 `errors.prediction.*` (B.3) and `wallet.*` (B.4) blocks as-is; `common.error_generic` (the B.3 / B.4 localized fallback) was ALSO mojibake and is now proper Arabic (`حدث خطأ ما. حاول مرة أخرى.`). Result: 0 residual mojibake markers, Arabic char count rose from 846 → 4,466, all 322 keys preserved, file reformatted to `indent=2` / `ensure_ascii=False`. Visual sanity pass on 20 high-traffic strings (app title, nav, home hero, auth welcome, store title, wheel title, missions title) reads naturally in Arabic. Full `flutter analyze --no-pub` green. **Native-speaker tone review before MENA launch pilot is still outstanding and tracked below**
- S70 Pass B.4 wallet screen scaffold: read-only `coin_transactions` viewer at `/profile/wallet`; `CoinTransaction` model (`app/lib/core/models/coin_transaction.dart`); `WalletRepository` + `recentCoinTransactionsProvider` (`app/lib/features/wallet/data/wallet_repository.dart`); `WalletScreen` with balance header reusing global `coinBalanceProvider`, transaction list (limit 50), empty/loading/error states with CTAs, localized reason labels for the 19 `coin_tx_reason` enum values (`signup_bonus`, `daily_login`, `prediction_win`, `pick_stake`, `pick_refund`, `quiz_reward`, `mission_reward`, `referral_reward`, `iap_purchase`, `stand_purchase`, `badge_purchase`, `booster_purchase`, `pin_purchase`, `cosmetic_purchase`, `admin_adjust`, `iap_refund`, `streak_bonus`, `buy_shield`, `booster_open`), per-reason material icon map, coin disclaimer footer; `WALLET` tile added to profile action list between PREDICTION HISTORY and AVATAR SHOP; route registered as `/profile/wallet` sub-route; `wallet.*` block with 10 UI strings + 19 reason keys added to `en/fr/ar.json` with cross-locale parity verified; RLS-gated via existing `coin_transactions` policies (no migrations touched); `flutter analyze --no-pub` on all touched files returns `No issues found!`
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

- [x] ~~wire real mobile IAP for Apple and Google (`in_app_purchase` dep present but zero imports in `app/lib`)~~ — server side shipped in S70 Pass D.2 (`verify-receipt` EF + `credit_iap_purchase_v1` RPC); client side shipped in S70 Pass D.3 (`IapService` + Riverpod provider + `IapRepository` + `coinPacksProvider` + `StoreScreen` rewired off the hardcoded pack list + `PurchaseOverlay` lifecycle UI + `_RestoreFooter` + Android `com.android.vending.BILLING` permission + 12-bucket `IapException.localizedMessage()` mapping). Sandbox E2E with real TestFlight + Play internal-testing receipts is still required (see env-vars + sandbox-verification follow-ups below)
- [x] ~~validate receipt / purchase credit flow server-side (new Edge Function required)~~ — shipped in S70 Pass D.2; `verify-receipt` EF + `credit_iap_purchase_v1` RPC. **Manual verification with real sandbox receipts (TestFlight / Google internal testing track) is still outstanding and MUST precede any store submission** — see launch blockers below
- [x] ~~add Android `POST_NOTIFICATIONS` permission + runtime request (API 33+)~~ — shipped in S70 Pass B.1; manual device verification on API 33+ still outstanding
- [ ] manual verification of POST_NOTIFICATIONS prompt + grant state on a real Android 13+ device (emulator verification optional)
- [ ] handle `denied` / `notDetermined` / `provisional` branches in `NotificationService.initialize()` (currently only `authorized` sets up listeners — denied users get no in-app re-prompt path)
- [x] ~~rewrite iOS `NSUserTrackingUsageDescription` copy to match actual app behaviour (no ad SDK in repo)~~ — shipped in S70 Pass B.2; the key was **removed** rather than rewritten because the app never calls `ATTrackingManager.requestTrackingAuthorization()`, links no ad SDK, and reads no IDFA. Keeping an ATT string when no tracking occurs is an App Review 5.1.1 risk
- [ ] **adjacent finding (B.2)**: three other iOS `NS*UsageDescription` keys describe capabilities the app does not actually exercise — `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSLocationWhenInUseUsageDescription`. App Review 5.1.1 will flag unused permissions. Options: (a) remove all three until features that genuinely use them ship; (b) keep them as placeholders for near-term avatar-from-camera / avatar-from-library / location-based leaderboard features. Decide in a dedicated pass
- [ ] when any analytics SDK that may touch IDFA is added later (Firebase Analytics, PostHog iOS, etc.), re-add `NSUserTrackingUsageDescription` with honest copy **and** declare matching App Privacy tracking data categories
- [ ] produce Android release keystore proof and iOS provisioning/archive proof
- [ ] verify rivala.app domain registration + DNS live before store submission
- [ ] **adjacent follow-up (D.2)**: provision + seed the 7 `verify-receipt` env vars in the Supabase project (`APPLE_PRIVATE_KEY_P8`, `APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_BUNDLE_ID`, `APPLE_STORE_ENV`, `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`). Without these, the EF returns `APPLE_CONFIG_MISSING` / `GOOGLE_CONFIG_MISSING` (500). Document the exact Apple/Google console paths + rotation cadence in `docs/LAUNCH_CHECKLIST.md`
- [ ] **adjacent follow-up (D.2)**: end-to-end sandbox verification of `verify-receipt` with a real TestFlight IAP purchase AND a real Google Play internal-testing IAP purchase. Proof artifact: server logs showing `[verify-receipt] already_processed=false coins_credited=N balance_after=…` plus a matching `purchases.status='completed'` row and a `coin_transactions` row with `reason='iap_purchase'`. MUST happen before any store submission
- [ ] **adjacent follow-up (D.2)**: idempotency soak test — replay the same `transaction_id` 5× and confirm only one credit lands (expect `already_processed=true` on replays 2–5). Can be scripted against the staging EF once env vars are seeded

### P1 — trust + coherence

- [x] ~~ship wallet screen with `coin_transactions` history (no `app/lib` consumer today)~~ — shipped in S70 Pass B.4; read-only scaffold at `/profile/wallet` with 50-row limit, localized reason labels for all 19 `coin_tx_reason` enum values, RLS-backed by existing policies. Cursor-based pagination tracked as follow-up below
- [ ] cursor-based pagination for `/profile/wallet` (currently fetches newest 50 only; `WalletRepository.getRecentTransactions` takes `limit` but no `before_id` / `before_created_at` cursor)
- [x] ~~replace hardcoded French error strings in `submit-prediction` with stable error codes + client-side i18n~~ — shipped in S70 Pass B.3; `errorCodeResponse` envelope + `PredictionException.localizedMessage()` + 19 keys × 3 locales
- [x] ~~**CRITICAL launch blocker (adjacent, found during B.3)**: `app/assets/translations/ar.json` is **entirely mojibake** outside the `errors.prediction` and `wallet` blocks — every other Arabic value is UTF-8 bytes that were interpreted as Windows-1252 and re-saved as UTF-8 (classic double-encoding, e.g. `Ã˜Â§Ã™â€ž` where `الـ` is expected). Arabic-speaking users — the primary MENA audience — see garbage across the **entire app** (home, predict, profile, leaderboard, etc.). Scope: ≈340 lines of ar.json, full human QA pass with a native Arabic speaker, single commit. Must ship before any MENA launch pilot~~ — MECHANICALLY shipped in S70 Pass C: 246 leaves re-encoded via ftfy round-trip, 0 residual mojibake markers, all 322 keys preserved
- [ ] **native-speaker tone + cultural-fit QA on `ar.json`** — Pass C fixed encoding mechanically, not translation quality. Some machine-fixed strings (e.g. `أقفل اختياري` for "Lock my pick", `عجلة المنافس` for "Wheel of Rivalry") need a native Arabic speaker to confirm tone matches the brand voice (competitive, gen-Z, MENA football culture). Must be done before any MENA launch pilot
- [ ] **adjacent finding (B.3 recon)**: `supabase/functions/shootout-engine/index.ts` still contains 6 hardcoded French user-facing strings (`"Zone de tir invalide"`, `"Coins insuffisants"`, `"Échec du débit des coins"`, `"Erreur interne"`, etc. via `errorResponse(…, status)`); `supabase/functions/wheel-engine/index.ts` contains 5 more (`"Coins insuffisants pour relancer la roue"`, `"Erreur de vérification d'éligibilité"`, etc.). Apply the same `errorCodeResponse` + `errors.shootout.*` / `errors.wheel.*` i18n migration pattern as B.3. (Note: the original TODO entry named `settle-predictions` as an offender — that file only ships a **single** English `errorResponse("Method not allowed")` and is not the offender; correcting the attribution here.)
- [x] ~~**adjacent finding (B.4 i18n parity)**: `app/assets/translations/en.json` contains a flat top-level key `"app.tagline"` while `fr.json` and `ar.json` use a nested `"app": { "tagline": "…" }` structure~~ — VERIFIED S74.7: all 3 locales use nested `app: { tagline }` structure. easy_localization resolves correctly. TODO was stale.
- [x] ~~**adjacent finding (B.4)**: profile action tile labels (`PROFILE SETTINGS`, `PREDICTION HISTORY`, `WALLET`, `AVATAR SHOP`, `STATS`, etc.) in `app/lib/features/profile/presentation/screens/profile_screen.dart` are hardcoded English uppercase strings, not i18n keys. `tr()`-ify in a dedicated pass so FR/AR users see localized labels~~ — VERIFIED S74.7: all tiles already use `.tr()` keys (`profile.tiles.wallet`, `profile.tiles.history`, etc.). TODO was stale.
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
