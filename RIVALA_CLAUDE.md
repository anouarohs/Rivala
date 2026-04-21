# RIVALA_CLAUDE.md

Repo-truth operating guide for Rivala.

Last updated: 2026-04-21
Status owner: Codex / repo-truth mode

If this file disagrees with the codebase, the codebase wins and this file must be updated in the same work cycle.

---

## 1. Current Truth

### 1.1 Repositories and runtime

- Source repo: `C:\Users\Anouar Ohsain\Rivala`
- Flutter runtime copy: `C:\Rivala\app`
- Reason for runtime copy: Windows username path with spaces broke parts of the Flutter toolchain and native hooks in earlier passes.

### 1.2 Proven runtime state

The following are currently proven, not assumed:

- `flutter analyze` on `C:\Rivala\app` returns `ERROR_COUNT=0`
- the same full runtime analyze still reports repo-wide analyzer debt (`621 issues`, mostly info/lint)
- `flutter run -d chrome` reaches the app shell and login flow
- `npm run build` in `web/` succeeds
- `npm run type-check` in `web/` succeeds
- English is the default locale
- Shared premium shell primitives are in place:
  - `RivalaLogo`
  - `ArenaCard`
  - `ArenaBottomNav`
  - `FootballFieldPattern`
  - `FloatingRewardOverlay`

### 1.3 Product status

Rivala is not yet launch-ready.

The product has a strong technical and product base, but the current truth is:

- core shell is stabilized
- several premium redesign blocks are now in progress or partially completed
- S66 foundation work has started and repo-truth DB column mismatches were corrected in client code
- S66 revenue atoms are now implemented in the home discovery flow and stand CTA surfaces
- S66 onboarding now has a premium four-step flow with shared shell, age gate, and Supabase-backed club identity
- S67 web credibility surfaces are now in place:
  - landing page
  - privacy policy page
  - terms of service page
  - support page
- S67 motion/performance truth improvements are now in place on critical looping surfaces:
  - `match_card.dart` wraps the live animated border in `RepaintBoundary`
  - `arena_bottom_nav.dart` isolates the pulsing center-button shell
  - `floating_reward_overlay.dart` now uses `RepaintBoundary` and heavy haptics for reward events
  - `arena_stats_viz.dart` now restores teal home values and cyan away values to match the visual comparison grammar
- S67 codebase cleanup truth improved materially:
  - `withOpacity` usage in `app/lib` has been replaced with `withValues(alpha: ...)`
  - repo-wide analyzer debt dropped from `879 issues` to `621 issues`
- S67 release pipeline groundwork is now in place:
  - `docs/STORE_SUBMISSION_RC1.md` captures metadata, screenshots, build commands, TestFlight, and WC2026 rollout
  - `app/assets/icon/icon_1024.png` now exists as the Rivala master icon
  - `app/assets/icon/icon_512.png` now exists for store packaging support
  - iOS AppIcon, Android launcher icons, and Flutter web icons no longer point at the default Flutter brand mark
- important surfaces are still incomplete:
  - final match detail premium pass
  - screenshot capture set
  - release build proof for Android/iOS
  - final i18n/doc polish pass

Any document or prompt claiming "launch ready", "production ready", or "worldwide deployment ready" is stale unless backed by fresh validation in the same pass.

---

## 2. S65 Work Already Completed

These items are already implemented in the repo and should not be re-described as TODOs:

### 2.1 Shared and shell layer

- `StatCard` now uses `JetBrainsMono` for numeric value display
- `StatCard` supports a `trend` parameter
- `ArenaScaffold` supports `showFieldPattern`
- reusable shared widgets created:
  - `EmptyStateWidget`
  - `ShimmerCard`
  - `DivisionBadgeWidget`

### 2.2 Auth and onboarding shell

- `otp_verify_screen.dart` redesigned with a premium 6-box OTP flow

### 2.3 Home and missions

- `home_screen.dart` restructured around a cleaner premium hierarchy
- `SectionHeader` restored with `trailing` support
- `missions_screen.dart` cleaned and no longer shadows `featureFlagProvider`

