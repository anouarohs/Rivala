-- Migration 0018: Atomic coin debit RPC for predictions
-- Called by submit-prediction Edge Function with service_role key.
-- Uses SELECT FOR UPDATE to prevent double-spend race conditions.

CREATE OR REPLACE FUNCTION debit_coins_for_prediction(
  p_user_id  uuid,
  p_amount   int,
  p_match_id uuid
)
RETURNS bigint   -- returns balance_after
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance       bigint;
  v_balance_after bigint;
BEGIN
  -- Lock the profile row to prevent concurrent debits
  SELECT coins_balance
    INTO v_balance
    FROM profiles
   WHERE id = p_user_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'profile_not_found'
      USING ERRCODE = 'P0001';
  END IF;

  IF v_balance < p_amount THEN
    RAISE EXCEPTION 'insufficient_coins: balance=%, required=%',
      v_balance, p_amount
      USING ERRCODE = 'P0002';
  END IF;

  v_balance_after := v_balance - p_amount;

  UPDATE profiles
     SET coins_balance = v_balance_after,
         updated_at    = now()
   WHERE id = p_user_id;

  RETURN v_balance_after;
END;
$$;

-- Grant execution to service_role only (Edge Function uses service_role key)
REVOKE EXECUTE ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) FROM authenticated;
REVOKE EXECUTE ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) FROM anon;
GRANT  EXECUTE ON FUNCTION debit_coins_for_prediction(uuid, int, uuid) TO service_role;


-- ─── credit_coins (best-effort refund) ───────────────────────────────────────
-- Used by Edge Function to refund on unexpected insert failure.

CREATE OR REPLACE FUNCTION credit_coins(
  p_user_id   uuid,
  p_amount    int,
  p_reason    text,
  p_reference_id uuid
)
RETURNS bigint   -- returns balance_after
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance_after bigint;
BEGIN
  UPDATE profiles
     SET coins_balance = coins_balance + p_amount,
         updated_at    = now()
   WHERE id = p_user_id
  RETURNING coins_balance INTO v_balance_after;

  INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
  VALUES (p_user_id, p_amount, v_balance_after, 'refund', p_reference_id);

  RETURN v_balance_after;
END;
$$;

REVOKE EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) FROM authenticated;
REVOKE EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) FROM anon;
GRANT  EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) TO service_role;


-- ─── Ensure UNIQUE on (user_id, match_id, pick_type) ─────────────────────────
-- One pick per type per match per user. Immutable after creation.

ALTER TABLE predictions
  DROP CONSTRAINT IF EXISTS predictions_user_match_picktype_unique;

ALTER TABLE predictions
  ADD CONSTRAINT predictions_user_match_picktype_unique
  UNIQUE (user_id, match_id, pick_type);

-- Ensure updated_at column exists (for optimistic lock on prediction rows)
ALTER TABLE predictions
  ADD COLUMN IF NOT EXISTS updated_at timestamptz DEFAULT now();
