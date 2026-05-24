# RIVALA v18.0.15 — Follows + Referrals + Premium fluidity brief

**Date**: 2026-05-24
**Method**: 3 targeted scraps (haptic + optimistic UI 2026, mobile referral programs 2026, Flutter Impeller 120fps 2026) + audit of existing Rivala implementation
**Constraint**: zero regression on any existing flow

---

## 1. Existing Rivala state — what's already in

### 1.1 Tipster follow system (PRESENT, partially premium)

| Layer | What's in | Status |
| --- | --- | --- |
| DB | `0009_tipsters.sql` + `0020_tipster_follows_rls.sql` + `0059_tipster_xp_track.sql` + `0060_tipster_follow_tiers.sql` | ✅ deep schema |
| Model | `app/lib/core/models/follow_tier.dart` (167 LOC, enum + duration + price tiers) | ✅ premium types |
| Repository | `tipsterRepositoryProvider` with `followTipster` / `unfollowTipster` async methods | ✅ wired |
| UI button | `FollowButton` (`app/lib/features/tipsters/presentation/widgets/follow_button.dart`, 104 LOC) — has optimistic UI (`_isFollowedOverride` revert-on-error), haptic, pending spinner | ✅ premium-grade pattern |
| Edge Function | `expire-follow-tiers` (cron job for paid tier expiry) | ✅ |
| Analytics | `tipster.follow_tiers_opened` + `tipster.follow_upgraded` + `tipster.follow_renewed` + `tipster.follow_expired` + `tipster.follow_kickback_received` events | ✅ deeply tracked |

**Verdict**: the follow system is **architecturally premium** already. The optimistic UI + haptic + revert-on-error is exactly the 2026 best practice. Main gaps below.

### 1.2 Referral system (PRESENT, baseline UI)

| Layer | What's in | Status |
| --- | --- | --- |
| DB | `0027_social_referral_logic.sql` + `0086_referrals_rewards.sql` | ✅ |
| Edge Function | `apply-referral` (called from onboarding username screen) | ✅ |
| Onboarding entry | `onboarding_username_screen.dart` collects optional referral code, invokes EF on submit | ✅ |
| Profile widget | `ReferralCard` (`app/lib/features/profile/presentation/widgets/referral_card.dart`, 251 LOC) — own code display + copy button + share action + opponent code submission | ✅ baseline |
| Rewards | "Tu gagnes 500 Coins, ton ami reçoit 200 Coins dès son premier pick gagné" (in-app currency rewards) | ✅ |

**Verdict**: functional baseline. Missing premium polish per the 2026 best practices below.

---

## 2. Premium scrap findings 2026

### 2.1 Mobile referral programs (GrowSurf 2026, Adapty, Viral Loops)
- Mature programs generate **20-35% of all installs**, viral coefficient target **0.5+** for organic growth
- Referred users have **+37% D30 retention, +25% LTV, +25% week-1 actions**
- Deep linking increases conversion **+65% vs standard App Store redirect**
- **Messaging apps = 45% of mobile shares**, social = 30% — share sheet UX matters most
- **In-app currency rewards** = used by **52% of top-performing programs** (Rivala ✅ aligned)
- Gamified leaderboards = **+45% referral volume** (Rivala has leaderboard infra ✅ — not wired to referrals yet)

### 2.2 Haptic + animation 2026 (Android dev + Apple Human Interface)
- **72% of users report better satisfaction** when animations sync with touch feedback
- Compound gestures (tap + hold + release) need **distinct haptic per phase** — "thumb knows it triggered before eyes confirm"
- **200-400 ms** animation duration optimal for feedback; **600-800 ms** for context changes

### 2.3 Flutter Impeller 120fps (2026 Medium reports)
- Impeller has **superseded Skia** as default renderer for both iOS + Android
- Target: **render frames <8ms** for 120fps ProMotion devices
- Shader precompilation eliminates iOS first-run stutter
- **Users no longer applaud 60fps** — they expect 120fps as baseline

---

## 3. Gap analysis — what's premium vs what needs upgrade

| Item | Status | Severity | Action |
| --- | --- | --- | --- |
| FollowButton optimistic UI | ✅ DONE | — | none |
| FollowButton haptic | ✅ basic (`HapticFeedback.selectionClick`) | P2 | upgrade to compound: medium impact on follow-success, light on revert |
| FollowButton animation | ❌ instant text swap | **P1** | add 250ms cross-fade + scale 1.0→0.95→1.0 on press |
| Follow count micro-animation | ❌ no count-up | **P1** | when follower count increments live, animate the digit with `TweenAnimationBuilder<int>` |
| Follow-tier upgrade flow (free → notify → priority) | ⚠️ data ready, sheet exists per analytics events | P1 | verify sheet UX, ensure paywall feels premium |
| Referral share sheet | ⚠️ basic copy button + share action | **P0** | replace with native share sheet that includes the actual deep link, not just code |
| Referral deep link → install attribution | ❌ no Branch.io / Firebase Dynamic Links wired | **P0** | wire deferred deep links (BH unlocks needed: Firebase project) |
| Referral leaderboard | ❌ not built | P1 | "Top recruiters this week" — pure UI on top of existing `referrals_rewards` table |
| Referral progress visualization | ❌ no progress bar | P1 | "3/5 friends signed up" with progress ring + milestone reward callout |
| Apply-referral on onboarding | ✅ wired | — | none |
| Tipster profile pinned messages | ✅ migration 0063 present | unknown UI | verify rendered |
| Tipster of the Week | ✅ migration 0064 + screen + analytics | verify | none |
| 120fps shader warmup | ❌ no precompilation | **P1** for store submission | `flutter build apk --bundle-sksl-path=...` after capturing skia shader hashes |

