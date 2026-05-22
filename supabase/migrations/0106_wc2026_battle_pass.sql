-- v17 — WC2026 Battle Pass (P1-4 from 1000-user simulation).
--
-- A 60-tier seasonal pass valid June 10 → July 19, 2026 (WC2026 group +
-- knockout window). $9.99 IAP one-shot per Battlefield 6 / Pokemon
-- Champions BP standards (sim §14.3.3). Tier rewards = R-Coins +
-- cosmetic avatars + WC-themed badges. Tier 60 = "Champion of Champions"
-- legendary badge.
--
-- Free track parallel: 8 tiers worth ~200 R-Coins each (1 600 total).
-- Premium track (paid): 60 tiers worth ~30k R-Coins + cosmetics.
--
-- Apple 5.3.4 compliant: pure cosmetic/virtual rewards, no real-money
-- payout, no chance gating (linear progress XP-based).
--
-- Source-of-truth pattern: each user has 1 row in user_battle_pass
-- tracking their tier + premium status. claim_battle_pass_tier(p_tier)
-- RPC validates eligibility and grants reward via credit_coins +
-- earn_badge.

-- ── 1. Catalog: pass definitions ────────────────────────────────────
-- Schema is generic so future passes (Euro2028, AFCON, etc.) reuse it.
CREATE TABLE IF NOT EXISTS battle_passes (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code            text UNIQUE NOT NULL,           -- 'wc2026'
  name_fr         text NOT NULL,
  name_en         text NOT NULL,
  name_ar         text,
  description_fr  text,
  starts_at       timestamptz NOT NULL,
  ends_at         timestamptz NOT NULL,
  total_tiers     int NOT NULL DEFAULT 60 CHECK (total_tiers > 0),
  iap_sku         text,                            -- 'rivala.pass.wc2026'
  iap_price_usd   numeric(6,2),
  is_active       boolean NOT NULL DEFAULT false,
  created_at      timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT bp_dates_valid CHECK (ends_at > starts_at)
);

-- ── 2. Tier rewards definitions ─────────────────────────────────────
-- Each tier has a free reward AND a premium reward (premium adds extras).
CREATE TABLE IF NOT EXISTS battle_pass_tiers (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pass_id         uuid NOT NULL REFERENCES battle_passes ON DELETE CASCADE,
  tier_number     int NOT NULL CHECK (tier_number > 0),
  xp_required     int NOT NULL CHECK (xp_required >= 0),
  free_reward     jsonb,                           -- {coins: 100} or null
  premium_reward  jsonb,                           -- {coins: 200, badge_code: 'wc_qualifier', cosmetic: 'avatar_lions'}
  UNIQUE(pass_id, tier_number)
);

-- ── 3. User progress + premium gate ─────────────────────────────────
CREATE TABLE IF NOT EXISTS user_battle_pass (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  pass_id         uuid NOT NULL REFERENCES battle_passes ON DELETE CASCADE,
  current_xp      int NOT NULL DEFAULT 0 CHECK (current_xp >= 0),
  current_tier    int NOT NULL DEFAULT 0 CHECK (current_tier >= 0),
  is_premium      boolean NOT NULL DEFAULT false,
  premium_purchased_at  timestamptz,
  premium_iap_tx_id     text,
  free_claimed_tiers    int[] NOT NULL DEFAULT '{}'::int[],
  premium_claimed_tiers int[] NOT NULL DEFAULT '{}'::int[],
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE(user_id, pass_id)
);

CREATE INDEX IF NOT EXISTS idx_user_bp_user ON user_battle_pass(user_id);

ALTER TABLE battle_passes ENABLE ROW LEVEL SECURITY;
ALTER TABLE battle_pass_tiers ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_battle_pass ENABLE ROW LEVEL SECURITY;

CREATE POLICY "battle_passes_select_active" ON battle_passes
  FOR SELECT TO authenticated USING (is_active = true);

CREATE POLICY "battle_pass_tiers_select_all" ON battle_pass_tiers
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "user_bp_select_own" ON user_battle_pass
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE POLICY "user_bp_insert_own" ON user_battle_pass
  FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid());

-- ── 4. Seed the WC2026 pass ─────────────────────────────────────────
INSERT INTO battle_passes (code, name_fr, name_en, name_ar, description_fr,
                           starts_at, ends_at, total_tiers, iap_sku,
                           iap_price_usd, is_active)
VALUES
  ('wc2026',
   'Battle Pass WC2026',
   'WC2026 Battle Pass',
   'باتل باس مونديال 2026',
   'Pass saisonnier — 60 paliers de récompenses pendant le Mondial.',
   '2026-06-10 00:00:00+00',
   '2026-07-19 23:59:59+00',
   60,
   'rivala.pass.wc2026',
   9.99,
   true)
ON CONFLICT (code) DO UPDATE SET
  starts_at = EXCLUDED.starts_at,
  ends_at = EXCLUDED.ends_at,
  is_active = true;

