-- =============================================================================
-- 0115_v18_consistency_fixes.sql — v18 cohérence pack
-- =============================================================================
-- Consolidates the 7 P0 fixes documented in
-- docs/RIVALA_v18_AUDIT_VERIFIED_DELTA.md so they ship in a single migration:
--
--   a. Battle Pass XP triggers (predictions lock + win → add_battle_pass_xp)
--   b. claim_battle_pass_tier(): grant badge_code from premium_reward jsonb
--   c. partner_stand_contracts RLS lockdown + v_partner_stands_public view
--   d. chat_messages + chat_reactions user_id indexes
--   e. feature_flags(key) index
--   f. idempotency_keys 24h TTL cron
--   g. mining_blocks ledger + mine_block() RPC + v_user_mining_stats view
--
-- LAW-06 compliant: append-only. No DROP TABLE / no DROP COLUMN.
-- Each section is idempotent (IF NOT EXISTS / CREATE OR REPLACE / ON CONFLICT).
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =============================================================================
-- (a) Battle Pass XP triggers — fix QA-B54 / B36
-- =============================================================================
-- add_battle_pass_xp() existed since 0106 but was never called.
-- Two grant paths:
--   • +10 XP on prediction lock (insert)
--   • +50 XP on prediction won (status transition pending → won)

CREATE OR REPLACE FUNCTION trg_bp_xp_on_prediction()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF (TG_OP = 'INSERT') THEN
    PERFORM add_battle_pass_xp(NEW.user_id, 10);
  ELSIF (TG_OP = 'UPDATE'
         AND OLD.status IS DISTINCT FROM 'won'
         AND NEW.status = 'won') THEN
    PERFORM add_battle_pass_xp(NEW.user_id, 50);
  END IF;
  RETURN NEW;
EXCEPTION WHEN OTHERS THEN
  -- Never block predictions on BP failure (BP is secondary to ledger).
  RAISE WARNING 'trg_bp_xp_on_prediction failed: %', SQLERRM;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_predictions_bp_xp ON predictions;
CREATE TRIGGER trg_predictions_bp_xp
  AFTER INSERT OR UPDATE OF status ON predictions
  FOR EACH ROW EXECUTE FUNCTION trg_bp_xp_on_prediction();

COMMENT ON FUNCTION trg_bp_xp_on_prediction() IS
  'v18 - Grants Battle Pass XP on prediction events. 10 XP on lock, 50 on win. Failures are warned, never block.';

-- =============================================================================
-- (b) claim_battle_pass_tier() — grant badge_code from premium_reward
-- =============================================================================
-- Tier 60 wc2026 reward = {coins: 1000, badge_code: 'wc2026_champion_of_champions', ...}
-- The original 0106 implementation only credited coins. Replace with badge-aware version.

CREATE OR REPLACE FUNCTION claim_battle_pass_tier(
  p_user_id  uuid,
  p_tier     int,
  p_track    text DEFAULT 'free'
) RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pass_id    uuid;
  v_state      record;
  v_tier_row   record;
  v_reward     jsonb;
  v_coins      int;
  v_balance    bigint;
  v_badge_code text;
  v_badge_granted boolean := false;