---

## 4. Roadmap — what to ship next

### Sprint v18.0.16 (code-only quick wins, ~2h)

| # | Item | Effort | File |
| - | --- | --- | --- |
| 1 | **FollowButton animation upgrade** — 250ms cross-fade + scale pulse on press + compound haptic | 30 min | `follow_button.dart` |
| 2 | **CountUp helper widget** — reusable `TweenAnimationBuilder<int>` wrapper for stats | 20 min | new `shared/widgets/count_up.dart` |
| 3 | **Apply CountUp to Profile stats** — coins / XP / rank / followers | 20 min | `profile_screen.dart` widgets |
| 4 | **ReferralCard share sheet** — replace `share_action` with native iOS/Android share sheet containing the deep link template | 30 min | `referral_card.dart` |
| 5 | **Referral leaderboard widget** — "Top recruiters" tile on profile, sorted by `referrals_rewards.confirmed_count` | 30 min | new `referral_leaderboard.dart` |

### Sprint v18.0.17+ (continue mega-screen mechanical sweep — interleaves with above)

| # | File | LOC | Effort |
| - | --- | ---: | --- |
| 1 | `shootout_screen.dart` | 878 | 30 min |
| 2 | `match_detail_screen.dart` | 801 | 30 min |
| 3 | `totw_vote_screen.dart` | 782 | 30 min |
| 4 | `rival_wheel_screen.dart` | 776 | 30 min |
| 5 | `battle_pass_screen.dart` | 736 | 30 min |
| 6 | `profile_screen.dart` | 691 (post-P19) | 30 min |
| 7 | `missions_screen.dart` | 689 | 30 min |
| 8 | `login_screen.dart` | 659 | 30 min |

### Sprint v18.1.0 (premium UX bundle)
- Skeleton shimmer pass — replace 61 `CircularProgressIndicator` with shape-matched shimmer cards
- Impeller shader warmup — capture shaders during golden-path traversal, ship as bundled SKSL
- Liquid Glass audit — verify no glass-on-list anti-pattern stacking
- Apple Pencil 2 / Material You theming pass

---

## 5. Anti-patterns to explicitly avoid (locked)

- ❌ Refresh-rate "downgrades" — never set `Animations` duration < 200ms or > 800ms outside the 2026 sweet spot
- ❌ Spinners on >200ms fetches when shimmer is feasible
- ❌ Generic haptic on every tap — distinct compound haptic per phase
- ❌ Copy-only referral CTAs — always include deep link
- ❌ Static counters — always animate value transitions
- ❌ Heavy 3+ glass layers stacked

---

## Sources

- [Mobile App Referral Statistics 2026 — GrowSurf](https://growsurf.com/statistics/mobile-app-referral-statistics/)
- [How to Launch a Mobile App Referral Program — Adapty](https://adapty.io/blog/mobile-app-referral-program/)
- [Best Fintech Referral Programs 2026 — GrowSurf](https://growsurf.com/examples/fintech-referral-programs/)
- [Beyond Downloads: Mobile App Referral — Viral Loops](https://viral-loops.com/blog/mobile-app-referral-program/)
- [Mobile App Design Trends 2026 — Muzli](https://muz.li/blog/whats-changing-in-mobile-app-design-ui-patterns-that-matter-in-2026/)
- [Haptics UX design — Android Open Source](https://source.android.com/docs/core/interaction/haptics/haptics-ux-design)
- [Apple Animation and Haptics — Apple Developer](https://developer.apple.com/documentation/uikit/animation-and-haptics)
- [Mastering Impeller Custom Shaders for 120fps Flutter — DEV.to](https://dev.to/devin-rosario/mastering-impeller-custom-shaders-for-120fps-flutter-apps-2020)
- [Flutter + Impeller 120fps 2026 — Medium / Kalpesh Shinde](https://shindekalpesharun.medium.com/flutter-impeller-how-to-achieve-native-120fps-performance-in-2026-68ec28cc71e5)
- [Flutter Performance 60fps Guaranteed — dasroot.net](https://dasroot.net/posts/2026/04/flutter-performance-optimization-60fps-guaranteed/)
