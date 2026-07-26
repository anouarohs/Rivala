# P01 — POWER REBRAND · Acceptance

**Commit**: `9bb617b`
**Date**: 2026-05-23
**Duration**: ~45min (delta on existing work)

## What shipped

- Deleted `app/lib/core/services/farming_service.dart` (51 farming refs)
- Deleted `app/lib/shared/dopamine/home_farm_chip.dart` (19 farming refs)
- Cleaned 2 residual comment refs in power_service.dart + home_power_chip.dart
- Created `supabase/functions/claim-power-slot/index.ts` (auth-gated EF proxy)
- Committed master CTO prompt + QUICK_START to `docs/`
- Committed audit scripts (`scripts/i18n_audit.py` + `scripts/rls_audit.sql`)

## Acceptance criteria

- [x] `git grep farming app/lib` = 0 hits (was 73)
- [x] farming_service.dart DELETED
- [x] home_farm_chip.dart DELETED
- [x] EF claim-power-slot/index.ts created
- [x] Migration 0117 already applied (claim_power_slot RPC live, tested)
- [x] HomePowerChip renders on Home with countdown (verified live)
- [x] i18n power.\* keys in EN/FR/AR (919 keys parity 100%)
- [x] flutter analyze = 0 errors
- [x] Master prompt committed for session continuity

## Already shipped (prior commits)

- Migration 0117 with claim_power_slot RPC (commit 41d23f7)
- HomePowerChip widget with 3-slot dots + countdown (commit 912f2bc)
- Countdown fix server-anchored (commit e261dbc)
- power_triple badge in registry (commit 1ed505b)

## Known issues (deferred)

- Slot windows are cooldown-based (8h from last claim) not time-of-day-based (00-08/08-16/16-24). Master prompt spec prefers time-based. Decision: keep cooldown-based for v1.0.0 (simpler, timezone-agnostic, no edge cases at midnight). Revisit v1.1 if retention data suggests time-based is better.
- AdMob rewarded ad not yet wired in widget (P09 scope)
- sound power_charge.mp3 not yet sourced (P05/P06 scope)

## Next

P02 (Dev Seed) already shipped in commit 41d23f7. Proceed to P03 (Empty States).
