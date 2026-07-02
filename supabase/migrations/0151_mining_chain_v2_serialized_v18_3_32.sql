-- ════════════════════════════════════════════════════════════════════════
-- 0151 — B9: mining chain v2 — serialized, canonical, no silent drops
--        (v18.3.32, executes the approved RIVALA_S98_B9_CHAIN_PLAN)
-- ════════════════════════════════════════════════════════════════════════
-- Founder GO received on the S98 plan (design §2 + genesis-2 checkpoint §3).
--
-- FACTS (verified): mine_block() is DEAD since 0130 removed its call from
-- claim_power_slot (no EF/app caller) → the 0123 auto-mine trigger is the ONLY
-- live writer. So the "single writer" goal reduces to fixing the trigger path
-- + revoking the dead function.
--
-- V2 PATH (behind the mining_chain_v2 flag, default OFF = instant rollback):
--   * pg_advisory_xact_lock serializes the chain link (a chain is serial by
--     nature; the lock is held only for one tiny INSERT+UPDATE).
--   * canonical, DETERMINISTIC payload (no timestamp):
--       sha256(height:user_id:amount:coin_tx_id:prev_hash:epoch)
--     → any verifier can recompute the whole v2 chain. Heights may have gaps
--     (serial skips on rollback); verification walks rows in height order and
--     checks prev_block_hash linkage, so gaps are harmless.
--   * INSERT lets the sequence assign block_height (rollback-safe), RETURNING
--     it; the hash is then computed from the ACTUAL height and set in the
--     same transaction (invisible until commit — the row is born complete).
--   * NO silent drops: any failure inserts a mining_block_failures row
--     (repairable + alertable) instead of a NOTICE lost in the logs. The
--     caller's coin credit is still never blocked.
--
-- HISTORY (genesis-2 checkpoint, per the approved plan): pre-v2 rows are NOT
-- rewritten (LAW-23). coin_transactions stays the airdrop source of truth for
-- the pre-v2 era (reconciled by the 0143 drift views); the chain is
-- authoritative from the v2 activation height onward.
-- ════════════════════════════════════════════════════════════════════════

-- ── rollback flag (OFF until staged activation) ──────────────────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('mining_chain_v2', 'false',
   'v18.3.32 B9: serialized+canonical mining chain writer. OFF = legacy 0123 path.')
ON CONFLICT (key) DO NOTHING;

-- ── failures table (no more silent drops) ────────────────────────────────
CREATE TABLE IF NOT EXISTS mining_block_failures (
  id          bigserial PRIMARY KEY,
  coin_tx_id  uuid,
  user_id     uuid,
  amount      bigint,
  error_text  text NOT NULL,
  failed_at   timestamptz NOT NULL DEFAULT now(),
  repaired_at timestamptz
);

ALTER TABLE mining_block_failures ENABLE ROW LEVEL SECURITY;
-- Ops-only surface: no client policies (service_role bypasses RLS).
REVOKE ALL ON mining_block_failures FROM anon, authenticated;

COMMENT ON TABLE mining_block_failures IS
  'v18.3.32 B9 — every failed ledger append lands here (was: silent NOTICE). '
  'repaired_at set by the (future) repair job once re-minted.';

-- ── the serialized v2 writer ─────────────────────────────────────────────
CREATE OR REPLACE FUNCTION append_mining_block_v2(
  p_user_id    uuid,
  p_action     text,
  p_action_ref text,
  p_amount     bigint,
  p_coin_tx_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_prev_hash      text;
  v_height         bigint;
  v_halving_period int;
  v_epoch          int;
  v_payload        text;
BEGIN
  -- Serialize the chain link for this transaction.
  PERFORM pg_advisory_xact_lock(hashtext('rivala_mining_chain'));

  SELECT block_hash INTO v_prev_hash
    FROM mining_blocks ORDER BY block_height DESC LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, 'genesis');

  v_halving_period := COALESCE(
    (SELECT (value::text)::int FROM feature_flags
      WHERE key = 'mining_halving_period_blocks'), 1000000);

  -- Let the sequence assign the height (rollback-safe), then finalize the
  -- hash from the ACTUAL height inside the same transaction.
  INSERT INTO mining_blocks (
    block_hash, prev_block_hash, user_id, action_type, action_ref,
    reward_coins, multiplier, halving_epoch, nonce, coin_tx_id
  ) VALUES (
    'pending:' || gen_random_uuid()::text,  -- placeholder, unique
    v_prev_hash, p_user_id, p_action, p_action_ref,
    p_amount, 1.0, 0, gen_random_uuid()::text, p_coin_tx_id
  )
  RETURNING block_height INTO v_height;

  v_epoch := (v_height / v_halving_period)::int;
  v_payload := v_height::text
            || ':' || p_user_id::text
            || ':' || p_amount::text
            || ':' || COALESCE(p_coin_tx_id::text, 'none')
            || ':' || v_prev_hash
            || ':' || v_epoch::text;

  UPDATE mining_blocks
     SET block_hash    = encode(extensions.digest(v_payload, 'sha256'), 'hex'),
         halving_epoch = v_epoch
   WHERE block_height = v_height;
