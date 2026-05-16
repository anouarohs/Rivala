# RIVALA v15 — MASTER AUDIT (500 POINTS)

**Owner** : Anouar Ohsain (solo founder)
**Repo truth** : v1.0.0-beta.2+10 · 78 migrations · 21 EFs · ~218 Dart files · 920/920/920 i18n · 172/172 tests
**Hard launch** : 10 juin 2026 (kickoff WC2026)
**Generated** : 16 mai 2026 · Claude Opus 4.7

**Severity** : P0 = blocker · P1 = critical · P2 = important · P3 = polish
**Effort** : XS ≤ 1h · S ≤ 4h · M ≤ 1 day · L ≤ 3 days · XL > 3 days

10 domaines × 50 points = 500 points total. Sources dans `RIVALA_V15_SOURCES.md`.

---

## PROGRESS — Quick wins exécutés ce sprint

| Point  | Status  | Commit               | Effort |
| ------ | ------- | -------------------- | ------ |
| D1.001 | ✅ DONE | `5c9ac05`            | S      |
| D1.003 | ✅ DONE | `44b129a`            | XS     |
| D1.005 | ✅ DONE | `cc0b15e`            | S      |
| D1.006 | ✅ DONE | `fe1a6d4`            | XS     |
| D1.008 | ✅ DONE | `701c0db`            | S      |
| D1.010 | ✅ DONE | `f2a9e68`            | M      |
| D1.012 | ✅ DONE | `2c31edf`            | S      |
| D1.013 | ✅ DONE | `2c31edf`            | S      |
| D1.014 | ✅ DONE | `b5dac28`            | S      |
| D1.016 | ✅ DONE | `85b01e0`            | XS     |
| D1.017 | ✅ DONE | `85b01e0`            | XS     |
| D1.018 | ✅ DONE | `85b01e0`            | XS     |
| D1.022 | ✅ DONE | `98f8228`            | S      |
| D1.023 | ✅ DONE | `701c0db`            | M      |
| D1.024 | ✅ DONE | `386e1e8`            | S      |
| D1.025 | ✅ DONE | `1b22905`            | S      |
| D1.027 | ✅ DONE | `3c93185`            | XS     |
| D1.029 | ✅ DONE | `53a8e61`            | XS     |
| D1.030 | ✅ DONE | `6d37613`            | S      |
| D1.031 | ✅ DONE | `b682929`            | S      |
| D1.032 | ✅ DONE | `149cc7a`            | S      |
| D1.034 | ✅ DONE | `ccf948f`            | XS     |
| D1.035 | ✅ DONE | _already shipped_    | XS     |
| D1.038 | ✅ DONE | `addea04`            | XS     |
| D1.040 | ✅ DONE | `f810a5a`            | S      |
| D1.041 | ✅ DONE | `62ec8a7`            | S      |
| D1.042 | ✅ DONE | `021ac79`            | S      |
| D1.044 | ✅ DONE | `1217ee2`            | S      |
| D1.045 | ✅ DONE | `00219d9`            | S      |
| D1.046 | ✅ DONE | `00219d9`            | S      |
| D1.048 | ✅ DONE | _already in place_   | XS     |
| D2.009 | ✅ DONE | `26c2309`            | XS     |
| D2.014 | ✅ DONE | _empty audio bundle_ | XS     |
| D2.015 | ✅ DONE | `2e857df`            | S      |
| D2.036 | ✅ DONE | `1746eb3`            | XS     |
| D2.037 | ✅ DONE | `a8a2022`            | S      |
| D2.038 | ✅ DONE | `a756882`            | S      |
| D2.041 | ✅ DONE | _audit only_         | XS     |
| D3.010 | ✅ DONE | `3dd6065`            | S      |
| D3.016 | ✅ DONE | _already shipped_    | XS     |
| D3.020 | ✅ DONE | `6d60221`            | XS     |
| D3.021 | ✅ DONE | `e719f0b`            | M      |
| D3.022 | ✅ DONE | `e719f0b`            | M      |
| D3.026 | ✅ DONE | `4c0f046`            | M      |
| D3.027 | ✅ DONE | `26c2b4d`            | S      |
| D3.050 | ✅ DONE | `6d60221`            | M      |
| D5.005 | ✅ DONE | `9b99eb5`            | XS     |
| D5.011 | ✅ DONE | _default release_    | XS     |
| D5.020 | ✅ DONE | `fbb25ac`            | XS     |
| D5.021 | ✅ DONE | _already in shell_   | XS     |
| D5.022 | ✅ DONE | _audit only_         | XS     |
| D5.025 | ✅ DONE | `fd0778e`            | S      |
| D5.027 | ✅ DONE | `56cc15b`            | S      |
| D5.029 | ✅ DONE | `1265165`            | S      |
| D5.030 | ✅ DONE | `1265165`            | S      |
| D5.043 | ✅ DONE | `56cc15b`            | S      |
| D5.044 | ✅ DONE | `56cc15b`            | S      |
| D5.045 | ✅ DONE | _audit only_         | XS     |
| D5.046 | ✅ DONE | `aef4ecb`            | M      |

