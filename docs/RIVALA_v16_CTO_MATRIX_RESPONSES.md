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

## PART B — PROFIL 31: Chat Cooldown Economy Designer (50)

### B.1 — Cooldown System Base (15)

[CDC-001] TODO · No `chat_message_rate_limit_service.dart` exists; no sliding window logic · effort M
[CDC-002] TODO · No cooldown tier system (L0/L1/L2/Premium/Stand); all users same rate · effort M
[CDC-003] TODO · No server-side cooldown enforcement via RLS/trigger on chat_messages; current insert is unthrottled · effort M
[CDC-004] TODO · No migration `0093_chat_rate_limit.sql`; table `chat_rate_limit_state` absent · effort S
[CDC-005] TODO · No cooldown validation in `send-chat-message` EF (if exists) or chat insert path · effort M
[CDC-006] TODO · No client-side countdown UI ("Tu peux écrire dans Xs") on input bar · effort S
[CDC-007] TODO · No greyed input bar + spinner during cooldown · effort S
[CDC-008] TODO · No per-room cooldown separation; no (user_id, room_id) scoping · effort S
[CDC-009] TODO · No auto slow-mode when room > 200 msgs/min · effort M
[CDC-010] TODO · No slow-mode banner UI · effort XS
[CDC-011] TODO · No first-message-free exemption for new users · effort XS
[CDC-012] TODO · No duplicate detection (3 identical msgs in 5min) · effort S
[CDC-013] TODO · No caps-lock detection (>70% uppercase) · effort XS
[CDC-014] TODO · No URL spam detection (3+ URLs in 1h) · effort S
[CDC-015] TODO · No emoji-only message rate limit (5/min) · effort XS

### B.2 — R-Coin Bypass Mechanics (15)

[CDC-016] TODO · No R-Coin bypass cooldown mechanic (20 R-Coins / 5min) · effort M
[CDC-017] TODO · No bypass modal UI ("Skip cooldown · 20 R-Coins · 5min libre") · effort S
[CDC-018] TODO · No migration `0094_chat_bypass.sql`; table `chat_cooldown_bypasses` absent · effort S
[CDC-019] TODO · No bypass duration/pricing tiers (5min/30min/2h/24h) · effort S
[CDC-020] TODO · No hard-cap anti-bot (100 msgs/min even with bypass) · effort XS
[CDC-021] TODO · No bypass stacking (extend cumulative) · effort XS
[CDC-022] TODO · No bypass analytics event `cooldown_bypass_purchased` · effort XS
[CDC-023] TODO · No bypass gift mechanic (user A → user B) · effort M
[CDC-024] TODO · No bypass via rewarded ad alternative · effort S, depends ADX-001
[CDC-025] TODO · No bypass refund (<30s + 0 msgs → 90% refund) · effort S
[CDC-026] TODO · No premium subscriber bypass discount (50%) · effort XS
[CDC-027] TODO · No match boost (50% off during favorite team LIVE) · effort S
[CDC-028] TODO · No WC2026 derby boost (70% off during Maroc-X) · effort S
[CDC-029] TODO · No daily first bypass free (1×/jour) · effort XS
[CDC-030] TODO · No bypass active floating chip UI ("🔓 Libre 4:32") · effort S

### B.3 — Stand Pack (Unlimited Tier) (10)

[CDC-031] PARTIAL · "Stand" concept exists in tipster_profiles/stand_bookings schema; not wired as chat unlimited tier · ref supabase/migrations/0010_stands.sql
[CDC-032] TODO · No Stand Pack pricing tiers (Day/Week/Month) as IAP SKUs · effort M
[CDC-033] TODO · No StoreKit/Google Play Billing wiring for Stand Pack · effort M
[CDC-034] TODO · No SKU entries in `iap_catalog.dart` for stand.day/week/month · effort S
[CDC-035] TODO · No crown icon next to username in chat for Stand users · effort S
[CDC-036] TODO · No badge_stand_first_time achievement trigger · effort XS
[CDC-037] TODO · No VIP rooms gated by Stand access · effort M
[CDC-038] TODO · No Stand user message highlight (teal subtle bg) · effort S
[CDC-039] TODO · No Stand offer placement on cooldown wall · effort S
[CDC-040] TODO · No Stand → premium conversion tracking · effort S

### B.4 — Moderation & Quality Gate (10)

[CDC-041] PARTIAL · `moderate-message` EF exists with Mistral AI moderation; no OpenAI Moderation API free tier · ref supabase/functions/moderate-message/index.ts
[CDC-042] PARTIAL · Toxic feedback exists via moderation rejection; copy humanized in EF · ref moderate-message
[CDC-043] PARTIAL · Ban escalation exists (hard_ban + shadow_ban in moderate-message); 3-strike → 24h not formalized · ref moderate-message
[CDC-044] PARTIAL · Word filter exists in moderate-message (Mistral-based); no curated 200-word MENA list · effort S
[CDC-045] PARTIAL · Context-aware moderation via Mistral AI (not simple keyword match) · ref moderate-message
[CDC-046] TODO · No anti-flood (5 msgs in 10s → silent mute 5min) server-side · effort S
[CDC-047] DONE · Report flow exists: tap-hold → "Signaler" → moderator queue via `reportMessage` + `submit_user_report_v1` RPC · ref chat_room_screen.dart + report_sheet.dart
[CDC-048] PARTIAL · Mod tools exist (mute_user, dismiss actions in admin_dashboard); no 1h timeout granularity · ref admin_dashboard_screen.dart
[CDC-049] DONE · Mod audit log via `moderation_reports` table + `audit_logs` table · ref 0080_audit_logs.sql + 0012_notifications_moderation.sql
[CDC-050] TODO · No GIN index on chat_messages.content for full-text search · effort S

