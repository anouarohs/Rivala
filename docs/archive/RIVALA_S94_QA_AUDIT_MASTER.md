# RIVALA — S94 MASTER QA AUDIT (startup-grade, multi-agent)

> **Method:** 3 parallel QA agents (economy/tokenomics · social/chat/tipster/badges ·
> games/IAP/onboarding/i18n), read-only, against the real code (137 migrations +
> Flutter + Edge Functions). Agents 1 & 2 completed; agent 3 hit a session limit —
> that slice was audited inline. **Date:** 2026-07-01 (WC live). **~90 QA cases.**
>
> **Headline:** the architecture is sound and the recent integrity passes
> (`0130`/`0131`/`0132`) fixed the worst regressions; the RPCs (pins, follow-tiers,
> amplification, TOTW-vote, stand pricing, cosmetics) are **textbook** (advisory
> locks, `FOR UPDATE`, atomic debit+ledger); the identity **primitives**
> (`CountryFlag`, `TeamCrest`, `PremiumChip`, `VerificationBadge`, `RivalaAvatar`)
> are genuinely **AAA**. BUT there are **~12 launch-blockers**, almost all from
> **wiring/composition gaps, not primitive quality** — plus the hash-chain is
> **not yet airdrop-grade**. Two trivial ones are already fixed (`0137`).

---

## 0. CONSOLIDATED LAUNCH-BLOCKERS (ranked — the action list)

