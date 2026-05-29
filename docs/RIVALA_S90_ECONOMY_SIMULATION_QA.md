# RIVALA — S90 MATRICIAL ECONOMY SIMULATION + QA + ANTI-ABUSE AUDIT

> **Mode:** Zero-trust, war-machine. Every number below is read from the actual
> migrations/seeds (cited `file:line`), not estimated. Where a value is a
> behavioural assumption (engagement %, conversion %) it is **flagged `[ASSUMPTION]`**.
> Date: 2026-05-29 · HEAD after fixes: migrations through `0131` · `flutter analyze` 0 errors/0 warnings.
> Builds on: `RIVALA_v17_50USER_SIMULATION.md`, `RIVALA_v18_QA_MASSIVE.md`,
> `TIPSTER_ECONOMY_AUDIT.md`, `RIVALA_v18_2_ECONOMY_WEB3_MASTER_MAP.md`, `PRE_LAUNCH_QA.md`.

---

## 0. HEADLINE FINDINGS (read this first)

| # | Severity | Finding | Status |
|---|----------|---------|--------|
| **F1** | 🔴 CRITICAL | **POWER claim double-credit** — `claim_power_slot` credited `v_reward` then `mine_block` credited `v_reward×mult` again (epoch 0: 75c claim paid 187c). | ✅ **FIXED** `0130` |
| **F2** | 🔴 CRITICAL | **Mining ledger silently dead** — auto-mine trigger called bare `digest()` (pgcrypto is in `extensions` schema) → every engagement credit's block write threw + was swallowed → Match Log empty. | ✅ **FIXED** `0130` |
| **F3** | 🟠 HIGH | **Security Circle network boost silently dead** — referral reward trigger sets `rewarded_at` but never `completed_at`; the boost + dashboard count `WHERE completed_at IS NOT NULL` → 0 for everyone post-0086. The entire v18.2.10/v18.3.0 boost was stuck at 1.000×. | ✅ **FIXED** `0131` |
| **F4** | 🟠 HIGH | **IDOR** on `get_mining_dashboard(p_user_id)` — any authenticated user could read any other user's boost + referral count. | ✅ **FIXED** `0130` |
| **F5** | 🟠 HIGH | **Free-earn inflation** — the 2024 rebalance (`0073`) targeted **+200 coins/day net**. Power mining (`0117`), rewarded ads (`0073`), and Derby (`0127`, 500–1500c) have since pushed an optimizing free user to **~1,300–2,300 coins/day** — **6–11× over target**. This erodes IAP coin-pack value and is the #1 monetization risk. | ⚠️ **OPEN — needs rebalance pass (see §10)** |
| **F6** | 🟠 HIGH | **Referral farming is economically viable** — guards block self-referral + one-code-per-referee, and the referrer reward is gated on the referee's *first win*. But there is **no device/IP/phone de-dup** on referral payout. A farmer with N burner accounts nets `100c (referee) + 250c (referrer) + network-boost` per burner, capped only at 100 referrals (`max_referral_rewards`) = up to **25,000c + a 1.6× permanent mining boost**. | ⚠️ **OPEN — see §8** |
| **F7** | 🟡 MED | **Derby win logged as generic `mission_reward`** (no derby-specific reason) → indistinguishable in Match Log/analytics. | Documented |
| **F8** | 🟡 MED | **Reward-amount inconsistency** — `referrals.reward_referrer/referred` columns default `500/200` (`0086:17-18`) but the live RPCs pay `250/100` (`0049:241,290`). The columns are vestigial + misleading. | Documented |
| **F9** | 🟡 MED | Two cron EFs (`assign-leaderboard-stands`, `reactivation-push-cron`) had **no in-code auth gate**. | ✅ **FIXED** (EF auth) |
| **F10** | 🟡 MED | `sync-fixtures` hardcoded `is_featured=false` on every hourly upsert → silently reset editorial Derby curation. | ✅ **FIXED** |

---

## 1. VERIFIED ECONOMY CONSTANTS (source of truth)

### 1.1 Coin FAUCETS (free earn)

