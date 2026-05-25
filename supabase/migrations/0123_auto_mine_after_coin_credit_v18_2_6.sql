-- ════════════════════════════════════════════════════════════════════════
-- 0123 — Auto-mine every engagement coin credit (v18.2.6)
-- ════════════════════════════════════════════════════════════════════════
-- Closes the v18.1.18 master-map gap: pre-0123, ONLY power_claim wrote
-- to mining_blocks (via 0117_power_mining_v2.sql calling mine_block).
-- Wheel spins, scratch reveals, shootout goals, pick wins, daily bonuses,
-- mission rewards — all credited coins but left ZERO ledger trail. The
-- Match Log screen (v18.2.0) consequently showed only "ENTRAÎNEMENT"
-- entries despite the user playing across all surfaces.
--
-- Fix: AFTER INSERT trigger on coin_transactions that appends a
-- mining_blocks row for every engagement-earned emission. IAP purchases,
-- admin adjustments, and refunds are EXCLUDED so the "engagement-mined"
-- supply stays cleanly separable from "purchased" supply for any future
-- airdrop computation (per 0115 design comment line 304-307).
--
-- Why we INSERT mining_blocks directly here instead of calling mine_block:
-- mine_block internally calls credit_coins(...), which INSERTs a new
-- coin_transactions row. If the trigger called mine_block, that nested
-- INSERT would (a) double-credit the user and (b) re-fire the trigger
-- → infinite recursion. By inserting mining_blocks directly we log the
-- event without touching coin balances — the caller already credited.
--
-- Hash-chain integrity caveat: under concurrent INSERTs two blocks may
-- end up with the same prev_block_hash (race window between SELECT MAX
-- and INSERT). This is acceptable for the v18.2.6 "Match Log alive"
-- objective. Proper serialization (advisory lock) ships if/when the
-- chain is anchored to a real L2 — out of scope here.
--
-- LAW-06: append-only. No edits to 0007 / 0115 / 0117. Trigger and
-- helper function are net-new.
-- ════════════════════════════════════════════════════════════════════════

-- ── _reason_to_action_type — single conversion point ─────────────────
-- Maps coin_tx_reason enum values to the mining action_type wire string
-- that the Match Log UI's _actionToFrench() switch knows how to render.
CREATE OR REPLACE FUNCTION _reason_to_action_type(p_reason text)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE p_reason
    WHEN 'signup_bonus'    THEN 'welcome_bonus'
    WHEN 'daily_login'     THEN 'daily_login'
    WHEN 'prediction_win'  THEN 'pick_win'
    WHEN 'quiz_reward'     THEN 'quiz_completed'
    WHEN 'mission_reward'  THEN 'mission_reward'
    WHEN 'referral_reward' THEN 'referral_referrer'
    WHEN 'streak_bonus'    THEN 'first_win_bonus'
    WHEN 'reaction_boost'  THEN 'mission_reward'
    WHEN 'coin_drop'       THEN 'mission_reward'
    WHEN 'booster_open'    THEN 'mission_reward'
    WHEN 'buy_shield'      THEN 'mission_reward'
    -- Fallback: generic engagement bucket. Better to log under "BLOCK"
    -- than to lose the event entirely.
    ELSE 'mission_reward'
  END;
$$;

COMMENT ON FUNCTION _reason_to_action_type(text) IS
  'v18.2.6 — coin_tx_reason → mining action_type mapping. Used by the '
  'auto-mine trigger and any caller wishing to pre-compute the action '
  'before the credit.';

-- ── trg_auto_mine_after_coin_credit ──────────────────────────────────
CREATE OR REPLACE FUNCTION trg_auto_mine_after_coin_credit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_action_type     text;
  v_genesis_reward  int;
  v_halving_period  int;
  v_height          bigint;
  v_prev_hash       text;
  v_block_hash      text;
  v_payload         text;
  v_current_epoch   int;
