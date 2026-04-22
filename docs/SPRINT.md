# Sprint Status

Last updated: 2026-04-23
Current sprint: S69 - Repo Truth Hardening

This file tracks the current delivery state.
Historical sprint logs belong in the changelog or archived reports, not here.

## Verified baseline

- tracked files: `395`
- Flutter files under `app/`: `233`
- Dart files under `app/lib`: `137`
- migrations: `49`
- Edge Functions: `13`
- web App Router entries: `8`

## S69 delivered or verified

- prediction history screen exists and is routed at `/profile/picks`
- notification center exists at `/notifications`
- unread notification badge provider exists
- coin balance chip is already surfaced on:
  - missions
  - tipsters
  - leaderboard
- `0047_recent_form.sql` exists
- `0048_indexes.sql` exists
- WC2026 XP multiplier is read in `settle-predictions`
- shared motion isolation improved with additional `RepaintBoundary` usage

## S69 issues closed in the current pass

- client wallet reads aligned to `profiles.coins_balance`
- onboarding profile seed aligned to `coins_balance`
- missions screen WC flag aligned to `wc2026_mode`
- prediction history screen user copy localized
- French translation file rewritten without BOM during this pass
- stale trading SQL in `0045_launch_gate_controls.sql` aligned to `coins_balance`
- active daily rewards, store, pack opening, and referral SQL normalized on `coins_balance` in `0049_repo_truth_hardening.sql`
- legacy WC2026 flag aliases normalized to `wc2026_mode` / `xp_multiplier_wc`

## Still open after this pass

### P0

- real Apple / Google IAP flow is still not wired in Flutter

### P1

- wallet / coin transaction history screen is still missing
- premium membership flow is still incomplete
- docs must continue to be kept in sync whenever code truth changes

### P2

- referral/profile surfaces still rely on dynamic profile joins and need cleanup
- some historical docs under `docs/runtime/` remain archival rather than current truth

## Immediate next block

1. finish real IAP wiring
2. ship wallet transaction history
3. validate release builds
4. keep docs and repo map in sync with code

## Validation snapshot

- source of truth branch: `main`
- CI workflows target `main`
- current public web surface includes:
  - landing page
  - boost page
  - privacy
  - terms
  - support