| Source | Value | `file:line` |
|---|---|---|
| Signup bonus (one-time) | **500c** | `0017:20` (`signup_bonus_coins`) |
| Daily-login escalator | **10 / 30 / 80 / 150 / 200c** at streak day 1/3/7/14/30 | `0073:8` |
| First-win bonus (one-time) | **500c** | `0073:32` |
| POWER mining (3 slots/day) | **[25,50,100]=175c + 50c combo = 225c** base | `0117:50-51` |
| └ × streak mult | ×1.0 / 1.2 / 1.5 / 2.0 / 2.5 (day 1/3/7/14/30) | `0117:233-239` |
| └ × premium mult | ×1.5 (premium active) | `0117:242-245` |
| └ × ad mult | ×1.0 watch / ×0.5 skip | `0117:248` |
| Rewarded ad | **75c × 2/day = 150c/day** | `0073:48-49` |
| Daily missions (8 in pool) | ~115c if all done, **capped 200c/day** | `0017:72-79`, `0073:37` |
| Weekly missions | predict15 **80** · win5 **150** · streak7 **200** · refer1 **100** · quiz5 **120** · chat5 **80** = **730c/wk** | `0017:81-86` |
| Quiz | **50c/day** cap | `0073:42` |
| Wheel (free daily spin) | EV **~150c** | `0073:22` |
| Scratch card | free every **12h** | `0073:12` |
| Shootout | **3 free shots/day** | `0073:17` |
| **Derby of the Day** | **500c base × escalator** (×1.0/1.25/1.5/2.0/3.0 at streak 0/2/3/5/7) = **500–1,500c** on a correct pick | `0129:120,35-38` |
| Prediction win (virtual) | profit = `floor(stake × (odds−1))` + ranking pts | `0017:51` |
| Win-streak bonus | **+50c every 5 wins** | `0017:56` |
| Referral — referee | **+100c** (on applying a code) | `0049:241` |
| Referral — referrer | **+250c +50xp** (on referee's 1st win) | `0049:290-291` |
| Network boost | **+3%/confirmed referral, cap 1.600× (60 refs)** — applies to mining | `0126` |

### 1.2 Coin SINKS (spend coins)

| Sink | Cost | `file:line` |
|---|---|---|
| Streak shield | **200c** | `0039:11` |
| Extra shootout shot | **50c** | `0036:35` |
| Extra wheel spin | **100c** | `0037:30` |
| **Pick amplification** (tipster) | **200c / 800c / 2,500c** (1h / 6h / 24h) | `0062:127-129` |
| Avatar / cosmetic | variable `a_price` | `0035:31` |
| Booster pack | variable `p_cost` | `0040:93` |
| Match trading (buy shares) | `price = 100/odds`, **2% sell tax** | `0045:74,134` |

### 1.3 REAL-MONEY (USD)

| Product | Price → coins | `file:line` |
|---|---|---|
| `rivala.coins.starter` | **$0.99 → 100c** (+0 bonus) | `0017:33` |
| `rivala.coins.popular` | **$4.99 → 550c** (500+50) | `0017:34` |
| `rivala.coins.fan` | **$9.99 → 1,400c** (1200+200) | `0017:35` |
| `rivala.coins.pro` | **$19.99 → 3,700c** (3000+700) | `0017:36` |
| `rivala.coins.legend` | **$49.99 → 10,500c** (8000+2500) | `0017:37` |
| **Stands** (B2B / tipster ad inventory) | **$9–$29 / 24h · $49–$149 / 7d · $149–$499 / 30d** (homepage hero top: $29/$149/$499) ×1.3 WC2026 | `0016:4-25`, `0017:6` |
| Premium (`rivala.pro`) | weekly ~$1.49 / WC pass ~$9.99 → ×1.5 mining + perks | store config (human-blocker) |

### 1.4 LEADERBOARD / RANKING (`0017:40-67`)

- Points: **1X2 win = 10 · exact score = 30 · scorer = 20 · O/U 2.5 = 8 · BTTS = 8**.
- Modifiers: difficulty `×(1+difficulty)` · lead-time ≥48h `×1.2` · **+50 every 5-win streak** · featured match `×1.5`.
- Penalties: **market-concentration `×0.7`** (anti-herding) · risk-flag exclusion.
- Eligibility floor: weekly **5** picks · monthly **20** · season **50** · tipster **15**.
- Hard cap: **30 picks/user/day** (`0017:27`).
- Verified Tipster: **21d age · 50 settled picks · 53% win-rate · 100 followers · 60 trust** (`0017:14-18`).

> **Fairness keystone (verified):** money buys **visibility** (stands → eyeballs → followers) and **mining rate** (premium ×1.5), but it **cannot buy leaderboard rank** — rank is points-from-settled-picks only, with a `×0.7` concentration penalty against herding. A free skilled predictor and a whale stand on the same rank ladder. This is the central integrity property of the product and it holds in code.

---

## 2. FREE-EARN INFLATION ANALYSIS (Finding F5)

The `0073` rebalance explicitly set the **net free-earn target at +200 coins/day** (`0073:2`). Since then three large faucets were added without a re-rebalance:

| Optimizing free user (day-30 streak, watches ads) | coins/day |
|---|---|
| Daily login (day-30) | 200 |
| POWER mining 225 × 2.5 streak (no premium) | **562** |
| Rewarded ads 75 × 2 | 150 |
| Daily missions (capped) | 200 |
| Quiz | 50 |
| Wheel (free spin EV) | 150 |
| Scratch + shootout (~) | ~100 |
| **Derby correct pick (avg, mid-streak ×1.5)** | **~750** |
| Predictions net (skilled, ~5 picks) | ~150 |
| **TOTAL (typical optimizing day)** | **≈ 2,310c/day** |
| **Floor (casual, day-1, no ads, no derby)** | **≈ 250–400c/day** |

**Implication:** the optimizing free curve is **~11× the 0073 target**. Against the IAP table ($9.99 = 1,400c), a day-30 user **out-earns the mid coin pack every single day for free**. Unless sinks deepen or faucets tighten, the coin packs are economically irrational to buy for engaged users — IAP revenue will concentrate almost entirely in **cosmetics, premium (the ×1.5 multiplier, not the coins), and tipster stands** rather than coin packs. **This is fine IF positioned that way** — but the coin-pack SKUs as currently priced are dead weight for engaged users. See §10 for the rebalance options.

---

## 3. USER ARCHETYPE MATRIX (the core simulation)

Population model `[ASSUMPTION]` for a 10,000-MAU cohort at WC2026 launch (mix typical of a F2P social-prediction app in MENA/Francophone):

| Archetype | % | n | Daily coin earn (realistic) | Monthly coin spend → where | Monthly **USD** → where + why |
|---|---|---|---|---|---|
| **A. Lambda / Casual** | 55% | 5,500 | **~300c** (login + 1 power slot + 1–2 picks) | ~0–200c (occasional shield) | **$0**. Watches a few ads. Pure audience/ad-impression value. |
| **B. Engaged free / "Accro au pari"** | 22% | 2,200 | **~1,200–1,800c** (3 slots + ads + derby + 5–10 picks + missions) | ~1,500c (shields, extra spins, cosmetics) | **$0–$1.49**. Some buy **premium** for the ×1.5 mining + streak insurance. Motivation = *Variable Reward + streak loss-aversion*. |
| **C. Daily Farmer / Miner** | 10% | 1,000 | **~2,000–2,300c** (max mining + ads + refers friends for boost) | ~1,000c (boost is the goal, not spend) | **$1.49–$9.99**. Premium for ×1.5; WC pass. Motivation = *Investment (streak + Security Circle compounding)*. |
| **D. Tipster — free climber** | 5% | 500 | **~1,500c** + follower kickback | ~2,500c (amplification 200–2,500c to surface picks) | **$0**. Climbs tipster leaderboard on **consecutive wins** (+50/5-streak, featured ×1.5). Monetizes via **follow-tier kickback**, not spend. |
| **E. Tipster — Pro / Paying** | 2% | 200 | **~1,500c** + larger kickback | ~10,000c (heavy amplification) | **$19–$149/mo** on **stands** (homepage/tipster-tab/chat pins) to farm visibility → followers → kickback. Motivation = *creator ROI flywheel*. |
| **F. Whale / Spender** | 1% | 100 | low (skill-agnostic) | 5,000–20,000c (cosmetics, shields, amplification) | **$20–$200/mo** on coin packs + premium + cosmetics. Motivation = *status, collection, convenience*. |
| **G. Abuser / Farmer** | ~5% *attempt* | ~500 | farmed (multi-account) | n/a | **$0** — net **drain**. See §8. |

### 3.1 What each spends on & WHY (Hook-model lens)

- **A. Lambda** — *Trigger*: push + derby card. *Reward*: small daily login + occasional wheel jackpot. *Spend*: ~none. **Value to Rivala = ad impressions + chat liquidity + leaderboard tail.** Retention risk highest (the `reactivation-push-cron` H+18/D+3 exists exactly for them).
- **B. Engaged** — spends coins on **streak shields** (loss-aversion: a 200c shield protects a streak worth ×2.5 mining) and **cosmetics** (identity). USD only when the ×1.5 premium math beats their time. The Derby + power streak are their daily hook.
- **C. Farmer** — the Pi-Network analogue. Their entire spend logic is **compounding the network boost** (refer → +3%/ref → 1.6× cap) and protecting the mining streak. They are the **referral engine** *and* the **abuse surface** — same mechanic, F3/F6 make it work and make it exploitable.
- **D. Free tipster** — burns **coins on amplification** (200c/1h → 2,500c/24h) to get a pick in front of eyeballs, converting wins into followers. Pure meritocratic climb; no USD. The product's "proof you don't need to pay to win" story.
- **E. Pro tipster** — the **B2B revenue core**. Buys **stands in USD** for guaranteed placement (homepage hero $499/mo, tipster-tab $299/mo). ROI = followers × kickback. This is where stand pricing (`0016`) + dynamic surge pricing (`0061`) earns. **Stands buy reach, never rank** (§1.4 keystone).
- **F. Whale** — coin packs + premium + cosmetics. Note F5: engaged users out-earn coin packs, so whales who buy coins are typically **low-skill convenience buyers** or **gifters**. Cosmetics + premium are the durable whale sinks.

---

## 4. POPULATION-LEVEL SIMULATION (10,000 MAU, monthly)

### 4.1 Coin emission (faucet pressure) `[ASSUMPTION on engagement]`

| Archetype | n | avg c/day | c/day total | c/month total |
|---|---|---|---|---|
| A | 5,500 | 300 | 1,650,000 | 49.5M |
| B | 2,200 | 1,500 | 3,300,000 | 99.0M |
| C | 1,000 | 2,100 | 2,100,000 | 63.0M |
| D | 500 | 1,500 | 750,000 | 22.5M |
| E | 200 | 1,500 | 300,000 | 9.0M |
| F | 100 | 400 | 40,000 | 1.2M |
| **Total emission** | | | **~8.14M c/day** | **~244M c/month** |

### 4.2 Coin sink (burn) — rough `[ASSUMPTION]`

Shields + spins + amplification + cosmetics ≈ **40–70M c/month** → **net inflation ~170M c/month**. The chain hash-ledger (`mining_blocks`) records this as "engagement-mined supply" — now that **F2 is fixed**, this is finally tracked and auditable for any future tokenisation/airdrop math. **Inflation is real and large** (consistent with F5). The mining halving (`0124`, genesis/2^epoch) is the long-term counter-pressure but the halving period is **1,000,000 blocks** (`0123:120`) — far away at launch, so **no near-term brake**.

### 4.3 Revenue model `[ASSUMPTION on conversion]`

| Stream | Payers | ARPPU/mo | Monthly rev |
|---|---|---|---|
| Premium (B+C) | ~6% × (B+C) = ~190 | $4 | ~$760 |
| Coin packs (F + convenience) | ~120 | $25 | ~$3,000 |
| Cosmetics (B+F) | ~250 | $6 | ~$1,500 |
| **Stands (E, B2B)** | ~200 tipsters | **$60** | **~$12,000** |
| **Total** | | | **~$17,260/mo @ 10k MAU** |
| **Blended ARPU** | | | **~$1.73/MAU/mo** |

**Read:** stands (B2B tipster inventory) are projected the **single largest revenue line (~70%)** — which validates the "tipster super-app" thesis and explains why F9/F10 (stand-adjacent bugs) and stand pricing matter. Coin packs are a minor line (F5). **The monetization engine is creators paying for reach, not players paying to win.**

---

## 5. LEADERBOARD DYNAMICS — free climbers vs paying tipsters

**Scenario sim `[ASSUMPTION]` — two users, same week, WC2026:**

| | **Skilled free predictor (B)** | **Paying pro tipster (E)** |
|---|---|---|
| Picks/wk | 12, 8 won (66%) | 15, 9 won (60%) |
| Base pts | 8×10 + featured ×1.5 on 3 = ~110 | ~120 |
| Streak bonus | +50 (5-win streak) | +50 |
| Concentration penalty | none (diversified) | ×0.7 if herding popular favourites |
| **Leaderboard pts** | **~160** | **~140** (penalty bites) |
| Stand spend | $0 | $299/mo tipster-tab |
| Followers gained | organic, slow | fast (bought visibility) |
| **Rank outcome** | **can out-rank the payer** | higher reach, not higher rank |

**This is the fairness story working as designed:** the free skilled predictor on consecutive wins *out-ranks* the paying tipster, because rank = settled-pick points with an anti-herding penalty, and **stands buy discovery, not points**. The payer wins on **audience size + kickback income**, the free climber wins on **rank + credibility**. Both have a viable path. ✅

**Risk:** the **market-concentration penalty (×0.7)** and **risk-flag exclusion** are the only anti-gaming levers on rank. They must actually fire — QA item §7-Q12 verifies they do. If they don't, a coordinated group betting the same heavy favourite could farm rank. (Currently a code path exists; verify it's wired into the settlement scorer.)