### 2.4 Tipsters and stands

- typed `TipsterFilter` support added in `tipster_repository.dart`
- `TipstersScreen` now has:
  - proper filter chips
  - empty states
  - shimmer loading state
- stands no longer open arbitrary external URLs directly from the app shell
- `SocialLinksBottomSheet` now centralizes stand CTA behavior around social-channel exposure

### 2.5 Profile

- `profile_screen.dart` now includes:
  - division progression surface
  - an XP-to-next-division helper label aligned with repo constants
  - recent form surface based on repo-truth data

### 2.6 Data correctness

- `prediction_repository.dart` now reads the repo-truth `profiles.coins` column
- `auth_repository.dart` onboarding upsert now seeds `coins`, not stale `coins_balance`
- `AppColors.divisionColor()` now centralizes division-to-color mapping for status surfaces

### 2.7 Store

- `store_screen.dart` now has:
  - 1-column premium coin pack surfaces
  - popularity and value badges
  - cleaner no-noise monetization hierarchy
  - badge pack rarity treatments
  - badge unlock reveal dialog
- store translations were expanded in:
  - `en.json`
  - `fr.json`
  - `ar.json`
- shared coin balance provider is now resilient to both `coins` and `coins_balance` payloads from profile rows

### 2.8 Chat

- `chat_repository.dart` now enriches chat messages with repo-truth author identity data:
  - `country_code`
  - `division`
  - `club.logo_url`
- `chat_room_screen.dart` now exposes that identity in the conversation layer:
  - division dot beside usernames
  - club badge beside usernames
  - `JetBrainsMono` time labels for message meta
  - stronger own-message bubble styling with teal tint and explicit border
  - send CTA only activates when the composer has content

### 2.9 Leaderboard

- `leaderboard_screen.dart` now surfaces `DivisionBadgeWidget` directly in leaderboard rows and in the sticky self-status bar
- `tournament_banner.dart` now reads `feature_flags.tournament_end_date` and renders a real countdown instead of hardcoded timer values
- the tournament banner now collapses cleanly when no tournament end date is configured in Supabase

### 2.10 Revenue atoms

- `native_ad_card.dart` now provides a reusable native sponsor surface for feed insertion without breaking the visual hierarchy
- `home_screen.dart` now:
  - injects a native sponsor card inside the upcoming matches flow every sixth item when a homepage stand is active
  - promotes a sponsored stand card at the start of the top tipster rail
  - tracks impressions for both native feed and top tipster sponsor placements
- stand CTA behavior is now unified around `showStandLinksSheet(...)` so home hero, chat pin, and sponsored tipster placements all open the same curated social-links bottom sheet
- stand disclosure copy was tightened to keep the CTA surface social-links-only and avoid stray external-website wording

### 2.11 Onboarding

- onboarding flow state now lives in `presentation/providers/onboarding_state.dart` instead of being buried inside one screen file
- `onboarding_stage_scaffold.dart` now provides a shared premium shell across all four steps:
  - football field background
  - progress bar and step label
  - centered Rivala logo
  - unified CTA treatment
- `OnboardingLanguageScreen` now:
  - uses a premium language selector
  - updates locale immediately on selection
  - requires an 18+ age confirmation before continuing
- `OnboardingCountryScreen` now uses a cleaner search-driven country selector with MENA-first ordering
- `OnboardingClubScreen` now loads curated club options from Supabase via `onboarding_repository.dart`, highlights the national team slot, and uses real crest URLs when available with graceful fallbacks
- `OnboardingUsernameScreen` now has:
  - 400ms debounced username availability checks
  - stronger profile preview hierarchy
  - cleaner submission flow tied to repo-truth onboarding completion
- onboarding translations were added across:
  - `en.json`
  - `fr.json`
  - `ar.json`

---

## 3. Remaining Priority Backlog

The next high-value work items are:

1. Match detail premium stats pass
2. screenshot capture and release build proof
3. final i18n/doc polish pass

---

## 3.1 S67 Web Surface

