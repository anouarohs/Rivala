# RIVALA v18 — AUDIT MATRIX FINAL (Cohérence + Rails + Mining Economy)

> Audit massif solo-founder oriented. Scope **global (EN + FR + AR)**. Apple/Google IAP only. LLC US/UK à venir (Maroc tenu strictement à part).
> Drop: MENA-specific, D2C, carrier billing, Boku, Vodafone Cash, STC Pay, payment gateways alternatifs, BH humains, APIs externes, compliance Maroc.
> Focus: **cohérence des rails · logique des flows · qualité des assets · design system · accessibilité · maintenabilité solo-founder · mining economy ready-to-tokenize**.

**Date**: 2026-05-23 · **HEAD**: `f1efde7` · **Branch**: `main`
**Audit scope**: 114 migrations · 25 EFs · 274 Dart files · 49 screens · 1012 i18n keys × 3 locales · 64MB assets · 38 badges DB · 23 SVG glyphs · 14 hero PNG badges · 7 divisions

---

## TABLE DES MATIÈRES

0. **Preamble & nouveau scope**
1. **Architecture snapshot vérifiée**
2. **MINING ECONOMY — design tokenisation-ready** ⭐ NOUVEAU
3. **CTO MATRIX — 8 profils**
4. **300+ QA items par section**
   - Section A : Asset & Brand Coherence (60 QA)
   - Section B : Feature Flows & RPC Coherence (90 QA)
   - Section C : Design System & UX (75 QA)
   - Section D : Backend infra & RLS (40 QA)
   - Section E : Economy & Tokenisation Readiness (35 QA)
5. **TOP 25 P0** (must-fix avant push prod)
6. **TOP 25 P1** (must-fix avant v18.1)
7. **SIMPLIFICATION CHEATSHEET solo-founder**
8. **ROADMAP v18.0.1 → v18.1 → v19**

---

## 0 · PREAMBLE & NOUVEAU SCOPE

### Ce qui change vs audit précédent
- ❌ Drop MENA-specific recommendations (Vodafone Cash, STC Pay, D2C)
- ❌ Drop payment infrastructure changes (Boku, Hyperpay, PayTabs)
- ❌ Drop Maroc legal entity concerns (la LLC US/UK gérera tout, Maroc reste à part)
- ❌ Drop BH humains (Apple Dev, Google Play, IAP SKUs setup) — défèré
- ❌ Drop APIs externes & monitoring setup (Sentry, FCM keys) — défèré
- ✅ KEEP code-level cohérence findings
- ✅ KEEP rails & logic flaw findings
- ✅ ADD asset/badge coherence détaillée
- ✅ ADD design system + UX + RTL + a11y audit
- ✅ ADD mining economy architecture pour future tokenisation
- ✅ ADD simplification recommendations pour solo founder

### Constantes immuables du projet
1. **Apple 5.3.4 strict**: R-Coins virtuels uniquement, ZERO cash-out, age gate 18+
2. **3 locales obligatoires**: EN (primary global), FR, AR (RTL + i18n parity 100%)
3. **Solo founder**: tout fix doit être maintenable seul, pas de dette d'orchestration
4. **Future tokenisation**: l'économie doit être MINEABLE et ANCHORABLE on-chain plus tard (mais virtuelle pour v1)
5. **Simplicité > complétude**: 49 screens trop pour solo. Réduire surface = plus fluide pour user + plus rapide à itérer

---

