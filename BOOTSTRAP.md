# RIVALA - Bootstrap Status

Last updated: 2026-04-23
Repo state: S69 repo-truth hardening

This file is not a launch announcement.
It is the current bootstrap and delivery status for the real repo.

## Current state

Rivala is an active monorepo with:

- `393` tracked files (verified by `git ls-files` during S70 Pass A)
- `229` Flutter tracked files under `app/`
- `137` Dart files under `app/lib`
- `38` Flutter screen files (`*_screen.dart`)
- `49` SQL migrations
- `13` Supabase Edge Functions plus `_shared`
- `8` App Router entries under `web/src/app`
- CI pins Flutter `3.41.0`; `pubspec.yaml` tolerates Dart SDK `>=3.4.0 <4.0.0`

The repository is usable for ongoing product work, but it is not launch-ready yet.

## What is already in place

- Flutter mobile app in `app/`
- Next.js public web companion in `web/`
- Supabase backend-as-code in `supabase/`
- shared design tokens in `shared/tokens.json`
- CI workflows on `main`
- AR / FR / EN localization assets
- public legal pages:
  - `/privacy`
  - `/terms`
  - `/support`

## What is still blocking launch

- mobile IAP is not wired to real Apple / Google purchase flows yet
- wallet / coin transaction history UI is still missing
- release proof for Android and iOS is still missing
- several repo-truth docs had drifted and need to be kept in sync with code

## Runtime notes

- source repo: `C:\\Users\\Anouar Ohsain\\Rivala`
- Flutter runtime copy used in some validation passes: `C:\\Rivala\\app`
- reason: Windows paths with spaces previously broke parts of the Flutter toolchain and native hook execution

## Source of truth order

When documents disagree:

1. committed code and migrations
2. `RIVALA_CLAUDE.md`
3. `docs/SPRINT.md`
4. `docs/TODO.md`
5. older historical reports

Any file claiming "released", "launch ready", or "production ready" without fresh validation in the same pass should be treated as stale.