-- ── 5. Seed 60 tier rewards (8 free milestones + 60 premium) ────────
-- Free track : tiers 5, 10, 20, 30, 40, 50, 55, 60 → 200 R-Coins each = 1 600 R-Coins
-- Premium track : every tier → coins ramping 100→500 + 1 badge at 60.
DO $$
DECLARE
  v_pass_id uuid;
  v_tier int;
  v_xp int;
  v_free_reward jsonb;
  v_premium_reward jsonb;
  v_premium_coins int;
BEGIN
  SELECT id INTO v_pass_id FROM battle_passes WHERE code = 'wc2026';
  IF v_pass_id IS NULL THEN RETURN; END IF;

  FOR v_tier IN 1..60 LOOP
    -- XP curve: tier 1 = 100 XP, tier 60 = 4 200 XP (linear ramp).
    v_xp := 100 + (v_tier - 1) * 70;

    -- Free track: only at milestones.
    IF v_tier IN (5, 10, 20, 30, 40, 50, 55, 60) THEN
      v_free_reward := jsonb_build_object('coins', 200);
    ELSE
      v_free_reward := NULL;
    END IF;

    -- Premium track: coins ramp from 100 to 500.
    v_premium_coins := 100 + ((v_tier - 1) * 7);  -- 100 → 513 at tier 60
    IF v_tier = 60 THEN
      v_premium_reward := jsonb_build_object(
        'coins', 1000,
        'badge_code', 'wc2026_champion_of_champions',
        'cosmetic_pack', 'wc2026_legendary'
      );
    ELSIF v_tier IN (10, 25, 40) THEN
      v_premium_reward := jsonb_build_object(
        'coins', v_premium_coins,
        'cosmetic_pack', 'wc2026_avatar_pack_' || (v_tier / 10)::text
      );
    ELSE
      v_premium_reward := jsonb_build_object('coins', v_premium_coins);
    END IF;

    INSERT INTO battle_pass_tiers (pass_id, tier_number, xp_required,
                                   free_reward, premium_reward)
    VALUES (v_pass_id, v_tier, v_xp, v_free_reward, v_premium_reward)
    ON CONFLICT (pass_id, tier_number) DO UPDATE SET
      xp_required = EXCLUDED.xp_required,
      free_reward = EXCLUDED.free_reward,
      premium_reward = EXCLUDED.premium_reward;
  END LOOP;
END $$;

-- ── 6. RPC: add_battle_pass_xp(uuid, int) ──────────────────────────
-- Called from triggers when user does an XP-yielding action (pick locked,
-- pick won, mission completed, etc.). Auto-advances current_tier.
CREATE OR REPLACE FUNCTION add_battle_pass_xp(p_user_id uuid, p_xp int)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pass_id uuid;
  v_new_xp int;
  v_new_tier int;
