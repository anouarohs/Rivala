# RIVALA_CLAUDE.md

Repo-truth operating guide for Rivala.

Last updated: 2026-04-23
Status owner: Codex / repo-truth mode

If this file disagrees with committed code or migrations, the codebase wins and this file must be updated in the same work cycle.

## 1. Current truth

### 1.1 Repository and runtime

- source repo: `C:\\Users\\Anouar Ohsain\\Rivala`
- Flutter runtime copy sometimes used for validation: `C:\\Rivala\\app`
- reason: Windows paths with spaces previously broke parts of the Flutter toolchain

### 1.2 Repo snapshot

Counts verified by `git ls-files` during the S70 Pass A reconciliation.

- tracked files: `393`
- Flutter tracked files (`app/`): `229`
- Dart files in `app/lib`: `137`
- Flutter screen classes (`*_screen.dart`): `38`
- web tracked files: `19`
- Supabase tracked files: `69`
- docs tracked files: `16`
- migrations: `49`
- Edge Functions: `13` plus `_shared`
- web App Router entries: `8`
- Flutter runtime pinned in CI: `3.41.0` (see `.github/workflows/flutter-ci.yml`); `pubspec.yaml` tolerates Dart SDK `>=3.4.0 <4.0.0`

### 1.3 Product state

Rivala is not launch-ready yet.

What is verified:

- public landing/legal/support web surfaces exist
- notification center exists
- prediction history screen exists
- `recent_form` is persisted in schema and updated by settlement
- `coins_balance` is the repo-truth wallet column
- WC2026 XP multiplier is read in settlement

What is still open:

- real mobile IAP
- wallet / transaction history UI
- release proof for Android and iOS

Any document claiming "released", "launch ready", or "production ready" without fresh validation in the same pass is stale.

## 2. Non-negotiable repo truths

- wallet column: `profiles.coins_balance`
- recent form column: `profiles.recent_form`
- current branch target for CI: `main`
- public web pages:
  - `/`
  - `/boost`
  - `/privacy`
  - `/terms`
  - `/support`
- current profile history route: `/profile/picks`

## 3. Key open priorities

1. wire real Apple / Google IAP
2. ship wallet transaction history
3. keep docs aligned with code after every pass
4. prove release builds before any submission claim

## 4. Source of truth order

1. committed code and migrations
2. this file
3. `docs/SPRINT.md`
4. `docs/TODO.md`
5. older reports and archived runtime notes
