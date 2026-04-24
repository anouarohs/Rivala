-- Migration 0050: credit_iap_purchase_v1 RPC
-- Version: 1.0.0
-- Date: 2026-04-24
-- Pass: S70 D.2 (IAP server-side verification)
--
-- Scope: ADDS ONE new RPC. No schema alter, no new tables, no enum change.
--
-- Idempotency is inherited from the existing `purchases.transaction_id text
-- UNIQUE NOT NULL` constraint (migration 0007). A second call with the same
-- (platform, transaction_id) pair returns the previously-credited balance
-- without double-crediting — a hard guarantee at the DB layer, not a check
-- the caller can bypass.
--
-- The RPC is `SECURITY DEFINER`, `service_role`-only — callable only by the
-- verify-receipt Edge Function (which uses the service-role key after
-- validating the user's JWT and verifying the receipt with Apple / Google).

BEGIN;

CREATE OR REPLACE FUNCTION credit_iap_purchase_v1(
  p_user_id        uuid,
  p_product_sku    text,
  p_platform       text,
  p_transaction_id text,
  p_receipt_hash   text DEFAULT NULL
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pack           record;
  v_coins_total    int;
  v_purchase_id    uuid;
  v_balance_after  bigint;
  v_already_done   boolean := false;
BEGIN
  -- Validate platform (CHECK constraint on purchases will also catch it, but
  -- we fail earlier with a cleaner error code that the EF can surface).
  IF p_platform NOT IN ('apple','google','stripe','web') THEN
    RAISE EXCEPTION 'PLATFORM_UNSUPPORTED' USING ERRCODE = 'P0001';
  END IF;

  -- Resolve coin pack. `is_active=true` protects us from accidentally
  -- honouring a legacy SKU that has been retired from the storefront.
  SELECT id, sku, coins, bonus_coins, price_usd
    INTO v_pack
    FROM coin_packs
   WHERE sku = p_product_sku AND is_active = true;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PRODUCT_NOT_FOUND' USING ERRCODE = 'P0002';
  END IF;

  v_coins_total := v_pack.coins + COALESCE(v_pack.bonus_coins, 0);

  -- Idempotency: INSERT INTO purchases with ON CONFLICT on the UNIQUE
  -- (transaction_id) index. If the row already exists AND is completed, we
  -- short-circuit with the balance the user already has. If it exists but is
  -- still `pending` (crash between insert + completion), we continue the
  -- completion path below — the coin_transactions UPSERT is the authoritative
  -- "has the credit actually happened" check.
  INSERT INTO purchases (
    user_id, coin_pack_id, platform, transaction_id, receipt_data, status,
    coins_granted, amount_usd, metadata
  ) VALUES (
    p_user_id, v_pack.id, p_platform, p_transaction_id, p_receipt_hash,
    'pending', v_coins_total, v_pack.price_usd,
    jsonb_build_object(
      'sku', p_product_sku,
      'pack_id', v_pack.id,
      'coins', v_pack.coins,
      'bonus_coins', v_pack.bonus_coins
    )
  )
  ON CONFLICT (transaction_id) DO NOTHING
  RETURNING id INTO v_purchase_id;

  IF v_purchase_id IS NULL THEN
    -- Row already existed. Re-read so we can distinguish "already completed"
    -- from "pending — resume completion".
    SELECT id INTO v_purchase_id
      FROM purchases
     WHERE transaction_id = p_transaction_id AND platform = p_platform;

    IF NOT FOUND THEN
      -- transaction_id collides across platforms (shouldn't happen in
      -- practice — Apple and Google ID-spaces don't overlap — but we fail
      -- loudly rather than silently double-credit).
      RAISE EXCEPTION 'TRANSACTION_ID_COLLISION' USING ERRCODE = 'P0003';
    END IF;

    -- If ANY coin_transactions row already references this purchase_id with
    -- reason=iap_purchase, the credit has already been applied. Return the
    -- current balance without touching anything.
    IF EXISTS (
      SELECT 1 FROM coin_transactions
       WHERE reference_id = v_purchase_id AND reason = 'iap_purchase'
    ) THEN
      SELECT coins_balance INTO v_balance_after
        FROM profiles WHERE id = p_user_id;
      v_already_done := true;

      RETURN json_build_object(
        'already_processed', true,
        'coins_credited',    v_coins_total,
        'balance_after',     v_balance_after,
        'pack', json_build_object(
          'sku',          v_pack.sku,
          'coins',        v_pack.coins,
          'bonus_coins',  v_pack.bonus_coins
        )
      );
    END IF;
    -- Otherwise: a prior attempt inserted the `purchases` row but crashed
    -- before crediting. Fall through to the credit path below — the
    -- reference_id is already set to v_purchase_id, so the ledger row we're
    -- about to write is still uniquely tied to this transaction.
  END IF;

  -- Lock the profile row so concurrent credits against the same user don't
  -- race on coins_balance. (Concurrent credits against *different* users are
  -- fine; this is a per-user lock, not a table lock.)
  PERFORM 1 FROM profiles WHERE id = p_user_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'PROFILE_NOT_FOUND' USING ERRCODE = 'P0004';
  END IF;

  -- Atomic credit: balance update + ledger row in the same implicit
  -- transaction (PL/pgSQL functions run inside the outer transaction).
  UPDATE profiles
     SET coins_balance = coins_balance + v_coins_total,
         updated_at    = now()
   WHERE id = p_user_id
  RETURNING coins_balance INTO v_balance_after;

  INSERT INTO coin_transactions (
    user_id, amount, balance_after, reason, reference_id, metadata
  ) VALUES (
    p_user_id,
    v_coins_total,
    v_balance_after,
    'iap_purchase',
    v_purchase_id,
    jsonb_build_object(
      'platform',       p_platform,
      'transaction_id', p_transaction_id,
      'sku',            p_product_sku,
      'coins',          v_pack.coins,
      'bonus_coins',    v_pack.bonus_coins
    )
  );

  UPDATE purchases
     SET status       = 'completed',
         completed_at = now()
   WHERE id = v_purchase_id;

  RETURN json_build_object(
    'already_processed', false,
    'coins_credited',    v_coins_total,
    'balance_after',     v_balance_after,
    'pack', json_build_object(
      'sku',          v_pack.sku,
      'coins',        v_pack.coins,
      'bonus_coins',  v_pack.bonus_coins
    )
  );
END;
$$;

-- Lock down: only service_role can execute. authenticated / anon CANNOT
-- credit themselves coins by calling this RPC directly — the verify-receipt
-- Edge Function is the only legitimate caller, and it authenticates with the
-- service-role key AFTER validating the user's JWT and the Apple / Google
-- receipt.
REVOKE ALL ON FUNCTION credit_iap_purchase_v1(uuid, text, text, text, text)
  FROM PUBLIC, authenticated, anon;
GRANT EXECUTE ON FUNCTION credit_iap_purchase_v1(uuid, text, text, text, text)
  TO service_role;

COMMIT;
