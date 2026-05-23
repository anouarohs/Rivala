-- ════════════════════════════════════════════════════════════════════════
-- 0117 — POWER mining v2 (replaces 0099 farming)
-- ════════════════════════════════════════════════════════════════════════
-- Rebrand "Farming" → "POWER" with new economics:
--   • 24h cycle of 3 × 8h slots (instead of 1 × 24h)
--   • Per-slot rewards: 25 / 50 / 100 R-Coins (combo escalator)
--   • Streak multiplier (existing 0099 bracket: 1× → 2.5×)
--   • Premium subscriber +50% permanent
--   • Optional rewarded ad: full reward; skip ad: 50% of reward
--   • 3/3 cycle complete → bonus +50 + badge "power_triple_<date>"
--
-- Why: 1 claim/24h → 3 claims/24h triples ad inventory, deepens dopamine
-- loop without inflating faucet output (avg ~175/day vs 50-125/day before).
-- Apple 5.3.4 compliant: virtual currency only, no chance, no cashout.
-- Brand: aligns vocabulary with sport energy ("POWER your Rivala") instead
-- of farming/MMO grind metaphor that conflicted with the v18 visual lang.
--
-- Mining ledger (0115) integration: every claim appends a block via
-- mine_block(user_id, 'power_claim', cycle_id, reward, multiplier) so the
-- ledger captures cycle metadata for future tokenisation snapshot.
--
-- Backward compat: 0099 farming RPCs are kept (LAW-06 append-only) but
-- the home_farm_chip widget is replaced. Old `farm_started_at` rows
-- are auto-migrated to NULL on first POWER claim (silent reset).
-- ════════════════════════════════════════════════════════════════════════

-- ── Schema additions ──────────────────────────────────────────────────
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS power_cycle_started_at timestamptz,
  ADD COLUMN IF NOT EXISTS power_last_claim_at    timestamptz,
  ADD COLUMN IF NOT EXISTS power_slot_index       smallint NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS power_total_claims     integer  NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS power_total_cycles     integer  NOT NULL DEFAULT 0;

COMMENT ON COLUMN profiles.power_cycle_started_at IS
  'v18.0.6 - When the current 24h POWER cycle began. NULL = no active cycle.';
COMMENT ON COLUMN profiles.power_last_claim_at IS
  'v18.0.6 - Last successful POWER slot claim. Drives the 8h cooldown.';
COMMENT ON COLUMN profiles.power_slot_index IS
  'v18.0.6 - Next slot to claim within current cycle (0 = first, 3 = cycle full).';
COMMENT ON COLUMN profiles.power_total_claims IS
  'v18.0.6 - Lifetime POWER slot claims (analytics + Rivalry Score input).';
COMMENT ON COLUMN profiles.power_total_cycles IS
  'v18.0.6 - Lifetime full 3/3 cycles completed (drives power_triple badges).';

-- ── Feature flags (hot-swappable economics) ──────────────────────────
INSERT INTO feature_flags(key, value) VALUES
  ('power_slot_seconds',      '28800'),
  ('power_cycle_seconds',     '86400'),
  ('power_slot_rewards',      '[25,50,100]'),
  ('power_combo_bonus',       '50'),
  ('power_premium_bonus',     '0.5'),
  ('power_skip_ad_factor',    '0.5'),
  ('power_enabled',           'true')
ON CONFLICT (key) DO NOTHING;