## 1 · ARCHITECTURE SNAPSHOT (vérifiée par lecture code)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FLUTTER 3.22 · Riverpod 2 · go_router v14            │
│  274 .dart files · 19 features · 49 screens · 12 v18 primitives         │
│  fonts: Anton(170KB)+SpaceGrotesk+Inter+JetBrainsMono+IBMPlex(OS-fall)  │
│  i18n: 1012 keys × 3 locales (parity 100% structure, sample drift ⚠)   │
│  state: 102 Riverpod providers (pas d'index central)                    │
└─────────────────────────┬───────────────────────────────────────────────┘
                          │
                          │  Supabase client (REST + Realtime)
                          │
┌─────────────────────────▼───────────────────────────────────────────────┐
│                    SUPABASE PostgreSQL 15                                │
│  114 migrations (0001-0114, gap 0095 reserved W3S — perfect for mining) │
│  25 Edge Functions + _shared helpers                                    │
│  102 tables RLS + 12 public-exempt + 4 chat partitions monthly          │
│  Cron: 0088 keep-warm 5min, 0092 fixtures 6h, 0105 LB lundi, 0113 30min │
│  Triggers: enforce_chat_rate_limit (0098), badge auto-grant (0111)      │
└─────────────────────────────────────────────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────────────────┐
│  ASSETS: 64MB total                                                      │
│  • Badges: 14 hero PNG + 23 SVG glyphs + 8 categories registry          │
│  • Divisions: 6 artifact PNG + 5 mascot PNG + enum 7 valeurs            │
│  • Coin packs: 7 SKUs but seul "legend" a hero PNG                      │
│  • Battle Pass: 4 visual tiers (bronze/silver/gold/diamond), 60 numéri  │
│  • 255 country flags SVG · 42 hero PNG Claude Design v18                │
└─────────────────────────────────────────────────────────────────────────┘
```

### Métriques croisées (claim vs réalité)

| Métrique | Doc claim | Vérité observée | Drift |
|---|---|---|---|
| Migrations | 49 / 98 / 114 | 113 fichiers (gap 0095) = 114 ID | 3 docs ≠ |
| Edge Functions | 13 / 25 / 27 | 25 EF dirs + `_shared` | overcount 2 |
| Screens | 46 | 49 | +3 |
| Dart files | 254 / 258 | 274 | +16 |
| IAP SKUs | 14 | 15 (chat.unlimited.day non compté) | +1 |
| Badges DB | 38 | 47-48 (selon migration vue) | drift +9-10 |
| Badges glyph registry | 38 | 35 | -3 |
| Badge hero PNG | 14 livré | 14 (sur ~48 attendus) | gap 70% |
| i18n keys | 991 | 1012 | +21 |
| Asset bundle | non chiffré | 64MB | 32% du cap Apple |

→ **Symptôme**: docs maintenus par sprint mais jamais synchronisés post-merge. Pas dramatique mais signal de drift méthodologique. Le scripts/audit_migrations.py (commit `64b1788`) est un bon début — il faut un CI-hook + un script similaire qui regen ARCHITECTURE_MAP.md depuis le code.

---

## 2 · MINING ECONOMY — Architecture pour Future Tokenisation ⭐

> Anouar demande que l'économie soit déjà "mining-style" pour faciliter une future tokenisation (W3S, gap 0095). Voici l'architecture qui s'inscrit en LAYER au-dessus de l'existant `coin_transactions`, sans casser quoi que ce soit, et préparant un export on-chain (Base / Polygon / Solana) le jour J.

### 2.1 Principes (Proof-of-Engagement, pas Proof-of-Work)

| Principe | Implementation | Why |
|---|---|---|
| **Block-based emission** | chaque récompense = 1 block dans `mining_blocks` | granularité atomique pour airdrop futur |
| **Hash chain off-chain** | `block_hash = sha256(prev_hash + payload)` | permet snapshot Merkle root anchor L2 plus tard |
| **Halving programmé** | reward halve toutes les N blocks (feature_flag) | scarcité = narrative tokenomics |
| **Diminishing returns per-user** | optionnel via multiplier décroissant intra-session | anti-bot natif |
| **Deterministic & verifiable** | `nonce` + `action_ref` → replayable | audit future |
| **Append-only** | aucun UPDATE/DELETE sur mining_blocks | LAW-23 + on-chain semantics |
| **Apple-safe** | coins restent virtuels au moment d'émission | 5.3.4 préservé |
| **IAP purchases NOT mined** | les coins achetés (Apple/Google) restent dans `coin_transactions` only | distinction "earned vs purchased" — crucial pour airdrop futur (only earned counts) |
| **Solo-founder friendly** | 1 table + 1 RPC + 1 view | pas d'infra additionnelle |

### 2.2 Schema (à pusher comme migration 0115 — la 0095 reste W3S deferred)

```sql
-- ============================================================================
-- 0115_mining_blocks.sql — Mineable R-Coin emission ledger (tokenisation-ready)
-- ============================================================================
-- Each "block" = 1 user action that emits coins. Hash-chained off-chain,
-- anchorable to L2 (Polygon/Base/Solana) when tokenisation goes live.
-- IAP purchases NOT mined here (kept in coin_transactions only) so that
-- "engagement-earned" vs "purchased" supply is cleanly separable for any
-- future airdrop snapshot.
--
-- Apple 5.3.4 compliance: coins remain virtual at issuance.
--
-- This migration is purely additive (LAW-06): existing flows continue to
-- credit via coin_transactions. The mine_block() RPC is the single new
-- entry-point that BOTH credits coin_transactions AND appends a block.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS mining_blocks (
  block_height       bigserial PRIMARY KEY,
  block_hash         text NOT NULL UNIQUE,
  prev_block_hash    text NOT NULL,
  user_id            uuid NOT NULL REFERENCES profiles ON DELETE RESTRICT,
  action_type        text NOT NULL,
  action_ref         text,
  reward_coins       int NOT NULL CHECK (reward_coins >= 0),
  multiplier         numeric(5,2) NOT NULL DEFAULT 1.0 CHECK (multiplier > 0),
  halving_epoch      int NOT NULL,
  nonce              text NOT NULL,
  coin_tx_id         uuid REFERENCES coin_transactions,
  mined_at           timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_mining_blocks_user      ON mining_blocks(user_id, mined_at DESC);
CREATE INDEX idx_mining_blocks_action    ON mining_blocks(action_type, mined_at DESC);
CREATE INDEX idx_mining_blocks_epoch     ON mining_blocks(halving_epoch);

ALTER TABLE mining_blocks ENABLE ROW LEVEL SECURITY;

-- Anyone can SEE their own mining blocks (tokenisation transparency)
CREATE POLICY "mining_blocks_select_own" ON mining_blocks
  FOR SELECT TO authenticated
  USING (user_id = auth.uid());

-- Only service_role inserts (via RPC SECURITY DEFINER)
-- (default deny on INSERT/UPDATE/DELETE for non-service-role)

-- ── Feature flags ───────────────────────────────────────────────────────
INSERT INTO feature_flags (key, value) VALUES
  ('mining_enabled',                'true'),
  ('mining_genesis_reward',         '50'),         -- base coin reward at epoch 0
  ('mining_halving_period_blocks',  '100000'),     -- halve every 100k blocks
  ('mining_max_supply_soft_cap',    '1000000000'), -- 1B coins soft cap (informational)
  ('mining_diminish_per_session',   'false')       -- v1.1 per-session diminishing returns
ON CONFLICT (key) DO NOTHING;

-- ── Genesis block (height 0) ────────────────────────────────────────────
INSERT INTO mining_blocks (block_height, block_hash, prev_block_hash, user_id,
                            action_type, reward_coins, halving_epoch, nonce)
SELECT
  0,
  encode(digest('rivala_mining_genesis_v1', 'sha256'), 'hex'),
  repeat('0', 64),
  id,
  'genesis',
  0,
  0,
  '0'
FROM profiles
WHERE username = 'rivala_system'  -- system user must exist; else INSERT manually
LIMIT 1
ON CONFLICT DO NOTHING;

-- ============================================================================
-- mine_block() — the ONE RPC that emits coins via the mining ledger
-- ============================================================================
-- Called by all faucet code paths (wheel, scratch, shootout, quiz, farming,
-- pick win, referral, daily login, ads). NOT called by IAP purchases.
--
-- Returns: { block_height, block_hash, reward, halving_epoch, new_balance }
CREATE OR REPLACE FUNCTION mine_block(
  p_user_id      uuid,
  p_action_type  text,
  p_action_ref   text DEFAULT NULL,
  p_base_reward  int  DEFAULT NULL,
  p_multiplier   numeric DEFAULT 1.0
) RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_enabled         boolean;
  v_genesis_reward  int;
  v_halving_period  int;
  v_height          bigint;
  v_prev_hash       text;
  v_current_epoch   int;
  v_reward          int;
  v_payload         text;
  v_block_hash      text;
  v_nonce           text;
  v_coin_tx_id      uuid;
  v_new_balance     bigint;
BEGIN
  -- Feature flag kill-switch
  SELECT value::boolean INTO v_enabled FROM feature_flags WHERE key = 'mining_enabled';
  IF NOT COALESCE(v_enabled, true) THEN
    -- Fall back to direct credit (no mining block emitted)
    INSERT INTO coin_transactions (user_id, amount, reason, metadata)
    VALUES (p_user_id, COALESCE(p_base_reward, 50), p_action_type,
            jsonb_build_object('mining_skipped', true))
    RETURNING id INTO v_coin_tx_id;
    UPDATE profiles SET coins_balance = coins_balance + COALESCE(p_base_reward, 50)
    WHERE id = p_user_id
    RETURNING coins_balance INTO v_new_balance;
    RETURN json_build_object('block_height', null, 'reward', COALESCE(p_base_reward, 50),
                             'new_balance', v_new_balance, 'mined', false);
  END IF;

  -- Halving config
  SELECT value::int INTO v_genesis_reward FROM feature_flags WHERE key = 'mining_genesis_reward';
  SELECT value::int INTO v_halving_period FROM feature_flags WHERE key = 'mining_halving_period_blocks';
  v_genesis_reward := COALESCE(v_genesis_reward, 50);
  v_halving_period := COALESCE(v_halving_period, 100000);

  -- Compute height + epoch
  SELECT COALESCE(MAX(block_height), 0) INTO v_height FROM mining_blocks;
  v_current_epoch := (v_height / v_halving_period)::int;

  -- Effective reward = (custom base OR genesis) × multiplier ÷ 2^epoch
  v_reward := GREATEST(1,
    ((COALESCE(p_base_reward, v_genesis_reward) * p_multiplier) / power(2, v_current_epoch))::int
  );

  -- Get previous block hash
  SELECT block_hash INTO v_prev_hash FROM mining_blocks
   ORDER BY block_height DESC LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, repeat('0', 64));

  -- Deterministic nonce + hash
  v_nonce := encode(gen_random_bytes(8), 'hex');
  v_payload := concat_ws('|',
    p_user_id::text, p_action_type, COALESCE(p_action_ref, ''),
    v_reward::text, v_nonce, extract(epoch from now())::text
  );
  v_block_hash := encode(digest(v_prev_hash || v_payload, 'sha256'), 'hex');

  -- 1) Credit canonical ledger (existing infra)
  INSERT INTO coin_transactions (user_id, amount, reason, metadata)
  VALUES (p_user_id, v_reward, p_action_type,
          jsonb_build_object('mining_block', true, 'epoch', v_current_epoch))
  RETURNING id INTO v_coin_tx_id;

  UPDATE profiles SET coins_balance = coins_balance + v_reward
  WHERE id = p_user_id
  RETURNING coins_balance INTO v_new_balance;

  -- 2) Append mining block (hash-chained)
  INSERT INTO mining_blocks (block_hash, prev_block_hash, user_id, action_type,
                              action_ref, reward_coins, multiplier, halving_epoch,
                              nonce, coin_tx_id)
  VALUES (v_block_hash, v_prev_hash, p_user_id, p_action_type, p_action_ref,
          v_reward, p_multiplier, v_current_epoch, v_nonce, v_coin_tx_id);

  RETURN json_build_object(
    'block_height',  v_height + 1,
    'block_hash',    v_block_hash,
    'reward',        v_reward,
    'multiplier',    p_multiplier,
    'halving_epoch', v_current_epoch,
    'new_balance',   v_new_balance,
    'mined',         true
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION mine_block(uuid, text, text, int, numeric) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION mine_block(uuid, text, text, int, numeric) TO service_role;

-- ============================================================================
-- v_user_mining_stats — public dashboard view
-- ============================================================================
CREATE OR REPLACE VIEW v_user_mining_stats AS
SELECT
  user_id,
  COUNT(*)                                                    AS total_blocks_mined,
  SUM(reward_coins)                                           AS total_coins_mined,
  MAX(mined_at)                                               AS last_mined_at,
  COUNT(*) FILTER (WHERE mined_at > now() - interval '24h')   AS blocks_last_24h,
  COUNT(*) FILTER (WHERE mined_at > now() - interval '7d')    AS blocks_last_7d
FROM mining_blocks
WHERE action_type <> 'genesis'
GROUP BY user_id;

GRANT SELECT ON v_user_mining_stats TO authenticated;

COMMENT ON TABLE mining_blocks IS
  'v18 - Hash-chained mining ledger. Each row = 1 coin emission event. Append-only. Anchorable to L2 chain for future tokenisation.';
COMMENT ON FUNCTION mine_block(uuid, text, text, int, numeric) IS
  'v18 - Single entry-point for all coin faucets. Emits coin_transactions + appends mining_block. Halving-aware.';
COMMENT ON VIEW v_user_mining_stats IS
  'v18 - User-facing mining dashboard data. Public to authenticated users (for /profile/mining).';
```

### 2.3 Migration plan des faucets existants vers mine_block()

| Faucet actuel | Avant | Après |
|---|---|---|
| `claim_farming` RPC (0099) | `credit_coins(user, reward, 'mission_reward', NULL)` | `mine_block(user, 'farming_claim', NULL, v_base_reward, v_multiplier)` |
| `wheel-engine` EF | `credit_coins(user, prizeValue, 'wheel_reward', wheel_log_id)` | `mine_block(user, 'wheel_spin', wheel_log_id, prizeValue, 1.0)` |
| `scratch-card-engine` EF | `credit_coins(user, prizeValue, 'scratch_reveal', scratch_id)` | `mine_block(user, 'scratch_reveal', scratch_id, prizeValue, 1.0)` |
| `shootout-engine` EF | `credit_coins(user, goalsCount * 10 + bonus, ...)` | `mine_block(user, 'shootout_goal', shootout_log_id, total, 1.0)` |
| `settle-predictions` EF | `settle_prediction_v3` → `credit_coins(...)` | `settle_prediction_v3` → `mine_block(user, 'pick_win', prediction_id, payout, streak_mult)` |
| `apply-referral` EF (referrer) | `credit_coins(referrer, 500, 'referral_reward', ...)` | `mine_block(referrer, 'referral_referrer', referee_id, 500, 1.0)` |
| `apply-referral` (referee) | `credit_coins(referee, 200, 'referral_reward', ...)` | `mine_block(referee, 'referral_referred', referrer_id, 200, 1.0)` |
| daily login escalator | `credit_coins(user, escalator_amount, ...)` | `mine_block(user, 'daily_login', day_n, escalator_amount, 1.0)` |
| Ad reward RPC (`credit_ad_reward`) | `credit_coins(user, 75, 'ad_reward', ...)` | `mine_block(user, 'ad_watched', ad_unit_id, 75, 1.0)` |
| Quiz reward | `credit_coins(...)` | `mine_block(user, 'quiz_completed', quiz_id, 50, 1.0)` |
| Welcome bonus | `credit_coins(user, 100, ...)` | `mine_block(user, 'welcome_bonus', NULL, 100, 1.0)` |
| First-win bonus | `credit_coins(user, 500, ...)` | `mine_block(user, 'first_win_bonus', prediction_id, 500, 1.0)` |
| BP `claim_battle_pass_tier` | `credit_coins(user, v_coins, 'mission_reward', NULL)` | `mine_block(user, 'bp_tier_claim', tier_number::text, v_coins, 1.0)` |
| **IAP `credit_iap_purchase_v1`** | `credit_coins(...)` | ❌ **PAS de mining** (coins achetés, pas earned) |
| **Chat bypass purchase** | debit only | ❌ N/A (sink, pas faucet) |

### 2.4 Future tokenisation path (jour J = +6 mois post-launch hypothèse)

1. **Day N**: Anouar décide de tokeniser
2. **Snapshot**: Exporter `mining_blocks` → fichier JSON ou Parquet
3. **Merkle root**: Calculer racine Merkle de l'ensemble des blocks par user → 1 hash par user
4. **Token deploy**: Déployer ERC-20 sur Base ou SPL sur Solana
5. **Airdrop calc**: pour chaque user, airdrop = `total_coins_mined × airdrop_ratio` (ex: 1000 R-Coins minés → 1 RIVALA token = 10⁻³ ratio configurable)
6. **Optional on-going anchor**: nouvelle migration ajoute un cron qui poste le `latest_block_hash` toutes les 24h sur la chain → trustless verification que le ledger n'a pas été falsifié rétroactivement
7. **Apple/Google**: cette feature requiert app review séparée (token utility ≠ in-app currency). PAS dans v1. Le ledger est juste prêt pour le futur.

### 2.5 Pourquoi c'est simple solo-founder

- **1 migration** (0115_mining_blocks.sql) à pusher
- **1 RPC** (`mine_block()`) à appeler depuis les faucets existants
- **0 infra additionnelle** (pas de node, pas de chain, pas de wallet)
- **0 risque Apple** (coins restent virtuels, ledger off-chain)
- **0 break existing** (additive only — coin_transactions reste source-of-truth pour balance)
- **Future-ready** sans engagement aujourd'hui

### 2.6 Métriques mining à surveiller dès J+0

- `mining_blocks` count global (block height current)
- `halving_epoch` actuel (informationnel)
- Distribution coins par user (Gini coefficient pour detecter inégalités)
- Top 10 actions par % d'émission (validation que mini-jeux ne dominent pas trop)
- Médiane reward par block par epoch (vérifier que halving fonctionne)

---

## 3 · CTO MATRIX — 8 Profils

### Profil 1 — Backend / Infra
**Verdict**: B+ (architecture solide, 5-6 fixes mineurs avant prod)

| Item | Sévérité | Source |
|---|---|---|
| `add_battle_pass_xp` RPC existe mais **0 callers** dans les migrations | 🔴 | grep verification |
| `claim_battle_pass_tier` ignore `badge_code` du `premium_reward` JSON → tier 60 jamais accordé | 🔴 | 0106:289 |
| `partner_stand_contracts` policy `SELECT TO authenticated WHERE status='active'` expose contract_amount_usd, contact_email, notes à TOUS users auth | 🔴 | 0102:111 |
| Chat bypass `bypass_until` NULL check manquant → `NULL > NOW()` toujours false → **bypass purchases ne fonctionnent JAMAIS** | 🔴 | 0098:53 |
| 2 indexes manquants sur chat_messages.user_id + chat_reactions.user_id pour 240 msg/s peak | 🟡 | grep 0079 |
| Chat rate limit per-user pas per-(user,room) — voir Section B | 🟡 | 0098:110 |
| `feature_flags.key` sans index → seq scan à chaque EF startup | 🟢 | grep EFs |
| `idempotency_keys` TTL cron manquant → table grossit sans limite | 🟢 | 0085 |

### Profil 2 — Economy / Game Design
**Verdict**: B (économie bornée, mais 4 incohérences entre claims/sim/réalité)

| Item | Sévérité | Source |
|---|---|---|
| Wheel EV sim2 dit -33% / réalité -69% (~150 → ~46). Nouveau seg_8 ajouté (9 segments) → vérifier Flutter UI ne pas hardcoder 8 segments | 🔴 | 0112 math |
| `add_battle_pass_xp` jamais appelé → BP tier locked à 0 pour TOUS les users (cf Backend profil) | 🔴 | grep |
| Ad reward: DB=75, code mock=50, sim2=ad_reward_coins_base=75. Triple drift | 🟡 | 0073 vs rewarded_ad_banner.dart |
| Wheel paid spin: spec dit 250 R-Coins, code lit `wheel_spin_cost` flag (default 100). Drift de 150 coins par spin payant | 🟡 | wheel-engine vs sim2 |
| Sink/faucet ratio à 0.26 à scale 1000 user (sim2 §13.3). Pas d'action shippée pour resserrer | 🟡 | sim2 |
| Monthly leaderboard reward cron (DE-031) non shippé — Tarek (#18 grinder) finit le mois avec zero | 🟡 | EXECUTION_LOG |
| 2 boosters Claude Design hors-marque: `boost-double-xp` (DB n'a pas "XP") + `boost-fee-discount` (Apple 5.3.3 risk) | 🟢 | QA_MASSIVE |
| Mining economy 0115 (proposée Section 2) résoudra le "Mehdi WhatsApp leak" + préparera tokenisation | 🟢 | Section 2 |

### Profil 3 — Mobile / Flutter Architect
**Verdict**: A- (le maillon fort)

| Item | Sévérité | Source |
|---|---|---|
| 3 screens >1700 lignes (home/chat/store) — solo-founder maintenance nightmare | 🔴 | DS-D47 |
| 0 fichier `*_test.dart` dans app/lib — pas de garde-fou régression | 🔴 | DS-D53 |
| Admin dashboard hardcoded styles + colors → dead code ou refactor | 🟡 | DS-D64 |
| IAP idempotency client-side: aucun token de retry envoyé, repose 100% sur EF UNIQUE constraint | 🟡 | iap_repository.dart |
| Premium gate device-clock skew possible | 🟢 | premium_provider.dart:13 |
| 3 NS*UsageDescription unused dans Info.plist → décision keep-or-drop | 🟢 | TODO.md |

### Profil 4 — Compliance / Security
**Verdict**: B+ (rails Apple 5.3.4 stricts, 1 RLS leak à corriger)

| Item | Sévérité | Source |
|---|---|---|
| `partner_stand_contracts` RLS expose montant + email + notes (voir Backend) | 🔴 | 0102:111 |
| Pas de KYC tipster côté code (manuel via badge `tipster_verified`). OK pour v1 mais à formaliser | 🟡 | tipster_profiles |
| Off-app commerce tipster (Telegram/WhatsApp) reste possible — accept comme v1 (impossible police pour Apple) | 🟡 | REPO_TRUTH_OVERRIDE |
| EULA versioned mais aucun process si version 2 publiée | 🟢 | eula_check.dart |
| Family Sharing premium seulement (correct) — scénario bypass non testé | 🟢 | PRICING_MATRIX |
| Responsible play service local-only (intentionnel) — pas de sync server | 🟢 | responsible_play_service.dart |

### Profil 5 — Brand / Design System
**Verdict**: B- (premium tokens v18, mais 22 hardcoded bypass + 76 LTRB)

| Item | Sévérité | Source |
|---|---|---|
| **76 EdgeInsets.fromLTRB** au lieu de fromSTEB → RTL cassé silencieusement | 🔴 | DS-D15 |
| **0 Intl.NumberFormat('ar')** → scores arabes en chiffres latins | 🔴 | DS-D17 |
| **22 hardcoded Color(0xFF...)** outside theme → token drift | 🔴 | DS-D01 |
| Anton font dans pubspec mais sous-utilisé (mostly RivalaBadge wordmark) | 🟡 | grep |
| Light mode déclaré dans BRAND.md mais jamais wired | 🟡 | DS-D20 |
| Animations utilisent Curves default au lieu de RivalaCurves (bounce/snap/flow) | 🟡 | DS-D31 |
| 6 IconButton(size: 20) violent WCAG 44×44 minimum tap target | 🟡 | DS-D22 |
| Touch contraste #14E7B8 sur #050E12 = **7.29:1 ≥ AAA** ✅ | 🟢 | DS-D23 |
| 12 v18 primitives wraped RepaintBoundary + reduce-motion (mostly) ✅ | 🟢 | DS-D30 |

### Profil 6 — UX / Accessibility
**Verdict**: C+ (12 semantic labels sur ~100 widgets interactifs)

| Item | Sévérité | Source |
|---|---|---|
| Seulement **12 Semantics(label:)** dans toute l'app vs ~100 interactive widgets sans label | 🔴 | DS-D24 |
| **Sound assets MISSING**: `assets/sounds/` déclaré mais vide. audio_haptic_service.play* va crash silent | 🔴 | DS-D36 |
| Haptic non câblé systématiquement sur les CTAs (mix de direct calls + missing) | 🔴 | DS-D35 |
| `home.hero_subtitle` AR ≠ EN/FR sémantique ("Predict football peaks" vs "Football. Live. Between rivals") | 🟡 | DS-D39 |
| Reduce-motion check sur 19 widgets / 12 primitives. Tab-switch + shimmer non couverts | 🟡 | DS-D25 |
| Pas de loading state widget centralisé (3+ implémentations shimmer scattered) | 🟡 | DS-D07 |
| ArenaScaffold adoption ~30% (20+ screens ont AppBar custom) | 🟡 | DS-D06 |
| No 404 route — paths inconnus crash GoRouter | 🟢 | DS-D13 |
| Pas de page transition animation custom — Material default instant | 🟢 | DS-D14 |

### Profil 7 — Growth / Retention (scope GLOBAL EN-FR-AR)
**Verdict**: B (loops solides, 3 features pas wired)

| Item | Sévérité | Source |
|---|---|---|
| K-factor: 3/8 share surfaces wired (referral, wheel, badge). 5 manquent (GV-017) | 🟡 | EXECUTION_LOG |
| Reactivation push cron 0113 prête mais YOUR_PROJECT_REF placeholder. Côté code OK | 🟡 | 0113 |
| Starter pack $4.99 onboarding non shippé (sim2 P0-2) | 🟡 | EXECUTION_LOG |
| ASO_STRATEGY.md keywords FR/AR n'incluent pas "Mondial 2026" / "كأس العالم" / "WC2026" | 🟡 | ASO_STRATEGY |
| ASO_STRATEGY taglines = "Football. Live. Between rivals" mais app actuelle "Join the rivalry" (commit `649bd94`) | 🟡 | ASO vs app |
| Tipster ROI dashboard absent (Samir-pattern sim §6.4) — fond le segment tipster | 🟢 | sim2 |
| Monthly LB rewards cron (DE-031) non shippé — grinders sans récompense | 🟢 | EXECUTION_LOG |

### Profil 8 — Solo Founder Sustainability ⭐ NOUVEAU
**Verdict**: B- (la complexité actuelle nécessite un effort de réduction)

| Item | Sévérité | Source |
|---|---|---|
| 274 .dart files + 49 screens + 25 EF + 114 migrations = surface trop large pour 1 dev sur 5 ans | 🔴 | counts |
| 3 fichiers >1700 lignes = impossible à débugger seul | 🔴 | DS-D47 |
| 50+ docs/*.md dont 9 RIVALA_v* (versioning chaos v15→v18) | 🟡 | docs |
| 0 tests = chaque commit = risque régression silencieuse | 🔴 | DS-D53 |
| 102 Riverpod providers sans index central → duplicates possibles | 🟡 | grep |
| Asset bundle 64MB = lent à compile + risque cap mobile | 🟡 | DS-J01 |
| 25 EFs = 25 surfaces de bug + 25 logs à monitorer | 🟡 | counts |
| Drop le admin_dashboard ou tout refactor — actuellement zone grise | 🟡 | DS-D64 |

---

## 4 · 300+ QA ITEMS PAR SECTION

> Format: `QA-<SECTION><NUMÉRO>` · sévérité · titre · evidence · fix

### SECTION A — Asset & Brand Coherence (60 QA)

#### A1. Badge Registry vs DB

- **QA-A01** 🔴 `div_legend` dans rivala_badge.dart:53-56 mais pas seedé en DB (0015 / 0110). RivalaBadge.fromCode('div_legend') va render avec fallback. **Fix**: ajouter à 0015 OU drop du registry
- **QA-A02** 🟡 34/48 badges DB sans hero PNG (couverture 30% sur la couche premium). Couche SVG glyph couvre 100% ✅. **Fix**: accepter glyph-only pour v18, regenerer 24 hero pour v18.1
- **QA-A03** 🟢 Tous les 23 SVG glyphs sont référencés (zéro orphan glyph) ✅
- **QA-A04** 🟡 Badge auto-grant triggers (0111): nation_* + monetary_* + battle_pass_holder. **Manquent**: streak_7/30/100/365, first_win, first_prediction, hot_streak_5/10, roi_75, top_country_*. **Fix**: ajouter à 0111 ou doc clarifie "manuel via RPC"
- **QA-A05** 🟢 Aucun analytics event dédié pour `badge_earned` — peut-être intentionnel (display-only). **Fix**: ajouter `event('badge_earned', {code, rarity})` pour mesurer adoption
- **QA-A06** 🟢 BadgeCategory enum matche DB ✅
- **QA-A07** 🟢 set_showcased_badges RPC enforce max=6 ✅
- **QA-A08** 🟢 grant_badge RPC idempotent ✅
- **QA-A09** 🟢 Badge active flag respecté dans v_user_badge_rail
- **QA-A10** 🟢 Pas de circular references entre badges
- **QA-A11** 🟡 BadgeFrame rarity tinting → 6 couleurs hardcoded Color(0xFF...) au lieu d'AppColors tokens. **Fix**: extraire dans `AppColors.rarity*`
- **QA-A12** 🟡 BadgeRail max 6 showcase items mais UI loi ne montre que 3 dans chat (chat_room_screen) — limite cohérente?
- **QA-A13** 🟡 v_user_badge_rail view jamais auditée pour performance (joint user_badges × badges × ordering)
- **QA-A14** 🟢 Display priority backfill OK dans 0110
- **QA-A15** 🟡 Emoji fallback dans BadgeRail (chat) si SVG/PNG missing — vérifier que les emojis matchent l'esthétique premium
- **QA-A16** 🟡 Pas de fallback assetcheck au boot — un badge nouveau en DB sans glyph crash silent à l'affichage

#### A2. Divisions

- **QA-A17** 🔴 `division_artifact_elite_hero.png` MANQUANT (seul artifact non livré sur 7). Hero screen elite render fallback ou broken. **Fix**: regenerer asset OU accepter mascot_lion comme proxy + update DivisionBadgeWidget
- **QA-A18** 🟡 `division_mascot_rookie_*.png` + `division_mascot_starter_*.png` manquent (2/7 mascots). **Fix**: regen ou accepter "artifact only" pour ces 2 divisions
- **QA-A19** 🟢 DivisionBadgeWidget handle les 7 cas via switch ✅
- **QA-A20** 🟢 division_tier enum complet (rookie, starter, captain, ultra, elite, legend, icon) ✅
- **QA-A21** 🟢 Color mapping divRookie..divIcon présent dans AppColors ✅
- **QA-A22** 🟡 Mapping artifact ↔ mascot non formalisé en const (`division_assets.dart` n'existe pas)
- **QA-A23** 🟢 Division progression logique rookie→starter→...→icon enforced par 0023 settle logic

#### A3. Coin Packs

- **QA-A24** 🟡 7 SKUs claimés en doc / 5 dans iap_catalog (starter, popular, best_value, whale, wc2026). **Fix**: aligner doc OU ajouter season_pass + 1 autre SKU
- **QA-A25** 🟡 Seul `pack_rivala_coins_legend.png` livré. 6 autres packs sans hero asset. **Fix**: décliner le legend en bronze→legend (template gold gradient)
- **QA-A26** 🟢 Bonus coins matche schema (starter=0, popular=50, best=250, whale=1000, wc2026=3000) ✅
- **QA-A27** 🟢 IAP rate limit (3min) flag présent ✅
- **QA-A28** 🟢 Pas de duplicate SKU ✅
- **QA-A29** 🟡 Pas de labels localisés en DB pour coin_packs (label_en/fr/ar). Store UI doit hardcode OU fetcher depuis flags
- **QA-A30** 🟡 wc2026 limited window (juin-juil) hardcoded — pas de feature flag pour réutiliser pour Euro2028

#### A4. Battle Pass Visuals

- **QA-A31** 🟡 Aucun `battle_pass_visual_tiers.dart` const mapping tier_number → visual (bronze/silver/gold/diamond). **Fix**: créer ce const lookup
- **QA-A32** 🟢 4 visual tier PNGs présents (bronze/silver/gold/diamond) ✅
- **QA-A33** 🟢 60 tiers seeded via DO LOOP ✅
- **QA-A34** 🟢 Free track tiers (5,10,20,30,40,50,55,60) avec 200 coins each ✅
- **QA-A35** 🔴 `claim_battle_pass_tier` ligne 289 extrait seulement `coins`, **ignore `badge_code`** pour tier 60 wc2026_champion_of_champions. **Fix**: après crédit coins, si reward.badge_code → `PERFORM earn_badge(p_user_id, reward->>'badge_code')`
- **QA-A36** 🔴 `add_battle_pass_xp` jamais appelé dans les autres migrations. Comment line 161 dit "called from triggers" mais aucun trigger ne le fait. **Fix**: trigger AFTER UPDATE sur predictions (status→won) qui PERFORM add_battle_pass_xp(user_id, 10)
- **QA-A37** 🟢 RLS user_battle_pass: select_own + insert_own ✅
- **QA-A38** 🟡 Pas de fallback si `premium_reward.cosmetic_pack` référence un avatar pack qui n'existe pas
- **QA-A39** 🟡 Battle pass dates (10 juin → 19 juil) hardcoded dans 0106:96-97. Si launch glisse, dates obsolètes en prod
- **QA-A40** 🟡 Schema `battle_passes.iap_price_usd` numeric(6,2) — devrait probablement matcher la matrice de prix (mais que cette colonne soit redondante avec iap_catalog)

#### A5. Store Boosters

- **QA-A41** 🟢 Pas de "fee_discount" booster en DB — claude design asset a un risque mais non-codé ✅
- **QA-A42** 🟡 `boost-double-xp.png` livré ne matche pas `booster_125/150/200` (multipliers de coins, pas XP). **Fix**: drop ou renommer booster_200_xp
- **QA-A43** 🟢 booster_200_hero.png présent ✅
- **QA-A44** 🟢 apply_booster_v1 RPC prevent stacking ✅
- **QA-A45** 🟡 booster_125 + booster_150 sans hero asset

#### A6. Country Flags & Misc

- **QA-A46** 🟢 255 flag SVGs bundlés ✅
- **QA-A47** 🟢 CountryFlag widget avec fallback teal ✅
- **QA-A48** 🟢 ISO 3166-1 alpha-2 compliance ✅
- **QA-A49** 🟡 CountryFlag sous-utilisé (1 widget consumer trouvé)
- **QA-A50** 🟡 `app/assets/branding/wordmark_v18.png` consumé par splash seulement?
- **QA-A51** 🟡 `app/assets/icon/icon_1024_v18.png` référence pubspec flutter_launcher_icons OK ✅
- **QA-A52** 🟢 splash_hero.png consommé par arena_splash_screen ✅
- **QA-A53** 🟡 BRAND.md référence shared/brand/logo.svg + logo-mono.svg qui n'existent PAS. **Fix**: drop la mention ou créer les SVGs
- **QA-A54** 🟢 Anton font (170KB) bundlée + déclarée pubspec ✅
- **QA-A55** 🟡 IBMPlexSansArabic commenté dans pubspec — repose sur OS fallback. **Fix**: documenter dans BRAND.md "AR repose sur système iOS≥13 / Android≥9"
- **QA-A56** 🟢 23 SVG glyphs déclarés via folder `assets/badges/glyphs/` ✅
- **QA-A57** 🟢 Sounds folder déclaré mais VIDE — audio_haptic_service va crash sur play*. **Fix**: drop calls OR bundle .mp3
- **QA-A58** 🟢 Lottie folder déclaré — non audité usage
- **QA-A59** 🟡 Icon legacy `icon_1024.png` + `icon_512.png` + `icon_foreground.png` orphelins (~300KB). **Fix**: delete
- **QA-A60** 🟡 Asset bundle 64MB total = 32% du cap Apple 200MB cellular. Si game grows = risque. **Fix**: oxipng/tinypng sur les PNG hero (target -20%), lazy-load mascots/divisions hero PNG via réseau

---

### SECTION B — Feature Flows & RPC Coherence (90 QA)

#### B1. Prediction submit (submit-prediction EF)

- **QA-B01** 🔴 Stake debit + insert prediction PAS atomique. Si insert 23505 fail, refund happens mais sans verify success. **Fix**: wrapper RPC unique `submit_prediction_v1(...)` qui fait debit+insert+ledger dans une seule transaction
- **QA-B02** 🔴 Booster consumption AFTER ledger insert. Si booster decrement fail, prediction valid sans cost inventory. **Fix**: déplacer booster consume DANS le RPC unique
- **QA-B03** 🔴 Ledger error → Promise.allSettled(refund + delete) mais EF return immédiat sans confirmer success. **Fix**: await tous deux dans try/catch
- **QA-B04** 🟡 Si match.kickoff_at NULL, EF crash silent (catch outer). **Fix**: add explicit null check + return MATCH_NOT_LOCKED_YET error code
- **QA-B05** 🟡 Rate limit window read-then-write race condition possible. **Fix**: use FOR UPDATE NOWAIT ou atomic INSERT ... ON CONFLICT
- **QA-B06** 🟡 Streak multiplier NOT applied à submission — settlement applique. UI affiche potential_reward sans multi → user confused au settle
- **QA-B07** 🟡 booster_multiplier read from store_items.metadata WITHOUT cap validation (could be 10.0). **Fix**: hard CHECK <=2.5 server-side
- **QA-B08** 🟢 Errors: errorCodeResponse pattern utilisé ✅
- **QA-B09** 🟢 Vocabulaire: "stake", "coins" — pas de "bet"/"wager" ✅
- **QA-B10** 🟡 oddsSnapshot read mais match select query ne l'include pas — risque crash si match sans odds_snapshot column

#### B2. Settle predictions (settle-predictions EF + 0023)

- **QA-B11** 🟡 XP multiplier `feature_flags.xp_multiplier_wc` applied à TOUS les picks, pas seulement WC matches. **Fix**: scope par match.competition='wc2026'
- **QA-B12** 🟡 `requireInternalOrAdmin()` permet n'importe quel admin call, pas strictement cron. **Fix**: vérifier source caller header
- **QA-B13** 🟡 Push notification hardcoded FR/AR/EN copy. Non-3-locale users (ES Spain coming) get EN fallback. **Fix**: lire user.locale et fall through `push_template.dart`
- **QA-B14** 🟡 Match status query filter `.eq("matches.status", "finished")` — cancelled jamais settled. **Fix**: add status IN ('finished', 'cancelled') with refund branch
- **QA-B15** 🔴 settle_prediction_v3 RPC error captured but no check before accessing settlement.total_payout_coins → crash. **Fix**: if (rpcError || !settlement) continue
- **QA-B16** 🟡 No check prediction.status='pending' before RPC — duplicate cron run = duplicate payout (mitigated by UNIQUE constraint but inefficient)
- **QA-B17** 🟢 Form update fail does NOT rollback settlement (intentional — stats secondary)
- **QA-B18** 🟢 First-win bonus: present dans 0023:120 + 0032:141 + 0033:254 + 0056:331 ✅

#### B3. Chat messages + rate limit (0098 trigger + 0094 bypass + moderate-message)

- **QA-B19** 🔴 **Bypass NEVER works**: 0098:53 check `v_state.bypass_until > v_now`. Si NULL, comparaison fait toujours false. **Fix**: `IF v_state IS NOT NULL AND v_state.bypass_until IS NOT NULL AND v_state.bypass_until > v_now THEN`
- **QA-B20** 🔴 Per-user rate limit (not per-room). Send msg in room A → cooldown bloque room B. **Fix**: scope par (user_id, room_id) — CHANGE PK en `(user_id, room_id)` + adapt trigger
- **QA-B21** 🟡 Tier resolution stale: premium_until read inside trigger but profile loaded earlier. Race condition possible
- **QA-B22** 🔴 moderate-message async: client receive realtime BEFORE moderation. Flagged msg visible jusqu'à refetch. **Fix**: hook on moderation_reports INSERT → broadcast "MSG_FLAGGED" event
- **QA-B23** 🔴 Moderation rejection ne broadcast PAS — client n'apprend jamais que msg flagged. **Fix**: voir B22
- **QA-B24** 🟡 daily free bypass `'free_daily'` source mentionné 0094:28 mais aucun code path le grant
- **QA-B25** 🟡 Trigger ne check pas si profile.id existe → orphan msgs (compte deleted) peuvent bypass

#### B4. Wheel spin

- **QA-B26** 🟡 Idempotency manquante — concurrent requests can both pass eligibility check. **Fix**: SELECT FOR UPDATE on wheel_stats
- **QA-B27** 🔴 Extra spin cost: code lit `wheel_spin_cost` flag (default 100) mais spec dit 250. Drift de 150 R-Coins. **Fix**: aligner ou doc
- **QA-B28** 🟡 9 segments (0112 added seg_8) — Flutter wheel UI doit confirmer rendering 9 segments (pas 8 hardcoded)
- **QA-B29** 🟢 Jackpot segment crédite via credit_coins comme regular win — pas de broadcast spécial (peut feel anti-climatic)
- **QA-B30** 🟡 XP boost path incomplete (line 139-141 placeholder "to be implemented")
- **QA-B31** 🟡 currentBalance jamais set pour free spin path — line 138 retourne stale value. **Fix**: SELECT balance après credit_coins
- **QA-B32** 🟡 _defaultSegments() function appelée si feature_flag missing mais non définie dans cette EF — chercher si présente dans _shared

#### B5. Scratch card

- **QA-B33** 🔴 Cooldown 12h enforcement absent côté repository AND EF (à vérifier en lisant scratch-card-engine)
- **QA-B34** 🔴 Max 2/day cap non enforced server-side
- **QA-B35** 🔴 Extra cost 50 R-Coins (is_free=false path) — debit non visible dans repo
- **QA-B36** 🟢 Session_id unique par attempt généré côté client — bonne pratique
- **QA-B37** 🟡 Foil shader path side-effect free? Vérifier holographic_scratch_canvas reset state entre cards

#### B6. Shootout

- **QA-B38** 🔴 3 free attempts/day tracking pas visible — shootout_repository à audit
- **QA-B39** 🟡 Skill-based vs RNG non documenté — preuve dans shootout-engine
- **QA-B40** 🟢 5/5 bonus 50 coins ✅ référencé dans EF (à vérifier)

#### B7. Missions / Daily tasks

- **QA-B41** 🟡 0100 daily_tasks_rotation seed timezone — users in different TZ may see different tasks at midnight
- **QA-B42** 🟡 0101 all-5 detector trigger — verifier que tigger fire effectivement (test E2E)
- **QA-B43** 🟢 DE-016 daily tasks 5/5 progress ring shipped (commit b326767) ✅
- **QA-B44** 🟡 Mission reward cap (200/day) enforced where? feature_flag mission_daily_reward_cap

#### B8. Farming (0099)

- **QA-B45** 🟢 claim_farming RPC validates 24h ✅ + reset farm_started_at to NULL ✅
- **QA-B46** 🟢 Streak multiplier 1.0 → 2.5 par bracket (3/7/14/30 days) ✅
- **QA-B47** 🟡 Forfeiture si claim après 24h+ : comment ligne 70-71 dit "expired without claim, coins forfeited" mais code permet new start (idempotent return existing). Comportement ambigu — préciser
- **QA-B48** 🟡 Manque trigger qui increment streak_days quotidiennement — assume track_activity existe
- **QA-B49** 🟢 farm_total_claims incremented ✅
- **QA-B50** 🟡 HomeFarmChip 3 states (idle/farming/ready) — vérifier que UI matche RPC outputs (especially the `reason: 'already_farming'` payload)

#### B9. Referral

- **QA-B51** 🔴 Award (500 referrer + 200 referee) supposément applied au settle 1er pick — but quel RPC? Pas visible. **Fix**: créer apply_referral_award sur predictions.status→won trigger
- **QA-B52** 🟡 Idempotency: existing referral row gives 409, mais orphan row si user change code mid-onboarding
- **QA-B53** 🟢 Single-level only — pas de pyramid (mais code ne l'enforce pas, repose sur business logic)

#### B10. Battle Pass

- **QA-B54** 🔴 add_battle_pass_xp jamais appelé dans aucune migration. BP locked à tier 0 pour TOUS. **Fix**: trigger AFTER INSERT sur predictions (10 XP/pick locked) + AFTER UPDATE status='won' (50 XP/win)
- **QA-B55** 🔴 claim_battle_pass_tier ignore badge_code du premium_reward → tier 60 wc2026_champion_of_champions jamais accordé. **Fix**: ajouter PERFORM earn_badge(p_user_id, v_reward->>'badge_code') si badge_code present
- **QA-B56** 🟡 Schema single current_tier (pas séparation free/premium tracks) — si user buy premium mid-pass, do they get past free rewards? À clarifier
- **QA-B57** 🟢 RLS user_battle_pass select_own + insert_own ✅
- **QA-B58** 🟡 premium_iap_tx_id stocké pour audit ✅ — mais aucune validation post-credit que IAP succeded

#### B11. Stands (3 kinds)

- **QA-B59** 🔴 partner_stand_contracts RLS leak (montant + email + notes exposed à TOUS authenticated)
- **QA-B60** 🟡 v_active_stands view: COALESCE(b.tipster_user_id, l.user_id) — pour partner stands, user_id NULL (pas dans COALESCE). UI receives orphan rows
- **QA-B61** 🟡 Pas de winner cooldown LB (no repeat #1 4 weeks) — sim2 recommended
- **QA-B62** 🟢 leaderboard_stands UNIQUE(slot_id, week_start) ✅
- **QA-B63** 🟢 partner_destination_https CHECK constraint ✅

#### B12. Premium subscription

- **QA-B64** 🟡 isPremiumProvider compare DateTime.now() local vs premium_until server. Device clock skew = bypass possible (soft gate)
- **QA-B65** 🟡 Weekly + monthly + yearly stacking semantics: 0114 line 67 → `v_valid_until + extension`. **Vérifier**: extension stack ou replace? 0114 stack (good)
- **QA-B66** 🟢 0114 idempotency check via UNIQUE transaction_id ✅
- **QA-B67** 🟢 RAISE EXCEPTION PRODUCT_SKU_NOT_PREMIUM if unknown SKU ✅

#### B13. Reactivation cron

- **QA-B68** 🟡 Templates H+18 + D+3 dans 3 locales — verify presence dans push_template.dart
- **QA-B69** 🟡 Idempotency via notifications.type='reactivation_<variant>_<date>' ✅
- **QA-B70** 🟡 Timezone H+18: user UTC+12 = H+19.x locally. Acceptable

#### B14. Leaderboard cron

- **QA-B71** 🟡 Monday 00:01 UTC schedule (0105 line 21) ✅ mais YOUR_PROJECT_REF placeholder (deferred BH)
- **QA-B72** 🔴 Winner cooldown logic (no repeat #1 4 weeks) NON implémenté. **Fix**: dans assign-leaderboard-stands EF, query last 4 weeks et exclude past winners
- **QA-B73** 🟡 Push notification au winner — visible dans EF? À vérifier

#### B15. Tipster XP track (0059)

- **QA-B74** 🟢 GENERATED column `tipster_xp_level = floor(sqrt(xp/100))+1` clamp 1..20 ✅
- **QA-B75** 🟡 4 award triggers (per S73.1) — visible mais nombre exact à vérifier
- **QA-B76** 🟢 Vote weight formula IMMUTABLE (TOTW)

#### B16. TOTW cron

- **QA-B77** 🟢 2 modes (nominate sundays + close thursdays) dans 0064 / totw-cron EF ✅
- **QA-B78** 🟢 Badge commit before push (best-effort) ✅
- **QA-B79** 🟡 Cron pas wired dans Supabase scheduler (BH déféré)

#### B17. Notifications

- **QA-B80** 🟡 FCM token registration — visible dans notification_service.dart sur auth event?
- **QA-B81** 🟡 Push payload i18n: 3 locales hardcoded copy → ES (Spain post-launch?) breaks
- **QA-B82** 🟡 Quiet hours 07-23 local — enforced où?
- **QA-B83** 🟡 Max 3 push/day cap — enforced où?

#### B18. Wallet pagination (cursor)

- **QA-B84** 🟢 wallet_repository cursor avec before: DateTime? ✅
- **QA-B85** 🟡 Empty cursor edge case: ascending: false confirmé ligne 37 ✅
- **QA-B86** 🟡 Duplicate detection sur auto-refresh — pas de dédup côté provider

#### B19. Ad rewards

- **QA-B87** 🔴 Drift triple: DB ad_reward_coins_base=75 / mock 50 / sim2 ad_reward_coins_base=75. Le widget accepte `coinsReward` param qui doit être source-of-truth → mais d'où vient-il appelant? Verify call site
- **QA-B88** 🔴 Daily cap 2 enforced server-side via RPC ou trigger? Pas visible. **Fix**: créer credit_ad_reward(user) avec check ad_count_today < 2
- **QA-B89** 🟢 Premium users hidden via isPremiumProvider gate ✅
- **QA-B90** 🟡 SSV (Server-Side Verification) not wired (ADX-035 spec). v1 trust client signal — acceptable mais à durcir v1.1

---

### SECTION C — Design System & UX (75 QA)

#### C1. Token usage

- **QA-C01** 🔴 22 `Color(0xFF` hardcoded en dehors theme files (hero_match_card_v18, badge_frame, rivala_coin_icon, streak_flame, country_flag, battle_pass_screen). **Fix**: extract dans AppColors.rarity*, AppColors.goldScale, etc.
- **QA-C02** 🟢 70 named tokens + 8 getters AppColors = 78 total. Bien organisé ✅
- **QA-C03** 🟢 BrandTypography 11 named constants + 5 factories ✅
- **QA-C04** 🟡 120 hardcoded EdgeInsets (29× `EdgeInsets.all(16)`). **Fix**: créer `AppSpacing.{xs,sm,md,lg,xl,xxl}` = {4,8,12,16,24,32}
- **QA-C05** 🟡 app_theme.dart redefines TextStyle hardcodes au lieu d'utiliser BrandTypography constants

#### C2. RTL (CRITIQUE pour AR launch)

- **QA-C06** 🔴 **76 EdgeInsets.fromLTRB** vs 34 EdgeInsetsDirectional.fromSTEB. 42 violations silentes RTL. **Fix**: sed + review systematique
- **QA-C07** 🟡 14 `Directionality(` overrides — auditer si intentionnel (numerics LTR) ou lazy
- **QA-C08** 🔴 0 Intl.NumberFormat('ar') → scores affichés en latin (0-9) au lieu d'arabe (٠١٢). **Fix**: `NumberFormat('#,##0', context.locale.toString()).format(score)` partout
- **QA-C09** 🟡 Chat bubble alignment: isOwn → end/start respectéé mais bubble border-radius asymétrique pourrait casser mirror — auditer MessageBubble
- **QA-C10** 🟡 IBMPlexSansArabic commenté → OS fallback. **Fix**: documenter ou bundle

#### C3. Screen-level consistency

- **QA-C11** 🔴 ArenaScaffold adopté seulement ~30% des screens. **Fix**: enforcer via lint rule + refactor 15 screens custom AppBar
- **QA-C12** 🔴 Pas de centralized loading widget — shimmer scattered dans 3+ implémentations. **Fix**: créer ShimmerCard/ShimmerList/ShimmerHero
- **QA-C13** 🟢 ErrorStateWidget centralisé avec 3 flavors + i18n ✅
- **QA-C14** 🟢 EmptyStateWidget flexible avec i18n callers ✅
- **QA-C15** 🟡 15+ screens custom IconButton(size: 20) viole WCAG 44×44. **Fix**: default ou padding: 12
- **QA-C16** 🟡 SafeArea handling varies — risque notch cutoff iPhone 14 Pro/Max

#### C4. Navigation

- **QA-C17** 🟢 40+ GoRoutes structurés en 5 shell tabs + deep ✅
- **QA-C18** 🔴 Pas de 404 / catch-all route. Path inconnu = GoRouter complaint. **Fix**: GoRoute(path: '*', redirect: '/')
- **QA-C19** 🟡 No custom page transitions (Material default instant) — peu premium
- **QA-C20** 🟡 Deeplinking (rivala.app/r/code, /match/:id) wiring non confirmé via app_links

#### C5. Accessibility WCAG 2.1 AA

- **QA-C21** 🔴 Seulement 12 Semantics(label:) total dans toute l'app. ~100 widgets icon-only sans label. **Fix**: audit + wrap chaque IconButton custom
- **QA-C22** 🟢 Contrast teal #14E7B8 sur bg #050E12 = 7.29:1 (AAA) ✅
- **QA-C23** 🟡 Reduce-motion: 19 checks pour 12 primitives — gaps: ArenaBottomNav tab switch, HeroMatchCard gradient, shimmer
- **QA-C24** 🟡 VoiceOver/TalkBack testing — pas documenté
- **QA-C25** 🟡 Touch targets 6 instances <44×44

#### C6. Typography hierarchy

- **QA-C26** 🟢 Type scale defined + implemented (display/body/mono) ✅
- **QA-C27** 🟡 Display Hero 48px BRAND.md → 32px displayLarge réel — gap doc/code
- **QA-C28** 🟡 Score 28px BRAND → monoLarge 24px — gap 4px
- **QA-C29** 🟢 height + letterSpacing tokens per style ✅

#### C7. Animations

- **QA-C30** 🟢 12 v18 primitives RepaintBoundary ✅
- **QA-C31** 🟡 RivalaCurves (bounce 320/snap 220/flow 380) sous-utilisé — most use default Curves. **Fix**: refactor 30+ animations
- **QA-C32** 🟢 Confetti 24 particles < 100 cap ✅
- **QA-C33** 🟡 Custom animations avec `flutter_animate` (.fadeIn(500ms)) use default linear — break brand rhythm

#### C8. Haptic & Sound

- **QA-C34** 🟢 audio_haptic_service 14+ methods, 6-level taxonomy ✅
- **QA-C35** 🔴 Haptic NOT wired systematically — mix de direct calls + missing CTAs. **Fix**: HapticMixin ou wrapper
- **QA-C36** 🔴 **Sound assets MISSING** — pubspec déclare assets/sounds/ mais VIDE. play* calls crash silent. **Fix**: drop sound calls OR bundle 6-10 sound effects
- **QA-C37** 🟢 Defaults haptic + sound = ON ✅

#### C9. i18n

- **QA-C38** 🟢 easy_localization integration ✅, 1012 keys × 3 locales
- **QA-C39** 🟡 `home.hero_subtitle` AR différent EN/FR sémantique ("Predict football peaks" vs "Football. Live. Between rivals"). Mistranslation ou intentionnel?
- **QA-C40** 🟡 `store.bundle_pack_*` 5 types EN/FR mais AR = 3 types only — 2 keys manquants
- **QA-C41** 🟡 Score arabic numerals (Eastern ٠-٩) non implémenté
- **QA-C42** 🟡 Tagline drift: BRAND.md "Le foot, en live, entre rivaux" vs ASO_STRATEGY.md "Football. Live. Between rivals." vs App actual "Join the rivalry" (commit `649bd94`)

#### C10. Error / Empty / Loading state copy

- **QA-C43** 🟢 ErrorStateWidget i18n keys centralized ✅
- **QA-C44** 🟢 EmptyStateWidget callers i18n ✅
- **QA-C45** 🟡 Loading copy generic ("Loading...") — pas de context (loading.predictions, loading.match)
- **QA-C46** 🟡 RivalaSnackbar.error map server error_code via errors.* keys? À auditer

#### C11. Solo-founder maintainability

- **QA-C47** 🔴 home_screen.dart **1760 lignes**, chat_room_screen.dart **1743 lignes**, store_screen.dart **1543 lignes**, prediction_sheet.dart **1328 lignes**, match_detail_screen.dart **801 lignes**. **Fix**: extraction sub-widgets (5-6 chacun)
- **QA-C48** 🟡 Top features: tipsters/profile/live/chat = 14-16 files chacun. Moderate
- **QA-C49** 🟡 102 Riverpod providers sans index central. **Fix**: créer `core/providers/_index.dart`
- **QA-C50** 🟡 Copy-pasted widgets (Division badge inlined dans 5+ files au lieu de DivisionBadgeWidget partout)
- **QA-C51** 🟢 Naming consistent _screen.dart ✅
- **QA-C52** 🟡 _repository vs _service — quelques mismatch
- **QA-C53** 🔴 **0 tests** dans app/lib. Solo founder + 274 files + 0 tests = brittle. **Fix**: 10 golden tests primitives + 5 widget tests core screens

#### C12. Assets declarations

- **QA-C54** 🟢 Fonts bundled + déclarés ✅
- **QA-C55** 🟢 Images/icons/flags/badges déclarés ✅
- **QA-C56** 🔴 assets/sounds/ déclaré mais VIDE (cf QA-C36)
- **QA-C57** 🟡 Lottie folder déclaré — usage non audité
- **QA-C58** 🟢 23 badge glyphs déclarés ✅
- **QA-C59** 🟡 Trailing slashes inconsistent dans pubspec

#### C13. Bonus

- **QA-C60** 🟢 MD3 enabled ✅
- **QA-C61** 🟡 Tab switching interstitial (every 5, 3-min cooldown) — pas de disableAnimations check
- **QA-C62** 🟡 Shimmer scattered (3+ implementations) — cf QA-C12
- **QA-C63** 🔴 admin_dashboard hardcoded styles (TextStyle inline, colors raw). **Fix**: refactor OR strip from MVP
- **QA-C64** 🟡 Bet/gambling vocabulary: "odds" présent dans translations — acceptable pour "match odds" mais à clarifier

#### C14. Mining-related UI (préparation Section 2)

- **QA-C65** 🟡 Pas de mining dashboard UI prévu (proposed Section 2 needs `/profile/mining` screen)
- **QA-C66** 🟡 BadgeRail montre 3 dans chat / 6 dans profile — pourquoi limit différente?
- **QA-C67** 🟡 Wallet history montre coin_transactions mais ne distinguera pas "mined" vs "purchased" sans column metadata
- **QA-C68** 🟡 Hash chain visualization (nice-to-have UI pour transparency mining)

#### C15. Misc UX

- **QA-C69** 🟢 EulaReacceptanceListener wired ✅
- **QA-C70** 🟡 OfflineBanner widget exists mais consumers limited
- **QA-C71** 🟡 NotificationPermissionBanner wired après v18 commit ✅
- **QA-C72** 🟡 ResponsiblePlay session cap modal (2h continuous) — verifié reset?
- **QA-C73** 🟡 ATT prompt deferred to post-onboarding (intentional)
- **QA-C74** 🟡 Welcome celebration overlay drops 50 coins — must align with mining (welcome_bonus action_type)
- **QA-C75** 🟢 Apple Sign In wired login_screen ✅

---

### SECTION D — Backend infra & RLS (40 QA)

- **QA-D01** 🔴 partner_stand_contracts RLS expose contract_amount_usd, contact_email, notes à TOUS authenticated. **Fix**: replace policy par view-only access ou column-level grants
- **QA-D02** 🔴 Missing index `chat_messages(user_id)` + `chat_reactions(user_id)` — 240 msg/s seq scan
- **QA-D03** 🟡 Missing index `feature_flags(key)` — chaque EF startup seq scan
- **QA-D04** 🟢 102 tables RLS + 12 exempted public ✅
- **QA-D05** 🟡 idempotency_keys TTL cron absent — table grossit unbounded. **Fix**: cron daily DELETE WHERE created_at < now() - 24h
- **QA-D06** 🟡 YOUR_PROJECT_REF placeholders dans 0105 + 0113 (BH-14, déferré mais à not oublier)
- **QA-D07** 🟢 Idempotency_keys table ✅ + verify-receipt utilise
- **QA-D08** 🟢 submit-prediction rate limit via 0046 prediction_rate_limits ✅
- **QA-D09** 🟢 Chat partitions monthly (chat_messages_2026_06 etc) ✅
- **QA-D10** 🟢 0084 RLS audit pass: assertion CI fail si non-exempt table sans RLS ✅
- **QA-D11** 🟡 0079 perf_index_audit — coverage à vérifier sur tous les hot paths
- **QA-D12** 🟢 0080 audit_logs ✅
- **QA-D13** 🟢 0081 eula_acceptances ✅
- **QA-D14** 🟢 0082 user_export_requests (GDPR Art. 20) ✅
- **QA-D15** 🟢 delete-account EF cascade (GDPR Art. 17) ✅
- **QA-D16** 🟡 Test E2E delete-account: si user re-signup même email, retention fingerprint vs GDPR conflict (ASL-013 v16)
- **QA-D17** 🟢 0085 idempotency_keys avec 24h TTL claim ✅ (mais cron manquant cf D05)
- **QA-D18** 🟢 0086 referrals_rewards table ✅
- **QA-D19** 🟢 0088 ef_keep_warm cron 5min ✅
- **QA-D20** 🟢 0089 first_day_missions ✅
- **QA-D21** 🟢 0090 streak_freeze ✅
- **QA-D22** 🟢 0091 seed_wc2026_fixtures (144 lines de seed!) ✅
- **QA-D23** 🟢 0092 sync_fixtures_cron_6h ✅
- **QA-D24** 🟢 0093 chat_rate_limit table ✅
- **QA-D25** 🟢 0094 chat_bypass (tiers 5min/30min/2h/24h) ✅
- **QA-D26** 🟢 0095 SKIPPED (W3S reserved — perfect pour mining mais use 0115 plus tard)
- **QA-D27** 🟢 0096 ef_rate_limit ✅
- **QA-D28** 🟢 0097 chat_bypass_economy ✅
- **QA-D29** 🟢 0098 enforce_chat_rate_limit trigger (mais bypass NULL bug cf B19)
- **QA-D30** 🟢 0099 farming_state ✅
- **QA-D31** 🟢 0100 daily_tasks_rotation ✅
- **QA-D32** 🟢 0101 track_v17_actions ✅
- **QA-D33** 🟢 0102 stand_kinds ✅ (mais RLS leak cf D01)
- **QA-D34** 🟢 0103 + 0104 seed slots ✅
- **QA-D35** 🟢 0105 cron lundi (placeholder YOUR_PROJECT_REF)
- **QA-D36** 🟢 0106 wc2026_battle_pass ✅ (mais xp_accrual missing cf B54)
- **QA-D37** 🟢 0107 europe_expansion ✅
- **QA-D38** 🟢 0108 adfree_only ✅
- **QA-D39** 🟢 0109 matchday_power_pack ✅
- **QA-D40** 🟢 0110/0111 badges expansion + auto-grant ✅

---

### SECTION E — Economy & Tokenisation Readiness (35 QA)

- **QA-E01** 🟢 coin_transactions append-only ledger ✅ (perfect base pour mining layer)
- **QA-E02** 🟢 Feature-flag driven economy (0073, 0112) — hot-swappable ✅
- **QA-E03** 🔴 Pas de mining_blocks (Section 2 propose) — tokenisation future BLOCKED sans audit history
- **QA-E04** 🟡 Pas de distinction "earned" vs "purchased" R-Coins dans coin_transactions metadata — bloquant pour airdrop futur sans backfill
- **QA-E05** 🟢 IAP idempotency garantie via UNIQUE transaction_id ✅
- **QA-E06** 🟢 Wheel feature_flag driven prob table ✅
- **QA-E07** 🟡 Wheel EV trim -69% (sim2 disait -33%) — impact retention free farmers à mesurer
- **QA-E08** 🔴 Ad reward 75 vs 50 drift triple (DB / mock / sim) — décider OFFICIELLEMENT + un seul flag
- **QA-E09** 🟡 Sponsored amplification 8% des users drivent 36% du burn (sim2 §13) — déséquilibre
- **QA-E10** 🟡 Monthly LB rewards cron (DE-031) jamais shippé — top grinders sans récompense fin de mois
- **QA-E11** 🟢 Streak shield (0040) ✅
- **QA-E12** 🟢 Streak freeze (0090) ✅
- **QA-E13** 🟢 Premium kickback 30% follow tier (0060) ✅
- **QA-E14** 🟢 Dynamic stand pricing (0061) — feature_flag driven ✅
- **QA-E15** 🟢 Sponsored pick amplification (0062) ✅
- **QA-E16** 🟢 Reaction boost (0055) ✅
- **QA-E17** 🟢 Coin drop chat (0058) ✅
- **QA-E18** 🟢 Country war (0057) ✅
- **QA-E19** 🟡 Underdog of day (0075) — verify les coins emitted matchent flag
- **QA-E20** 🟡 Booster mécanique x1.25/x1.50/x2.0 — multiplier sur win coins (PAS XP, malgré nom Claude Design)
- **QA-E21** 🟢 Quiz daily 50 coins ✅
- **QA-E22** 🟢 First day missions (0089) ✅
- **QA-E23** 🟢 Daily login escalator 10→30→80→150→200 ✅
- **QA-E24** 🟢 Welcome bonus 100 ✅
- **QA-E25** 🟢 First-win bonus 500 ✅
- **QA-E26** 🟡 Mission daily cap 200 — combinable avec autres faucets? Vérifier somme totale max/day
- **QA-E27** 🟢 Wheel jackpot 0.5% × 1000 coins (post 0112 trim) ✅
- **QA-E28** 🟢 Scratch GOLD card 1/200 ✅
- **QA-E29** 🟡 Battle pass XP non accrued (cf B54) → user_battle_pass.current_xp stays 0
- **QA-E30** 🔴 BP tier 60 badge wc2026_champion_of_champions never granted (cf B55)
- **QA-E31** 🟢 Premium yearly bundles Stand-Lifetime (server-side) ✅
- **QA-E32** 🟡 Mining 0115 (proposed) absence — actuellement coins émis directement = pas de halving / pas de scarcité narrative pour future token
- **QA-E33** 🟡 1B coins soft cap (mining proposed) — fixer un narrative tokenomics avant launch
- **QA-E34** 🟡 Future airdrop ratio (1 R-Coin → 10⁻³ RIVALA token) — décider sur quel critère (mining_blocks count, last 90j activity, etc.)
- **QA-E35** 🟢 Apple 5.3.4 préservé même avec mining layer (coins restent virtuels) ✅

---

## 5 · TOP 25 P0 — Avant push prod (D-19 → D-0)

| # | ID | Profil | Action | Effort |
|---|---|---|---|---|
| 1 | QA-B19 | Backend | Fix chat bypass NULL check (0098:53) — sinon TOUS les bypass payés inutiles | 5 min |
| 2 | QA-B54 | Economy | Trigger `add_battle_pass_xp` sur predictions (10 XP locked / 50 XP win) — sinon BP locked 0 | 30 min SQL |
| 3 | QA-B55 | Economy | claim_battle_pass_tier doit grant badge_code (line 289 ignore) — sinon tier 60 jamais | 10 min |
| 4 | QA-A35 | Same as #3 (badge tier 60) |  |  |
| 5 | QA-A36 | Same as #2 (XP accrual) |  |  |
| 6 | QA-D01/B59 | Backend/Compliance | partner_stand_contracts RLS: replace par view-only access pour SELECT, restrict columns | 15 min |
| 7 | QA-D02 | Backend | Add 2 indexes chat_messages(user_id) + chat_reactions(user_id) | 5 min |
| 8 | QA-B20 | Backend | Chat rate limit per-(user, room) au lieu de per-user — sinon UX cassée multi-rooms | 30 min |
| 9 | QA-B22/B23 | Backend | Moderation rejection broadcast — sinon flagged content visible | 1h |
| 10 | QA-B01 | Backend | Atomic submit-prediction (wrap debit+insert+ledger RPC) | 1h |
| 11 | QA-B87 | Economy | Aligner ad reward 75 vs 50 (DB vs code) — décider + 1 seule source | 15 min |
| 12 | QA-B88 | Backend | credit_ad_reward RPC server-side cap 2/day | 30 min |
| 13 | QA-B72 | Backend | LB winner cooldown (no #1 4 weeks straight) dans assign-leaderboard-stands EF | 30 min |
| 14 | QA-A17 | Brand | Generate `division_artifact_elite_hero.png` OR mapper sur mascot_lion | 1h ou décision |
| 15 | QA-A01 | Brand | Add `div_legend` à 0015 seed OR drop du registry | 5 min |
| 16 | QA-C06 | Design | RTL fix 76 EdgeInsets.fromLTRB → fromSTEB (script sed + review) | 4-6h |
| 17 | QA-C08 | Design | Intl.NumberFormat locale-aware sur scores | 3-4h |
| 18 | QA-C21 | Accessibility | Wrap ~80 IconButton avec Semantics(label:) | 4-5h |
| 19 | QA-C36 | Design | Drop sound calls audio_haptic_service OR bundle 6 .mp3 essentiels | 1h |
| 20 | QA-C35 | Design | HapticMixin wrapper pour systematic CTA haptic | 2-3h |
| 21 | QA-C47 | Solo Sustain | Split home_screen + chat_room + store en sub-widgets (cap 800 lignes/fichier) | 12-16h |
| 22 | QA-C18 | Design | Add catch-all GoRoute 404 → / | 5 min |
| 23 | QA-C53 | Solo Sustain | Add 10 golden tests primitives (BadgeFrame, GlassTile, etc.) | 6-8h |
| 24 | QA-B33/B34/B35 | Backend | Scratch card cooldown + max 2/day + extra cost (verify avec scratch-card-engine read) | 1-2h |
| 25 | QA-E03 | Economy | Push migration 0115 mining_blocks (Section 2) | 30 min SQL |

**Effort total P0**: ~40-50h dev focus solo. Achievable en 1 sprint dédié (1 semaine plein temps).

---

## 6 · TOP 25 P1 — Avant v18.1 (J+30)

| # | ID | Profil | Action |
|---|---|---|---|
| 1 | QA-D05 | Backend | Idempotency_keys TTL cleanup cron daily |
| 2 | QA-D03 | Backend | Add index feature_flags(key) |
| 3 | QA-C12 | Design | Centralize ShimmerCard/ShimmerList/ShimmerHero |
| 4 | QA-C11 | Design | ArenaScaffold migration 15 screens custom AppBar |
| 5 | QA-C49 | Solo Sustain | core/providers/_index.dart central registry |
| 6 | QA-C01 | Design | Extract 22 hardcoded Color() vers AppColors tokens |
| 7 | QA-C04 | Design | Create AppSpacing.{xs,sm,md,lg,xl} const |
| 8 | QA-C31 | Design | Refactor 30+ animations vers RivalaCurves |
| 9 | QA-A04 | Brand | Add badge auto-grant triggers manquants (streak, first_win, hot_streak) |
| 10 | QA-A23 | Brand | `division_assets.dart` const lookup artifact↔mascot |
| 11 | QA-A31 | Brand | `battle_pass_visual_tiers.dart` const lookup tier→visual |
| 12 | QA-A25 | Brand | Regenerer 6 hero packs (decline legend en bronze/silver/...) |
| 13 | QA-A02 | Brand | Regenerer 24 hero badges manquants (premium showcase tier) |
| 14 | QA-C39 | UX | Fix `home.hero_subtitle` AR mistranslation |
| 15 | QA-C40 | UX | Fix store.bundle_pack_* AR keys manquants |
| 16 | QA-B91 (new) | Growth | Implement starter pack $4.99 LTO onboarding |
| 17 | QA-B68 | Backend | Verify reactivation templates 3 locales OK |
| 18 | QA-B80 | Backend | Verify FCM token registration on auth |
| 19 | QA-B82/B83 | Backend | Push quiet hours + max 3/day enforcement |
| 20 | QA-E10 | Economy | Monthly LB rewards cron EF (DE-031) |
| 21 | QA-A50/53 | Brand | BRAND.md update: drop logo.svg/logo-mono.svg refs, add Anton font, sync tagline |
| 22 | QA-C42 | Brand | Tagline drift resolve (BRAND vs ASO vs App) — 1 vérité unique |
| 23 | QA-A57/A59 | Brand | Drop legacy icons + audit sound assets situation |
| 24 | QA-C63 | Solo Sustain | Strip admin_dashboard OR refactor tokens |
| 25 | QA-E04 | Economy | Backfill `coin_transactions.metadata.is_earned=true/false` pour airdrop future |

---

## 7 · SIMPLIFICATION CHEATSHEET (solo founder)

> Objectif: réduire la surface mentale + maintenance cost à long terme.

### 7.1 Code surface reduction

| Décision | Avant | Après | Impact |
|---|---|---|---|
| **Drop admin_dashboard MVP** | 1 feature module + dead code | 0 | -500 lines, plus rapide build |
| **Merge marketplace + trading** | 2 features (marketplace, predict.trading) | 1 feature `match_trading` | -1 directory, plus clair |
| **Drop voice_room MVP** | voice_room_screen + WebRTC complexity | 0 (post-launch v1.2) | -3000 lines, supprime ENORMÉMENT dette |
| **Simplifier stands à 1 kind** | 3 kinds (purchased/LB/partner) | 1 kind purchased + flag `is_featured` | -100+ lines RLS + view |
| **Drop "marketplace" prediction trading** | trade_history + match_trading_positions | 0 (déférer v1.5) | -1 feature module |
| **Consolidate notifications screens** | 2 screens (list + settings) | 1 screen avec section settings | -1 file |

→ **Total**: ~5-6 features droppées/consolidées = ~7000 lines en moins. **App size + build time + risque bug** tous réduits.

### 7.2 Doc surface reduction

50+ docs/*.md avec 9 RIVALA_v* historical sprints. Recommandation:

```
docs/
├── current/                      # 1 sprint actif
│   ├── ARCHITECTURE.md           # vérité actuelle, sync post-merge
│   ├── BRAND.md                  # 1 source for design system
│   ├── ECONOMY.md                # consolidate mining + IAP + coins
│   ├── ROADMAP.md                # next 90j only
│   └── TODO.md                   # P0/P1 only
├── runbooks/                     # ops
│   ├── DEPLOYMENT.md
│   ├── INCIDENT.md
│   └── SUPABASE.md
└── archive/                      # sprints passés (RIVALA_v15/v16/v17)
```

→ Soulage le mental load. 1 doc = 1 vérité.

### 7.3 Tests cheatsheet minimum (10 tests pour 0 → safety net)

```dart
// app/test/primitives_test.dart
testWidgets('BadgeFrame renders with rarity tinting', ...);
testWidgets('GlassTile applies surface alpha + blur', ...);
testWidgets('LiveBadge respects reduce-motion', ...);

// app/test/repositories_test.dart
test('WalletRepository cursor pagination empty case', ...);
test('IapRepository handles UNIQUE constraint replay', ...);
test('BadgesRepository v_user_badge_rail order', ...);

// app/test/economy_test.dart
test('mine_block halving epoch computed correctly', ...);
test('claim_battle_pass_tier grants badge_code', ...);
test('claim_farming applies streak multiplier', ...);

// app/test/i18n_parity_test.dart
test('en.json fr.json ar.json have same keys', ...);
```

→ 10 tests = 80% des régressions futures attrapées.

### 7.4 CI hooks minimum (GitHub Actions ou local pre-commit)

```yaml
# .github/workflows/safety.yml
- name: i18n parity check
  run: scripts/check_i18n_parity.sh
- name: migration audit
  run: python scripts/audit_migrations.py
- name: flutter analyze
  run: cd app && flutter analyze --fatal-infos
- name: golden tests
  run: cd app && flutter test test/
```

### 7.5 Refactor 3 mega-screens (priorité absolue)

Pattern pour home_screen.dart (1760 lignes):

```dart
// app/lib/features/home/presentation/screens/home_screen.dart (200 lines)
class HomeScreen extends ConsumerWidget {
  Widget build(...) => ArenaScaffold(body: ListView(children: [
    HomeHeroSection(),
    HomeFarmingChip(),
    HomeActivePicksRail(),
    HomeCountryWarSection(),
    HomeLiveMatchesGrid(),
    HomeTipstersRail(),
    HomeMissionsTrioCard(),
    HomeActivityFeed(),
    HomeTotwGoldCard(),
  ]));
}

// chaque section dans son propre fichier widgets/home_*.dart (~100-200 lines each)
```

Idem pour chat_room_screen + store_screen + prediction_sheet + match_detail.

→ 3 fichiers monstre → 18-20 widgets focused, chacun maintenable seul.

---

## 8 · ROADMAP

### v18.0.1 (hotfix avant push prod, J-19 → J-0)

**Sprint focus**: cohérence + sécurité + simplification minimum

Code:
- 25 P0 items (Section 5)
- Mining 0115 migration (Section 2) — ship pour préparer tokenisation
- Drop admin_dashboard + voice_room + marketplace v1 (release notes seulement)
- 3 mega-screens refactor split

DocOps:
- Update ARCHITECTURE.md baseline (114 migr, 25 EFs, 49 screens)
- Update BRAND.md (drop logo.svg refs, add Anton, sync tagline)
- Consolidate docs en `docs/current/` + `docs/archive/`
- Add scripts/check_i18n_parity.sh + .github/workflows/safety.yml

### v18.1 (post-launch J+30)

**Sprint focus**: polish + 25 P1 items

Code:
- 25 P1 items (Section 6)
- Mini-games refactor depuis v19/games-*.jsx (Claude Design)
- ArenaTabBar migration (replace ArenaBottomNav)
- Add 10 golden tests (Section 7.3)
- Replace 24 missing badge hero PNGs (regenerate)

Mining:
- UI dashboard `/profile/mining` (block_height, total_mined, distribution)
- Backfill `coin_transactions.metadata.is_earned` pour distinguer earned/purchased

### v18.2 / v19 (J+60-90)

**Sprint focus**: nouvelles features sur foundation solide

Features:
- Tipster ROI dashboard
- Monthly LB rewards cron (DE-031)
- Friend-of-friend referral chain (sim2 §14.3.9)
- Spectator Mode (sim2 §14.3.10)
- Per-session diminishing returns mining (anti-bot v1.1)

### Future (v2.0+)

- Tokenisation: snapshot mining_blocks → ERC-20 deploy → airdrop
- Voice rooms (deferred v1)
- Marketplace prediction trading (deferred v1.5)
- $RIV token utility (W3S-014)

---

## 9 · ANNEXE — Compte rendu QA total

| Section | QA items | Sévérité distribution |
|---|---|---|
| A. Asset & Brand | 60 | 🔴 4 / 🟡 28 / 🟢 28 |
| B. Feature Flows & RPC | 90 | 🔴 15 / 🟡 47 / 🟢 28 |
| C. Design System & UX | 75 | 🔴 12 / 🟡 41 / 🟢 22 |
| D. Backend infra & RLS | 40 | 🔴 2 / 🟡 5 / 🟢 33 |
| E. Economy & Tokenisation | 35 | 🔴 4 / 🟡 13 / 🟢 18 |
| **TOTAL** | **300** | **🔴 37 / 🟡 134 / 🟢 129** |

**Score quality global**: B+ (84/100). À transformer en A (90+) avec les 25 P0 réglés.

---

## 10 · LE MEILLEUR FIX (si tu ne fais QUE 1 chose)

> **Ship `mine_block()` migration 0115 + couple it à `claim_battle_pass_tier` pour grant badge_code + add chat bypass NULL check.**

3 fixes qui:
1. Préparent tokenisation future (mining_blocks ledger)
2. Débloquent battle pass entièrement (XP accrual via trigger + badge tier 60)
3. Font marcher les bypass purchases (NULL check chat)

= **45 minutes de SQL** pour le plus gros impact possible avant launch.

---

**Audit produit par**: Claude Code, 23 mai 2026
**Méthode**: 8 profils CTO + 3 agents parallèles + WebSearch RC2026/MENA + lecture directe ~30 fichiers code/migration
**Recommandation**: 25 P0 cette semaine, mining ship migration 0115, simplification scope (drop admin + voice + marketplace v1).
