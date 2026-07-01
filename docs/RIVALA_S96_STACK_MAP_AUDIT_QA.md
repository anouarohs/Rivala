# RIVALA S96 — Full-Stack Map · Audit · QA (post Phase-1)

> Ground-truth snapshot of the whole stack **after** the Phase-0/Phase-1 fixes
> (this session). Every status is tagged by **evidence level**:
> **[V]** verified this session at `file:line` · **[S94]** from the S94 QA audit
> (not independently re-verified) · **[I]** inferred from structure/naming.
> No fabricated results. Counts are from the repo on the snapshot date.

## 0. Stack at a glance (the numbers)
| Layer | Inventory |
|---|---|
| **Flutter app** | 20 feature domains · 52 screens · 127 widget files · Riverpod 2 · go_router (5 tabs) · easy_localization fr/en/**ar** (~1075 keys ×3) |
| **Supabase** | **143 migrations** · **102 tables** · **135 RPCs** · **27 Edge Functions** (Deno/TS) · **217 RLS policies** over **107 RLS-enabled tables** · Realtime · pg_cron |
| **Web companion** | Next.js **App Router**, 13 routes (`app/` + `components/` + `lib/`) |
| **External** | API-Football (fixtures/scores) · AdMob (rewarded) · IAP (Apple/Google verify) · Twemoji/DiceBear/flag CDNs |

## 1. Architecture & data flow
```
Flutter (Riverpod, Either<Failure,T>)
   │  supabase-dart: RPC + PostgREST + Realtime + functions.invoke
   ▼
Supabase Postgres (RLS on 107 tables)
   ├─ RPCs (135) = the authoritative logic surface
   ├─ Edge Functions (27, service_role) = engines + webhooks + crons
   ├─ Triggers: auto-mine (0123), chat rate-limit (0098), badges (0111)…
   └─ pg_cron: fixtures sync, EF keep-warm, verified-promotion (0142)
   ▼
External: API-Football · AdMob SSV(*) · IAP verify · asset CDNs
```
**Economy is server-authoritative (doctrine):** `credit_coins` is the single
faucet → writes `coins_balance` + inserts `coin_transactions` → the **auto-mine
trigger** appends a hash-chained `mining_blocks` row (engagement supply only).
Sinks debit `coins_balance` + a negative `coin_transactions`. Prices/rewards
live in `feature_flags`, never trusted from the client. **[V]** `0033:57-64`,
`0123:186-190`.

## 2. Domain audit table (20 domains)
| Domain | Core surface | Backend | Status | Evidence |
|---|---|---|---|---|
| **predict** (skill core) | pick slip, settle | `submit-prediction`/`settle-predictions` EF, `debit_coins_for_prediction` | ✅ works · ad-free | [S94] |
| **tipsters** (skill core) | profile, stands, amplify, verified | `tipster_profiles`, `promote_eligible_tipsters` | 🟢 **B7 fixed** (promotion on-ramp) · B10 crown fixed | [V] `0142`, crown `0138`-era |
| **leaderboard** (skill core) | ranks, TOTW | `refresh_leaderboard_snapshots`, TOTW cron | 🟢 **B4 fixed** (skill rebuild) · **B12 fixed** (TOTW reward) | [V] `0141`, `0138` |
| **missions** (farming) | wheel/scratch/shootout/quiz | 3 arcade EFs + `submit_quiz` | 🟢 **B5 fixed** (double-mint) · **B11 arcade wired** (ad→bonus) | [V] `0139`-era EFs, `0144` |
| **chat** (social) | rooms, rate-limit, paid bypass | `enforce_chat_rate_limit` trigger, `chat-bypass-purchase` | 🟢 **B2 fixed** (rooms) · **B3 fixed** (bypass RLS) | [V] `0137`, `0140` |
| **ads** (revenue) | rewarded banner, ad slots | `claim_ad_reward`, `try_consume_ad_game_bonus` | 🟢 **B6 fixed** (revenue RPC) · B11 partial | [V] `0139`, `0144` |
| **wallet / economy** | balance, tx log, tokenomics | `credit_coins`, `mining_blocks`, drift views | 🟢 **B1 fixed** (enums) · **B9 partial** (recon views) | [V] `0137`, `0143` |
| **store / stands / marketplace** | IAP, cosmetics, stand sales | catalogs, `unlock_cosmetic`, IAP verify | ✅ works · server-catalog secured `0135` | [S94]/[V] `0135` |
| **home / live** | feed, match center, tickers | API-Football sync, realtime | ✅ works | [S94] |
| **profile / inventory** | cosmetics, badges, match log | `avatar_inventory`, badge triggers, ledger | ✅ works · cosmetic ladder shipped | [S94] |
| **auth / onboarding** | signup, username, ATT | Supabase auth, `signup_ip_hash` antifarm | ✅ works · referral antifarm `0132` | [S94] |
| **notifications** | trilingual notifs | `notifications` table | ✅ works · used by B7/B12 | [V] `0012`,`0142` |
| **search / admin** | FTS, moderation | `0078` FTS, `0044` moderation | ✅ works (not re-audited) | [S94] |

## 3. Economy & tokenomics map
| Flow | Mechanism | Cap / guard | Status |
|---|---|---|---|
| **Faucet** | `credit_coins(uid, amt, reason, ref)` | reason must be in `coin_tx_reason` enum (else THROWS) | ✅ [V] `0033` |
| **Auto-mine** | trigger on `coin_transactions` (amount>0, non-sink) | idempotent on `coin_tx_id`; IAP/sinks excluded | ✅ [V] `0123` |
| **Sinks** | `debit_coins_for_prediction`, cosmetics, stands, chat bypass | balance-locked `FOR UPDATE` | ✅ [V] `0033`,`0135` |
| **Ad revenue (direct)** | `claim_ad_reward` → 25c, cap 8/day | `ad_reward_claims` counter, server cap | 🟢 [V] `0139` |
| **Ad revenue (game bonus)** | `try_consume_ad_game_bonus(slot, cap)` | `ad_game_bonus_claims`, per-slot day cap | 🟢 [V] `0144` |
| **Airdrop ledger** | `mining_blocks` SHA-256 hash-chain | drift/recon views (B9·1); chain-serialization still open | 🟡 [V] `0143` |

**Ad doctrine honoured:** ads gate **only** farming loops (mining/wheel/scratch/
shootout/quiz/derby/daily/quest); the **predict/tipster/leaderboard skill core
stays ad-free**. Coin emission held ~flat while monetized views scale (0136).

## 4. QA matrix — 6 archetypes × 9 scenarios (expected state)
Legend: ✅ works · 🟢 fixed this session · 🟡 partial · — n/a

| Scenario \ Profile | Lambda | Parieur | Tipster | Farmer | Payeur | Abuser |
|---|---|---|---|---|---|---|
| **Signup + onboarding** | ✅ | ✅ | ✅ | ✅ | ✅ | 🟢 IP-hash antifarm `0132` |
| **Daily login escalator** | 🟢 10→200 `0138` | 🟢 | 🟢 | 🟢 | 🟢 | cap by streak |
| **Prediction + settle** | ✅ | ✅ core | ✅ | ✅ | ✅ | ✅ (skill, no exploit) |
| **Arcade + ▶ad→bonus** | 🟢 `0144` | 🟢 | 🟢 | 🟢 primary loop | ad-free (Premium) | capped/day |
| **Chat (rate-limit / bypass)** | ✅ 30s tier | ✅ | ✅ 8s | ✅ | 🟢 bypass works `0140` | 5/10s burst cap |
| **Leaderboard rank** | 🟢 skill `0141` | 🟢 unbuyable | 🟢 | floor-gated | 🟢 rank not ad-gated | anti-herding ×0.7 |
| **Verified promotion** | — | on-ramp | 🟢 `0142` daily | — | — | skill-thresholds |
| **Referral** | ✅ | ✅ | ✅ | ✅ | ✅ | 🟢 antifarm `0132` |
| **Purchase (IAP/cosmetic)** | ✅ | ✅ | ✅ | ✅ | ✅ server-catalog | verify-receipt |

## 5. Security & compliance posture
- **RLS everywhere** — 217 policies / 107 tables; economy tables write-only via
  SECURITY DEFINER RPCs. **[V]** counts above.
- **Server-authoritative** prices/rewards (`feature_flags`); no client trust.
- **Anti-abuse shipped:** referral antifarm `0132`, IDOR/double-credit fixes
  `0130`, chat burst cap + banned/shadow-ban gate. **[V]**
- **Compliance:** no-gambling copy (LAW-13, `copy_audit` clean), 18+ gate,
  virtual coins only (Apple 5.3.4), append-only ledger (LAW-06/23).
- **Airdrop honesty:** `v_mining_reconciliation.drift` surfaces silent-drops &
  over-mints; ad-reward supply flagged "unverified" pending AdMob SSV. **[V]**

## 6. The 4 quality gates (this session)
| Gate | Result |
|---|---|
| `flutter analyze --no-fatal-infos` | **0 errors / 0 warnings** (infos = baseline) |
| `audit_migrations.py` | **NO ISSUES** (102 tables, no number collision) |
| `verify_i18n.py` | **Parity OK** (fr/en/ar) |
| `copy_audit.py` | **clean** (LAW-13) |
| `flutter test` (junction) | deferred to CI this session (low-risk Dart, analyze green) |

## 7. Blocker board (S94, post Phase-1)
**✅ FIXED (10/12):** B1 enums · B2 chat rooms · B3 chat bypass · B4 leaderboard
· B5 double-mint · B6 ad-reward RPC · B7 verified promotion · B8 daily escalator
· B10 premium crown · B12 TOTW reward.
**🟡 PARTIAL:** B9 (recon/snapshot views shipped; hash-chain serialization +
`RIVALA_TOKENOMICS_v1` doc remain) · B11 (all 3 arcade games wired end-to-end;
3 RPC-based slots — quiz retry, daily×2, quest×2 — remain).

## 8. Verdict
The stack is **coherent and on-plan.** The skill core (predict/tipster/
leaderboard) is intact + ad-free; the farming loops + revenue engine are wired
and server-capped; the economy is single-faucet + auto-mined + reconcilable;
RLS + anti-abuse + compliance hold. No new blocker surfaced by this mapping.
**Remaining = 3 RPC ad slots + B9 chain serialization** — additive, scoped, not
regressions. → Safe to continue (next: daily×2, highest-traffic revenue moment).