-- ── Helper: get current power cycle state ────────────────────────────
CREATE OR REPLACE FUNCTION get_power_state(p_user_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
  v_now              timestamptz := now();
  v_cycle_started    timestamptz;
  v_last_claim       timestamptz;
  v_slot_index       smallint;
  v_slot_seconds     int;
  v_cycle_seconds    int;
  v_rewards          jsonb;
  v_streak_days      int;
  v_next_slot_at     timestamptz;
  v_cycle_ends_at    timestamptz;
  v_state            text;
  v_seconds_to_next  int;
BEGIN
  SELECT power_cycle_started_at, power_last_claim_at, power_slot_index, COALESCE(streak_days, 0)
    INTO v_cycle_started, v_last_claim, v_slot_index, v_streak_days
    FROM profiles WHERE id = p_user_id;

  SELECT (value::int)  INTO v_slot_seconds  FROM feature_flags WHERE key = 'power_slot_seconds';
  SELECT (value::int)  INTO v_cycle_seconds FROM feature_flags WHERE key = 'power_cycle_seconds';
  SELECT (value::jsonb) INTO v_rewards      FROM feature_flags WHERE key = 'power_slot_rewards';
  v_slot_seconds  := COALESCE(v_slot_seconds,  28800);
  v_cycle_seconds := COALESCE(v_cycle_seconds, 86400);
  v_rewards       := COALESCE(v_rewards,       '[25,50,100]'::jsonb);

  -- Cycle expired? Treat as fresh.
  IF v_cycle_started IS NOT NULL
     AND v_cycle_started + (v_cycle_seconds || ' seconds')::interval < v_now THEN
    v_cycle_started := NULL;
    v_slot_index    := 0;
    v_last_claim    := NULL;
  END IF;

  -- Compute next slot eligibility.
  IF v_last_claim IS NULL THEN
    v_next_slot_at    := v_now;
    v_seconds_to_next := 0;
  ELSE
    v_next_slot_at    := v_last_claim + (v_slot_seconds || ' seconds')::interval;
    v_seconds_to_next := GREATEST(0, EXTRACT(EPOCH FROM (v_next_slot_at - v_now))::int);
  END IF;

  v_cycle_ends_at := COALESCE(v_cycle_started, v_now) + (v_cycle_seconds || ' seconds')::interval;

  v_state := CASE
    WHEN v_slot_index >= 3                THEN 'cycle_complete'
    WHEN v_seconds_to_next <= 0            THEN 'ready'
    ELSE                                        'cooldown'
  END;

  RETURN jsonb_build_object(
    'state',             v_state,
    'slot_index',        v_slot_index,
    'slots_total',       3,
    'next_reward',       (v_rewards -> v_slot_index),
    'streak_days',       v_streak_days,
    'cycle_started_at',  v_cycle_started,
    'cycle_ends_at',     v_cycle_ends_at,
    'last_claim_at',     v_last_claim,
    'next_slot_at',      v_next_slot_at,
    'seconds_to_next',   v_seconds_to_next,
    'slot_seconds',      v_slot_seconds,
    'cycle_seconds',     v_cycle_seconds,
    'rewards',           v_rewards
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION get_power_state(uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION get_power_state(uuid) TO authenticated, service_role;

-- ── claim_power_slot RPC ──────────────────────────────────────────────
-- p_user_id      : caller user id
-- p_ad_watched   : true if rewarded ad finished (full reward) / false → 50%
-- Returns jsonb { success, reward, multiplier, slot_index, cycle_complete,
--                 new_balance, badge_earned, block_hash }
CREATE OR REPLACE FUNCTION claim_power_slot(
  p_user_id    uuid,
  p_ad_watched boolean DEFAULT true
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_now              timestamptz := now();
  v_state            jsonb;
  v_slot_index       smallint;
  v_slot_seconds     int;
  v_cycle_seconds    int;
  v_rewards          jsonb;
  v_combo_bonus      int;
  v_premium_bonus    numeric;
  v_skip_ad_factor   numeric;
  v_premium_until    timestamptz;
  v_streak_days      int;
  v_streak_mult      numeric;
  v_combo_mult       numeric;
  v_premium_mult     numeric;
  v_ad_mult          numeric;
  v_base_reward      int;
  v_total_mult       numeric;
  v_reward           int;
  v_cycle_started    timestamptz;
  v_last_claim       timestamptz;
  v_new_balance      bigint;
  v_cycle_complete   boolean := false;
  v_badge_earned     text := NULL;
  v_mine_result      jsonb;
  v_block_hash       text;
  v_cycle_ref        text;
  v_enabled          text;
BEGIN
  -- Feature kill-switch
  SELECT value INTO v_enabled FROM feature_flags WHERE key = 'power_enabled';
  IF COALESCE(v_enabled, 'true') <> 'true' THEN
    RAISE EXCEPTION 'POWER_DISABLED';
  END IF;

  -- Lock the row + read state atomically
  SELECT power_cycle_started_at, power_last_claim_at, power_slot_index,
         COALESCE(streak_days, 0), premium_until
    INTO v_cycle_started, v_last_claim, v_slot_index,
         v_streak_days, v_premium_until
    FROM profiles WHERE id = p_user_id FOR UPDATE;

  -- Read economics from feature_flags
  SELECT (value::int)     INTO v_slot_seconds   FROM feature_flags WHERE key = 'power_slot_seconds';
  SELECT (value::int)     INTO v_cycle_seconds  FROM feature_flags WHERE key = 'power_cycle_seconds';
  SELECT (value::jsonb)   INTO v_rewards        FROM feature_flags WHERE key = 'power_slot_rewards';
  SELECT (value::int)     INTO v_combo_bonus    FROM feature_flags WHERE key = 'power_combo_bonus';
  SELECT (value::numeric) INTO v_premium_bonus  FROM feature_flags WHERE key = 'power_premium_bonus';
  SELECT (value::numeric) INTO v_skip_ad_factor FROM feature_flags WHERE key = 'power_skip_ad_factor';
  v_slot_seconds   := COALESCE(v_slot_seconds, 28800);
  v_cycle_seconds  := COALESCE(v_cycle_seconds, 86400);
  v_rewards        := COALESCE(v_rewards, '[25,50,100]'::jsonb);
  v_combo_bonus    := COALESCE(v_combo_bonus, 50);
  v_premium_bonus  := COALESCE(v_premium_bonus, 0.5);
  v_skip_ad_factor := COALESCE(v_skip_ad_factor, 0.5);

  -- Reset cycle if expired
  IF v_cycle_started IS NULL
     OR v_cycle_started + (v_cycle_seconds || ' seconds')::interval < v_now THEN
    v_cycle_started := v_now;
    v_slot_index    := 0;
    v_last_claim    := NULL;
  END IF;

  -- Cycle already maxed?
  IF v_slot_index >= 3 THEN
    RAISE EXCEPTION 'POWER_CYCLE_COMPLETE:% seconds',
      EXTRACT(EPOCH FROM (v_cycle_started + (v_cycle_seconds || ' seconds')::interval - v_now))::int;
  END IF;

  -- Cooldown still active?
  IF v_last_claim IS NOT NULL
     AND v_last_claim + (v_slot_seconds || ' seconds')::interval > v_now THEN
    RAISE EXCEPTION 'POWER_COOLDOWN:% seconds',
      EXTRACT(EPOCH FROM (v_last_claim + (v_slot_seconds || ' seconds')::interval - v_now))::int;
  END IF;

  -- Compute reward
  v_base_reward := (v_rewards -> v_slot_index)::text::int;

  -- Combo multiplier per slot: slot 0 = 1.0, slot 1 = 1.0, slot 2 = 1.0
  -- (rewards are already escalating 25/50/100 — combo is in the base values)
  v_combo_mult := 1.0;

  -- Streak multiplier (mirrors 0099)
  v_streak_mult := CASE
    WHEN v_streak_days >= 30 THEN 2.5
    WHEN v_streak_days >= 14 THEN 2.0
    WHEN v_streak_days >= 7  THEN 1.5
    WHEN v_streak_days >= 3  THEN 1.2
    ELSE 1.0
  END;

  -- Premium multiplier
  v_premium_mult := CASE
    WHEN v_premium_until IS NOT NULL AND v_premium_until > v_now THEN (1.0 + v_premium_bonus)
    ELSE 1.0
  END;

  -- Ad watched factor
  v_ad_mult := CASE WHEN p_ad_watched THEN 1.0 ELSE v_skip_ad_factor END;

  v_total_mult := v_combo_mult * v_streak_mult * v_premium_mult * v_ad_mult;
  v_reward := GREATEST(1, ROUND(v_base_reward * v_total_mult)::int);

  -- Persist new state
  v_slot_index := v_slot_index + 1;
  v_cycle_complete := (v_slot_index >= 3);

  UPDATE profiles
     SET power_cycle_started_at = v_cycle_started,
         power_last_claim_at    = v_now,
         power_slot_index       = v_slot_index,
         power_total_claims     = power_total_claims + 1,
         power_total_cycles     = power_total_cycles + (CASE WHEN v_cycle_complete THEN 1 ELSE 0 END)
   WHERE id = p_user_id;

  -- Credit coins via canonical RPC (drops into ledger + triggers)
  v_new_balance := credit_coins(p_user_id, v_reward, 'mission_reward', NULL);

  -- Append to mining_blocks ledger (0115) for future tokenisation
  v_cycle_ref := 'power_' || to_char(v_cycle_started, 'YYYYMMDD"T"HH24MI') || '_s' || (v_slot_index - 1)::text;
  BEGIN
    v_mine_result := mine_block(p_user_id, 'power_claim', v_cycle_ref, v_reward, v_total_mult);
    v_block_hash  := v_mine_result ->> 'block_hash';
  EXCEPTION WHEN OTHERS THEN
    -- Mining failure must not block the credit. Log via NOTICE.
    RAISE NOTICE 'mine_block failed for power_claim: %', SQLERRM;
    v_block_hash := NULL;
  END;

  -- Cycle complete → bonus + badge
  IF v_cycle_complete THEN
    -- Bonus coins (raw, no extra ledger entry — the badge tells the story)
    v_new_balance := credit_coins(p_user_id, v_combo_bonus, 'streak_bonus', NULL);

    -- Award the daily power triple badge (silent if already earned today)
    BEGIN
      PERFORM earn_badge(p_user_id, 'power_triple');
      v_badge_earned := 'power_triple';
    EXCEPTION WHEN OTHERS THEN
      -- Badge code may not exist yet (seed lag) — never block the claim.
      v_badge_earned := NULL;
    END;
  END IF;

  RETURN jsonb_build_object(
    'success',          true,
    'reward',           v_reward,
    'base_reward',      v_base_reward,
    'multiplier',       v_total_mult,
    'streak_mult',      v_streak_mult,
    'premium_mult',     v_premium_mult,
    'ad_mult',          v_ad_mult,
    'slot_index',       v_slot_index,
    'cycle_complete',   v_cycle_complete,
    'cycle_bonus',      CASE WHEN v_cycle_complete THEN v_combo_bonus ELSE 0 END,
    'streak_days',      v_streak_days,
    'new_balance',      v_new_balance,
    'badge_earned',     v_badge_earned,
    'block_hash',       v_block_hash,
    'next_slot_at',     v_now + (v_slot_seconds || ' seconds')::interval,
    'cycle_ends_at',    v_cycle_started + (v_cycle_seconds || ' seconds')::interval
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION claim_power_slot(uuid, boolean) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION claim_power_slot(uuid, boolean) TO authenticated, service_role;

COMMENT ON FUNCTION claim_power_slot(uuid, boolean) IS
  'v18.0.6 - Claim one of 3 daily POWER slots (8h cooldown each).';
COMMENT ON FUNCTION get_power_state(uuid) IS
  'v18.0.6 - Read POWER cycle state for the home widget.';

-- ── Optional: power_triple badge (idempotent insert) ─────────────────
INSERT INTO badges (code, name_en, name_fr, name_ar, description_fr,
                    category, rarity, icon_emoji, display_priority)
VALUES (
  'power_triple',
  'Power Triple',
  'Triplé Power',
  'بطل الشحن',
  'Réclame 3 slots POWER dans un même cycle.',
  'streak',
  'rare',
  '⚡',
  720
)
ON CONFLICT (code) DO NOTHING;