---

## 6. TIPSTER B2B ECONOMY (the revenue core)

- **Stands** (`0016`): 22 slots across homepage hero, homepage tipster strip, chat-room pins (FR/AR/country), league banners, tipster-tab featured (×5), profile-suggested. Priced **$9–$499** by reach × duration, with **dynamic surge pricing** (`0061` `compute_stand_price_v1`) and **WC2026 ×1.3** (`0017:6`).
- **Amplification** (`0062`): coin-funded pick boosting (200/800/2,500c), **push-eligible at ≥6h** — a coin sink that lets free tipsters compete for attention without USD.
- **Follow tiers + kickback** (`0060`): the monetization return path — followers drive kickback to tipsters.
- **Verified Tipster gate** (`0017:14-18`): 21d/50 picks/53% WR/100 followers/60 trust — a real quality bar before a tipster can sell credibility.

**Flywheel:** free tipster amplifies (coins) → wins → followers → crosses Verified gate → buys stands (USD) → more followers → kickback. **Rivala monetizes the creator's growth, the creator monetizes their audience.** This is the defensible loop.

**Gap:** the `assign-leaderboard-stands` cron (now auth-fixed, F9) populates *editorial* leaderboard stands; the *paid* stand purchase → placement path lives in `0061`/`stand_orders`. Verify the **paid-stand checkout → live placement** end-to-end before launch (QA §7-Q15) — it's the revenue-critical path and the simulation assumes it works.

