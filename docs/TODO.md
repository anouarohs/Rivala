# Rivala TODO

Last updated: 2026-04-23

This file tracks current remaining work only.

## Done recently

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

### P0

- [ ] wire real mobile IAP for Apple and Google
- [ ] validate receipt / purchase credit flow server-side

### P1

- [ ] ship wallet screen with `coin_transactions` history
- [ ] produce Android and iOS release build proof
- [ ] finish remaining launch docs cleanup
- [ ] verify store metadata and IAP catalog in external consoles

### P2

- [ ] clean remaining dynamic profile joins
- [ ] review historical archived docs for stale guidance
- [ ] keep repo map refreshed after structural changes

## Validation gates

- [ ] `flutter analyze` stays green after the current pass
- [ ] translation JSON files remain valid after BOM cleanup and key additions
- [ ] no stale `profiles.coins` reads or writes remain in active Flutter or active Supabase runtime paths
- [ ] public web still builds after doc/code cleanup

## Commit discipline

- [ ] commit each coherent block separately
- [ ] update docs in the same cycle as code truth changes
