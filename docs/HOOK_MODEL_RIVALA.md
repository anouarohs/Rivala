# Rivala — Hook Model Mapping (D3.001 / D3.002 / D3.004 / D3.005 / D3.006)

Generated 2026-05-16. Maps every retention loop in Rivala to the four
phases of Nir Eyal's Hook Model (Trigger → Action → Variable Reward
→ Investment) plus B=MAT (Behaviour = Motivation × Ability × Trigger)
analysis.

This document is the source of truth for retention design decisions.
When in doubt about whether a feature should ship, run it through the
checklist at the bottom.

---

## Phase 1 — Triggers

### External triggers

| Surface                        | Frequency cap                  | Permission gate           |
| ------------------------------ | ------------------------------ | ------------------------- |
| Push: match start (-15 min)    | Unlimited (per followed match) | iOS APNS / Android FCM    |
| Push: tipster pick             | Max 3/day per tipster followed | Same                      |
| Push: derby reminder (-1h)     | Max 1/day                      | Same                      |
| Push: re-engagement (D+3, D+7) | Max 2 cumulative               | Same                      |
| Email: weekly digest           | 1/week, opt-in                 | Email confirmed at signup |
| In-App Banner: live goal       | Cooldown 30s per match         | Always-on (in-app only)   |
| In-App Banner: coin drop       | Per drop event                 | Same                      |

External trigger budget per active user per day: **~3 pushes max**
during quiet hours respect window (07:00–23:00 local). Anything beyond
this saturates and triggers OS-level disable.

### Internal triggers (instrumented)

| Internal feeling                | Surface that resolves it                                | Analytics event                |
| ------------------------------- | ------------------------------------------------------- | ------------------------------ |
| FOMO ("did I miss a goal?")     | Live ticker bar + match dynamic island                  | `match.dynamic_island_seen`    |
| Curiosity ("who's winning?")    | Home featured match hero card                           | `home.featured_match_seen`     |
| Belonging ("my tribe")          | Country war live ribbon + chat room badge               | `home.country_war_seen`        |
| Self-validation ("am I right?") | Pick result reveal + leaderboard rank update            | `predict.pick_settled`         |
| Boredom                         | Wheel daily free spin + scratch card holographic        | `mission.wheel_spin_initiated` |
| Social proof seeking            | Tipster profile follower count + "1247 picks today" HUD | `tipster.profile_seen`         |

Each internal trigger is wired to at least one analytics event in
`app/lib/core/analytics/analytics_events.dart`. Drift is detected by
the parity test (`analytics_events_test.dart`).

---

## Phase 2 — Action (B = MAT)

For every core action, Motivation × Ability must clear the
behavioral threshold or the user drops off. The audit below
asserts ≤ 2 taps from the most relevant surface.

| Action             | Tap count from home | Motivation hook            | Ability simplification        |
| ------------------ | ------------------- | -------------------------- | ----------------------------- |
| Make a pick        | 2 (match → submit)  | Win streak + R-Coins gain  | Pre-filled stake slider       |
| Send chat message  | 2 (room → input)    | Belonging + reaction boost | Quick reactions row           |
| Follow a tipster   | 1 (one-tap heart)   | Tribe identification       | Visible win-rate badge        |
| Open paywall       | 2 (settings → pro)  | Status (gold border)       | 7-day free trial removes risk |
| Claim daily reward | 1 (HUD chip tap)    | Variable reward (size)     | Always visible R-Coin chip    |
| Share a pick       | 2 (card → share)    | Social proof               | Native share sheet            |

**Friction allowed** intentionally on:

- IAP purchase (3-step: paywall → confirm → Apple/Google sheet)
- Account deletion (2-step + 24h cool-off optional)
- Self-exclusion lift (24h cool-off mandatory, see D3.022)

---

## Phase 3 — Variable Reward (3 types per Eyal)

### Reward of the Tribe

- Chat reactions ↑ (tribe approval).
- Follower count gains.
- Country war ranking up.
- Tipster of the Week vote count.

### Reward of the Hunt

- R-Coin scratch card payout (variable schedule).
- Wheel daily prize (5 outcomes, variable).
- Pick win payout (deterministic but feels variable).
- Underdog of the Day reveal.

### Reward of the Self

- Streak counter advancement (+1 day badge).
- Tipster XP level promotion.
- Division climb on leaderboard.
- Badge unlocks.

### Schedule mix

- **Fixed Ratio (FR)** : daily login = +50 R-Coins (predictable).
  Anchor reward, not a hook by itself.
- **Variable Ratio (VR)** : scratch payout, wheel outcome, pick win
  amount within a deterministic floor/ceiling. Drives the dopamine
  loop.
- **Variable Interval (VI)** : coin drops in chat rooms (random
  timing during live matches). Creates "stay watching" pressure.

The mix is intentionally weighted ~70% VR / 20% VI / 10% FR. Going
heavier on FR makes the app feel like a chore; heavier on VR risks
ethical overreach (we cap with D3.024–026 cooldowns).

---

## Phase 4 — Investment

| Investment        | Surface                              | Re-engagement hook                       |
| ----------------- | ------------------------------------ | ---------------------------------------- |
| Picks made        | Prediction history + Tipster profile | "Your last 5 picks averaged 60% win"     |
| Messages sent     | Chat room presence                   | Mention notifications                    |
| Likes given       | Reaction boost rewards               | "Your reaction earned a tip"             |
| Tipsters followed | Personal feed of their picks         | Tipster pick notification                |
| Streak            | Always-visible streak chip           | Loss-aversion push when streak in danger |
| Coins spent       | Balance always visible               | Daily login replenishment                |

Each investment makes the next session more rewarding (fresh data,
fresh notifications, fresh badges to claim). Removing any of these
flatlines D7 retention.

---

## Ethical guardrails applied

The Hook Model is a sharp tool. We blunt the dark-pattern edge with:

- **D3.019** Brignull dark patterns audit before each release.
- **D3.020** Easy unsubscribe (1 tap).
- **D3.021** Spending limit opt-in (50 MAD/day default).
- **D3.022** Self-exclusion 7d / 30d.
- **D3.023** 18+ age gate (D8.008 already shipped).
- **D3.024** Scratch cooldown (1 free / day).
- **D3.025** Wheel cooldown (1 free / day).
- **D3.026** Daily session cap modal at 2h.
- **D3.027** Win celebration ≤ 2s (already shipped).

These are non-negotiable. Any future hook surface MUST pass through
these guardrails, not around them.

---

## Pre-ship checklist for any new retention feature

- [ ] Mapped to a phase (Trigger / Action / Reward / Investment) above.
- [ ] Variable reward type identified (Tribe / Hunt / Self).
- [ ] Schedule labeled (FR / VR / VI).
- [ ] B=MAT analyzed: ≤ 2 taps from relevant surface.
- [ ] Internal trigger emotion identified + analytics event wired.
- [ ] Ethical guardrail applies (cooldown, cap, opt-in).
- [ ] Push frequency cap respected (D3.003).
- [ ] Retention impact measurable (cohort dashboard hook for D1, D7,
      D30).

If 1 or more of these is unchecked: **do not ship.**

## References

- "Hooked" — Nir Eyal (2014).
- Apple App Review Guideline 4.5.4 (Push spam).
- Google Play User Engagement Policy.
- Rivala internal: `RIVALA_V15_MASTER_AUDIT.md` D3 column.
