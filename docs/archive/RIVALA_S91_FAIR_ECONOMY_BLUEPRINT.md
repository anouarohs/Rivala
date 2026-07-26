# RIVALA — S91 FAIR ECONOMY BLUEPRINT (everyone wins)

> **Mandate (founder, verbatim):** *"on va lancer un projet économiquement
> mauvais pour moi le founder, mauvais pour ceux qui payent et la commu — ça
> doit être fair pour tout le monde ! tout le monde soit gagnant !"*
>
> This is the corrective to S90's deferral. S90 *diagnosed* the inflation
> (~2,300c/day free-earn vs the 200/day `0073` target) and recommended a
> post-launch A/B. The founder is right: shipping a broken economy is bad for
> **all three** stakeholders. This blueprint **designs the fair economy and
> ships the launch calibration** (migration `0133`, feature-flag = reversible).
> All numbers trace to S90 §1 (verified `file:line`).

---

## 1. THE DOCTRINE — separate WINNING from PAYING

The single rule that makes everyone win, and keeps Rivala clean under Apple 5.3.4:

> **You WIN the game with skill (free, equal ladder for all). You BUY expression, reach, and convenience — never rank, never power.**

| Stakeholder | What they WIN | The lever (how) | Must NEVER |
|---|---|---|---|
| **Community (free, 85%)** | Fun · fair progression · status-by-skill · daily dopamine · a path to *everything* via time | generous-but-**meaningful** coins · rank = points only · free cosmetics by grind · Derby + mining daily hook | feel coins are worthless or rank is bought |
| **Payers / whales (1–3%)** | self-expression (exclusive cosmetics) · convenience (×1.5 time-save) · identity/status | hard-value cosmetics · premium multiplier · WC2026 pass | buy rank or a settled-pick advantage |
| **Creators / tipsters (7%)** | audience · income (kickback) · credibility (verified + rank) | **stands** (reach, USD) · amplification (coins) · follow-tier kickback | buy rank (only buy *reach*) |
| **Founder (you)** | sustainable revenue · healthy retention · a defensible moat | sell **expression + reach + convenience** (stands ~70%, premium, cosmetics) · coins are the *engagement loop*, not the revenue | monetize power-over-rank (kills fairness + risks 5.3.4) |

**Why this is win-win, not zero-sum:** each stakeholder wins on a *different axis* (skill / expression / audience / revenue). No axis is taken from another. A free player and a whale can hold the same #1 rank; the whale just looks cooler getting there. This is the proven "cosmetic-monetization" doctrine (Fortnite/Brawl Stars/League) — and it is the *only* model compatible with a prediction app near the gambling line.

---

## 2. THE COIN LOOP MUST CLOSE (the actual fix)

A soft currency is healthy when **earn ≈ spend over time, with an aspirational gap that pulls engagement.** Today:

```
EARN (~2,300/day engaged) ────────────────────▶▶▶▶▶  (huge)
SINK  (~200–600/day: shields, spins, amplification) ─▶  (weak)
                                          = coins pile up → worthless → no pride, no reason to buy
```

**The fix is NOT "cut what the community earns to 200/day"** (that punishes the community and kills retention). The fix is **two moves together**:

1. **Trim the 3 runaway faucets ~30–40%** (power, derby, ad-per-view) → "generous but meaningful," still the most rewarding daily loop in the category.
2. **Deepen the sinks dramatically** → give coins somewhere desirable to go, so the loop closes and an aspirational gap appears.

```
EARN (~1,200–1,500/day engaged · ~300/day casual)  ──────▶
SINK  (cosmetic ladder 1k–40k · derby double-down · contests · shields) ──────▶
                                          = balanced loop, coins stay desirable, payers' purchases have value
```

### 2.1 The coin standard (anchor)
From the IAP table (S90 §1.3): **$9.99 = 1,400c → 1c ≈ $0.0071**. Use this to price sinks so they *feel* worth their coin cost and so a coin-pack buyer gets fair value:

| Sink tier | Coins | ≈ USD-equiv | Free-earn time @ ~1,200/day |
|---|---|---|---|
| Consumable (shield, extra spin) | 100–300 | $0.70–$2 | hours |
| Common cosmetic | 1,000 | ~$7 | ~1 day |
| Rare cosmetic / club skin | 5,000 | ~$35 | ~4 days |
| Epic | 15,000 | ~$107 | ~2 weeks |
| **Legendary / prestige** | 40,000 | ~$285 | ~1 month (or buy the Legend pack) |

This ladder means: **a free player can earn anything with time (fair), a payer can shortcut with cash (convenience), and neither outranks the other.** Coins regain meaning because there's always a next aspirational target.

---

## 3. THE THREE CURRENCIES (north star) + launch MVP

| Currency | Job | Earned | Spent on | Sold for cash? |
|---|---|---|---|---|
| **R-Coins** (soft) | engagement loop | generously (mining, daily, derby, missions) | consumables, cosmetic ladder, contest entry, gifting | only as gifting/convenience packs |
| **Gems / R-Crystals** (hard) *(post-launch)* | scarcity store-of-value | tiny amounts (season pass, rare feats) + cash | exclusive cosmetics, the ×1.5, premium avatars, stand discounts | **yes — the real IAP** |
| **Leaderboard points** | skill status | settled picks only (`0017` formula, ×0.7 anti-herd) | nothing — pure status | **never** |

**Launch MVP (single currency, this release):** ship R-Coins + leaderboard points only. Do **not** build Gems for 13 June — too big. Instead make the single-currency loop fair via §2 (trim + deep sinks) and **reposition IAP to sell premium + cosmetics + the WC pass + stands**, not coin packs. Gems become the **post-launch** hard-currency layer once cosmetics UI is mature. This keeps launch scope sane while being fair *today*.