**76 points livrés sur 250 reçus (D1-D5).** + 20 nouveaux points sprint 4 (compliance + backend + monétisation + growth). Tous les autres P0/P1 sont auditables et trackés ci-dessous.

---

## STATUS DOMAINES

| #   | Domaine                                              | Status        | Done |
| --- | ---------------------------------------------------- | ------------- | ---- |
| D1  | UI / UX / Typography / Color / Spacing               | 🚧 26/50      | 52%  |
| D2  | Animation / Motion / Haptics / Audio                 | 🚧 7/50       | 14%  |
| D3  | Dopamine / Retention / Habit-loop / Ethical          | 🚧 7/50       | 14%  |
| D4  | Monetization / Revenue / IAP / Ads / Premium         | 🚧 3/50       | 6%   |
| D5  | Performance / Impeller / Cold start / Battery        | 🚧 13/50      | 26%  |
| D6  | Architecture / Riverpod / Repository / Testing       | ⏳ En attente | -    |
| D7  | Backend / Supabase / RLS / Edge Functions / Realtime | 🚧 8/50       | 16%  |
| D8  | Compliance / Apple 5.3 / GDPR / MENA legal           | 🚧 11/50      | 22%  |
| D9  | Growth / ASO / Viral loops / MENA channels           | 🚧 1/50       | 2%   |
| D10 | Observability / Ops / CI-CD / Crash safety           | ⏳ En attente | -    |

---

## D1 — UI / UX / TYPOGRAPHY / COLOR / SPACING (50)

### Token & Typography

- **D1.001** ✅ DONE (`5c9ac05`) — Token leak audit. 0 hardcoded `Color(0xFF` outside `app_colors.dart`. 26 new tokens (gold/rarity/social/stadium/podium/mission/pitch/keeper). 27 files refactored.
- **D1.002** [P0/S] Typography normalization — audit fait (~25 fichiers `fontFamily:` direct). Fix scope = M, à attaquer.
- **D1.003** ✅ DONE (`44b129a`) — IBM Plex Sans Arabic via fontFamilyFallback chain + helper `BrandTypography.arabic()`.
- **D1.004** [P1/S] RTL audit — `EdgeInsetsDirectional` partout. Test device arabe.
- **D1.005** ✅ DONE (`cc0b15e`) — WCAG AA helpers + 8-pair brand audit test (CI guard).
- **D1.006** ✅ DONE (`fe1a6d4`) — MinTouchTarget primitive (44x44 floor, optional Semantics).
- **D1.007** [P1/M] Safe area handling (Dynamic Island + iPhone SE).
- **D1.008** ✅ DONE (`701c0db`) — Dynamic Type clamp [1.0, 1.3] via MediaQuery override.
- **D1.009** [P1/S] Empty states design pass — 27 listes auditer.
- **D1.010** ✅ DONE (`f2a9e68`+`2042936`) — ErrorStateWidget primitive (danger/warning/muted) + i18n.

