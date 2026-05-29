-- ════════════════════════════════════════════════════════════════════════
-- 0130 — Economy integrity + security fixes (v18.3.4)
-- ════════════════════════════════════════════════════════════════════════
-- Multi-agent stack audit (S90) surfaced four backend defects shipped in the
-- v18.2.x–v18.3.x economy cluster. All are fixed here via CREATE OR REPLACE
-- (LAW-06 append-only — no prior migration file is edited):
--
--   [CRITICAL-1] 0123 auto-mine trigger calls bare digest() under
--     search_path=public. pgcrypto lives in the `extensions` schema on
--     Supabase, so digest() raises "function digest(unknown,unknown) does
--     not exist" on EVERY engagement credit. The error is swallowed by the
--     trigger's WHEN OTHERS handler, so the mining_blocks ledger silently
--     never gets written → the Match Log screen shows nothing despite the
--     user playing across all surfaces. FIX: qualify as extensions.digest
--     (mirrors 0115 mine_block, which already does this correctly).
--
--   [CRITICAL-2] claim_power_slot (0117) DOUBLE-CREDITS every POWER claim:
--     it calls credit_coins(v_reward) directly AND then mine_block(...),
--     which internally calls credit_coins AGAIN on (v_reward * multiplier).
--     At epoch 0 a 75-coin claim actually paid 75 + 112 = 187. Now that the
--     0123 trigger is fixed (CRITICAL-1), every credit_coins call already
--     auto-appends a mining_blocks row — so the explicit mine_block() call
--     is redundant for the ledger AND is the source of the double-credit
--     (and a duplicate block). FIX: drop the mine_block() call; the single
--     credit_coins + auto-mine trigger is the one faucet + one ledger row.
--     mine_block() remains defined (service_role only) but is no longer on
--     the POWER hot path.
--
--   [HIGH-3] get_mining_dashboard(p_user_id) (0124) is SECURITY DEFINER,
--     GRANTed to authenticated, takes an arbitrary p_user_id with no
--     auth.uid() check → any authenticated user can read any other user's
--     network boost + confirmed-referral count (IDOR). FIX: pin the read to
--     COALESCE(auth.uid(), p_user_id) — authenticated callers can only read
--     their own row; service_role (auth.uid() IS NULL) may still pass an
--     explicit id for cron/backfill. The app already passes its own id, so
--     no client change is needed.
--
--   [MEDIUM-4] derby_current_streak (0129) anchored v_prev to NULL, so the
--     FIRST settled row was accepted regardless of how old it was. Called
--     from get_my_derby_combo with p_up_to = today-1, a correct derby from
--     5 days ago still reported an "active" streak. Payouts were unaffected
--     (settle passes p_up_to = the just-settled row's date). FIX: anchor
--     v_prev := p_up_to + 1 so the most-recent settled row must be exactly
--     p_up_to (no leading gap). Also REVOKE FROM PUBLIC + GRANT explicitly
--     (defense-in-depth; the function is SECURITY INVOKER so RLS already
--     filtered direct calls, but anon should not be able to call it at all).
-- ════════════════════════════════════════════════════════════════════════

-- ── [CRITICAL-1] Fix digest() schema in the auto-mine trigger ────────────
CREATE OR REPLACE FUNCTION trg_auto_mine_after_coin_credit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_action_type     text;
  v_halving_period  int;
  v_height          bigint;
  v_prev_hash       text;
  v_block_hash      text;
  v_payload         text;
  v_current_epoch   int;
BEGIN
  -- Negative amounts = sinks (spend), not engagement emissions.
  IF NEW.amount <= 0 THEN
    RETURN NEW;
  END IF;

  -- IAP / admin / refund / sink reasons are NEVER mined.
  IF NEW.reason::text IN (
    'iap_purchase', 'iap_refund', 'admin_adjust', 'pick_refund',
    'pick_stake', 'badge_purchase', 'stand_purchase', 'booster_purchase',
    'pin_purchase', 'cosmetic_purchase', 'follow_upgrade',
    'chat_bypass_refund'   -- v18.3.4: a refund, not engagement — skip.
  ) THEN
    RETURN NEW;
  END IF;

  -- Idempotency: if a mining_block already references this coin_tx, skip.
  IF EXISTS (SELECT 1 FROM mining_blocks WHERE coin_tx_id = NEW.id) THEN
    RETURN NEW;
  END IF;

  -- Feature-flag kill-switch (reuses 0115 flag).
  IF NOT COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'mining_enabled'),
    true
  ) THEN
    RETURN NEW;
  END IF;

  v_action_type := _reason_to_action_type(NEW.reason::text);

  v_halving_period := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'mining_halving_period_blocks'),
    1000000
  );

  SELECT block_hash INTO v_prev_hash
    FROM mining_blocks
    ORDER BY block_height DESC
    LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, 'genesis');

  SELECT COALESCE(MAX(block_height), 0) + 1 INTO v_height FROM mining_blocks;
  v_current_epoch := (v_height / v_halving_period)::int;

  v_payload := v_height::text
            || ':' || NEW.user_id::text
            || ':' || NEW.amount::text
            || ':' || NEW.id::text
            || ':' || v_prev_hash
            || ':' || extract(epoch from now())::text;
  -- v18.3.4 FIX: pgcrypto digest() lives in the `extensions` schema on
  -- Supabase; bare digest() fails under search_path=public. Qualify it
  -- (mirrors 0115 mine_block line 434).
  v_block_hash := encode(extensions.digest(v_payload, 'sha256'), 'hex');

  BEGIN
    INSERT INTO mining_blocks (
      block_hash, prev_block_hash, user_id, action_type, action_ref,
      reward_coins, multiplier, halving_epoch, nonce, coin_tx_id
    ) VALUES (
      v_block_hash,
      v_prev_hash,
      NEW.user_id,
      v_action_type,
      NEW.reference_id::text,
      NEW.amount,
      1.0,
      v_current_epoch,
      gen_random_uuid()::text,
      NEW.id
    );
  EXCEPTION
    WHEN unique_violation THEN
      RAISE NOTICE 'auto_mine: hash collision on coin_tx %, skipping', NEW.id;
    WHEN OTHERS THEN
      RAISE NOTICE 'auto_mine: unexpected error % on coin_tx %, skipping',
        SQLERRM, NEW.id;
  END;

  RETURN NEW;