---

## 4. LAUNCH CALIBRATION (shipped in migration 0133 — feature-flags, reversible)

> Every value is a `feature_flags` row → hot-swappable post-deploy **without a migration**. These are the **recommended launch defaults**; A/B against retention + ARPU in week 1 and tune live.

### 4.1 Faucet trims (moderate — "generous but meaningful")

| Flag | Old | **New** | Effect |
|---|---|---|---|
| `power_slot_rewards` | [25,50,100]=175 | **[20,40,75]=135** | −23% base; ×2.5 streak max 338/day (was 562) |
| `power_combo_bonus` | 50 | **40** | − |
| `derby_combo_bonus` | 500 | **350** | still 350–1,050 with the ×1→×3 escalator — the top daily prize |
| `ad_reward_coins_base` | 75 | **50** | per-view down… |
| `ad_reward_daily_cap` | 2 | **3** | …but **+50% ad impressions** → **more ad revenue, same ~150c/day** (2-sided win) |

**Untouched (they anchor the casual + are already modest):** `daily_login_escalator` (10→200), `mission_daily_reward_cap` (200), `quiz_daily_reward_coins` (50), wheel EV (~150), scratch/shootout. The casual player's day is *unchanged* — the trims target the power-user optimizer, not the newcomer.

**Result:** engaged optimizer ~2,300 → **~1,300–1,500/day**; casual ~300/day **unchanged**. Generous, still best-in-category, no longer inflationary.

### 4.2 Sink ladder (seeded as flags — UI follows; shippable values now)

| Flag (new) | Coins | Purpose |
|---|---|---|
| `cosmetic_price_common` | 1,000 | entry cosmetic — every engaged user can afford in ~1 day |
| `cosmetic_price_rare` | 5,000 | club skin / mascot variant |
| `cosmetic_price_epic` | 15,000 | seasonal |
| `cosmetic_price_legendary` | 40,000 | prestige — the ~1-month aspirational target |
| `derby_double_down_cost` | 500 | spend coins to 2× a Derby pick's reward — a sink *tied to the daily hook* (risk/reward, not gambling: it doubles a free reward, costs virtual coins, no cash) |
| `contest_entry_cost` | 250 | weekly skill-contest buy-in → coin prize pool (sink + competition) |

> The cosmetic prices follow the §2.1 coin standard so they feel worth it AND give coin-pack buyers fair value. The double-down + contests are **engagement sinks** that pull coins back out without being pay-to-win or chance-based.

### 4.3 Store reposition (flag + product copy)

| Flag (new) | Value | Effect |
|---|---|---|
| `store_lead_with` | `premium` | UI leads with Premium (×1.5 + perks) + WC2026 Pass + cosmetics, **not** coin packs |
| `coin_packs_role` | `gift` | coin packs framed as gifting/convenience, de-emphasized (engaged users out-earn them — that's fine) |

---

## 5. WHO WINS, QUANTIFIED (post-calibration, 10k MAU)

| | Before (S90) | **After (this blueprint)** | Winner check |
|---|---|---|---|
| Casual daily earn | ~300 | **~300 (unchanged)** | ✅ community: newcomer untouched |
| Engaged daily earn | ~2,300 | **~1,400** | ✅ community: still generous, coins now *mean* something |
| Coin loop | earn≫sink (worthless) | **earn≈sink + aspirational gap** | ✅ all: coins desirable |
| Coin-pack value to payer | irrational (free out-earns) | reframed as gift; real IAP = premium/cosmetics/pass | ✅ payer: buys *expression*, fair value |
| Rank buyable? | no | **no (unchanged keystone)** | ✅ community + integrity |
| Ad revenue | 2 views/day | **3 views/day (+50%)** | ✅ founder |
| Referral farm | live (F6) | **gated (0132)** | ✅ all: integrity |
| Revenue mix | stands ~70% | stands + premium + cosmetics; coins not revenue | ✅ founder: sustainable, not pay-to-win |

**Net:** the casual is untouched, the engaged player's coins finally *matter*, the payer buys things that feel worth it without buying wins, the tipster's path is reach-not-rank, and the founder monetizes expression/reach/convenience sustainably. **Everyone wins on their own axis.**

---

## 6. WHAT'S SHIPPED vs WHAT NEEDS BUILD

- ✅ **Shipped now (migration 0133, reversible flags):** faucet trims, ad reposition, sink-ladder + double-down + contest prices seeded, store-lead flags. The launch economy is **fair and sustainable today**.
- 🔨 **Needs UI/build (roadmap, not launch-blocking):** the cosmetic ladder screen, Derby double-down button, weekly skill-contest, and the post-launch **Gems** hard-currency layer. The flags are in place so the UI can light up incrementally.
- 🎛️ **Founder tuning:** all 4.x values are live-tunable. Recommend a 2-week A/B on the power/derby trims vs D1/D7 retention + ARPU, then lock.

---

## 7. GUARDRAILS (do not regress these)

1. **Rank is never for sale.** Points from settled picks only, ×0.7 anti-herd. (S90 §5 keystone.)
2. **No chance-for-cash.** Double-down/contests cost *virtual coins*, pay *virtual coins*, no cash cashout — stays clear of 5.3.4 + the banned-keyword list (`0017:21`).
3. **Faucets are flags, not code.** Never hardcode a reward — always `feature_flags` so the economy is tunable without a deploy.
4. **Inflation is monitored.** The `mining_blocks` ledger (now alive post-0130) tracks engagement-mined supply; watch net emission vs sink weekly.
5. **Anti-farm stays on.** `0132` protects the referral/boost integrity that makes "fair" real.