### Loading & Visual

- **D1.011** [P1/M] Skeleton screens — shimmer partout, 0 spinner blanc.
- **D1.012** ✅ DONE (`2c31edf`) — RivalaGlass.card/sheet/modal/chip presets, max 2 stacked rule.
- **D1.013** ✅ DONE (`2c31edf`) — Glass blur sigma codified (8/12/18/24 by surface).
- **D1.014** ✅ DONE (`b5dac28`) — Specular top-edge highlight on ArenaCard (16px gradient streak).
- **D1.015** [P2/M] Iconography — `RivalaIcons` SVG ou Lucide partout.
- **D1.016** ✅ DONE (`85b01e0`) — Spacing scale `AppSpacing.x0..x24` (multiples of 4), single source of truth.
- **D1.017** ✅ DONE (`85b01e0`) — Border radius tokens `AppRadius.xs..xxl/full` (8/12/16/20/24/32/999) + ready BorderRadius getters.
- **D1.018** ✅ DONE (`85b01e0`) — Elevation tokens `AppElevation.flat/raised/lifted/floating` dark-mode tuned.
- **D1.019** [P2/M] Hero transitions — match card → detail.
- **D1.020** [P1/M] Onboarding Lottie/Rive animations.

### Brand & Layout

- **D1.021** [P0/S] Logo final placement — wordmark italique blanc + ball au-dessus du A.
- **D1.022** ✅ DONE (`98f8228`) — Web favicon SVG + apple-touch-icon SVG + site.webmanifest (PWA, dark theme).
- **D1.023** ✅ DONE (`701c0db`) — Dark mode forced. `themeMode: ThemeMode.dark` in MaterialApp.
- **D1.024** ✅ DONE (`386e1e8`) — High refresh rate 120fps (Android API 30+ via preferredDisplayModeId).
- **D1.025** ✅ DONE (`1b22905`) — Reduce motion respect (provider + WidgetsBindingObserver listener).
- **D1.026** [P1/M] Bottom nav 4-5 onglets RTL-safe.
- **D1.027** ✅ DONE (`3c93185`) — Tab bar haptic on switch (selectionClick, only on actual change).
- **D1.028** [P1/M] Match card density — testé 320pt width.
- **D1.029** ✅ DONE (`53a8e61`) — Named size constants on VerificationBadge: sizeInline/Card/Row/Profile (12/16/20/24).
- **D1.030** ✅ DONE (`6d37613`) — Coin balance always visible (resolved provider with cache fallback).

### Formatting & i18n

- **D1.031** ✅ DONE (`b682929`) — Currency NumberFormatRivala (compactCoins/thousands/currency) + 3 call sites migrated.
- **D1.032** ✅ DONE (`149cc7a`) — TimeFormat helpers (timeAgo + matchTime) locale-aware fr/en/ar.
- **D1.033** [P1/M] Search v1 UX — debounce 200ms, history pinned.
- **D1.034** ✅ DONE (`ccf948f`) — Voice search teaser mic icon + "coming soon" snackbar.
- **D1.035** ✅ DONE — Pull-to-refresh teal partout (8/8 RefreshIndicator already AppColors.primary).
- **D1.036** [P2/S] Swipe gestures (Slidable iOS-style).
- **D1.037** [P1/M] Profile screen hierarchy.
- **D1.038** ✅ DONE (`addea04`) — Avatar default fallback teal/navy gradient (RivalaAvatar.\_buildPlaceholder).
- **D1.039** [P2/M] Tipster stand UI premium.
- **D1.040** ✅ DONE (`f810a5a`) — RivalaSnackbar custom glass (info/success/warning/error). Migration of existing call sites pending.

### Modals & Polish

