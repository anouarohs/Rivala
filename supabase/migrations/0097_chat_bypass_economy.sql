-- v16 CDC-016 / PRC-009 — Chat bypass economy hooks.
--
-- 1. Extends coin_tx_reason enum with 'chat_bypass' and 'chat_bypass_refund'
--    so the existing credit_coins / coin_transactions ledger can record
--    bypass purchases without changing call shape.
--
-- 2. Adds debit_coins() generic RPC mirroring credit_coins() shape, used by
--    the chat-bypass-purchase EF and any future feature spending R-Coins
--    outside of prediction stakes (which keep their own debit_coins_for_prediction
--    with FOR UPDATE row-lock).

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'chat_bypass';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'chat_bypass_refund';
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ──────────────────────────────────────────────────────────────────────
-- Generic debit_coins(p_user_id, p_amount, p_reason, p_reference_id)
--
-- Atomic debit using SELECT FOR UPDATE to prevent double-spend. Returns
-- the new balance, or raises 'insufficient_balance' when the account
-- can't cover the requested amount. Caller's job to translate that to
-- INSUFFICIENT_COINS HTTP error.
--
-- This is intentionally narrower than debit_coins_for_prediction (which
-- couples coin debit + booster cost in a single transaction). For
-- generic spends (chat bypass, stand pack non-IAP, future), use this.
-- ──────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION debit_coins(
  p_user_id      uuid,
  p_amount       int,
  p_reason       text,
  p_reference_id uuid
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance_before bigint;
  v_balance_after  bigint;
BEGIN
  IF p_amount IS NULL OR p_amount <= 0 THEN
    RAISE EXCEPTION 'invalid_amount';
  END IF;

  -- FOR UPDATE locks the row until commit, blocking concurrent debits.
  SELECT coins_balance INTO v_balance_before
  FROM profiles
  WHERE id = p_user_id
  FOR UPDATE;

  IF v_balance_before IS NULL THEN
    RAISE EXCEPTION 'profile_not_found';
  END IF;

  IF v_balance_before < p_amount THEN
    RAISE EXCEPTION 'insufficient_balance';
  END IF;

  v_balance_after := v_balance_before - p_amount;

  UPDATE profiles
     SET coins_balance = v_balance_after,
         updated_at    = now()
   WHERE id = p_user_id;

  INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
  VALUES (p_user_id, -p_amount, v_balance_after, p_reason::coin_tx_reason, p_reference_id);

  RETURN v_balance_after;
END;
$$;

REVOKE EXECUTE ON FUNCTION debit_coins(uuid, int, text, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION debit_coins(uuid, int, text, uuid) FROM authenticated;
REVOKE EXECUTE ON FUNCTION debit_coins(uuid, int, text, uuid) FROM anon;
GRANT  EXECUTE ON FUNCTION debit_coins(uuid, int, text, uuid) TO service_role;

COMMENT ON FUNCTION debit_coins(uuid, int, text, uuid) IS
  'v16 CDC-016 - Generic atomic R-Coin debit (FOR UPDATE). Service-role only.';
