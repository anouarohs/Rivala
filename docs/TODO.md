# Rivala TODO

Last updated: 2026-04-21

This file tracks the real remaining work. It is not a marketing artifact.

## Done Recently

- Shared premium widgets stabilized:
  - `StatCard`
  - `ArenaScaffold.showFieldPattern`
  - `EmptyStateWidget`
  - `ShimmerCard`
  - `DivisionBadgeWidget`
- OTP screen redesigned into a premium 6-box verification flow
- Home screen hierarchy reworked
- Missions screen cleaned and provider shadow removed
- Tipsters screen upgraded with real filters, shimmer, and empty states
- Stands CTA flow redirected to a social-links bottom sheet
- Profile screen upgraded with division progress and recent form
- S66 foundation fixes landed:
  - `profiles.coins` now used consistently in auth and prediction client code
  - profile status copy now shows XP remaining to the next division
  - shared division color mapping now lives in `AppColors.divisionColor()`
- S66 chat identity pass landed:
  - message author metadata now carries division and club badge URL from repo-truth joins
  - message bubbles now expose division dot + club badge and stronger own-message styling
  - chat send CTA now only activates when the composer has content
- S66 leaderboard pass landed:
  - leaderboard rows now expose division badges directly in the standings
  - tournament banner now reads a real Supabase countdown instead of hardcoded values
- S66 revenue atoms pass landed:
  - `NativeAdCard` now exists and can be injected into the home upcoming feed without breaking the premium card hierarchy
  - the top tipster rail can now surface a sponsored stand card with impression tracking
  - stand CTA handling is unified through the same social-links bottom sheet across hero, chat pin, and sponsored feed placements
- S66 onboarding pass landed:
  - the 4-step onboarding flow now shares a premium shell with progress, field DNA, and a unified CTA system
  - language selection now includes the 18+ gate and immediate locale switching
  - club selection now pulls curated club identity from Supabase with crest fallbacks and a national-team spotlight
  - username creation now uses debounced availability checks plus a cleaner profile preview
- S67 web credibility pass landed:
  - the placeholder homepage is replaced by a real public landing page
  - privacy and terms pages now exist for store/legal metadata
  - support page now exists for public support routing and store metadata
  - the boost flow no longer breaks local `next build` when Stripe or Supabase public env is absent during prerender
- S67 motion hardening pass landed:
  - `RepaintBoundary` now protects the live match border, the arena pulse shell, and the floating reward overlay
  - reward emergence now uses heavy haptics instead of medium haptics
  - arena stat comparison values now use teal for home and cyan for away
  - targeted analyze on the touched Flutter files returned `No issues found!`
- S67 lint debt pass landed:
  - `withOpacity` usage in `app/lib` has been replaced with `withValues(alpha: ...)`
  - full runtime analyze still returns `ERROR_COUNT=0`
  - repo-wide analyzer debt dropped from `879 issues` to `621 issues`
- S67 release groundwork landed:
  - `docs/STORE_SUBMISSION_RC1.md` now captures metadata, screenshot plan, build commands, TestFlight matrix, and WC2026 rollout
  - Rivala icon assets now exist in `app/assets/icon/` with 1024 and 512 exports
  - iOS AppIcon, Android launcher icons, and Flutter web icons no longer use the default Flutter blue mark
- Store screen upgraded with:
  - premium 1-column coin packs
  - rarity-aware badge unlock cards
  - reveal dialog for cosmetic unlocks
  - expanded EN / FR / AR storefront copy

## Must Finish Before Delivery

### P0

- [ ] Match detail premium stats pass

### P1

- [ ] Fill remaining i18n gaps cleanly across EN / FR / AR
- [ ] Clean stale launch-ready claims across all remaining docs
- [ ] Capture screenshot set for App Store and Play listing
- [ ] Produce release build proof for Android AAB and iOS release

## Validation Gates

- [ ] `flutter analyze` in `C:\Rivala\app` stays at `ERROR_COUNT=0`
- [x] repo-wide analyzer debt reduced from the current `1032 issues` baseline
- [x] repo-wide analyzer debt reduced further from the current `879 issues` baseline
- [ ] repo-wide analyzer debt reduced further from the current `621 issues` baseline
- [ ] `flutter run -d chrome` still reaches the app shell and auth flow
- [x] Next.js web passes its type/build checks after landing/legal work
- [x] public support page exists and builds in Next.js

## Commit Discipline

- [ ] Every completed block committed separately
- [ ] Docs updated in the same work cycle as product truth changes