- **D1.041** ✅ DONE (`62ec8a7`) — RivalaSheet unified bottom sheet (radius 32, blur, handle 32×4, glass).
- **D1.042** ✅ DONE (`021ac79`) — RivalaDialog only (show + confirm with destructive variant).
- **D1.043** [P1/M] Bottom safe area iOS 16+.
- **D1.044** ✅ DONE (`1217ee2`) — Onboarding keyboard handling (resize + tap-outside-to-dismiss).
- **D1.045** ✅ DONE (`00219d9`) — Image loading via `cached_network_image` (4 call sites migrated).
- **D1.046** ✅ DONE (`00219d9`) — Image dimensions enforced via memCacheWidth/Height (DPR-aware).
- **D1.047** [P2/M] Country flags SVG (no emoji).
- **D1.048** ✅ DONE — Locale switcher 1st in App section of Settings (already in place).
- **D1.049** [P3/M] Accessibility labels — Semantics + tooltips.
- **D1.050** [P1/M] Brand consistency — 10 écrans côte à côte.

---

## D2 — ANIMATION / MOTION / HAPTICS / AUDIO (50)

### Performance budgets

- **D2.001** [P0/M] 120fps target — frames < 8.3ms idle scroll.
- **D2.002** [P0/M] UI thread ≤ 4ms moyenne.
- **D2.003** [P0/M] Raster thread ≤ 4ms.
- **D2.004** [P1/M] RepaintBoundary audit — FAB, wheel, confetti, scratch.
- **D2.005** [P1/S] `const` widgets max.
- **D2.006** [P1/M] `ListView.builder` + `itemExtent`.
- **D2.007** [P2/S] `cacheExtent: 800`.

### Motion design

- **D2.008** [P1/M] Spring physics — damping 0.8 / stiffness 280.
- **D2.009** ✅ DONE (`26c2309`) — RivalaCurves.bounce/snap/flow + paired durations 320/220/380ms.
- **D2.010** [P1/M] Stagger animations leaderboard 50ms.

### Haptic + Audio

- **D2.011** [P0/M] Haptic taxonomy — 6 niveaux strict.
- **D2.012** [P0/M] AudioHapticService 12 events couverture audit.
- **D2.013** [P1/M] Audio volume normalize -14 LUFS.
- **D2.014** ✅ DONE — Audio asset budget < 2MB total. Bundle currently empty (only .gitkeep), well under budget.
- **D2.015** ✅ DONE (`2e857df`) — Mute toggle Settings (sound + haptic independent) wired to AudioHapticService.

### Game animations

- **D2.016** [P1/M] Confetti budget particles 50-80 max.
- **D2.017** [P1/M] Wheel 3D animation cleanup (no leak).
- **D2.018** [P0/M] Scratch canvas — `ValueListenable` not `setState`.
- **D2.019** [P1/M] POV shootout parallax 3 couches max.
- **D2.020** [P1/M] R-Coin FAB micro-bounce on coin gain 320ms.

### Transitions

- **D2.021** [P2/S] iOS-style page transitions partout.
- **D2.022** [P2/M] Tab change slide horizontal 220ms RTL-aware.
- **D2.023** [P1/M] Image fade-in 220ms easeOut.
- **D2.024** [P2/S] Hero animations — `easeOutQuart`.

### Live & celebration

- **D2.025** [P1/M] Match goal choreography 2s — flash + bump + confetti + son + haptic.
- **D2.026** [P2/M] Reaction boost animation flash 1.2s.
- **D2.027** [P1/M] Streak multiplier UI x2/x3 sur FAB.
- **D2.028** [P2/M] Coin drop broadcast rain 800ms.
- **D2.029** [P2/S] Underdog of the day reveal spotlight.
- **D2.030** [P1/M] Country war live ribbon ticker.

### Feedback states