| # | Blocker | Slice | Impact | Effort | Status |
|---|---------|-------|--------|--------|--------|
| **B1** | `coin_tx_reason` missing 4 values (`referral_signup_bonus`, `referral_success_bonus`, `wheel_win`, `shootout_win`) | Econ | **Referral apply+reward, wheel coins, shootout goals ALL throw at runtime** | trivial | ✅ **FIXED `0137`** |
| **B2** | Chat-room seed collision (0017 `permanent` vs 0019 typed) | Social | **Rooms screen ~empty** — general/country/league rooms hidden | trivial | ✅ **FIXED `0137`** |
| **B3** | Paid chat bypass inert — RLS `<5/10s` has no `bypass_until` exception | Social | The paid "chat without slowdown" (0094/0097) **does nothing** | small | ✅ **FIXED `0140`** — RLS burst ceiling is now bypass-aware (16/10s ≈96/min when `bypass_until` active, else 5/10s) |
| **B4** | Leaderboard is fake — ranks by raw XP, `win_rate`=0 for everyone, no eligibility floor, no anti-herding ×0.7, weekly==global | Social | Core competition surface shows wrong data | medium | ✅ **FIXED `0141`** — skill rebuild: odds-weighted points + anti-herding ×0.7 + loss penalty, real win_rate, eligibility floor (5/10/20), true weekly/monthly/global scoping |
| **B5** | Arcade double-write — wheel/scratch/shootout insert **2** `coin_transactions` per win | Econ | Double-credit + **double-mint** into the airdrop ledger | small | ✅ **FIXED (EF)** — audit insert now logs the paid COST only; the win is credited + mined once by `credit_coins` (historical dedup → B9) |
| **B6** | Rewarded-ad reward has **no server RPC** — `0136` is flags-only | Econ | The **revenue engine** reward loop isn't implemented (no crediting, no cap) | medium | ✅ **FIXED `0139`** — `claim_ad_reward` RPC (server-capped) + banner rewired (was mock/exploitable) |
| **B7** | No verified-tipster **promotion engine** | Social | The whole verified economy (lounge, amplify, badge) has no on-ramp | medium | ✅ **FIXED `0142`** — `promote_eligible_tipsters()` evaluates the 0017 thresholds → flips `is_verified`+`role` + trilingual notif; daily pg_cron |
| **B8** | Daily-login escalator dead — flat 25c, `daily_login_escalator` never read (+ base not seeded) | Econ | Retention escalator (10→200) never fires | small | ✅ FIXED `0138` |
| **B9** | Hash-chain **not airdrop-grade** — dual hash schema, unserialized prev-link (forest≠chain), silent drops, no snapshot/global/earned-vs-purchased view | Econ/Token | A snapshot today is **non-verifiable + inflated** | large/phased | ✅ **FIXED `0143`+`0151`** — drift/snapshot views + **chain v2** (single serialized writer under advisory lock, canonical timestamp-free payload, `mining_block_failures` au lieu des drops silencieux, `mine_block` mort révoqué, checkpoint genesis-2) + doc trilingue `RIVALA_TOKENOMICS_V1`. 👤 Reste : activation du flag `mining_chain_v2` staging→prod (S98 §4, drift=0 à surveiller) |
| **B10** | Premium crown dead code — `isPremium: role=='premium'`, but premium = `premium_until` | Social | Gold crown never renders | trivial | ✅ FIXED (B10 code) |
| **B11** | Ad-slot flags not wired — `0136` (`ad_wheel_extra_spin_cap` etc.) are config-only | Games | No "▶ ad → bonus" in game UIs yet | medium | ✅ **FIXED `0144`→`0150`** — **all 6 slots end-to-end**: Wheel extra-spin, Scratch skip-cooldown, Shootout extra-shot, daily×2, quest×2, quiz-retry (half tier-delta + `retried` guard + no_gain pre-check mirrored client-side — an ad is never wasted). One shared server primitive (`try_consume_ad_game_bonus`), premium-aware gated CTAs, i18n ×3 |
| **B12** | TOTW hero-stand reward missing — `close_totw_voting_v1` doesn't write the 7-day `homepage_hero` booking its header promises | Social | Winner shortchanged | small | ✅ FIXED `0138` |
| **B13** | **NEW** — `claim_mission_reward` credits the dead legacy `coins` column (never migrated in 0033), so completing missions/quests **never raises the spendable `coins_balance`** — yet still auto-mines the ledger (drift) | Econ | Core farming loop pays nothing real; airdrop ledger inflated | small | ✅ **FIXED `0146`** — routed through `credit_coins`. Broader legacy-`coins` sweep spun off (store/trading/…) |
| **B14** | **NEW (sweep)** — dead v1 RPCs still granted: `submit_quiz_answers` v1 (authenticated!) credits legacy `coins` + inserts `coin_transactions` → **free auto-mine into the airdrop ledger**, farmable on every active quiz (bypasses v2's 24h window); `settle_prediction` v1 idem (service_role) | Econ/Abuse | Airdrop-ledger inflation surface, user-invocable | trivial | ✅ **FIXED `0148`** — EXECUTE revoked on both (REVOKE, not DROP). **Sweep verdict: all LIVE functions write `coins_balance`** (0045/0049/0138/0146 verified) — B13 was the only live case |
| **B15** | **NEW** — the streak system had **no engine**: `last_login_at` never written anywhere (verified: only read) → the `streak_days+1` increments (0029/0030/0033) never fire, nothing resets, and **streak shields (sold 200c + earned in derby) are never consumed** — banner frozen, escalator pays day-1 forever, POWER ×streak multipliers never engage | Econ/Retention | Entire streak surface dead; a PAID feature (shields) did nothing (B3 class) | small | ✅ **FIXED `0152`** — `touch_login_streak()`: consecutive +1, **exactly-one-missed-day consumes a shield (grace-day B8.2)**, else reset; wired into `claim_daily_bonus` (the daily heartbeat) + client shield-burn toast ×3 |

---

## 1. SLICE 1 — Economy + Farming + Tokenomics (Agent 1, complete)

**~55 cases; the economy is architecturally sound post-`0130`.** Verified working: POWER 3-slot/8h mining + halving + streak/premium/ad multipliers, single-credit (double-credit regression fixed `0130`), auto-mine ledger (digest fixed `0130`), derby + double-down (window-gated, sink excluded from mining), cosmetics secure sink (`0135`), streak shield / amplification sinks, referral anti-farm (`0132`), IDOR fix (`0130`), IAP/refund excluded from mining.

**🔴 In-code bugs:**
- **B1** enum values (→ referrals/wheel/shootout throw). **FIXED `0137`.**
- **B5** arcade double-write: `wheel-engine:132+169`, `scratch:163+200`, `shootout:134+168` each credit twice.
- **B6** rewarded-ad reward: no `claim_ad_reward` RPC; `ad_reward_daily_cap` (8) read nowhere.
- **B8** `claim_daily_bonus` reads flat `daily_login_bonus` (`0049:94`, not seeded → hard-coded 25), ignores `daily_login_escalator` (`0073:8`).
- Dead config: `contest_entry_cost` (250, `0133:52`) seeded, used nowhere.

**🎯 TOKENOMICS READINESS (the airdrop question):** the *intent* is right — SHA-256 hash-chain (`mining_blocks`), IAP/purchased supply excluded by design, halving tracked. The capture path is wired (every non-excluded positive `credit_coins` → auto-mine block, `0130`). **But not airdrop-grade (B9):**
1. **Two hash formulas write one table** — `mine_block` (`0115:430`) vs the trigger (`0130:109`) use different payload schemas → the chain **cannot be recomputed by one verifier**.
2. **prev-hash not serialized** (no advisory lock; `SELECT MAX`→`INSERT` race) → concurrent credits share a `prev_block_hash` → it's a **forest, not a chain**.
3. **Ledger writes silently swallowed** (`WHEN OTHERS → NOTICE`, `0130:139`) → emission (`coins_balance`) and ledger can diverge with no alert.
4. **Double-mint arcade inflation** (B5) → `total_coins_mined` exceeds real granted supply.
5. ~~**No snapshot layer**~~ ✅ **SHIPPED `0143`** — `v_global_mining_supply`, `v_user_mining_ledger` (per-user cumulative net-mined), `v_mining_reconciliation` (earned-vs-purchased + **drift** diagnostic that surfaces both silent drops and the B5 over-mint). Service-role only.
→ **A snapshot taken today would be non-verifiable and numerically inflated.** Fixable; see §5.

---

## 2. SLICE 2 — Social + Chat + Tipster + Leaderboard + Badges (Agent 2, complete)

**~62 cases. RPCs textbook; primitives AAA; composition incoherent.** Verified working: chat pins (advisory-locked, atomic), rate-limit trigger tiers L0→Premium, `debit_coins`, stand dynamic pricing + telemetry, amplification (all guards), follow-tiers + kickback, TOTW vote anti-fraud, verified-lounge RLS gate, CountryFlag/TeamCrest/PremiumChip/level badge primitives.

**🔴 Bugs:** **B2** chat-room collision (FIXED `0137`) · **B3** chat-bypass RLS inert · **B4** leaderboard fake (XP rank, WR=0, no floor, no anti-herd, weekly==global) · **B7** no verified-promotion engine · **B10** premium crown dead · **B12** TOTW hero-stand missing.

**⚠️ Coverage gaps:** country rooms 9 of ~255 flags bundled; continent rooms only 3 (no Asia/Americas/Oceania); `create-match-room` EF correct but **nothing invokes it on the sync path** (per-fixture rooms not guaranteed); no in-app stand booking (web/Stripe only); chat filter chips hard-coded French.

**⚠️ Identity incoherence (premium credibility):** verified/premium status is **invisible on the leaderboard AND chat** (the two highest-traffic surfaces); 3 different "verified" visuals (profile shield / tipster-card bespoke box / leaderboard nothing); chat club logos bypass `TeamCrest` (raw image, no halo/fallback); `TeamCrest` used in only 2 files repo-wide. **Fix = one shared `IdentityRow` widget** reused everywhere (§5 P1).

---

## 3. SLICE 3 — Games + IAP + Onboarding + i18n/Visual (inline, agent 3 rate-limited)

**Verified from the session + code:**
- **Mini-game engines:** wheel/scratch/shootout carry the **B5 double-write + B1 enum** bugs (server-authoritative payout is correct; the *ledger write* is doubled). Recommend adopting `flutter_fortune_wheel` + a scratcher lib (S93) — server stays authoritative, lib is presentation only.
- **Ad slots (B11):** the `0136` flags (`ad_wheel_extra_spin_cap`, `ad_scratch_skip_cooldown_cap`, `ad_shootout_extra_shots`, `ad_quiz_retry_cap`, `ad_derby_dd_discount_pct`, `ad_daily_bonus_double_cap`, `ad_quest_double_cap`) are **config-only** — not yet read by any Flutter game screen. The "▶ ad → bonus" UX (the revenue engine) is unbuilt. Phase-1 build.
- **IAP/subs:** coin packs seeded (`0017`), premium credit (`0087`), receipt-verify EF exists — needs the 7 vault secrets + real store SKUs (human blockers, per the HUMAN report). **AdMob test IDs still in native config** (human, must swap before submit).
- **Onboarding/auth:** language/country/club/username + OTP/Apple — complete. **Guest-play (no-account first pick) NOT built** — a top S93 growth lever (deferred, Phase 2).
- **i18n:** ~1,160 keys × fr/en/ar, **parity enforced** all session (referral/derby-double-down/cosmetics namespaces added with verified parity). AR font (IBM Plex) now bundled + theme fallback. **Gaps:** chat filter chips hard-coded FR (B-social); some older screens still emoji-flag→now SVG (fixed this session); avatar_shop/tipster_dashboard i18n done via spin-offs. RTL: font bundled, **per-screen RTL runtime QA still pending**.
- **Visual coherence:** identity primitives premium (flags/logos/DiceBear/PremiumChip/Arabic font — all shipped this session), but composition incoherent (see §2). Loading-skeleton sweep (16 screens still on `CircularProgressIndicator`) pending.

---

## 4. MASTER STATE TABLE (every brick: works? premium? coherent? gap)

| Brick | Works? | Premium? | Coherent? | Gap / note |
|---|---|---|---|---|
| POWER mining + halving + ledger | ✅ | ✅ | ✅ | post-`0130` |
| Daily login bonus | ⚠️ | ✅ | 🔴 | B8 escalator dead |
| Missions / quiz | ✅ | ✅ | ✅ | reward values runtime |
| Wheel / scratch / shootout | 🔴→✅ | ✅ | ⚠️ | B1 fixed `0137`; B5 double-write fixed (EF) |
| Derby + Double-Down | ✅ | ✅ | ✅ | flagship, clean |
| Referral (apply/reward) | 🔴→✅ | ✅ | ✅ | B1 fixed `0137`; anti-farm `0132` solid |
| Rewarded ads (revenue) | 🔴→✅ | ✅ | — | B6 RPC `0139` + capped banner; B11 UI wiring next |
| Cosmetics sink + ladder UI | ✅ | ✅ | ✅ | `0135` + screen shipped |
| Chat rooms (gen/country/league) | 🔴→✅ | ✅ | ⚠️ | B2 fixed `0137`; coverage thin |
| Chat rate-limit + paid bypass | ⚠️ | ✅ | 🔴 | B3 bypass inert |
| Chat pins | ✅ | ✅ | ✅ | textbook |
| Tipster stands (pricing/telemetry) | ✅ | ✅ | ✅ | no in-app booking (web) |
| Amplification | ✅ | ✅ | ✅ | — |
| Follow tiers + kickback | ✅ | ✅ | ✅ | — |
| Verified tipster | ⚠️→✅ | ✅ | 🔴→✅ | B7 promotion engine `0142` (daily cron, 0017 thresholds) |
| TOTW | ✅ | ✅ | ⚠️ | B12 hero-stand missing |
| Leaderboard | 🔴→✅ | ⚠️ | 🔴→✅ | B4 skill rebuild `0141` (odds + anti-herd + floor + real WR) |
| Identity primitives (flag/crest/chip/avatar) | ✅ | ✅ | ✅ | AAA |
| Identity composition (chat/LB/card) | ⚠️ | ✅ | 🔴 | B10 + incoherent subset per surface |
| IAP / premium / receipt | ✅ | ✅ | ✅ | human: vault secrets, SKUs, AdMob prod IDs |
| Onboarding / auth | ✅ | ✅ | ✅ | guest-play unbuilt |
| i18n fr/en/ar parity | ✅ | ✅ | ⚠️ | chat chips FR; RTL runtime QA pending |
| Tokenomics hash-chain | ⚠️ | — | 🔴 | B9 not airdrop-grade |
| Loading states | ⚠️ | — | ⚠️ | 16 screens spinner→shimmer pending |

---

## 5. FUTURE MODIFICATIONS — the fix roadmap

**Phase 0 — trivial launch-blockers (do now):**
1. ✅ B1 enum values (`0137`) · ✅ B2 chat rooms (`0137`).
2. **B10** premium crown: pass `isPremium: premiumUntil?.isAfter(now)` (add `premium_until` to models + leaderboard SELECT).
3. **B8** daily escalator: make `claim_daily_bonus` read `daily_login_escalator` by streak day.
4. **B12** TOTW hero-stand INSERT in `close_totw_voting_v1`.

**Phase 1 — revenue + correctness (days):**
5. **B5** de-dup arcade `coin_transactions` writes (credit once) — restores emission↔ledger equality.
6. **B6** build `claim_ad_reward` RPC (credit `ad_reward_coins_base` via `credit_coins`, enforce `ad_reward_daily_cap` server-side) — **the revenue engine**.
7. **B11** wire the `0136` ad slots into the wheel/scratch/shootout/quiz/derby/daily UIs (the "▶ ad → bonus" pattern).
8. **B3** add a `bypass_until > now()` OR-branch to the chat rate-limit RLS + the missing stand-pack tier → makes chat monetization work.
9. **P1** unify identity into one `IdentityRow` widget (flag+crest+level+division+verified+premium) used by chat/leaderboard/tipster-card/profile; route chat club logos through `TeamCrest`.

**Phase 2 — depth + fairness (post-WC):**
10. **B4** rebuild `refresh_leaderboard_snapshots`: real formula points, real win_rate, eligibility floors, anti-herding ×0.7, weekly≠global, multi-axis (ROI/streak/accuracy).
11. **B7** verified-tipster promotion cron EF (evaluate the 0017 thresholds → flip `is_verified`/`role`).
12. Guest-play, room coverage (continents/countries + wire `create-match-room` into sync), in-app stand booking, loading-skeleton sweep, chat-chip i18n.

**Phase 3 — airdrop-grade tokenomics (B9):**
13. **One** canonical hash writer + `pg_advisory_xact_lock` on the chain append (fixes dual-schema + forest).
14. Stop swallowing ledger errors → dead-letter table + nightly reconciliation (Σ`mining_blocks.reward_coins` == Σ eligible `coin_transactions.amount` per user).
15. Ship the snapshot layer: `v_global_mining_supply`, frozen-height per-user cumulative **net**-mined view, earned-vs-purchased reconciliation. This is the credible-airdrop prerequisite.

---

## 6. WHAT'S FIXED NOW
- **`0137`** — B1 (4 enum values → referrals/wheel/shootout uncorked) + B2 (chat-room type collision → rooms visible). Both trivial, both confirmed in code, both launch-blocking.

**Bottom line:** Rivala is **not far** from "works A-Z" — the primitives + RPCs are strong; the blockers are wiring (enums, chat types, bypass RLS, ad-reward RPC, leaderboard compute, promotion engine) and composition (identity coherence), which are days of focused work, not a rewrite. The **tokenomics ledger is real but needs the airdrop-grade pass (B9)** before any snapshot is credible — and that must be explained seriously + trilingually to users (next doc: `RIVALA_TOKENOMICS_v1`).

---

## P0 — B13 live-impact verification (2026-07-02, S97 sprint)
**Verdict : NO-OP confirmé (pas de backfill).** Chaîne de preuve :
1. Le MCP Supabase connecté ne liste AUCUN projet Rivala (seul « moneybotos »,
   INACTIVE) — pas de base de production Rivala accessible/provisionnée.
2. `RIVALA_HUMAN_ACTIONS_REPORT.md` (TL;DR founder) liste encore « Supabase »
   dans les actions « Today » → la prod n'était pas provisionnée.
3. Le lancement glisse APRÈS la WC2026 (S97) → aucune fenêtre live pré-fix.
→ Aucun utilisateur réel n'a pu réclamer une mission avant le fix `0146`
(`016ee1b`). **Résidu** : si une prod Rivala existe sur un AUTRE compte
Supabase avec de vrais utilisateurs, le founder doit le signaler — la requête
diagnostique est prête :
```sql
-- B13 diagnostic (read-only) — à exécuter sur la prod avant tout backfill
SELECT user_id, count(*) AS missions, sum(amount) AS coins_owed
FROM coin_transactions
WHERE reason = 'mission_reward'
  AND created_at < '<timestamp du déploiement de 0146>'
GROUP BY user_id ORDER BY coins_owed DESC;
```
Si des lignes existent → migration de backfill idempotente via `credit_coins`
+ table de réconciliation loggée (jamais de backfill silencieux).

---

## QA inline — cellules critiques de la matrice TOKENOMICS §4 (2026-07-02)
> L'agent QA de fond a heurté la limite de session (58 tool-uses perdus, reset
> 20h50) → fallback inline sur les cellules à plus haut risque, citées :
1. **Quiz retry — parité formule client/serveur** ✅ : les colonnes
   `reward_*_coins` existent (0011:73-76) et arrivent au client via
   `select('*')` (missions_repository:49) ; le client évalue `_tierReward
   (score+1)` avec les mêmes bornes que 0150 (`+1 = total` ≡ `>= total`
   puisqu'une question ratée garantit `score < total`). Une pub ne se lance
   jamais si le palier n'est pas franchissable (miroir du `no_gain` serveur).
2. **0151 — fuite du hash placeholder impossible** ✅ : `PERFORM
   append_mining_block_v2` vit dans `BEGIN…EXCEPTION` (0151:176-183) → la
   sémantique savepoint de PL/pgSQL annule l'INSERT `pending:` sur toute
   erreur ; l'échec atterrit dans `mining_block_failures`. Aucun chemin où le
   placeholder persiste.
3. **Concurrence daily×2 / caps** ✅ : `try_consume_ad_game_bonus` est un
   upsert-incrément verrouillé par PK — deux doubles concurrents sérialisent,
   le second reçoit `cap_reached` (0144).
4. Gating ad-free (6 surfaces), `_isLoading` finally-guarded, invalidations
   post-octroi : vérifiés à la construction (commits v18.3.18→35).
→ **Aucun défaut trouvé sur les cellules critiques.** La passe complète 288
cas reste re-lançable à la prochaine fenêtre d'agents.