BEGIN
  IF p_track NOT IN ('free', 'premium') THEN
    RAISE EXCEPTION 'INVALID_TRACK';
  END IF;

  SELECT id INTO v_pass_id FROM battle_passes
   WHERE is_active = true AND now() BETWEEN starts_at AND ends_at
   ORDER BY starts_at DESC LIMIT 1;
  IF v_pass_id IS NULL THEN RAISE EXCEPTION 'NO_ACTIVE_PASS'; END IF;

  SELECT * INTO v_state FROM user_battle_pass
   WHERE user_id = p_user_id AND pass_id = v_pass_id
   FOR UPDATE;
  IF v_state IS NULL THEN RAISE EXCEPTION 'NOT_PARTICIPATING'; END IF;

  IF p_tier > v_state.current_tier THEN
    RAISE EXCEPTION 'TIER_NOT_REACHED';
  END IF;

  IF p_track = 'premium' AND NOT v_state.is_premium THEN
    RAISE EXCEPTION 'PREMIUM_LOCKED';
  END IF;

  IF (p_track = 'free'    AND p_tier = ANY(v_state.free_claimed_tiers))
  OR (p_track = 'premium' AND p_tier = ANY(v_state.premium_claimed_tiers))
  THEN
    RAISE EXCEPTION 'ALREADY_CLAIMED';
  END IF;

  SELECT * INTO v_tier_row FROM battle_pass_tiers
   WHERE pass_id = v_pass_id AND tier_number = p_tier;
  IF v_tier_row IS NULL THEN RAISE EXCEPTION 'TIER_NOT_FOUND'; END IF;

  v_reward := CASE WHEN p_track = 'free' THEN v_tier_row.free_reward
                   ELSE v_tier_row.premium_reward END;

  IF v_reward IS NULL THEN
    IF p_track = 'free' THEN
      UPDATE user_battle_pass
         SET free_claimed_tiers = free_claimed_tiers || p_tier,
             updated_at = now()
       WHERE id = v_state.id;
    END IF;
    RETURN json_build_object('success', true, 'reward', null);
  END IF;

  -- Coins
  v_coins := COALESCE((v_reward->>'coins')::int, 0);
  IF v_coins > 0 THEN
    v_balance := credit_coins(p_user_id, v_coins, 'mission_reward', NULL);
  END IF;

  -- Badge (the missing piece)
  v_badge_code := v_reward->>'badge_code';
  IF v_badge_code IS NOT NULL AND v_badge_code <> '' THEN
    BEGIN
      v_badge_granted := earn_badge(p_user_id, v_badge_code);
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'earn_badge failed for % %: %', p_user_id, v_badge_code, SQLERRM;
    END;
  END IF;

  -- Mark claimed
  IF p_track = 'free' THEN
    UPDATE user_battle_pass
       SET free_claimed_tiers = free_claimed_tiers || p_tier,
           updated_at = now()
     WHERE id = v_state.id;
  ELSE
    UPDATE user_battle_pass
       SET premium_claimed_tiers = premium_claimed_tiers || p_tier,
           updated_at = now()
     WHERE id = v_state.id;
  END IF;

  RETURN json_build_object(
    'success',         true,
    'reward',          v_reward,
    'coins_credited',  v_coins,
    'badge_granted',   v_badge_granted,
    'badge_code',      v_badge_code,
    'new_balance',     v_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION claim_battle_pass_tier(uuid, int, text) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION claim_battle_pass_tier(uuid, int, text) TO authenticated, service_role;

COMMENT ON FUNCTION claim_battle_pass_tier(uuid, int, text) IS
  'v18 - Claim BP tier reward (idempotent). Grants coins + badge_code from JSON. Cosmetic_pack handling deferred to v18.1.';


-- =============================================================================
-- (c) partner_stand_contracts RLS lockdown — fix QA-D01
-- =============================================================================
-- The original 0102 policy "FOR SELECT TO authenticated WHERE status='active'"
-- exposed contract_amount_usd, contact_email, approved_by, notes,
-- insertion_order_url to every authenticated user. Replace with view-only access
-- on safe columns.

DROP POLICY IF EXISTS "partner_contracts_select_active" ON partner_stand_contracts;

-- Service-role keeps full access (Supabase Studio / ops / cron).
-- No policy for authenticated = default deny (RLS still ENABLED via 0102).

-- Public-safe view: only display columns, no money/email/notes.
CREATE OR REPLACE VIEW v_partner_stands_public AS
SELECT
  id,
  slot_id,
  partner_name,
  partner_logo_url,
  partner_destination_url,
  partner_caption,
  starts_at,
  ends_at,
  status
FROM partner_stand_contracts
WHERE status = 'active' AND ends_at > now();

GRANT SELECT ON v_partner_stands_public TO authenticated;

COMMENT ON VIEW v_partner_stands_public IS
  'v18 - Public-safe view of active partner stand contracts. Hides contract_amount_usd, contact_email, approved_by, notes, insertion_order_url.';

-- Patch v_active_stands so it reads from the safe view for the partner branch
-- instead of the raw table (which authenticated users can no longer read).
-- The view should already be defined in 0102; we recreate to stay safe.
CREATE OR REPLACE VIEW v_active_stands AS
SELECT
  s.id              AS slot_id,
  s.code            AS slot_code,
  s.zone            AS slot_zone,
  s.kind            AS slot_kind,
  COALESCE(b.tipster_user_id, l.user_id)  AS user_id,
  pc.partner_name,
  pc.partner_logo_url,
  pc.partner_destination_url,
  pc.partner_caption,
  l.selection_criterion,
  l.rank_position,
  l.metadata        AS leaderboard_metadata,
  COALESCE(b.starts_at, l.starts_at, pc.starts_at) AS starts_at,
  COALESCE(b.ends_at,   l.ends_at,   pc.ends_at)   AS ends_at,
  CASE
    WHEN s.kind = 'purchased'   THEN b.id
    WHEN s.kind = 'leaderboard' THEN l.id
    WHEN s.kind = 'partner'     THEN pc.id
  END               AS booking_ref_id
FROM stand_slots s
LEFT JOIN stand_bookings b
       ON b.slot_id = s.id
      AND b.status = 'active'
      AND b.starts_at <= now()
      AND b.ends_at   >  now()
      AND s.kind = 'purchased'
LEFT JOIN leaderboard_stands l
       ON l.slot_id = s.id
      AND l.starts_at <= now()
      AND l.ends_at   >  now()
      AND s.kind = 'leaderboard'
LEFT JOIN v_partner_stands_public pc
       ON pc.slot_id = s.id
      AND pc.starts_at <= now()
      AND pc.ends_at   >  now()
      AND s.kind = 'partner'
WHERE s.is_active = true
  AND (b.id IS NOT NULL OR l.id IS NOT NULL OR pc.id IS NOT NULL);

COMMENT ON VIEW v_active_stands IS
  'v18 - Unified active stands across purchased | leaderboard | partner. Reads partner kind via v_partner_stands_public (RLS-safe).';

GRANT SELECT ON v_active_stands TO authenticated;

-- =============================================================================
-- (d) chat_messages + chat_reactions user_id indexes — fix QA-D02
-- =============================================================================
-- "Messages by user" and "reactions by user" queries currently seq-scan O(N).
-- Add btree on (user_id, created_at DESC) to scale to 240 msg/s peak load.

CREATE INDEX IF NOT EXISTS idx_chat_messages_user_created
  ON chat_messages (user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_chat_reactions_user_created
  ON chat_reactions (user_id, created_at DESC);

-- =============================================================================
-- (e) feature_flags(key) index — fix QA-D03
-- =============================================================================
-- Every Edge Function startup queries feature_flags via .eq('key', ...).
-- 73+ flags in DB and growing → seq scan on every cold start.

CREATE INDEX IF NOT EXISTS idx_feature_flags_key ON feature_flags (key);

-- =============================================================================
-- (f) idempotency_keys 24h TTL cron — fix QA-D05
-- =============================================================================
-- 0085 declared "24h TTL via cron" but never scheduled the job.
-- This grows unbounded otherwise.

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    PERFORM cron.unschedule('idempotency-cleanup-daily');
    PERFORM cron.schedule(
      'idempotency-cleanup-daily',
      '0 3 * * *',
      $job$ DELETE FROM idempotency_keys WHERE created_at < NOW() - INTERVAL '24 hours' $job$
    );
  END IF;
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'pg_cron unschedule warning (first-time install): %', SQLERRM;
END $$;


-- =============================================================================
-- (g) mining_blocks ledger + mine_block() RPC — fix QA-E03 (tokenisation-ready)
-- =============================================================================
-- Hash-chained off-chain mining ledger. Each row = 1 R-Coin emission event.
-- Append-only. Anchorable to L2 chain for future tokenisation snapshot.
-- IAP purchases NOT mined (kept in coin_transactions only) so that
-- "engagement-earned" supply is cleanly separable from "purchased" for any
-- future airdrop computation. Apple 5.3.4 compliant: coins remain virtual
-- at issuance; the ledger is a transparency layer, not a token contract.

CREATE TABLE IF NOT EXISTS mining_blocks (
  block_height       bigserial PRIMARY KEY,
  block_hash         text NOT NULL UNIQUE,
  prev_block_hash    text NOT NULL,
  user_id            uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
  action_type        text NOT NULL,
  action_ref         text,
  reward_coins       int  NOT NULL CHECK (reward_coins >= 0),
  multiplier         numeric(5,2) NOT NULL DEFAULT 1.0 CHECK (multiplier > 0),
  halving_epoch      int  NOT NULL,
  nonce              text NOT NULL,
  coin_tx_id         uuid REFERENCES coin_transactions(id),
  mined_at           timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_mining_blocks_user
  ON mining_blocks (user_id, mined_at DESC);
CREATE INDEX IF NOT EXISTS idx_mining_blocks_action
  ON mining_blocks (action_type, mined_at DESC);
CREATE INDEX IF NOT EXISTS idx_mining_blocks_epoch
  ON mining_blocks (halving_epoch);

ALTER TABLE mining_blocks ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mining_blocks_select_own" ON mining_blocks;
CREATE POLICY "mining_blocks_select_own" ON mining_blocks
  FOR SELECT TO authenticated
  USING (user_id = auth.uid());

-- Default deny on INSERT/UPDATE/DELETE for non-service_role (RPC SECURITY DEFINER inserts)

COMMENT ON TABLE mining_blocks IS
  'v18 - Hash-chained mining ledger (Proof-of-Engagement). Each row = 1 coin emission event. Append-only. Anchorable to L2 chain.';

-- ── Feature flags ──────────────────────────────────────────────────────
INSERT INTO feature_flags (key, value) VALUES
  ('mining_enabled',                'true'),
  ('mining_genesis_reward',         '50'),
  ('mining_halving_period_blocks',  '1000000'),
  ('mining_max_supply_soft_cap',    '1000000000'),
  ('mining_diminish_per_session',   'false')
ON CONFLICT (key) DO NOTHING;

-- ── mine_block() RPC ──────────────────────────────────────────────────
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
  v_reason          text;  -- mapped to coin_tx_reason enum
BEGIN
  -- Map mining action_type to the existing coin_tx_reason enum so we don't
  -- have to ALTER the enum (LAW-06). New action_types simply fall through to
  -- 'mission_reward' which is the generic engagement faucet bucket.
  v_reason := CASE p_action_type
    WHEN 'wheel_spin'      THEN 'mission_reward'
    WHEN 'wheel_spin_paid' THEN 'mission_reward'
    WHEN 'scratch_reveal'  THEN 'mission_reward'
    WHEN 'shootout_goal'   THEN 'mission_reward'
    WHEN 'pick_win'        THEN 'prediction_win'
    WHEN 'farming_claim'   THEN 'mission_reward'
    WHEN 'quiz_completed'  THEN 'quiz_reward'
    WHEN 'daily_login'     THEN 'daily_login'
    WHEN 'welcome_bonus'   THEN 'signup_bonus'
    WHEN 'first_win_bonus' THEN 'streak_bonus'
    WHEN 'referral_referrer' THEN 'referral_reward'
    WHEN 'referral_referred' THEN 'referral_reward'
    WHEN 'ad_watched'      THEN 'mission_reward'
    WHEN 'bp_tier_claim'   THEN 'mission_reward'
    WHEN 'audit_test'      THEN 'admin_adjust'
    ELSE 'mission_reward'
  END;
  -- Feature-flag kill-switch: fall back to direct credit_coins if disabled.
  SELECT (value::text)::boolean INTO v_enabled FROM feature_flags WHERE key = 'mining_enabled';
  IF NOT COALESCE(v_enabled, true) THEN
    v_new_balance := credit_coins(p_user_id, COALESCE(p_base_reward, 50), v_reason, NULL::uuid);
    RETURN json_build_object(
      'mined', false,
      'reward', COALESCE(p_base_reward, 50),
      'new_balance', v_new_balance
    );
  END IF;

  SELECT (value::text)::int INTO v_genesis_reward FROM feature_flags WHERE key = 'mining_genesis_reward';
  SELECT (value::text)::int INTO v_halving_period FROM feature_flags WHERE key = 'mining_halving_period_blocks';
  v_genesis_reward := COALESCE(v_genesis_reward, 50);
  v_halving_period := COALESCE(v_halving_period, 1000000);

  SELECT COALESCE(MAX(block_height), 0) INTO v_height FROM mining_blocks;
  v_current_epoch := (v_height / v_halving_period)::int;

  v_reward := GREATEST(1,
    ((COALESCE(p_base_reward, v_genesis_reward) * p_multiplier) / power(2, v_current_epoch))::int
  );

  SELECT block_hash INTO v_prev_hash FROM mining_blocks
   ORDER BY block_height DESC LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, repeat('0', 64));

  -- gen_random_bytes lives in pgcrypto extension; qualify explicitly so
  -- search_path resolution doesn't depend on the caller's settings.
  v_nonce := encode(extensions.gen_random_bytes(8), 'hex');
  v_payload := concat_ws('|',
    p_user_id::text, p_action_type, COALESCE(p_action_ref, ''),
    v_reward::text, v_nonce, extract(epoch from now())::text
  );
  v_block_hash := encode(extensions.digest(v_prev_hash || v_payload, 'sha256'), 'hex');

  -- 1) Credit canonical ledger (existing infra).
  -- credit_coins signature: (uuid, int, coin_tx_reason, uuid). The mapped
  -- v_reason fits the existing enum. mining-specific context (action_type,
  -- action_ref, halving_epoch) is preserved inside mining_blocks itself.
  v_new_balance := credit_coins(p_user_id, v_reward, v_reason, NULL::uuid);

  -- Capture the coin_transactions row we just created
  SELECT id INTO v_coin_tx_id FROM coin_transactions
   WHERE user_id = p_user_id
   ORDER BY created_at DESC LIMIT 1;

  -- 2) Append mining block
  INSERT INTO mining_blocks (
    block_hash, prev_block_hash, user_id, action_type, action_ref,
    reward_coins, multiplier, halving_epoch, nonce, coin_tx_id
  ) VALUES (
    v_block_hash, v_prev_hash, p_user_id, p_action_type, p_action_ref,
    v_reward, p_multiplier, v_current_epoch, v_nonce, v_coin_tx_id
  );

  RETURN json_build_object(
    'mined',         true,
    'block_height',  v_height + 1,
    'block_hash',    v_block_hash,
    'reward',        v_reward,
    'multiplier',    p_multiplier,
    'halving_epoch', v_current_epoch,
    'new_balance',   v_new_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION mine_block(uuid, text, text, int, numeric) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION mine_block(uuid, text, text, int, numeric) TO service_role;

COMMENT ON FUNCTION mine_block(uuid, text, text, int, numeric) IS
  'v18 - Single faucet for mining-aware coin emission. Wraps credit_coins + appends mining_blocks. Halving-aware. Feature-flag kill-switch via mining_enabled.';

-- ── v_user_mining_stats — per-user dashboard view ─────────────────────
CREATE OR REPLACE VIEW v_user_mining_stats AS
SELECT
  user_id,
  COUNT(*)                                                  AS total_blocks_mined,
  SUM(reward_coins)::bigint                                 AS total_coins_mined,
  MAX(mined_at)                                             AS last_mined_at,
  COUNT(*) FILTER (WHERE mined_at > now() - interval '24 hours') AS blocks_last_24h,
  COUNT(*) FILTER (WHERE mined_at > now() - interval '7 days')   AS blocks_last_7d
FROM mining_blocks
GROUP BY user_id;

GRANT SELECT ON v_user_mining_stats TO authenticated;

COMMENT ON VIEW v_user_mining_stats IS
  'v18 - User-facing mining dashboard data. /profile/mining target view. Public to authenticated (own data only via RLS on underlying table).';

-- =============================================================================
-- Genesis block — bootstrap the chain so subsequent prev_hash references resolve.
-- =============================================================================
DO $$
DECLARE
  v_genesis_user uuid;
BEGIN
  IF EXISTS (SELECT 1 FROM mining_blocks LIMIT 1) THEN
    RAISE NOTICE 'mining_blocks already initialized; skipping genesis';
    RETURN;
  END IF;

  -- Use the first existing profile as a placeholder genesis miner (or any).
  -- This row is not user-attributable; it just bootstraps the hash chain.
  SELECT id INTO v_genesis_user FROM profiles ORDER BY created_at ASC LIMIT 1;

  IF v_genesis_user IS NULL THEN
    RAISE NOTICE 'No profile yet; genesis block will be created on first mine_block call (via prev_hash COALESCE)';
    RETURN;
  END IF;

  INSERT INTO mining_blocks (
    block_hash, prev_block_hash, user_id, action_type, action_ref,
    reward_coins, multiplier, halving_epoch, nonce
  ) VALUES (
    encode(digest('rivala_mining_genesis_v1', 'sha256'), 'hex'),
    repeat('0', 64),
    v_genesis_user,
    'genesis',
    'v18',
    0,
    1.0,
    0,
    '0'
  )
  ON CONFLICT (block_hash) DO NOTHING;
END $$;

-- =============================================================================
-- DONE. v18 consistency pack applied.
-- =============================================================================
-- Post-migration verification queries (run manually):
--   SELECT proname FROM pg_proc WHERE proname IN ('mine_block','claim_battle_pass_tier','trg_bp_xp_on_prediction');
--   SELECT polname FROM pg_policies WHERE tablename = 'partner_stand_contracts';
--   SELECT indexname FROM pg_indexes WHERE tablename IN ('chat_messages','chat_reactions','feature_flags');
--   SELECT * FROM v_user_mining_stats LIMIT 5;
--   SELECT * FROM mining_blocks LIMIT 5;
--   SELECT key, value FROM feature_flags WHERE key LIKE 'mining%';