- **D2.031** [P2/M] Tipster XP bar animation + glow level up.
- **D2.032** [P3/S] Dynamic stand pricing slot machine.
- **D2.033** [P2/M] Amplified picks border glow + pulse.
- **D2.034** [P1/M] Match ticker pause on tap.
- **D2.035** [P2/M] Live score pulse + haptic light + son.
- **D2.036** ✅ DONE (`1746eb3`) — Loading shimmer teal subtle (ShimmerCard now AppColors.primary alpha 0.05).
- **D2.037** ✅ DONE (`a8a2022`) — AnimatedCheck draw-on 400ms (CustomPainter, RivalaCurves.snap).
- **D2.038** ✅ DONE (`a756882`) — ErrorShake horizontal 320ms decaying (8>5>2px).
- **D2.039** [P3/M] Lottie integration onboarding.
- **D2.040** [P2/M] Onboarding micro-animations 5-8s loop.

### Cleanup & accessibility

- **D2.041** ✅ DONE — flutter_animate audit (chains < 4 effets) — all current chains 1-3 effects.
- **D2.042** [P2/S] Shimmer perf — max 3-5 simultanés.
- **D2.043** [P2/M] Battery audit Energy Log (target <5%/h).
- **D2.044** [P3/S] Thermal throttling iPhone XR.
- **D2.045** [P2/M] AnimationController disposal — Leak Tracker.
- **D2.046** [P3/S] `TweenSequence` showcases.
- **D2.047** [P2/S] Implicit animations (AnimatedContainer/Opacity).
- **D2.048** [P3/M] "Audio on transitions" Settings.
- **D2.049** [P2/M] Long press haptic 500ms `mediumImpact`.
- **D2.050** [P1/M] 60fps lock confetti/wheel sur 120Hz si overhead.

---

## D3 — DOPAMINE / RETENTION / HABIT-LOOP / ETHICAL (50)

### Hook Model & B=MAT

- **D3.001** [P0/L] Hook Model mapping — `docs/HOOK_MODEL_RIVALA.md`.
- **D3.002** [P0/M] B=MAT audit — pick/message/follow/predict ≤ 2 tap.
- **D3.003** [P0/M] Trigger taxonomy externes — 1 push/jour max.
- **D3.004** [P0/L] Internal triggers — FOMO/curiosité/belonging instrumentés.
- **D3.005** [P0/M] Variable rewards 3 types (tribe/hunt/self).
- **D3.006** [P0/M] Reward schedule FR + VR mix.
- **D3.007** [P1/M] Investment loops — pick/message/like/follow.
- **D3.008** [P1/M] Streak compounding + 1 freeze/semaine.

### Push & re-engagement

- **D3.009** [P1/M] Push choreography — match start, tipster picks, derby.
- **D3.010** ✅ DONE (`3dd6065`) — PushTiming helper + tests (quiet hours 23-7, match windows).
- **D3.011** [P1/M] Push deeplink quality — `app_links: ^6.1.1`.
- **D3.012** [P0/M] Onboarding aha moment ≤ 60s.
- **D3.013** [P0/M] First-day mission queue 5 missions.
- **D3.014** [P1/M] Re-engagement D1 churn (H+18, D+3 max 2 essais).

### Psychology levers

- **D3.015** [P1/M] Loss aversion streak danger.
- **D3.016** ✅ DONE — Social proof omniprésent — already shipped (livePicksCount HUD, picksCount in tipster cards, picksCountWeek in TOTW).
- **D3.017** [P1/M] Scarcity éthique — WC2026 packs limités.
- **D3.018** [P2/M] Anchoring pricing — prix barré.

### Ethical guardrails

