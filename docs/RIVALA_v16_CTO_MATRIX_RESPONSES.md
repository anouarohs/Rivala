# RIVALA v16 — CTO Matrix Massive QA Responses

Generated: 2026-05-18
Total items: 520 across 11 profiles + 6 parts
Format: `[ID] STATUS · 1-line response · ref`

STATUS values: DONE / PARTIAL / TODO / BLOCKED / N/A

---

## PART A — PROFIL 30: AdMob Dopamine Monetization Strategist (60)

### A.1 — AdMob Setup & SDK (10)

[ADX-001] TODO · `google_mobile_ads` absent from pubspec.yaml; no ad SDK in deps · effort S
[ADX-002] TODO · No GADApplicationIdentifier in Info.plist, no APPLICATION_ID in AndroidManifest.xml · effort XS
[ADX-003] TODO · No MobileAds.instance.initialize() in main.dart · effort XS, depends ADX-001
[ADX-004] TODO · No test/prod ad unit ID separation; no kDebugMode gate for ad IDs · effort XS, depends ADX-001
[ADX-005] PARTIAL · `app_tracking_transparency` NOT in pubspec; ATT prompt not wired. CMP-008 v15 was about ATT concept but package not installed · effort S
[ADX-006] TODO · No `google_user_messaging_platform` (UMP) in deps; GDPR consent SDK absent · effort S
[ADX-007] PARTIAL · PrivacyInfo.xcprivacy exists in iOS Runner but no AdMob tracking declaration yet · effort XS, depends ADX-001
[ADX-008] TODO · No mediation SDK (AppLovin MAX / Unity LevelPlay) in deps · effort M
[ADX-009] TODO · No mediation network adapters (Meta/AppLovin/Unity/IronSource) · effort M, depends ADX-008
[ADX-010] TODO · No app-ads.txt hosted on rivala.app · effort XS (web deploy)

### A.2 — Ad Format Strategy (10)

[ADX-011] DONE · `rewarded_ad_banner.dart` exists as scaffold; no banner ads shipped (premium feel decision documented in D4.013 master audit) · ref D4.013 not_started = intentional no-banner
[ADX-012] PARTIAL · `rewarded_ad_banner.dart` ships CTA "+50 R-Coins" mock; real AdMob rewarded not wired (mock only) · ref app/lib/features/ads/presentation/widgets/rewarded_ad_banner.dart
[ADX-013] TODO · No RewardedInterstitial format implemented; only mock rewarded banner exists · effort M
[ADX-014] DONE · No pop-up ads in chat — design decision enforced by ad placement being only in rewarded_ad_banner widget (not in chat screens) · audit OK
[ADX-015] TODO · No native ads in feed; v1.1 scope per matrix · effort L, post-launch
[ADX-016] TODO · No App Open ad format; no cold-start ad logic · effort M
[ADX-017] PARTIAL · Catalogue decision documented (Rewarded + RewardedInterstitial + App Open); implementation pending · ref matrix spec
[ADX-018] TODO · No frequency cap logic (max 5/day, 90s between); no ad_state_provider · effort S
[ADX-019] TODO · No ad fatigue prevention (3 dismiss → 30min pause) · effort S
[ADX-020] DONE · Premium subscribers hidden from ads via `isPremiumProvider` gate on `rewarded_ad_banner.dart` · ref rewarded_ad_banner.dart:37

### A.3 — Reward Economy (15)

[ADX-021] PARTIAL · Current mock rewards 50 R-Coins per ad (rewarded_ad_banner.dart:162); spec says 25. Needs adjustment · ref rewarded_ad_banner.dart
[ADX-022] TODO · No reward tier system (standard/high-eCPM/WC2026 boost) · effort S
[ADX-023] TODO · No reward-bypass-cooldown mechanic (see PART B) · effort M
[ADX-024] TODO · No "double or nothing" post-pick-win ad option · effort M
[ADX-025] TODO · No "watch ad to preview premium tipster pick" · effort M
[ADX-026] PARTIAL · Wheel extra spin exists (R-Coin cost) but no rewarded ad alternative · ref rival_wheel_screen.dart
[ADX-027] PARTIAL · Streak freeze exists (D3.008 `ada5f58`) but no rewarded ad alternative · ref D3.008
[ADX-028] TODO · No "watch ad for badge preview" mechanic · effort S
[ADX-029] DONE · Reward passes through `credit_coins` RPC with source param; coin_transactions table logs all credits · ref rewarded_ad_banner.dart:159 + coin_transactions schema
[ADX-030] TODO · No anti-fraud IP/device-id/behavior limit on ad rewards · effort M
[ADX-031] TODO · No 1% "shock" 100 R-Coins loot-box mechanic · effort S
[ADX-032] TODO · No streak ad bonus (7 consecutive days with 1+ ad = +200) · effort S
[ADX-033] TODO · No first-ad-ever x2 reward + tutorial step · effort S
[ADX-034] TODO · No last-ad-of-day x1.2 bonus · effort XS
[ADX-035] TODO · No SSV (Server-Side Verification) callback EF for AdMob reward validation · effort M

### A.4 — Tab Transition & Mini-Game Interstitials (10)

[ADX-036] TODO · No tab_switch_counter or interstitial trigger on tab change · effort S
[ADX-037] TODO · No rapid-tap skip logic (2s threshold) · effort XS
[ADX-038] TODO · No critical-tab exclusion list (pick lock, paywall, age gate, settings) · effort XS
[ADX-039] TODO · No scratch card end interstitial · effort S
[ADX-040] TODO · No wheel spin result interstitial · effort S
[ADX-041] TODO · No shootout end interstitial · effort S
[ADX-042] TODO · No quiz end interstitial · effort S
[ADX-043] TODO · No match settle interstitial · effort S
[ADX-044] TODO · No "return after 1h" dormancy interstitial · effort S
[ADX-045] DONE · No interstitial in chat/pick-lock/leaderboard/search — enforced by absence of ad code in those screens · audit OK (by design)

### A.5 — Analytics & Optimization (15)

[ADX-046] PARTIAL · `analytics_events.dart` has no ad-specific events (ad_impression, ad_clicked, etc.) · effort S
[ADX-047] TODO · No revenue events sent to Firebase Analytics / PostHog · effort M
[ADX-048] TODO · No daily ARPDAU / fill rate / eCPM dashboard · effort M
[ADX-049] TODO · No Firebase Remote Config for reward amount A/B test · effort M
[ADX-050] TODO · No frequency cap A/B test infra · effort S
[ADX-051] TODO · No ad placement A/B test · effort S
[ADX-052] TODO · No cohort retention impact tracking (ads vs no-ads) · effort M
[ADX-053] TODO · No free→premium conversion tracking by ad exposure · effort M
[ADX-054] TODO · No premium churn impact tracking · effort M
[ADX-055] TODO · No DAU with ≥1 ad view metric (target 40% D30) · effort S
[ADX-056] TODO · No rewarded view rate metric (target 25% DAU) · effort S
[ADX-057] PARTIAL · Mediation failover concept documented (ADX-008/009) but not implemented · effort M
[ADX-058] TODO · No critical failure alert (fill < 50% for 1h → Sentry) · effort S
[ADX-059] TODO · No ad-blocker detection + hint UI · effort S
[ADX-060] TODO · No Apple Review submission explanation for ads compliance · effort XS (docs)

---
