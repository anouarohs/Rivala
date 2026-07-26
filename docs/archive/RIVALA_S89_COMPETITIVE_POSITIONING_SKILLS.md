# RIVALA — Competitive Teardown + Unique Positioning + Skills Upgrade (S89)

**Date:** 2026-05-29
**Owner:** Anouar (CTO mode agentique)
**Method:** Web scrap (Pi Network, Hamster Kombat, Notcoin, BetMines, Prodefy, Sweatcoin, StepN) + Rivala identity absorption (BRAND.md, HOOK_MODEL_RIVALA.md, CLAUDE_DESIGN_MASTER_PROMPT, v19 JSX prototypes)
**Goal:** Lock the brand identity coherence + map the unique 4-way positioning + upgrade the agent's own execution directives for all future passes.

---

## 0 · The thesis in one sentence

> **Rivala is the only app that fuses 4 proven retention engines into one football-native loop:** social gaming (Hamster Kombat daily habit) × social football (Prodefy live tribe) × tipster economy (BetMines copy-pick + climb) × node mining (Pi Network compound-by-network). No competitor runs all four. That's the moat.

---

## 1 · Competitive teardown — what each leader does right

### 1.1 Pi Network (mining / node)
| Mechanic | What works | Rivala status |
|---|---|---|
| 24h tap session | Forces daily check-in; mining stops if you forget | ✅ POWER 3-slot 8h (3 check-ins/day, even stronger) |
| Security Circle | +20% mining per trusted contact, max 100% (5 users) | ⚠️ We have +1%/referral capped +50% (0124). **Pi is 20× more aggressive on social boost.** |
| Halving narrative | Emission drops over time → urgency to mine now | ✅ Migration 0124 + MyClubCard epoch UI (v18.2.10) |
| Mining rate visible | "you mine 0.25 π/hr" always shown | ✅ MyClubCard "TAUX: N / session" |

**Steal:** Pi's Security Circle is the single strongest viral mechanic in the category. Our +1%/referral cap is too timid. **Recommendation: bump to +3%/referral, cap +60% (20 referrals).** Still inflation-safe (boost only applies to POWER which is itself capped), but makes inviting friends feel materially rewarding. (v18.3.x candidate.)

### 1.2 Hamster Kombat / Notcoin (tap-to-earn, 300M+ users)
| Mechanic | What works | Rivala status |
|---|---|---|
| Daily Cipher | New secret word at 00:00 UTC, Morse-tap to claim 1M coins; 24h exclusivity = habit anchor | ❌ **We have NO daily-exclusive skill puzzle.** |
| Daily Combo | Buy/upgrade 3 specific cards → +5M coins | ⚠️ We have missions but not a "combo of the day" |
| Progressive mastery | Easy to learn, hard to optimize | ✅ Tipster ROI + division climb |
| Telegram social layer | Community decodes cipher together | ✅ Chat rooms (but not wired to a daily puzzle) |

**Steal:** The **Daily Cipher** is the missing habit anchor. Rivala-native version: **"DERBY OF THE DAY"** — every day at kickoff-minus-3h, a featured marquee match is the "cipher". Predicting its exact outcome (1X2 + over/under) within a window unlocks a **combo bonus** (e.g. +500 coins + a streak shield). 24h exclusivity, skill-based (not chance — Apple-safe), drives daily check-in + chat-room discussion ("who's got the derby combo?"). **This is the #1 unique-factor opportunity.** (v18.3.x flagship candidate.)

### 1.3 BetMines (social tipster, virtual diamonds)
| Mechanic | What works | Rivala status |
|---|---|---|
| 1000 welcome virtual currency | Risk-free start | ✅ Welcome bonus |
| Follow + copy tipsters | Social proof + lazy engagement | ⚠️ We have follow (Notify/Priority tiers) but **no one-tap "copy this pick"** |
| Climb tipster rankings | Status ladder | ✅ Tipster XP + leaderboard + TOTW |

**Steal:** **One-tap "copy pick"** — when viewing a tipster's pinned pick, a "RÉPLIQUER CE PICK" button that pre-fills your prediction sheet with their exact pick. Lowers the B=MAT ability barrier (HOOK_MODEL §2) from 2 taps to 1. (v18.3.x candidate.)