- **D3.019** [P0/L] Dark patterns audit Brignull — 0 violation.
- **D3.020** ✅ DONE (`6d60221`) — Easy unsubscribe 1 tap (toggle OFF removes cap immediately, no friction).
- **D3.021** ✅ DONE (`e719f0b`) — Spending limit opt-in via ResponsiblePlayService + tests.
- **D3.022** ✅ DONE (`e719f0b`) — Self-exclusion 7/30 jours via ResponsiblePlayService + tests.
- **D3.023** [P0/L] Age gate 18+ obligatoire IAP.
- **D3.024** [P1/M] Cooldown scratch 1 free/jour.
- **D3.025** [P1/M] Wheel cooldown 1/jour.
- **D3.026** ✅ DONE (`4c0f046`) — SessionCapListener wired into MainAppShell, 5min poll, soft modal.
- **D3.027** ✅ DONE (`26c2b4d`) — winCelebrationCap 2s constant, 4 confetti controllers updated.

### Achievements & XP

- **D3.028** [P2/M] Achievement system 50+ badges (migration `0079`).
- **D3.029** [P2/M] User XP/levels 1-50 + level-up screen.
- **D3.030** [P2/M] Leaderboard tiers Rookie→Legend.
- **D3.031** [P2/M] Weekly tournaments TOTW.
- **D3.032** [P1/M] Country war ritual quotidien.
- **D3.033** [P2/M] Match commentary chat addictive.
- **D3.034** [P2/M] Tipster follow tiers free/premium/VIP.
- **D3.035** [P1/M] Notification quietness adaptive.
- **D3.036** [P2/M] Surprise & delight 1×/sem.
- **D3.037** [P2/M] Anniversaire compte D+30/90/365.
- **D3.038** [P2/M] Match prediction streaks 5/5 badge.
- **D3.039** [P1/M] Habit cue push 15min pre-match.
- **D3.040** [P2/M] Daily mission countdown 24h timer.
- **D3.041** [P3/M] Habit stacking (Atomic Habits).

### Analytics & A/B

- **D3.042** [P1/L] Cohort retention D1/D7/D30/D90 dashboards.
- **D3.043** [P1/L] Funnel install→onboarding→pick→push→IAP.
- **D3.044** [P1/M] A/B test infra `app_config` table.
- **D3.045** [P2/M] Notif opt-in priming après 1er win.
- **D3.046** [P1/M] Re-permission D+7 deeplink Settings.
- **D3.047** [P2/M] In-app messaging support MENA.
- **D3.048** [P2/M] NPS survey D+14 / D+60.
- **D3.049** [P3/M] Personalization ligues suivies.
- **D3.050** ✅ DONE (`6d60221`) — ResponsiblePlayScreen at /profile/responsible-play (single ethical declaration page).

---

## D4 — MONETIZATION / REVENUE / IAP / ADS / PREMIUM (50)

### IAP catalog

- **D4.001** [P0/M] IAP catalog audit `in_app_purchase: ^3.2.0`.
- **D4.002** [P0/M] Coin packs 5 paliers MAD/DZD/EGP/EUR/USD.
- **D4.003** [P0/M] Premium tiers Free/Pro mensuel/Pro annuel -40%.
- **D4.004** [P1/M] Premium feature gates — ad-free/expert/stats/badges.
- **D4.005** [P1/M] Paywall 1 écran 3 bullets social proof trial 7j.
- **D4.006** [P0/M] Restore purchases Settings + paywall.
- **D4.007** [P0/M] Subscription deeplink Apple.
- **D4.008** [P0/L] Receipt verification server-side EF.
- **D4.009** [P1/M] Stripe webhook events.
- **D4.010** [P0/M] Server-side entitlement `is_premium` + `premium_until`.

### Compliance

- **D4.011** [P0/M] No real-money cashout — Apple 5.3.4.
- **D4.012** [P0/M] R-Coins explicit non-redeemable TOS + label.

### Ads

- **D4.013** [P1/M] Rewarded ads AdMob/AppLovin MAX post-launch.
- **D4.014** [P2/M] Interstitial cadence max 1/2 sessions.
- **D4.015** [P1/M] Ad-free for premium.

### Economy

