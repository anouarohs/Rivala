# Sprint Status

Last updated: 2026-04-23
Current sprint: S70 - Android build + runtime + Edge hardening (Pass A doc reconciliation in flight)

This file tracks the current delivery state.
Historical sprint logs belong in the changelog or archived reports, not here.

## Verified baseline (S70 Pass A recount)

- tracked files: `393`
- Flutter tracked files under `app/`: `229`
- Dart files under `app/lib`: `137`
- Flutter screen classes: `38`
- web tracked files: `19`
- Supabase tracked files: `69`
- docs tracked files: `16`
- migrations: `49`
- Edge Functions: `13` plus `_shared`
- web App Router entries: `8`

## S70 delivered (this sprint)

- Android debug builds repaired on Windows (namespace, SDK 36, Kotlin plugin alignment, local `PUB_CACHE` in the safe Flutter wrapper)
- release startup hardened: release builds require `SUPABASE_URL` and `SUPABASE_ANON_KEY` `--dart-define`; no silent local fallback
- FCM and sound services tolerate missing Firebase/assets during local development
- defensive router redirects on detail routes that rely on `state.extra`
- Edge Functions cron/admin surfaces now require service-role/founder via `requireInternalOrAdmin`
- `submit-prediction` ordering corrected: boosters are only consumed after debit, prediction, and ledger writes are durable
- all non-webhook functions declared with `verify_jwt = true` in `supabase/config.toml` (`stripe-webhook` intentionally uses signature verification instead)

## S69 delivered or verified (already in main)

- prediction history screen routed at `/profile/picks`
- notification center at `/notifications`
- unread notification badge provider
- coin balance chip surfaced on missions, tipsters, leaderboard
- `0047_recent_form.sql` and `0048_indexes.sql` shipped
- WC2026 XP multiplier read in `settle-predictions`
- active Flutter client wallet reads aligned to `profiles.coins_balance`
- onboarding profile seed aligned to `coins_balance`
- missions screen WC flag aligned to `wc2026_mode`
- prediction history screen copy localized; `fr.json` rewritten without BOM
- stale trading SQL in `0045_launch_gate_controls.sql` aligned to `coins_balance`
- `0049_repo_truth_hardening.sql` normalizes active store, rewards, pack, and referral RPCs on `coins_balance`
- legacy WC2026 flag aliases canonicalized to `wc2026_mode` / `xp_multiplier_wc`
- shared motion isolation improved with additional `RepaintBoundary` usage

## S70 Pass A doc reconciliation (this pass)

- file-count drift corrected across `RIVALA_CLAUDE.md`, `BOOTSTRAP.md`, `docs/SPRINT.md`, `docs/REPO_MAP.md`
- Flutter version truth synced: README + `.ai-context.json` aligned with CI pin `3.41.0`
- sprint narrative corrected: S70 is the current active sprint (S69 closed; CHANGELOG already reflects the S70 block)
- `docs/SPRINT_V2.md` annotated as stale (historic P16-FIX artifact)
- `.codex/AGENTS.md` dangling reference to `RIVALA_CLAUDE.md section 1.4` fixed
- `docs/ROADMAP.md` updated so delivered sprints are marked delivered instead of planned

## Still open (carried into S71 unless accelerated)

### P0 — launch blockers

- real Apple / Google IAP wiring in Flutter (dep present, zero code usage in `app/lib`)
- Android release signing keystore proof (local only, not in repo)
- iOS release build proof (TestFlight upload)
- Android `POST_NOTIFICATIONS` permission + runtime request flow (API 33+)
- iOS ATT string in `Info.plist` claims "ads" — either add a real ad flow or rewrite copy to match actual behavior

### P1 — conversion/trust gaps

- wallet / `coin_transactions` history screen is still missing
- premium membership flow is still incomplete
- `submit-prediction` returns hardcoded French error strings — not localized for AR/EN users
- Data Safety and App Store privacy nutrition not completed
- UGC moderation: report/block end-to-end not proven in `app/lib` surfaces

### P2

- referral/profile surfaces still rely on dynamic profile joins
- some historical docs under `docs/runtime/` remain archival rather than current truth
- `shared/brand/` directory is empty — `docs/BRAND.md` references to `logo.svg`/`logo-mono.svg` need assets or the refs should be updated

## Immediate next block

1. Pass B — launch-blocker triage (Android POST_NOTIFICATIONS, iOS ATT string, prediction error codes, wallet route stub)
2. Pass C — mobile experience coherence
3. Pass D — wallet + IAP scaffolding
4. continue releasing per S71 Store Submission plan in `docs/ROADMAP.md`

## Validation snapshot

- source of truth branch: `main`
- CI workflows target `main` on `flutter-ci`, `nextjs-ci`, `supabase-ci`
- current public web surface: `/`, `/boost`, `/privacy`, `/terms`, `/support`, `/api/checkout`
- domain `rivala.app` is referenced by web build env (`NEXT_PUBLIC_APP_URL` in `nextjs-ci.yml`) and by deep-link intent filters in `AndroidManifest.xml`; public DNS is not yet proved