---

## 7. QA SCENARIO MATRIX (building on prior QA docs)

Prior QA docs covered UI/RLS/flows. This pass adds **economy + abuse + the new v18.3.x surfaces**. Status: ✅ verified-by-code · ⚠️ needs runtime QA · 🔴 bug found.

| # | Scenario | Expected | Status |
|---|---|---|---|
| Q1 | Claim 3 POWER slots in a day | Pays 25/50/100 ×mult **once each** (not double) | ✅ FIXED F1 (`0130`) |
| Q2 | Any engagement credit | Appends exactly **one** `mining_blocks` row; Match Log shows it | ✅ FIXED F2 (`0130`) |
| Q3 | Refer a friend who wins 1st pick | Referrer +250c, referral `completed_at` set, **boost +3%** | ✅ FIXED F3 (`0131`) |
| Q4 | Read another user's mining dashboard | **Denied** (pinned to auth.uid) | ✅ FIXED F4 (`0130`) |
| Q5 | Derby pick correct, 7-day streak | Pays **500 × 3.0 = 1,500c** | ✅ code-verified `0129` |
| Q6 | Derby streak with a skipped day | Streak resets (no false active streak) | ✅ FIXED (`0130` leading-gap) |
| Q7 | Derby with no fixtures loaded | Card dark, no crash (fail-soft to `none`) | ⚠️ runtime (needs API key) |
| Q8 | Enter derby after kickoff | `DERBY_WINDOW_CLOSED` | ✅ code-verified `0127:214` |
| Q9 | Power claim while `power_enabled=false` | `POWER_DISABLED`, no credit | ✅ `0130` |
| Q10 | 31st pick in a day | Blocked (`picks_per_day_limit=30`) | ⚠️ verify enforced server-side |
| Q11 | Weekly leaderboard with 4 picks | **Not eligible** (<5) | ✅ `0017:11` |
| Q12 | 5 users all bet same heavy favourite | **Concentration ×0.7** applies to rank | ⚠️ verify scorer wires penalty |
| Q13 | Buy streak shield with <200c | Insufficient-funds error, no debit | ✅ `0049:156` |
| Q14 | Amplify pick 24h with <2,500c | `missing` error, no debit | ✅ `0062:199` |
| Q15 | **Paid stand checkout → live placement** | Placement appears, expires on schedule | ⚠️ **runtime — revenue-critical** |
| Q16 | Sell match-trading position | 2% tax applied | ✅ `0045:134` |
| Q17 | IAP coin pack purchase (replay webhook) | Deduped, credited once | ✅ `0087` dedup |
| Q18 | Apply own referral code | `You cannot refer yourself` | ✅ `0049:260` |
| Q19 | Apply a 2nd referral code | `already used a referral code` | ✅ `0049:248` |
| Q20 | Multi-account referral farm (same device) | **NOT blocked** | 🔴 F6 / §8 |
| Q21 | AR (RTL) on derby/mining/club cards | Mirrors correctly, no overflow | ⚠️ runtime QA |
| Q22 | Premium expiry mid-cycle | Mining mult drops to ×1.0 next claim | ✅ `0117:242` |
| Q23 | `chat_bypass_refund` credit | **Not** auto-mined (it's a refund) | ✅ FIXED (`0130` skip-list) |
| Q24 | Network boost at 60+ referrals | Caps at 1.600× (no overflow) | ✅ `0126` CHECK |

---

## 8. REFERRAL ANTI-ABUSE AUDIT (Finding F6)

### 8.1 Current flow & guards (verified)

| Guard | Present? | `file:line` |
|---|---|---|
| Auth required to apply | ✅ | `0049:244` |
| One referral code per referee | ✅ | `0049:248` |
| Self-referral blocked | ✅ | `0049:260` |
| Referrer reward gated on referee's **first win** (activation, not signup) | ✅ | `0049:294,313` |
| Max referral rewards per user (100) | ✅ | `0017:19` |
| Referral inserts service-role only (no client insert) | ✅ | `0086:88` |
| Device fingerprint **captured** | ✅ | `0004:91` `device_installations` |
| Device fingerprint **checked against referrals** | ❌ | — none |
| IP-based throttle / same-IP block | ❌ | — none |
| Phone/SMS verification gating reward | ❌ | — none |
| Velocity anomaly detection (N refs/hour) | ❌ | — none |

### 8.2 The exploit (quantified)

A farmer creates burner accounts (same phone, same IP, fresh fingerprints are trivial to spoof):
1. Burner applies main's code → **burner +100c**.
2. Burner makes one pick on a 1.05-odds favourite → wins → trigger fires → **main +250c +50xp**, **+3% network boost**.
3. Repeat to the `max_referral_rewards=100` cap.

**Net to attacker:** up to **100 × 250 = 25,000c** + **network boost saturated to 1.600×** (permanent +60% mining) + 100×100c spread across burners. The burners are also countable MAU inflating vanity metrics. The activation gate (first win) raises effort slightly but a 1.05 favourite wins ~95% of the time — weak.

### 8.3 Recommended mitigations (priority order)

1. **[P0] Device + IP de-dup at reward time.** In `trg_reward_referrer_on_first_win` (or a pre-check), refuse the referrer reward if referee shares a `device_fingerprint` (via `device_installations`) **or** signup IP with the referrer or with ≥K already-referred accounts. Capture `signup_ip` (hashed) on profile — *new column needed*.
2. **[P0] Velocity cap.** Max **5 confirmed referrals / referrer / rolling 24h**; excess goes to `status='review'` not `'rewarded'`.
3. **[P1] Phone verification gate** for the *referrer* payout (the referee +100 can stay frictionless). Ties an SMS to the reward — the single highest-leverage anti-farm lever (the Telegram/WhatsApp verify bot in the human-blocker list, BH-O/BH-F, serves this).
4. **[P1] Activation gate hardening.** Require the referee's first win to be on **odds ≥ 1.5** *or* require **3 settled picks across ≥2 days** before the referrer is paid — defeats the 1.05-favourite trick.
5. **[P2] Network-boost decay.** Boost from a referral **expires if the referee goes inactive 30d** — aligns the boost with *real* network value (Pi-Network does this) and deflates farmed boosts automatically.
6. **[P2] Shadow-review dashboard.** Flag referrer clusters (shared device/IP, burst velocity) for manual `founder` review before payout above a threshold.

> **Brutal truth:** F3's fix (0131) *turned the network boost back on* — which means the farm in §8.2 is now **fully live and rewarding** the moment referrals confirm. **Mitigation #1 + #2 should ship before or with the public launch**, or the Security Circle becomes a coin-printing press. This is the highest-priority *new* economy work surfaced by this audit.

---

## 9. PUZZLE REASSEMBLED — the economy as one coherent system

```
        ┌─────────────── FAUCETS (coins in) ───────────────┐
 login ▸ POWER mining ▸ ads ▸ missions ▸ quiz ▸ wheel ▸ derby ▸ pick wins ▸ referral
        │                         │                         │
        ▼                         ▼                         ▼
  every credit ─▶ credit_coins ─▶ [0130-fixed] auto-mine trigger ─▶ mining_blocks (hash-chain ledger)
        │                                                              │
        │                                                  (engagement-mined supply, audit-ready)
        ▼
   coins_balance
        │
        ├──────────── SINKS (coins out) ────────────┐
   shields ▸ extra spins ▸ amplification ▸ cosmetics ▸ booster ▸ trading
        │
        ▼
   ┌─ REAL MONEY ─┐         ┌─ NETWORK BOOST [0131-fixed] ─┐    ┌─ LEADERBOARD ─┐
   coin packs       refer ▸ completed_at ▸ +3%/ref ▸ 1.6× cap   points (NOT buyable)
   premium ×1.5         (⚠ abuse surface §8)                     ×0.7 anti-herd
   STANDS (B2B) ◀──── tipster flywheel: amplify ▸ win ▸ follow ▸ verify ▸ stands ▸ kickback
```

**Three load-bearing truths the puzzle now reveals:**
1. **Revenue ≈ creators paying for reach (stands ~70%), not players paying to win.** Protect the fairness keystone (rank unbuyable) at all costs — it's the brand.
2. **Faucets >> sinks (F5).** Coins inflate ~170M/mo at 10k MAU. The coin-pack SKUs are dead for engaged users. Either deepen sinks, tighten faucets, or **reposition coins as a soft currency and sell the ×1.5 multiplier / cosmetics / stands** (recommended).
3. **The network boost (now live) is both the retention engine and the #1 abuse vector (F6/§8).** Ship anti-farm #1+#2 with launch.

---

## 10. REBALANCE RECOMMENDATIONS (all feature-flag driven, hot-swappable)

| Lever | Now | Proposed | Rationale |
|---|---|---|---|
| `power_slot_rewards` | [25,50,100] | **[15,30,60]** | Power is the biggest faucet (562c/day at streak). −40%. |
| `power_combo_bonus` | 50 | 30 | Same. |
| `derby_combo_bonus` | 500 | **300** | 500–1500 is huge for one daily pick; 300–900 still elite. |
| `ad_reward_daily_cap` | 2 | 3, base 50 | More ad views (2-sided monetization) at lower per-view coin. |
| Sink: **new** "mining rig" cosmetic | — | 5,000–50,000c | A deep coin sink for farmers/whales (status). |
| Sink: streak shield | 200 | dynamic 200→500 by streak value | Loss-aversion scales the price. |
| `mining_halving_period_blocks` | 1,000,000 | **250,000** | Bring the halving brake closer so inflation self-corrects within the first season. |
| Coin packs | as-is | **reposition** | Sell premium/cosmetics/stands; keep packs as gifting only. |

> All of the above are `feature_flags` rows — changeable post-deploy **without a migration**. Recommend an **A/B on the power/derby faucet** in the first 2 weeks against retention + ARPU before locking.

---

## 11. CROSS-REFERENCE — bugs fixed this pass (code)

| Bug | Fix location |
|---|---|
| F1 POWER double-credit | `migrations/0130` (claim_power_slot) |
| F2 mining ledger digest | `migrations/0130` (auto-mine trigger → `extensions.digest`) |
| F3 referral `completed_at` | `migrations/0131` (lockstep trigger + backfill + boost recompute) |
| F4 get_mining_dashboard IDOR | `migrations/0130` (COALESCE auth.uid) |
| F6-partial derby leading-gap | `migrations/0130` (derby_current_streak anchor) |
| F9 cron EF auth | `assign-leaderboard-stands`, `reactivation-push-cron` (requireInternalOrAdmin) |
| F10 sync-fixtures is_featured clobber | `sync-fixtures/index.ts` |
| Provider leak | `matches_repository.dart` (matchByIdProvider autoDispose) |

**Still OPEN (need product decision, not code):** F5 rebalance (§10), F6 referral anti-farm (§8.3 #1+#2 = P0 before launch), F7 derby reason label, F8 reward-column cleanup, Q12/Q15 runtime verification.