### 1.4 Prodefy / Verse Picks (social football tribe)
| Mechanic | What works | Rivala status |
|---|---|---|
| Celebrate goals together | Real-time emotional sync | ✅ Goal celebration overlay + match rooms |
| Share memes | Viral loop | ⚠️ We have share but no meme/sticker layer |
| Group prediction pools | Friends compete | ⚠️ Country War is country-level, not friend-group level |

**Steal:** **Friend-group private leagues** for WC2026 — invite a code, predict together, private leaderboard. Higher emotional stakes than country-level. (Post-launch candidate — needs schema work.)

### 1.5 Sweatcoin / StepN (move-to-earn)
| Mechanic | What works | Rivala status |
|---|---|---|
| Simple daily accrual | Low cognitive load | ✅ POWER claim |
| Marketplace sink | Spend earned currency | ✅ Store + follow tiers + stands |

**Steal:** Nothing new — our economy is more sophisticated. Their lesson is the **discipline of simplicity** in the core loop. Don't over-complicate POWER.

---

## 2 · The unique positioning map

```
                    ┌─────────────────────────────────────┐
                    │         RIVALA — THE FUSION          │
                    └─────────────────────────────────────┘
                              │
        ┌─────────────┬───────┼───────┬──────────────┐
        ▼             ▼       ▼       ▼              ▼
  SOCIAL GAMING  SOCIAL FB  TIPSTER  COINS/MINING  IDENTITY
  (Hamster)      (Prodefy)  (BetMines) (Pi)        (FC TON_CLUB)
        │             │       │       │              │
   Daily combo   Live rooms  Copy    POWER +        Division
   + cipher      + goal      pick +  network        mascot +
   habit         celebration follow  boost +        trophy
                              tiers   halving        cabinet
```

**No competitor occupies the center.** BetMines has tipster+coins but no mining/gaming habit. Hamster has gaming+mining but no football/tipster. Pi has mining but nothing else. Prodefy has social football but no economy depth.

**Rivala's moat = the center.** The job now is to make each of the 4 arms *feel* connected to the others, not 4 separate features. The **mining_blocks ledger** (Match Log) is the unifying spine — every action across all 4 arms writes a block. That's the genius already in place (v18.2.6 auto-mine trigger).

---

## 3 · The "thousands of users arriving" simulation

Mode: empathy-driven cold-start walkthrough. What does a real new user feel?

### 3.1 First 60 seconds (the make-or-break)
1. Splash → "Join the rivalry" → emotional hook ✅
2. Language → Country → **Club pick (now premium chrome, v18.2.11 P1.12)** ✅
3. Username → tutorial first pick → **immediate dopamine** ✅
4. Home → **FC TON_USERNAME card with division mascot + stade filling** ✅

**Verdict:** First-60s is strong post-v18.2.11. The premium framing makes it feel AAA from second 1.

### 3.2 First session (5-10 min) — where do they spend?
- Tap POWER → claim coins → see Match Log fill ✅
- Browse tipsters → **want to copy a pick but can't one-tap** ⚠️ (BetMines gap)
- Make a pick on a live match ✅
- Open a chat room → **see the tribe but no daily reason to return tomorrow** ⚠️ (Hamster gap)

**Verdict:** The session is rich but **lacks the "I MUST come back tomorrow" hook**. POWER is passive. We need the **Derby of the Day combo** (the active daily skill anchor).

### 3.3 First week (retention cliff)
- Day 1-3: POWER + missions keep them busy ✅
- Day 3+: needs the compound feeling — "my club is growing, my network boosts me, I'm climbing" ⚠️ network boost too timid (Pi gap)
- Day 7: WC2026 hype + chat tribe should carry, but friend-group stakes missing ⚠️ (Prodefy gap)

**Verdict:** The 3 highest-ROI retention additions, in order:
1. **Derby of the Day combo** (daily active habit) — closes the Hamster gap
2. **Network boost bump +3%/referral** (viral compound) — closes the Pi gap
3. **One-tap copy pick** (ability barrier) — closes the BetMines gap