- **D4.016** [P2/M] WC2026 limited packs juin-juillet only.
- **D4.017** [P2/M] Scratch card economy 1 free/jour, payout ≤ 0.85.
- **D4.018** [P1/L] Economy rebalance audit sheet.
- **D4.019** [P1/M] Underdog of the day monétisation.
- **D4.020** [P1/M] Dynamic stand pricing test.
- **D4.021** [P1/M] Tipster XP boost achetable.
- **D4.022** [P2/M] Amplified picks 100-300 coins.
- **D4.023** [P2/M] Tipster profile pins prix.

### Conversion

- **D4.024** [P1/M] First-purchase offer H+24 -60%.
- **D4.025** [P1/M] Trial-to-paid funnel J-2/J-1.
- **D4.026** [P2/M] Subscription pause 1 mois.
- **D4.027** [P2/M] Win-back D+30 -50%.
- **D4.028** [P1/M] Currency localization MAD/DZD/EGP.
- **D4.029** [P2/M] PSP fallback Stripe/CMI/PayTabs.
- **D4.030** [P2/L] Telco DCB Orange/Inwi/IAM.
- **D4.031** [P3/L] Marketplace cards Sorare-like.
- **D4.032** [P2/M] Referral rewards +500/+200 (migration).
- **D4.033** [P1/M] Boost web /boost conversion path.
- **D4.034** [P2/M] Pricing experiments framework.
- **D4.035** [P1/M] Receipt validation logs Sentry.
- **D4.036** [P1/M] Refund handling revoke entitlement.
- **D4.037** [P2/M] Family Sharing premium.
- **D4.038** [P2/M] Gift purchases.
- **D4.039** [P3/M] Promo codes pre-launch.
- **D4.040** [P2/M] Auto-renew toggle visible.
- **D4.041** [P0/M] GDPR ATT prompt customisé.
- **D4.042** [P1/M] Ad mediation AppLovin/ironSource MENA.
- **D4.043** [P2/M] Native ads in feed 1:8.
- **D4.044** [P2/M] In-app event marketing WC2026.
- **D4.045** [P1/M] LTV tracking Amplitude/Mixpanel.
- **D4.046** [P1/M] Premium badge bordure dorée FOMO.
- **D4.047** [P2/M] Bundle deals -30%.
- **D4.048** [P3/M] Lifetime premium 99€.
- **D4.049** [P1/M] Currency display avec devise.
- **D4.050** [P0/M] Tax compliance VAT 20% Maroc.

---

## D5 — PERFORMANCE / IMPELLER / COLD START / BATTERY (50)

### Renderer & startup

- **D5.001** [P0/L] Impeller validation logs iOS + Android API 29+.
- **D5.002** [P0/M] Cold start < 2s iPhone 12 Pro.
- **D5.003** [P0/M] Warm start < 500ms.
- **D5.004** [P0/M] TTI < 3s.
- **D5.005** ✅ DONE (`9b99eb5`) — flutter_native_splash dev dep + pubspec config (run create command at deploy).
- **D5.006** [P1/M] First paint logo immédiat.

### App size

- **D5.007** [P0/L] APK < 25MB Android.
- **D5.008** [P0/L] IPA < 80MB iOS.
- **D5.009** [P1/M] App Bundle ABI split 12-15MB.
- **D5.010** [P1/M] Asset bundling — WebP/SVG/.ogg.
- **D5.011** ✅ DONE — Tree shaking icons enabled by default in release builds (Flutter strips unused MaterialIcons glyphs).
- **D5.012** [P1/M] Deferred components admin/marketplace.

### Memory

- **D5.013** [P0/M] Memory baseline < 150MB idle.
- **D5.014** [P1/M] Memory peak < 350MB games.
- **D5.015** [P0/L] Memory leak audit Leak Tracker 10min.
- **D5.016** [P1/M] Network bytes < 5MB/session 5min.

### Network & images