BEGIN
  IF p_xp <= 0 THEN RETURN json_build_object('success', false, 'reason', 'invalid_xp'); END IF;

  -- Use the active pass (only 1 at a time during WC2026).
  SELECT id INTO v_pass_id
    FROM battle_passes
   WHERE is_active = true
     AND now() BETWEEN starts_at AND ends_at
   ORDER BY starts_at DESC
   LIMIT 1;
  IF v_pass_id IS NULL THEN RETURN json_build_object('success', false, 'reason', 'no_active_pass'); END IF;

  -- Upsert progress.
  INSERT INTO user_battle_pass (user_id, pass_id, current_xp, current_tier)
  VALUES (p_user_id, v_pass_id, p_xp, 0)
  ON CONFLICT (user_id, pass_id) DO UPDATE SET
    current_xp = user_battle_pass.current_xp + p_xp,
    updated_at = now()
  RETURNING current_xp INTO v_new_xp;

  -- Recompute current tier from xp_required ladder.
  SELECT MAX(tier_number) INTO v_new_tier
    FROM battle_pass_tiers
   WHERE pass_id = v_pass_id
     AND xp_required <= v_new_xp;
  IF v_new_tier IS NULL THEN v_new_tier := 0; END IF;

  UPDATE user_battle_pass
     SET current_tier = v_new_tier,
         updated_at = now()
   WHERE user_id = p_user_id AND pass_id = v_pass_id;

  RETURN json_build_object(
    'success', true,
    'new_xp', v_new_xp,
    'current_tier', v_new_tier,
    'pass_id', v_pass_id
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION add_battle_pass_xp(uuid, int) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION add_battle_pass_xp(uuid, int) TO service_role;

-- ── 7. RPC: claim_battle_pass_tier(p_tier_number, p_track) ─────────
-- p_track = 'free' | 'premium'. Validates tier reached + not yet claimed
-- + (for premium) is_premium=true. Credits rewards and marks claimed.
CREATE OR REPLACE FUNCTION claim_battle_pass_tier(
  p_user_id uuid,
  p_tier int,
  p_track text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pass_id uuid;
  v_state record;
  v_tier_row record;
  v_reward jsonb;
  v_coins int;
  v_balance bigint;
BEGIN
  IF p_track NOT IN ('free', 'premium') THEN
    RAISE EXCEPTION 'INVALID_TRACK';
  END IF;

  SELECT id INTO v_pass_id
    FROM battle_passes
   WHERE is_active = true
     AND now() BETWEEN starts_at AND ends_at
   LIMIT 1;
  IF v_pass_id IS NULL THEN RAISE EXCEPTION 'NO_ACTIVE_PASS'; END IF;

  SELECT * INTO v_state
    FROM user_battle_pass
   WHERE user_id = p_user_id AND pass_id = v_pass_id
   FOR UPDATE;
  IF v_state IS NULL THEN RAISE EXCEPTION 'NO_PROGRESS'; END IF;

  IF p_tier > v_state.current_tier THEN
    RAISE EXCEPTION 'TIER_NOT_REACHED:% < %', v_state.current_tier, p_tier;
  END IF;

  IF p_track = 'premium' AND v_state.is_premium IS NOT TRUE THEN
    RAISE EXCEPTION 'PREMIUM_LOCKED';
  END IF;

  -- Already claimed?
  IF (p_track = 'free' AND p_tier = ANY(v_state.free_claimed_tiers))
     OR (p_track = 'premium' AND p_tier = ANY(v_state.premium_claimed_tiers))
  THEN
    RAISE EXCEPTION 'ALREADY_CLAIMED';
  END IF;

  SELECT * INTO v_tier_row
    FROM battle_pass_tiers
   WHERE pass_id = v_pass_id AND tier_number = p_tier;
  IF v_tier_row IS NULL THEN RAISE EXCEPTION 'TIER_NOT_FOUND'; END IF;

  v_reward := CASE WHEN p_track = 'free' THEN v_tier_row.free_reward
                   ELSE v_tier_row.premium_reward END;
  IF v_reward IS NULL THEN
    -- Free track tier with no reward defined → mark claimed silently to
    -- prevent infinite retry.
    IF p_track = 'free' THEN
      UPDATE user_battle_pass
         SET free_claimed_tiers = free_claimed_tiers || p_tier,
             updated_at = now()
       WHERE id = v_state.id;
    END IF;
    RETURN json_build_object('success', true, 'reward', null);
  END IF;

  v_coins := COALESCE((v_reward->>'coins')::int, 0);
  IF v_coins > 0 THEN
    v_balance := credit_coins(p_user_id, v_coins, 'mission_reward', NULL);
  END IF;

  -- Append claim marker to the right array.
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
    'success', true,
    'reward', v_reward,
    'coins_credited', v_coins,
    'new_balance', v_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION claim_battle_pass_tier(uuid, int, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION claim_battle_pass_tier(uuid, int, text) TO authenticated, service_role;

-- ── 8. RPC: unlock_battle_pass_premium(p_iap_tx_id) ────────────────
-- Called by the verify-receipt EF after StoreKit/Play Billing validates
-- the rivala.pass.wc2026 SKU. Marks is_premium=true on the user's row.
CREATE OR REPLACE FUNCTION unlock_battle_pass_premium(
  p_user_id uuid,
  p_iap_tx_id text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pass_id uuid;
BEGIN
  SELECT id INTO v_pass_id
    FROM battle_passes
   WHERE code = 'wc2026' AND is_active = true
   LIMIT 1;
  IF v_pass_id IS NULL THEN RAISE EXCEPTION 'NO_ACTIVE_PASS'; END IF;

  INSERT INTO user_battle_pass (user_id, pass_id, is_premium,
                                premium_purchased_at, premium_iap_tx_id)
  VALUES (p_user_id, v_pass_id, true, now(), p_iap_tx_id)
  ON CONFLICT (user_id, pass_id) DO UPDATE SET
    is_premium = true,
    premium_purchased_at = COALESCE(user_battle_pass.premium_purchased_at, now()),
    premium_iap_tx_id = COALESCE(user_battle_pass.premium_iap_tx_id, p_iap_tx_id),
    updated_at = now();

  RETURN json_build_object('success', true, 'pass_id', v_pass_id);
END;
$$;

REVOKE EXECUTE ON FUNCTION unlock_battle_pass_premium(uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION unlock_battle_pass_premium(uuid, text) TO service_role;

COMMENT ON TABLE battle_passes IS 'v17 - Seasonal battle passes catalog. WC2026 is the first.';
COMMENT ON TABLE battle_pass_tiers IS 'v17 - Per-tier rewards (free + premium tracks).';
COMMENT ON TABLE user_battle_pass IS 'v17 - Per-user XP / tier / claim state per pass.';
COMMENT ON FUNCTION add_battle_pass_xp(uuid, int) IS 'v17 - Server-only XP grant; auto-advances current_tier.';
COMMENT ON FUNCTION claim_battle_pass_tier(uuid, int, text) IS 'v17 - Claim a free or premium tier reward (idempotent via *_claimed_tiers arrays).';
COMMENT ON FUNCTION unlock_battle_pass_premium(uuid, text) IS 'v17 - Wired by verify-receipt after rivala.pass.wc2026 IAP succeeds.';