END;
$$;

REVOKE EXECUTE ON FUNCTION append_mining_block_v2(uuid, text, text, bigint, uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION append_mining_block_v2(uuid, text, text, bigint, uuid) TO service_role;

COMMENT ON FUNCTION append_mining_block_v2(uuid, text, text, bigint, uuid) IS
  'v18.3.32 B9 — THE single chain writer: advisory-lock serialized, canonical '
  'deterministic payload sha256(height:user:amount:coin_tx:prev:epoch).';

-- ── trigger v3: flag-branched (v2 writer vs legacy body), failures logged ─
CREATE OR REPLACE FUNCTION trg_auto_mine_after_coin_credit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_action_type     text;
  v_use_v2          boolean;
  -- legacy-path locals (0123 body kept verbatim for instant rollback)
  v_halving_period  int;
  v_height          bigint;
  v_prev_hash       text;
  v_block_hash      text;
  v_payload         text;
  v_current_epoch   int;
BEGIN
  -- ── Skip conditions (identical to 0123) ────────────────────────────────
  IF NEW.amount <= 0 THEN
    RETURN NEW;
  END IF;

  IF NEW.reason::text IN (
    'iap_purchase', 'iap_refund', 'admin_adjust', 'pick_refund',
    'pick_stake', 'badge_purchase', 'stand_purchase', 'booster_purchase',
    'pin_purchase', 'cosmetic_purchase', 'follow_upgrade',
    'chat_bypass_refund'   -- v18.3.4: a refund, not engagement — skip.
  ) THEN
    RETURN NEW;
  END IF;

  IF EXISTS (SELECT 1 FROM mining_blocks WHERE coin_tx_id = NEW.id) THEN
    RETURN NEW;
  END IF;

  IF NOT COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'mining_enabled'),
    true
  ) THEN
    RETURN NEW;
  END IF;

  v_action_type := _reason_to_action_type(NEW.reason::text);

  v_use_v2 := COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'mining_chain_v2'),
    false
  );

  IF v_use_v2 THEN
    -- ── V2: serialized canonical writer; failures LOGGED, never silent ────
    BEGIN
      PERFORM append_mining_block_v2(
        NEW.user_id, v_action_type, NEW.reference_id::text, NEW.amount, NEW.id
      );
    EXCEPTION WHEN OTHERS THEN
      BEGIN
        INSERT INTO mining_block_failures (coin_tx_id, user_id, amount, error_text)
        VALUES (NEW.id, NEW.user_id, NEW.amount, SQLERRM);
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'auto_mine v2: failure-log failed for coin_tx %: %', NEW.id, SQLERRM;
      END;
    END;
    RETURN NEW;
  END IF;

  -- ── LEGACY path (0123 body verbatim) — active while the flag is OFF ─────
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
  'v18.3.32 B9 — flag-branched: mining_chain_v2 ON → serialized canonical '
  'writer + failure log; OFF → 0123 legacy body verbatim (instant rollback).';

-- ── hygiene: revoke the dead mine_block (no caller since 0130) ───────────
REVOKE EXECUTE ON FUNCTION mine_block(uuid, text, text, int, numeric)
  FROM PUBLIC, authenticated, anon, service_role;

COMMENT ON FUNCTION mine_block(uuid, text, text, int, numeric) IS
  'v18.3.32 B9 — DEAD (call removed from claim_power_slot in 0130). Revoked; '
  'the auto-mine trigger is the single chain writer.';