### 3.4 First spend (monetization moment)
- Runs low on coins → wants to keep predicting → 3 paths: wait for POWER, watch ad, or buy coins ✅
- Premium follow tier on a hot tipster → status + kickback ✅
- **Missing:** a "boost my mining permanently" IAP that ties to the Pi-style narrative (a premium "mining rig" cosmetic that +X% forever) — strong whale conversion. (Post-launch.)

---

## 4 · Brand coherence audit (the "tout doit être cohérent" mandate)

I read BRAND.md + CLAUDE_DESIGN_MASTER_PROMPT + the v19 JSX prototypes. The locked identity:

| Token | Value | Enforcement status |
|---|---|---|
| Background | `#050E12` | ✅ AppColors.background |
| Teal primary | `#14E7B8` | ✅ AppColors.primary |
| Cyan | `#1FD5FF` | ✅ AppColors.secondary |
| Profit green | `#18C866` | ✅ AppColors.profit |
| Loss red | `#D93636` / `#E0455B` (v18) | ⚠️ BRAND.md says D93636, code uses E0455B — **doc drift** |
| Warning amber | `#F5A524` | ✅ AppColors.warning |
| Display font | Space Grotesk 500/700 | ✅ |
| Body font | Inter 400/500/600 | ✅ |
| Mono font | JetBrains Mono | ✅ (also Anton for hero numbers) |
| Division colors | Rookie gray → Icon black+gold | ✅ AppColors.div* |
| **ZERO purple/violet** | hard rule | ⚠️ BRAND.md division "Ultra" = `#7C3AED` (purple!) — **brand contradiction** — but it's a division color, narrow scope; AppColors.neonPurple exists and is used in wheel. **Flag for review.** |
| No emojis in product UI | hard rule | ⚠️ chat rooms use flag emojis in names (0019 seed) — acceptable per BRAND.md ("OK in chat") |
| No casino vocabulary | hard rule | ✅ enforced (bet/odds/jackpot banned, audited S88) |

**Coherence findings:**
1. **Loss red drift** — BRAND.md `#D93636` vs code `#E0455B`. Code is newer (v18 D1.001 spec). **Action: update BRAND.md to match code** (code is source of truth per zero-trust).
2. **Purple contradiction** — BRAND.md bans purple but lists Ultra division as `#7C3AED` + wheel uses `neonPurple`. This is a **real identity tension**. Decision needed: either (a) accept purple ONLY for Ultra division + wheel segment (narrow exception), or (b) reskin Ultra to a non-purple (e.g. electric indigo that reads less "casino"). **Recommend (a) — document the exception explicitly so it's intentional, not drift.**

These are documentation fixes, not code emergencies. Shipped in the coherence commit alongside this doc.

---

## 5 · My own skills upgrade — directives for all future passes

Based on this research + the user's repeated directives, I codify my execution rules. These supersede ad-hoc decisions:

### 5.1 Brand-coherence directives (apply every commit)
1. **AppColors is the single source of truth** — never hardcode a hex. If a color is needed, it must exist in AppColors first.
2. **The chrome-ring system is now canonical** — any circular emblem (crest, avatar, badge, slot number) uses the gradient chrome ring pattern (gold=elite/derby, silver=default, accent-tinted=contextual). Documented in `RIVALA_S88_ASSET_STRATEGY_PREMIUM.md`.
3. **StatMuseStatCard is canonical for any stat display** — never build a one-off "label + number" tile again.
4. **Anton for hero numbers, Space Grotesk for titles, Inter for body, JetBrains Mono for data** — no exceptions.
5. **Every new UI string → 3-locale i18n key immediately** — never hardcode FR (the S88 §11.3 lesson).

### 5.2 Economy directives (apply to every faucet/sink)
1. Every coin emission goes through `credit_coins` (never direct column update) → auto-mined by 0123 trigger.
2. Every engagement action writes a `mining_blocks` row → visible in Match Log → reinforces the unifying spine.
3. IAP/admin/sinks excluded from mining (keep engagement-supply clean for future tokenisation).
4. Network/social mechanics should feel *compound* (Pi lesson) — invites, streaks, referrals must visibly multiply, not just add once.

