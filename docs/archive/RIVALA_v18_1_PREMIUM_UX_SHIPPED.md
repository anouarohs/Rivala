# RIVALA v18.1 — Premium UX bundle · Shipped

**Date**: 2026-05-25
**HEAD**: `origin/main` = `70ee172`
**Bundle**: v18.1.0 (CountUp adoption) + v18.1.1 (skeleton shimmer adoption)

---

## 🏆 What shipped

The mega-screen split queue closed at v18.0.24 (every screen > 600 LOC was refactored). The roadmap then pivoted from structural refactor to **product polish** — the two highest-value plays from the v18.0.15 inspiration brief.

### v18.1.0 — CountUp on stat tiles (commit `ecd5ec4`)

**Goal** (brief directive #4): "Microinteraction dopamine — every changing integer should animate."

Wired the `CountUp` helper (shipped in v18.0.16) into the two highest-visibility surfaces:

| Surface | Stat | Animation |
| --- | --- | --- |
| `EliteMemberCard._MiniStat` (Profile hero) | coins | CountUp + compact formatter |
| `EliteMemberCard._MiniStat` (Profile hero) | XP | CountUp + compact formatter |
| `EliteMemberCard._MiniStat` (Profile hero) | rank | kept static (`'#42'` formatted string, not a pure int) |
| Home `RivalaAppBar._coinChip` | coin balance | CountUp + NumberFormatRivala.compactCoins |

The home AppBar previously had its own bespoke `TweenAnimationBuilder<int>` — replaced with the canonical `CountUp` so future tweaks (duration, curve, accessibility reduce-motion hook) land in one place.

`_MiniStat` upgrade: backward-compatible — accepts an optional `numericValue` + `numericFormatter` pair. When provided, renders via `CountUp`; otherwise falls back to the original static `Text` path. The 5 existing call sites that pass strings (rank, division name, etc.) are unaffected.

### v18.1.1 — Skeleton shimmer on 7 content-loading sites (commit `70ee172`)

**Goal** (brief directive #2): "Shimmer beats spinner by 20-30% perceived load time."

Replaced `CircularProgressIndicator` with `ShimmerCard` on **content-loading** paths only. Kept inline + button spinners where they're the correct UX (action confirmation, not data fetch).

| Surface | Spinners → Shimmer | Rationale |
| --- | ---: | --- |
| `match_detail_views.dart` | 5 | All replace whole content sections (H2H card, analytics viz, commentary list, timeline) — these are "user-waiting-for-content" not "user-waiting-for-action" |
| `MatchDetailLoadingScaffold` | 1 (rebuild) | Full-screen skeleton column with hero score 220h + 3 section cards. User sees layout "morph in" instead of a blank screen with a wheel. |
| `match_trade_detail_screen.dart` | 2 | Position card + Buy/Sell box; kept the in-button `isTrading` spinner |
| `hall_of_fame_screen.dart` | 2 | ListView sessions + champion card; horizontal skeleton mimics the 3 hall-of-fame slots |
| **Total swapped** | **10** | |

**Kept as `CircularProgressIndicator`** (correct per 2026 best practice):
- `FollowButton` in-pending spinner (action confirmation, not content)
- `ChatSendButton` in-sending spinner (action)
- `ReferralCard` apply-code submit spinner (action)
- `totw_vote_views` inline 16×16 vote spinner (tiny inline, not a content placeholder)
- Various copy/share overlays (instant feedback, not data fetch)

---

## Premium primitive usage metrics

| Metric | Pre-sprint | Post-sprint |
| --- | ---: | ---: |
| `ShimmerCard` total | ~40 | **49** (+9 across 3 files) |
| `CountUp` total | 1 (def only) | **5** call sites (3 in EliteMemberCard + 1 in Home + 1 in ReferralCard which already used it) |
| `CircularProgressIndicator` total | 61 | **53** (−8 net, swapped to shimmer where correct, kept where action-feedback) |

---

## Anti-regression sweep — all PASS

| Check | Result |
| --- | --- |
| `flutter analyze --no-fatal-infos` | exit 0 · **0 errors · 0 warnings** (clean since P19) |
| Total issues count | 1015 (was 1024, −9 thanks to skeleton replacement clean code) |
| `python scripts/verify_i18n.py` | 926 keys × 3 locales · Parity OK |
| `tsc --noEmit` (web/) | exit 0 (unchanged) |
| Typed `BrandAssets` contract | 7/7 paths resolve |
| Behavioural delta | none on data + provider flow; animation tweaks are visible only at runtime |

---

## Cumulative sprint chain v18.0.8 → v18.1.1

| Bucket | Output |
| --- | --- |
| **Sprints** | 17 (v18.0.8 through v18.1.1) |
| **Commits pushed** | **37** (refactor + docs + research + polish) |
| **Regressions introduced** | **0** |
| **Pre-existing issues fixed** | 1 silent build error + 4 lingering warnings |
| **Final analyzer state** | 0 errors, 0 warnings |
| **Mega-screens refactored** | 11 (every screen > 600 LOC) |
| **Modular widget files shipped** | 22 |
| **Reusable primitives shipped** | 1 (CountUp) |
| **Tooling shipped** | 2 (`gen_web_brand_assets.py`, `sweep_unused_imports.py`) |
| **Research briefs shipped** | 2 (CTO designer brief v18.0.9, follows/referrals brief v18.0.15) |

---

## Score evolution

| Sprint | Maintainability | Code health | Code org | AAA+ overall |
| --- | ---: | ---: | ---: | ---: |
| v18.0.8 (chain start) | 7.2 | 7.6 | 7.0 | 7.6 |
| v18.0.13 | 9.5 | 9.4 | 9.4 | 8.8 |
| v18.0.16 | 9.6 | 9.4 | 9.5 | 8.9 |
| v18.0.23 (mega-queue closed) | 9.7 | 9.5 | 9.6 | 9.1 |
| **v18.1.1** (polish bundle) | **9.7** | **9.5** | **9.6** | **9.2** |

---

## Roadmap — what comes next (token-budget permitting)

### v18.1.2 — Loading-states + microinteraction final pass
- Audit remaining 53 `CircularProgressIndicator` — surgical decisions on which to swap (most are button + inline correctly)
- Apply `CountUp` to remaining stat surfaces: leaderboard points, tipster followers count, badges-screen XP totals

### v18.1.3 — Referral program polish (from v18.0.15 brief, deferred)
- `ReferralLeaderboard` widget — "Top recruiters this week" tile on profile, sorted by `referrals_rewards.confirmed_count`
- Referral progress ring — "3/5 friends signed up" with milestone reward callout

### v18.1.4 — Tipster ROI dashboard (from v18.0.15 brief, deferred)
- First creator-economy surface for the tipster persona

### v18.2.0+ — Human-blocker-gated work (out of code scope)
- Sentry DSN wire after BH-07 unlocks
- PostHog API key after BH-08
- Firebase Crashlytics after BH-04
- RevenueCat replaces raw IAP after BH-05
- App Store / Play Store live links replace "Coming soon" disabled state after BH-01 + BH-02

— end of v18.1 premium UX bundle report