---

## PART C — PROFIL 32: Mini-Games + Tab Transition Monetization (40)

### C.1 — Wheel (10)

[MG-001] DONE · Wheel daily 1 spin/jour + 24h cooldown enforced via `wheel_stats.last_spin_at` + D3.025 cooldown · ref rival_wheel_screen.dart + D3.025
[MG-002] PARTIAL · Extra spin costs R-Coins (100); no rewarded ad alternative wired · ref rival_wheel_screen.dart spin logic
[MG-003] DONE · 8 segments shipped (5/10/20/50/100/200 R-Coins + streak shield + mystery box) · ref rival_wheel_screen.dart segment config
[MG-004] DONE · Matrix4 perspective 10° tilt + gold rim shipped (VFX-011) · ref rival_wheel_screen.dart:435-438
[MG-005] PARTIAL · Ticking sound placeholder in audio_haptic_service; no actual .ogg asset bundled (audio bundle = 0KB) · ref D2.014
[MG-006] TODO · No RewardedInterstitial after wheel result (40% rate) · effort S, depends ADX-001
[MG-007] PARTIAL · Jackpot segment exists (200 R-Coins max); no 500 R-Coins 1% drop rate · effort XS (config change)
[MG-008] TODO · No WC2026 themed segments ("Pick boost x2") · effort S
[MG-009] TODO · No social proof sticky bottom ("47k tipsters ont spun aujourd'hui") · effort S
[MG-010] TODO · No rage-tap prevention (5s cooldown between tap-to-spin) · effort XS

### C.2 — Scratch Card (10)

[MG-011] DONE · Scratch card daily 1 free/jour + 24h cooldown enforced via `scratch_stats.last_scratch_at` + D3.024 · ref scratch_card_screen.dart
[MG-012] DONE · Reward range 1-100 R-Coins shipped via `scratch-card-engine` EF · ref supabase/functions/scratch-card-engine
[MG-013] PARTIAL · Extra scratch costs 50 R-Coins; no rewarded ad alternative · ref scratch_card_screen.dart
[MG-014] DONE · Holographic foil 60fps via ValueListenable + RepaintBoundary (D2.018 `676f389`) · ref VFX-010
[MG-015] DONE · Foil swipe-tracked + sparkle particles (30 max per D2.016 cap) · ref holographic_scratch_canvas.dart
[MG-016] TODO · No scratch streak bonus (5 consecutive days → +50 R-Coins) · effort S
[MG-017] TODO · No interstitial after scratch reveal · effort S, depends ADX-001
[MG-018] PARTIAL · Jackpot exists in EF payout table; no "GOLD CARD" special reveal animation · effort S
[MG-019] TODO · No WC2026 themed cards ("Maroc Lions", "Brazil Samba") · effort S
[MG-020] TODO · No shareable post-reveal card (+20 R-Coins viral loop) · effort M

### C.3 — Shootout (10)

[MG-021] DONE · Tap timing-based mini-game shipped; tap zone → goal/save result · ref shootout_screen.dart
[MG-022] PARTIAL · 3 attempts/jour free; no rewarded ad for +1 attempt · effort S, depends ADX-001
[MG-023] DONE · 10 R-Coins/goal, 0/miss, 50 bonus for 5/5 — via `shootout-engine` EF · ref supabase/functions/shootout-engine
[MG-024] DONE · POV stadium + premium keeper shipped (v14.5 `7591545`) · ref shootout_screen.dart
[MG-025] PARTIAL · Sound placeholder wired in audio_haptic_service; no actual crowd/keeper/net .ogg assets · ref D2.014
[MG-026] TODO · No shootout end interstitial · effort S, depends ADX-001
[MG-027] TODO · No weekly leaderboard top-scorer tournament (5000 R-Coins prize) · effort M
[MG-028] TODO · No WC2026 themed keeper jersey · effort S
[MG-029] TODO · No social share card post 5/5 (+30 R-Coins) · effort M
[MG-030] TODO · No difficulty progression (keeper improves with user level) · effort M

### C.4 — Tab Transition Monetization (10)

[MG-031] TODO · No tab_switch_counter or interstitial trigger logic · effort S
[MG-032] TODO · No intro screen "Cette pub permet à Rivala de rester gratuit" 2s · effort S
[MG-033] TODO · No frequency cap (max 8/jour) in ad_state_provider · effort S
[MG-034] TODO · No 3min cooldown between consecutive interstitials · effort XS
[MG-035] TODO · No rapid-nav skip (last tab change < 2s → skip) · effort XS
[MG-036] DONE · Premium subscribers = 0 interstitials enforced by `isPremiumProvider` gate · ref premium_provider.dart
[MG-037] TODO · No full-screen Google ad integration (depends ADX-001) · effort M
[MG-038] TODO · No tab_interstitial analytics events · effort XS
[MG-039] TODO · No A/B test frequency (5 vs 7 vs 10 switches) · effort M
[MG-040] TODO · No premium upsell modal after 3 consecutive ad dismissals · effort S

---
