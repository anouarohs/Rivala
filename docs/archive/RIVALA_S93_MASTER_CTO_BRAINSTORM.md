# RIVALA — S93 MASTER CTO BRAINSTORM: The Ad-Monetized Social Prediction Engine

> **Moment:** June 2026 — the World Cup is LIVE (11 Jun → 19 Jul). Prediction
> markets just crossed **$24B/mo** (87% of Kalshi volume = sports; WC = $2B on
> Polymarket). Tap-to-earn is **dead** (Notcoin's own team says so). This doc
> reconciles everything into one coherent, ad-monetized, long-term plan —
> grounded in **real 2026 numbers**, not marketing fluff. We do NOT touch the
> tipster/prediction core (the skill moat). We make everything else cohere
> around the one engine that scales: **rewarded video ads**.

---

## 0. TL;DR (the thesis)

1. **Positioning:** Rivala = the **gamified, social, virtual-coin layer on the prediction boom**, for the MENA/Francophone mainstream that will never touch Polymarket (crypto/real-money/haram). We capture the *energy* of the boom, monetized like a hybrid-casual game.
2. **Revenue engine = rewarded ads** (opt-in), NOT coin packs. Ads scale linearly with DAU; the WC surges DAU. IAP/premium/stands are the whale layer. Rewarded-ad users are **4× more likely to buy** — ads *feed* IAP.
3. **The moat vs dead tap-to-earn = SKILL (football) + SOCIAL identity + a fair economy** (we already killed multi-account farming in `0132` and dumped the token model for virtual coins + cosmetic monetization in `0133`/`0135`).
4. **The build:** raise ad density to ~8-10 opt-in slots/day across the *farming* loops (mining, wheel, scratch, quiz, derby, quests) — never the prediction/tipster core; add a **social quest engine** (follow/repost/share → coins) as the viral growth loop; swap hand-built mini-games for battle-tested libs; keep visuals to **SVG/emoji/DiceBear/Twemoji** (no bad AI art).

---

## 1. The moment (why now, why this shape)

- **Prediction markets are mainstream + exploding** ($24B/mo, tripled since Sep 2025; ICE put $2B into Polymarket; Google Finance embeds odds). **Sports is ~87% of it. The WC is the single biggest event.** [TRM, Pew, Yahoo]
- **But it's crypto / real-money / US-regulated** — structurally off-limits to Rivala's MENA/Franco mainstream (halal, unbanked, casual). That's the wedge: **same dopamine, virtual coins, social, no gambling line.**
- **Tap-to-earn collapsed** (HMSTR −99.93%, retention 5-20%, "T2E model is probably dead"). Causes: *no depth, token oversupply/dust, multi-account farming.* [ainvest, changenow] → We keep their **retention loops**, discard their **fatal flaws** (we have depth = football skill; no token = virtual coins; anti-farm shipped).

---

## 2. Research distilled — the numbers that drive the economy (2026)

| Signal | Real number | Source |
|---|---|---|
| Rewarded video eCPM, global | **$10–22** avg; Tier-1 $18–45 | Tenjin/AdReact 2026 |
| MENA eCPM — **two speeds** | GCC (Saudi iOS **$17.5**, UAE) ≈ Tier-1; Maghreb (MA/DZ/TN) ≈ **$3–8** | AdReact/Playwire 2026 |
| Rewarded vs other formats | **2–3× interstitial, 10× banner**; completion **85–95%** | ironSource/MAF |
| Ads/session benchmark | **~1.5 rewarded/session** × ~5 sessions ≈ 7–8/day | Playio/Tenjin |
| ARPDAU: hypercasual vs **hybrid** | $0.03–0.08 vs **$0.15–0.50** | GameGrowthAdvisor |
| D7 retention: hyper vs **hybrid** | 6–9% vs **18–22%** | MAF |
| Rewarded → IAP | rewarded users **4× more likely to buy**; spend **+326%** after; 50% *want* rewarded ads | AppsFlyer/MAF |

**CTO reading:** rewarded video is the **safe, high-eCPM, retention-positive** format. The goal isn't "cram ads" — it's "**make watching an ad feel like a good deal, everywhere**," so an engaged user *chooses* 8-10/day. And **court GCC users** (Saudi/UAE/Qatar) hard — they're where the eCPM money is; Maghreb drives volume + virality.

---

## 3. Revenue model — 3 scenarios (modeled, MENA-blended)

Blended rewarded eCPM assumption: **$6** (≈ 70% Maghreb @ $4 + 30% GCC @ $12). Linear in DAU.

| Scenario | Ad cap/day | Realized ads/DAU/day | @ 10k DAU | @ 100k DAU (WC surge) |
|---|---|---|---|---|
| **A. Conservative** (today, `0133` cap=3) | 3 | ~1.5 | ~$2.7k/mo ads | ~$27k/mo |
| **B. Base (recommended)** | 8 | ~3.5 | **~$6.3k/mo ads** | **~$63k/mo** |
| **C. Aggressive** | 12 | ~6 | ~$10.8k/mo ads | ~$108k/mo |
| + GCC courting (blended eCPM → $9) | — | — | **+50%** on all | +50% |

Add the hybrid layers (from S90/S91): **premium ×1.5, cosmetics (0135), stands (B2B ~70% of IAP), WC Pass.** Rewarded-ad engagement *lifts* these (+326% spend). **Net target: ARPDAU $0.15–0.35 blended** → at a WC peak of 100k DAU, that's **$450k–$1M/mo** total. The ads are the floor that scales; IAP/stands are the ceiling.

> **Correction to `0133`:** raise `ad_reward_daily_cap` 3 → **8**, keep `ad_reward_coins_base` ~40 (lower coin/view so more views ≠ more inflation), and add opt-in ad slots across loops (§4). This is Scenario B.

---

## 4. The ad-integration map — 10 opt-in slots/day (farming loops only)

**Rule of coherence:** one consistent pattern everywhere — *"▶ Watch a 15s ad → [bonus]"* — opt-in, never forced, never on the prediction/tipster core.

| Loop (exists) | Rewarded-ad slot | Cap |
|---|---|---|
| **POWER mining** (3 slots/8h) | watch ad → claim at full rate (skip ad → ½), already in `0117` | 3/day |
| **Rival Wheel** | daily free spin; **▶ ad → +1 extra spin** (was coin-cost) | 2/day |
| **Scratch card** | **▶ ad → skip the 12h cooldown** for one extra card | 1/day |
| **Shootout** | **▶ ad → +2 shots** beyond the free 3 | 1/day |
| **Quiz** | **▶ ad → retry** a wrong quiz for half credit | 1/day |
| **Derby Double-Down** | **▶ ad → −50% the 250c cost** (or free the double once) | 1/day |
| **Daily bonus / streak shield** | **▶ ad → 2× today's login bonus** / free 1 shield | 1/day |
| **Coin-low moment** (checkout wall) | **▶ ad → +50 coins** instead of buying | soft |

= **~10 opt-in ad opportunities/day.** Engaged users take 6-8; casuals 1-2. All rewarded, all value-adds, all outside the skill core. This is the founder's revenue machine, coherently woven.

**Also add: interstitial discipline** — one interstitial every ~5th tab-switch (already exists), premium-skipped. Rewarded is the star; interstitials are the quiet floor.

---

## 5. The best economy (recommended)

The fair-economy doctrine (S91) **stands** — WIN by skill (free, unbuyable rank), BUY expression (cosmetics/premium), **and now WATCH to accelerate** (ads). Three honest currencies:

- **R-Coins** (soft) — earned generously incl. via ads; spent on the cosmetic ladder (0135) + consumables. Ads mint a *controlled* amount (low coin/view, high view-count) so revenue scales without runaway inflation.
- **Ad-watch** = the *time currency* the founder monetizes. Every "watch to accelerate" is real $.
- **Cash (IAP)** — premium ×1.5, cosmetics shortcut, WC Pass, **stands (B2B)**. Rewarded-ad users convert 4×.

**Guardrails:** rank stays unbuyable + un-ad-gated (skill core untouched); ads are always opt-in (50% of users *like* rewarded — forcing them churns); anti-farm (`0132`) protects the referral/boost integrity; halving + low coin/view cap inflation.

---

## 6. Social growth engine (NEW) — quests that print virality

SocialFi (Galxe 668M quests, Zealy XP/seasons) proved: **reward social actions → growth.** Rivala's version, tied to coins (not tokens):

- **Daily/weekly social quests:** follow @Rivala on X/IG/TikTok · repost the daily Derby card · share a win-card (WhatsApp/X/IG) · invite a friend who plays · react/comment in a live room. Reward: coins + XP.
- **Verification (anti-abuse):** share/invite are self-verifiable (deep-link attribution + the `0132` anti-farm); follow/like need a light proof (paste profile / one-tap OAuth later, or honor-system with a cap). Cap coins/quest so it can't be farmed; suspicious → `review`.
- **Ad synergy:** the share-card view + the re-engagement it drives = more sessions = more ad views. Quests are the *acquisition + reactivation* top of the funnel; ads are the *monetization* bottom.
- **Seasons:** a WC2026 quest season (predict + share + invite) with a coin/cosmetic prize ladder — rides the live event.

Backend: reuse the `missions` table pattern (trilingual rows) + a `social_quests` extension + a claim RPC with the anti-farm gate. UI: a Quests tab/section with progress + "▶ ad to 2× a completed quest."

---

## 7. Engines + visuals (stop hand-building / stop bad AI art)

**Mini-game engines — adopt libs (pub.dev):**
- **Wheel** → `flutter_fortune_wheel` (customizable, animated, cross-platform) — replace the hand-built wheel; server decides the prize, the lib just animates.
- **Confetti** → already a dep (celebrations).
- **Scratch card** → a `scratcher`-style widget (reveal gesture) — replace custom.
- **Shootout/quiz** → keep logic, polish with `flutter_animate` + haptics; no heavy engine needed.
- Server stays authoritative on all payouts (anti-cheat); the lib is pure presentation.

**Visual doctrine (confirmed, founder-endorsed):** AI raster assets look bâclé → **use SVG + emoji + generated sets only**: real flags (SVG), club logos (API), avatars (DiceBear), emoji (Twemoji), badges (PremiumChip + Material glyphs), Arabic font (IBM Plex, bundled). One `PremiumChip`/`CountryFlag`/`TeamCrest`/`RivalaAvatar` system, reused everywhere. Designer only for the 3D hero art (app icon, division artifacts, mascots) — everything else is code-generated + consistent.

---

## 8. Matrix QA — profiles × questions (the stress test)

**15 profiles** (expanded from S90's 7), scored on ad-tolerance (AT), monetization (M$), virality (V), retention (R):

| # | Profile | AT | M$ | V | R | The one question it answers |
|---|---|---|---|---|---|---|
| P1 | Casual Maghreb (MA, Android, free) | med | $0 | med | low | Does the daily loop pull them back without forcing ads? |
| P2 | Engaged predictor (skill, free) | high | $0 | high | high | Do they get value without paying, and out-rank payers? |
| P3 | Daily farmer/miner | **very high** | low | med | high | Do they *choose* 8 ads/day happily? (revenue core) |
| P4 | GCC whale (Saudi, iOS) | low | **$$$** | low | high | Cosmetics/premium deep enough? (eCPM + IAP gold) |
| P5 | Free tipster climber | med | 0 | high | high | Rank earned on consecutive wins, reach not bought? |
| P6 | Paying pro tipster | low | $$ (stands) | high | high | Stand ROI = followers → kickback? |
| P7 | Social sharer (TikTok native) | med | $0 | **very high** | med | Do share-quests + win-cards go viral? |
| P8 | Ramadan night-owl | high | low | med | high | Night sessions + streak shields fit the rhythm? |
| P9 | Lapsed (D3 churn) | — | 0 | — | — | Does reactivation push + "2× comeback bonus (▶ad)" win them back? |
| P10 | Multi-account farmer | — | 0 | — | — | Blocked by `0132` device/velocity + quest caps? |
| P11 | Ad-hater | **zero** | 0 | low | med | Can they still enjoy it ad-free (opt-in only)? Yes. |
| P12 | WC-tourist (installs for the WC) | med | low | high | ? | Do they convert to post-WC retention? (the long-game) |
| P13 | Franco-EU expat | med | $ | med | high | Ligue 1/UCL content + FR/AR toggle land? |
| P14 | Female casual | med | low | high | med | Non-toxic social + cosmetics resonate? |
| P15 | Kid/teen (age-gated) | high | $0 | high | high | 17+ gate + no-gambling framing holds? |

**~40 sharp questions (grouped):**

*Economy/ads:* Is 8 ads/day too many? (No — benchmark is 7-8; rewarded is opt-in + wanted.) · Does raising ad views inflate coins? (No if coin/view drops — more views, same coins.) · Do ads cannibalize IAP? (No — rewarded users buy 4× more.) · What if eCPM in Maghreb is $2? (Then GCC + WC-surge DAU carry revenue; model at $4 floor holds Scenario B.) · Do we gate a *prediction* behind an ad? (**Never** — cheapens the skill core.) · What's the coin sink if ads mint more coins? (Cosmetic ladder 0135 + double-down + contests.) · …

*Retention/loops:* Does the Derby = daily cipher pull daily returns? (Yes — it's the anti-fatigue skill version.) · Is mining deep enough post-tap-to-earn-death? (Depth = it feeds a *fair* ledger + halving, not a dumping token.) · Do we have a Season for the WC? (Build it — §6.) · …

*Fairness/abuse:* Can quests be farmed? (Cap coins/quest + `0132` gate + review status.) · Can rank be bought? (No — points only, ×0.7 anti-herd.) · Does the referral farm survive? (No — `0131`+`0132`.) · …

*Growth/virality:* What makes a user share? (A *win-card* worth flexing + a coin reward.) · What's the K-factor lever? (Share-quest + referral +100/+250 + network boost.) · Does the WC drive installs? (Yes — 87% of prediction volume is sports; ride it.) · …

*Coherence:* Does every loop use the same "▶ ad → bonus" pattern? (Make it so — §4.) · One currency story? (R-Coins soft + cash hard + ad-time.) · One visual system? (SVG/emoji/DiceBear/PremiumChip.) · …

*(Full matrix is the living QA — each profile × each loop × each scenario is a test case tracked in the sim.)*

---

## 9. Coherence map (everything ties to one spine)

```
                 THE WORLD CUP (live, June 2026)  ← the demand shock
                              │
        ┌─────────────────────┼─────────────────────┐
   ACQUISITION            ENGAGEMENT             MONETIZATION
   social quests   →   daily loops (skill+farm)  →  rewarded ADS (the engine)
   (follow/repost/     Derby · mining · wheel ·      + IAP (premium/cosmetics)
    share/invite)      scratch · quiz · quests       + stands (B2B, GCC)
        │                     │                          │
        └──── viral K ────────┴──── ad views/DAU ────────┘
                              │
                  SKILL + SOCIAL MOAT (untouched core)
                  prediction · tipster · leaderboard (rank unbuyable)
                              │
                  FAIR ECONOMY (0131 anti-dead-boost · 0132 anti-farm ·
                  0133 calibration · 0135 cosmetics sink · halving)
```

Everything a casual/farmer touches can be **ad-accelerated** (revenue). Everything a predictor/tipster touches stays **skill-pure** (moat). The two never contaminate — that's the coherence.

---

## 10. Phased roadmap (WC-now → long-term)

**Phase 0 — NOW (WC live, days):** raise ad density (Scenario B calibration) + WC quest season + share-win-cards. Ride the live event. *Small migrations + the quest engine.*
**Phase 1 — 2 wks:** social quest engine (backend + UI), wheel→`flutter_fortune_wheel`, scratch→lib, loading-skeleton sweep, cosmetic-equip.
**Phase 2 — post-WC:** the [NEW] screens (WC-hub→generic tournaments, guest play, duels, private leagues, activity feed, multi-axis leaderboard) — the long-game retention depth that outlives the WC spike.
**Phase 3 — scale:** GCC growth push (higher eCPM), Gems hard-currency, self-host DiceBear, tokenization optionality (the mining ledger is already the spine).

---

## 11. Sources
- Tap-to-earn post-mortem: [ainvest](https://www.ainvest.com/news/hamster-kombat-future-tap-earn-gaming-crypto-2509/), [changenow](https://changenow.io/blog/tap-to-earn-hamster-kombat-blum-tapswap-are-they-worth-your-time)
- SocialFi quests: [KuCoin SocialFi](https://www.kucoin.com/learn/crypto/top-socialfi-crypto-projects), [Blockchain-Ads quest tools](https://www.blockchain-ads.com/post/top-crypto-quest-tools-platforms)
- Prediction boom: [TRM $21B](https://www.trmlabs.com/resources/blog/how-prediction-markets-scaled-to-usd-21b-in-monthly-volume-in-2026), [Pew](https://www.pewresearch.org/short-reads/2026/05/27/trading-volume-on-prediction-markets-has-soared-in-recent-months/), [Yahoo WC](https://finance.yahoo.com/markets/crypto/articles/polymarket-vs-kalshi-where-fans-160253815.html)
- Ad economics: [Tenjin 2026](https://tenjin.com/blog/ad-mon-gaming-2026/), [AdReact benchmarks](https://adreact.com/blog/app-ad-revenue-benchmarks-2026/), [MAF rewarded](https://maf.ad/en/blog/rewarded-ads-stats/), [GameGrowthAdvisor hybrid](https://gamegrowthadvisor.com/blog/2026-04-16-hybrid-casual-game-design-strategy-2026/)
- Engines: [flutter_fortune_wheel](https://pub.dev/packages/flutter_fortune_wheel), [Flutter Gems games](https://fluttergems.dev/games-rewards/)