### 5.3 Retention directives (apply to every feature)
1. Run every new feature through the HOOK_MODEL pre-ship checklist (Trigger/Action/Reward/Investment + ≤2 taps + ethical guardrail).
2. Prefer **active daily habits** (skill-based) over passive accrual (Hamster lesson) — but keep the core loop simple (Sweatcoin lesson).
3. Variable reward mix stays 70% VR / 20% VI / 10% FR (HOOK_MODEL §3).
4. Every retention feature must answer: "why does the user come back TOMORROW?"

### 5.4 Agentic execution directives (how I work)
1. **Zero hallucination** — every claim verified by reading code; every commit hash real and pushed.
2. **Atomic commits** — one logical change per commit, disciplined message format.
3. **flutter analyze 0/0 before every commit** — non-negotiable.
4. **LAW-06 append-only migrations** — never edit shipped migrations.
5. **Honesty over theater** — flag drift, contradictions, and limits explicitly (the "Grok" anti-pattern is banned).
6. **Frame-led over rebuild** — upgrade existing assets via wrappers, don't regenerate (asset strategy lesson).

---

## 6 · Roadmap — the 3 unique-factor flagships (v18.3.x)

| # | Flagship | Closes gap | Effort | Risk |
|---|---|---|---|---|
| 1 | **Derby of the Day combo** — daily skill puzzle, 24h exclusivity, combo bonus + streak shield, chat-room discussion hook | Hamster daily habit | ~6h (migration + EF + screen + i18n) | 🟡 |
| 2 | **Network boost bump** +3%/referral cap +60% + "Security Circle"-style UI showing your booster network | Pi viral compound | ~2h (migration tweak + MyClubCard panel) | 🟢 |
| 3 | **One-tap copy pick** — "RÉPLIQUER" button on tipster pinned picks → pre-fills prediction sheet | BetMines ability barrier | ~2h (sheet pre-fill + analytics) | 🟢 |

Plus coherence fixes (this commit): BRAND.md loss-red sync + purple exception documented.

---

## 7 · Sources (web scrap 2026-05-29)

- [Pi Network mining + Security Circle](https://coinbureau.com/education/pi-network-explained)
- [Hamster Kombat Daily Cipher/Combo design](https://zipmex.com/blog/hamster-kombat-daily-cipher-complete-guide-2026/)
- [BetMines social tipster model](https://play.google.com/store/apps/details?id=com.betmines)
- [Prodefy WC2026 prediction pool](https://prodefy.co/en)
- [Best football prediction apps 2026 (Tiki Taka)](https://www.tikitaka.gg/best-football-prediction-apps)
- [Gamification lures young to prediction markets](https://www.idahostatejournal.com/news/national/gamification-and-memes-lure-young-people-to-sports-wagering-apps-prediction-markets/article_c46833ce-d3aa-5074-94b0-54abd829c4b7.html)
- [Sweat Token move-to-earn](https://www.withtap.com/blog/what-is-sweat-token)
- [Rive in Flutter](https://medium.com/@ankii8946/why-i-switched-to-rive-animations-in-flutter-building-smooth-interactive-uis-without-losing-31812505cb27)
- [Awesome open-source Flutter apps](https://github.com/fluttergems/awesome-open-source-flutter-apps)

Internal:
- `docs/BRAND.md`, `docs/HOOK_MODEL_RIVALA.md`, `docs/CLAUDE_DESIGN_MASTER_PROMPT.md`
- `docs/RIVALA_S88_MASTER_CTO_AUDIT.md`, `docs/RIVALA_S88_UX_MATRIX_MASTER.md`, `docs/RIVALA_S88_ASSET_STRATEGY_PREMIUM.md`
- `RIVALA_Final_Design_v18/v19/*.jsx` (games prototypes)

---

**Verdict CTO:** Rivala's identity is locked and coherent (2 minor doc drifts flagged). The unique positioning — the 4-way fusion with the mining_blocks ledger as the spine — is real and defensible. The 3 flagship additions (Derby combo, network boost bump, copy pick) would close the remaining gaps vs each category leader and make the app genuinely the most complete in its space. **Join the rivalry.**