- `web/src/app/page.tsx` is now a real marketing landing page with:
  - full hero
  - social proof strip
  - product pillars
  - B2B tipster stand section
  - WC2026 call-to-action
- `web/src/app/privacy/page.tsx` now exists for App Store metadata compliance
- `web/src/app/terms/page.tsx` now exists for App Store metadata compliance
- `web/src/app/support/page.tsx` now exists for App Store support metadata and beta feedback routing
- `web/src/app/api/checkout/route.ts` no longer crashes `next build` when Stripe secrets are absent during build-time module evaluation
- `web/src/app/boost/page.tsx` now degrades safely when public Supabase env vars are not configured in the local build environment instead of crashing prerender

## 3.2 S67 Release Surface

- `docs/STORE_SUBMISSION_RC1.md` now tracks:
  - public URLs
  - store metadata
  - screenshot plan
  - build commands
  - TestFlight matrix
  - WC2026 feature-flag rollout
- `app/assets/icon/icon_1024.png` is now the Rivala master icon
- `app/assets/icon/icon_512.png` now exists for store packaging support
- `docs/LAUNCH_CHECKLIST.md` now reflects the live privacy, terms, support, and icon truth instead of stale bootstrap assumptions

---

## 4. Product and Business Constraints

These are non-negotiable.

### 4.1 Anti-gambling language

Do not use the following in user-facing UI:

- `bet`
- `betting`
- `stake`
- `wager`
- `odds`
- `jackpot`
- `gamble`

Preferred vocabulary:

- `pick`
- `prediction`
- `challenge`
- `multiplier`
- `virtual coins`

### 4.2 Money model

- Rivala users do not win real money
- coins are virtual only
- no cash-out
- no bookmaker affiliate links in stands
- stand CTAs should be social-channel oriented

### 4.3 Visual laws

- all numbers shown to users must use `JetBrainsMono`
- `SpaceGrotesk` is for headings and CTA emphasis
- `Inter` is for body copy and utility labels
- liquid glass belongs to:
  - nav
  - controls
  - overlays
- content cards must stay readable and restrained

---

## 5. Technical Constraints

### 5.1 Do not touch casually

These areas are effectively immutable unless explicitly required:

- `supabase/migrations/0001` through `0045`
- `supabase/functions/`
- locked palette in `app/lib/core/theme/app_colors.dart`

### 5.2 Provider rules

- do not redefine shared providers locally inside screens
- use shared providers from `supabase_provider.dart`
- do not hardcode user-visible live numbers when a provider-backed source exists

### 5.3 Runtime verification

Use these commands to validate truth:

```powershell
cd C:\Rivala\app
$out = flutter analyze 2>&1
($out | Select-String ' error - ').Count
```

```powershell
cd C:\Rivala\app
flutter run -d chrome
```

If those proofs are missing, do not claim completion.

---

## 6. Documentation Discipline

When a pass changes product truth, update the docs in the same work cycle.

Minimum docs to keep synchronized:

- `RIVALA_CLAUDE.md`
- `docs/TODO.md`
- `docs/NEXT_STEPS.md`
- `docs/CHANGELOG.md`

Do not leave "mission accomplished", "production launch", or "no bugs known" statements in the docs unless they are freshly validated.

---

## 7. Commit Discipline

Work must be committed by logical block, not as one giant dump.

Expected grouping:

- core/shared shell
- feature block
- docs/meta sync

Each commit should correspond to a real verified unit of work.

Recommended format:

```text
fix(core): shared shell stabilization <S65-CORE>
feat(revenue): tipsters and stands polish <S65-REVENUE>
feat(profile): status and progression upgrade <S65-PROFILE>
chore(docs): sync S65 repo truth <S65-DOCS>
```

---

## 8. Immediate Next Action

Close the next delivery block in this order:

1. `S66-3/Live` Match detail premium stats pass
2. screenshot capture and release build proof
3. final i18n/doc polish pass

If you are opening this file in a new session, the next priority is:

1. confirm `git status`
2. confirm `flutter analyze` truth in `C:\Rivala\app`
3. finish the next premium block from the remaining backlog
4. update docs
5. commit by block