END;
$$;

COMMENT ON FUNCTION trg_auto_mine_after_coin_credit() IS
  'v18.3.4 — Auto-append a mining_blocks row for every engagement coin '
  'credit. FIX: extensions.digest (was bare digest → silent failure). '
  'chat_bypass_refund added to skip-list. IAP / admin / sinks excluded.';

-- ── [CRITICAL-2] Remove the double-credit from claim_power_slot ──────────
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
  v_block_hash       text := NULL;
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

  -- Combo multiplier per slot (rewards already escalate 25/50/100).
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

  -- v18.3.4 FIX (CRITICAL-2): credit ONCE via the canonical faucet. The
  -- 0123 auto-mine trigger now (post-0130 digest fix) appends the
  -- mining_blocks row for THIS credit automatically. The previous explicit
  -- mine_block() call credited a SECOND time on (v_reward * v_total_mult)
  -- AND wrote a duplicate block — that is the double-credit / double-block
  -- this migration removes. mine_block() stays defined but off the hot path.
  v_new_balance := credit_coins(p_user_id, v_reward, 'mission_reward', NULL);

  -- Retained for response-shape backward-compat; block_hash is now produced
  -- by the trigger, not returned inline.
  v_block_hash := NULL;
  v_cycle_ref  := 'power_' || to_char(v_cycle_started, 'YYYYMMDD"T"HH24MI') || '_s' || (v_slot_index - 1)::text;

  -- Cycle complete → bonus + badge
  IF v_cycle_complete THEN
    -- Bonus coins (also auto-mined by the 0123 trigger).
    v_new_balance := credit_coins(p_user_id, v_combo_bonus, 'streak_bonus', NULL);

    BEGIN
      PERFORM earn_badge(p_user_id, 'power_triple');
      v_badge_earned := 'power_triple';
    EXCEPTION WHEN OTHERS THEN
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
  'v18.3.4 - Claim one of 3 daily POWER slots (8h cooldown each). FIX: '
  'single credit_coins faucet (auto-mine trigger appends the block); removed '
  'the double-credit caused by the redundant mine_block() call.';

