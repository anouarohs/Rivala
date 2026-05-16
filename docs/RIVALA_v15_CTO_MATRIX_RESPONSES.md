# RIVALA v15 — CTO Matrix Massive QA Responses

Generated: 2026-05-17
Total items: 505 across 17 profiles + 5 parts
Format: `[ID] STATUS · 1-line response · ref`

STATUS values: DONE / PARTIAL / TODO / BLOCKED / N/A

---

## PROFIL 18 — Premium Perception Auditor

[PP-001] TODO · No `FilterQuality.high` set on any `Image.asset` (logos rely on default low). Effort XS, depends on logo asset audit · grep `FilterQuality\.high` in app/lib → 0
[PP-002] PARTIAL · `cached_network_image` w/ DPR-aware memCacheWidth shipped, but no WebP @2x crest pipeline; assets/flags via SVG submodule · ref D1.045/046 commit 00219d9 + API.01 c1e9e40
[PP-003] TODO · No automated audit yet for raster <256px on >80x80 surfaces; team crests use SVG via country-flags but match-event icons unaudited · effort S
[PP-004] PARTIAL · `CountryFlag` widget shipped but only used in widget tests; `chat_room_screen.dart:1034` still uses emoji `_countryFlag()`; profile/leaderboard/onboarding/search not migrated · ref D1.047 c1e9e40
[PP-005] DONE · `AppRadius.xs/sm/md/lg/xl/xxl/full` = 8/12/16/20/24/32/999, chip/card/sheet covered by 8/12/16/24 tier · ref D1.017 commit 85b01e0 (app_spacing.dart:36)
[PP-006] DONE · `AppElevation.flat/raised/lifted/floating` ships 4 pre-baked BoxShadow lists; D1.001 sweep removed inline `Color(0xFF…)` from 27 files · ref D1.018 85b01e0 + D1.001 5c9ac05
[PP-007] DONE · `AppSpacing.x0..x24` = 0/4/8/12/16/20/24/28/32/40/48/56/64/80/96, all multiples of 4, single source · ref D1.016 85b01e0 (app_spacing.dart:18-29)
[PP-008] PARTIAL · `BrandTypography.display/body/mono` factories use w400/w500/w700/w900 but ad-hoc `FontWeight.w800` and `bold` still appear in tipster_card/totw_vote · ref grep app/lib for `w800`
[PP-009] PARTIAL · `BrandTypography` factories shipped (b22fa76) and 20+ files migrated (bae19e4 + 7added9), but ~30 raw `fontFamily: 'SpaceGrotesk'` remain in tipsters/store/avatar/snackbar/banner · ref D1.002
[PP-010] DONE · `themeMode: ThemeMode.dark` hard-locked in `RivalaApp.build` (main.dart:144); `theme: AppTheme.darkTheme; darkTheme: AppTheme.darkTheme` · ref D1.023 commit 701c0db
[PP-011] PARTIAL · `EdgeInsetsDirectional` sweep done (56fe7e7), `Directionality` reads via easy_localization, but no manual AR device walk-through of 10 screens recorded · ref D1.004
[PP-012] PARTIAL · MaterialApp `MediaQuery` clamp shipped, but no `SafeArea` audit per Scaffold; D1.007 still listed P1/M not started · ref D1.007 not_started
[PP-013] TODO · 0 `SystemUiOverlayStyle` / `AnnotatedRegion` references in app/lib; status bar relies on default which can flicker on iOS 17 · effort XS
[PP-014] DONE · `RivalaAvatar._buildPlaceholder` ships teal→navy `LinearGradient(AppColors.primary→AppColors.surface2)` + R initial · ref D1.038 commit addea04 (rivala_avatar.dart:130)
[PP-015] DONE · `ShimmerCard` uses `AppColors.primary.withValues(alpha:0.05)` teal-tinted shimmer (was white) · ref D2.036 commit 1746eb3 (shimmer_card.dart:32)
[PP-016] DONE · `EmptyStateWidget` wired in 16 screens (wallet/totw/tipster_profile/tipsters/store×4/search×3/history/badges/avatar/onboarding-club/notifications/missions/marketplace/leaderboard/inventory/home) — exceeds 12 target · ref D1.009 41f6b3b
[PP-017] PARTIAL · `ErrorStateWidget` primitive shipped (f2a9e68/2042936 with danger/warning/muted variants) but wiring incomplete — only 3 screens, target 8 · ref D1.010
[PP-018] DONE · `width: 0.5` hairlines used in `RivalaGlass` (border alpha 0.06) + `RivalaSnackbar` + `arena_ticker` + `arena_bottom_nav` + `pinned_messages_strip` + `chat_room_screen` · ref rivala_glass.dart:123
[PP-019] DONE · `RivalaGlass.modal` capped at sigma 24, `_Glass` rejects higher; class doc forbids stacking >2 BackdropFilters · ref D1.012/013 commit 2c31edf (rivala_glass.dart:18-22)
[PP-020] TODO · No automated raster <64px audit; icons via `RivalaIcons` SVG + lucide; need raster sweep on chips/badges · effort S
[PP-021] PARTIAL · `ShimmerCard` runs 1500ms repeating, no min/max clamp guard on the loader provider; risk of <800ms flash-of-shimmer · effort XS
[PP-022] TODO · No app-wide `fadeIn(220ms)+slideY(0.04)` enter convention; flutter_animate used ad-hoc per screen · effort M, depends on motion guidelines doc
[PP-023] BLOCKED · Premier paint ≤16ms post-nav unverified; needs DevTools timeline trace on iPhone 12 + Pixel 6 (D5.001 runbook ready, run pending) · BLOCKED humain (device run)
[PP-024] TODO · 0 `BouncingScrollPhysics` references in app/lib; lists default to platform physics (clamping on Android) · effort XS
[PP-025] TODO · 0 `Hero(tag:` widgets in app/lib; match card → detail uses fade only · effort M, depends on D1.019
[PP-026] PARTIAL · `MinTouchTarget` primitive shipped (D1.006 fe1a6d4), but visual feedback (InkWell/AnimatedScale) coverage uneven — many GestureDetector raw · effort S
[PP-027] PARTIAL · `BrandTypography._arabicFallback` chain `IBMPlexSansArabic→.SF Arabic→Geeza Pro→Noto Naskh` shipped; .ttf NOT bundled (relies on system) · ref D1.003 44b129a (pubspec.yaml:131-145)
[PP-028] TODO · 0 `FontFeature.tabularFigures` references in app/lib; scores/coins use proportional digits; JetBrains Mono used in some places per BRAND.md but not via tabular feature · effort S
[PP-029] DONE · `RivalaAvatar` ships premium golden border (`AppColors.goldBrand` 8% width + 35% alpha glow) when `isPremium=true`; D4.046 paywall bordure dorée FOMO wired · ref addea04 + 459b714
[PP-030] BLOCKED · Side-by-side SofaScore audit not performed; D1.050 P1/M open · BLOCKED humain (visual QA on devices)

---