BEGIN
  -- ── Skip conditions ────────────────────────────────────────────────

  -- Negative amounts = sinks (spend), not engagement emissions
  IF NEW.amount <= 0 THEN
    RETURN NEW;
  END IF;

  -- IAP / admin / refund / sink reasons are NEVER mined.
  -- Keeps "engagement-mined" supply cleanly separable from purchased.
  IF NEW.reason::text IN (
    'iap_purchase', 'iap_refund', 'admin_adjust', 'pick_refund',
    'pick_stake', 'badge_purchase', 'stand_purchase', 'booster_purchase',
    'pin_purchase', 'cosmetic_purchase', 'follow_upgrade'
  ) THEN
    RETURN NEW;
  END IF;

  -- Idempotency: if a mining_block already references this coin_tx
  -- (e.g. mine_block called by POWER claim already inserted one with
  -- coin_tx_id = NEW.id), skip to avoid duplicate ledger entries.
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

  -- ── Map + insert ───────────────────────────────────────────────────
  v_action_type := _reason_to_action_type(NEW.reason::text);

  -- Reuse 0115 halving constants for consistency.
  v_halving_period := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'mining_halving_period_blocks'),
    1000000
  );

  -- Get last block hash for chain linkage (best-effort under concurrency).
  SELECT block_hash INTO v_prev_hash
    FROM mining_blocks
    ORDER BY block_height DESC
    LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, 'genesis');

  -- block_height auto-increments via the bigserial sequence; we read it
  -- after INSERT for the hash payload below.
  -- The hash payload mirrors mine_block (0115 line 433-441):
  --   sha256(height || user_id || amount || coin_tx_id || prev_hash || now)
  -- We compute height optimistically (last+1) for the hash; if a race
  -- gives a different actual height, the hash is still unique because
  -- coin_tx_id + now are part of the payload.
  SELECT COALESCE(MAX(block_height), 0) + 1 INTO v_height FROM mining_blocks;
  v_current_epoch := (v_height / v_halving_period)::int;

  v_payload := v_height::text
            || ':' || NEW.user_id::text
            || ':' || NEW.amount::text
            || ':' || NEW.id::text
            || ':' || v_prev_hash
            || ':' || extract(epoch from now())::text;
  v_block_hash := encode(digest(v_payload, 'sha256'), 'hex');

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
    -- Defensive: under extreme concurrency the block_hash might collide
    -- (unique constraint on block_hash). We swallow rather than fail the
    -- caller's coin credit — losing one ledger entry is far less bad
    -- than blocking a wheel spin payout.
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
  'v18.2.6 — Trigger: every engagement-coin credit appends a mining_blocks '
  'row. IAP / admin / sinks excluded. Failures are swallowed to never block '
  'the underlying coin emission.';

-- ── Wire the trigger ─────────────────────────────────────────────────
DROP TRIGGER IF EXISTS auto_mine_after_coin_credit ON coin_transactions;
CREATE TRIGGER auto_mine_after_coin_credit
  AFTER INSERT ON coin_transactions
  FOR EACH ROW
  EXECUTE FUNCTION trg_auto_mine_after_coin_credit();

COMMENT ON TRIGGER auto_mine_after_coin_credit ON coin_transactions IS
  'v18.2.6 — Auto-populate the mining_blocks ledger from every engagement '
  'coin credit. Excludes IAP / admin / sinks (see trigger body).';

-- ── Verification: backfill is OPT-IN, not automatic ──────────────────
-- We do NOT backfill historical coin_transactions into mining_blocks at
-- migration apply time because (a) it would lock the table under heavy
-- load and (b) the Match Log "TON CLUB · SAISON EN COURS" framing
-- implies a current-season window, not full history.
--
-- If you want to seed the ledger from history later:
--   INSERT INTO mining_blocks (...)
--   SELECT ... FROM coin_transactions
--   WHERE amount > 0 AND reason::text NOT IN (...)
--     AND NOT EXISTS (SELECT 1 FROM mining_blocks WHERE coin_tx_id = ct.id)
--   ORDER BY created_at;
-- Run during a maintenance window.