-- ── [HIGH-3] Close the IDOR on get_mining_dashboard ──────────────────────
CREATE OR REPLACE FUNCTION get_mining_dashboard(p_user_id uuid)
RETURNS jsonb
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  -- v18.3.4 IDOR FIX: a SECURITY DEFINER reading cross-user data must not
  -- trust the caller-supplied p_user_id. Authenticated callers are pinned to
  -- their own auth.uid(); only service_role (auth.uid() IS NULL) may read an
  -- arbitrary p_user_id (cron/backfill). The app passes its own id already.
  SELECT jsonb_build_object(
    'network_boost', (
      SELECT mining_network_boost FROM profiles WHERE id = COALESCE(auth.uid(), p_user_id)
    ),
    'confirmed_referrals', (
      SELECT COUNT(*)::int FROM referrals
      WHERE referrer_id = COALESCE(auth.uid(), p_user_id) AND completed_at IS NOT NULL
    ),
    'current_epoch',           (SELECT current_epoch           FROM v_current_mining_epoch),
    'blocks_to_next_halving',  (SELECT blocks_to_next_halving  FROM v_current_mining_epoch),
    'halving_period',          (SELECT halving_period          FROM v_current_mining_epoch),
    'current_genesis_reward',  (SELECT current_genesis_reward  FROM v_current_mining_epoch),
    'next_genesis_reward',     (SELECT next_genesis_reward     FROM v_current_mining_epoch),
    'total_blocks_mined',      (SELECT total_blocks_mined      FROM v_current_mining_epoch)
  );
$$;

GRANT EXECUTE ON FUNCTION get_mining_dashboard(uuid) TO authenticated, service_role;

COMMENT ON FUNCTION get_mining_dashboard(uuid) IS
  'v18.3.4 — One-shot MyClubCard dashboard. IDOR FIX: pinned to '
  'COALESCE(auth.uid(), p_user_id) so authenticated callers can only read '
  'their own boost + referral count.';

-- ── [MEDIUM-4] Fix derby_current_streak leading-gap + lock down grants ───
CREATE OR REPLACE FUNCTION derby_current_streak(p_user_id uuid, p_up_to date)
RETURNS int
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_streak int := 0;
  r        record;
  -- v18.3.4 FIX: anchor at p_up_to+1 so the FIRST settled row must be
  -- exactly p_up_to (no leading gap). Previously NULL → a stale correct
  -- entry days old reported a false "active" streak in get_my_derby_combo
  -- (called with p_up_to = today-1). Payouts unaffected: settle passes
  -- p_up_to = the just-settled row's own date, which IS the first row.
  v_prev   date := p_up_to + 1;
BEGIN
  FOR r IN
    SELECT derby_date, is_correct
    FROM derby_combo_entries
    WHERE user_id = p_user_id
      AND is_settled = true
      AND derby_date <= p_up_to
    ORDER BY derby_date DESC
  LOOP
    -- Each row must be the immediately preceding day (no gap, incl. the
    -- leading edge at p_up_to).
    IF r.derby_date <> v_prev - 1 THEN
      EXIT; -- gap → chain broken
    END IF;
    IF r.is_correct THEN
      v_streak := v_streak + 1;
      v_prev := r.derby_date;
    ELSE
      EXIT; -- wrong → chain broken
    END IF;
  END LOOP;
  RETURN v_streak;
END;
$$;

REVOKE EXECUTE ON FUNCTION derby_current_streak(uuid, date) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION derby_current_streak(uuid, date) TO authenticated, service_role;

COMMENT ON FUNCTION derby_current_streak(uuid, date) IS
  'v18.3.4 — Consecutive-correct derby streak up to a date. FIX: leading-gap '
  'detection (anchor p_up_to+1). REVOKE PUBLIC + GRANT authenticated/service.';