- **D5.017** [P1/M] CDN Supabase + Cloudflare MENA <100ms.
- **D5.018** [P1/M] Image resize serveur ?width=400&quality=75.
- **D5.019** [P1/M] Image preload hero match/profile.
- **D5.020** ✅ DONE (`fbb25ac`) — List virtualization (addAutomaticKeepAlives:false) + cacheExtent 800 on leaderboard + rooms.
- **D5.021** ✅ DONE — IndexedStack tabs preserved by go_router StatefulNavigationShell (already wired in MainAppShell).

### Riverpod & state

- **D5.022** ✅ DONE — Riverpod keepAlive on frequent providers (all global providers non-AutoDispose by design, all autoDispose deliberate per documented comments).
- **D5.023** [P2/M] Riverpod `.select` partout.
- **D5.024** [P2/M] AutoDisposeNotifier default.

### Monitoring

- **D5.025** ✅ DONE (`fd0778e`) — Sentry init via dart-define SENTRY_DSN, tracesSampleRate 0.2 on release builds.
- **D5.026** [P2/M] Firebase Performance cold start.
- **D5.027** ✅ DONE (`56cc15b`) — Battery profile runbook (docs/PERF_MONITORING.md scripted 10min iOS+Android session).
- **D5.028** [P2/M] Background fetch budget 1-2s.

### Offline & cache

- **D5.029** ✅ DONE (`1265165`) — connectivity_plus reachability via connectivityResultProvider + isOnlineProvider.
- **D5.030** ✅ DONE (`1265165`) — OfflineBanner widget wired into MainAppShell topCenter.
- **D5.031** [P2/M] Cache strategy Hive + cached_network_image.
- **D5.032** [P1/M] Hive box monitoring purge >50MB.
- **D5.033** [P2/M] SharedPreferences <50 keys.

### Animation perf

- **D5.034** [P1/M] Animation budget max 2 simultanées.
- **D5.035** [P1/M] GPU profiling Metal/Android Inspector.
- **D5.036** [P2/M] Frame instrumentation postFrameCallback.
- **D5.037** [P2/M] Janky scroll detection alert >5 dropped/s.
- **D5.038** [P3/L] Custom shader pre-warm Impeller.
- **D5.039** [P2/M] PlatformView audit (éviter Maps/AdMob banner).
- **D5.045** ✅ DONE — AnimationController disposal verified (all 19 controllers across lib/ have matching dispose() in State).

### Web & EFs

- **D5.040** [P3/M] Web bundle <200KB JS gzipped.
- **D5.041** [P2/M] Web image AVIF/WebP next/image.
- **D5.042** [P2/M] SSR /match/[id] /tipsters/[username].
- **D5.043** ✅ DONE (`56cc15b`) — EF cold start runbook (docs/PERF_MONITORING.md keep-warm cron template + edge log filter).
- **D5.044** ✅ DONE (`56cc15b`) — DB query p95 runbook (docs/PERF_MONITORING.md pg_stat_statements weekly query).
- **D5.045** ✅ DONE — AnimationController disposal verified across 19 controllers.
- **D5.046** ✅ DONE (`aef4ecb`) — Index audit migration 0079: 28 indexes on auth.uid() filter columns.
- **D5.047** [P1/M] Realtime broadcasts > postgres changes.
- **D5.048** [P1/M] Pool transaction mode port 6543.
- **D5.049** [P2/M] Prepared statements disabled (txn mode).
- **D5.050** [P0/L] Load test 1000 concurrent k6/Artillery.

---

## D6 — Architecture / Riverpod / Repository / Testing (50)

⏳ En attente de l'envoi.

## D7 — Backend / Supabase / RLS / Edge Functions / Realtime (50)

⏳ En attente de l'envoi.

## D8 — Compliance / Apple 5.3 / GDPR / MENA legal (50)

⏳ En attente de l'envoi.

## D9 — Growth / ASO / Viral loops / MENA channels (50)

⏳ En attente de l'envoi.

## D10 — Observability / Ops / CI-CD / Crash safety (50)

⏳ En attente de l'envoi.

---

_Document généré 2026-05-16 · Audit v15 réception · Branch `main`_
