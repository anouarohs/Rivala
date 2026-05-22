-- v15.D4.010 - Server-side premium entitlement for IAP subscriptions.
--
-- New SECURITY DEFINER RPC credit_premium_iap_v1 invoked by the
-- verify-receipt EF when the verified product_id is a premium SKU
-- (rivala.pro.monthly | rivala.pro.yearly).
--
-- Atomically:
--   1. Computes valid_until based on plan (monthly = +30d, yearly = +365d).
--      Extends from current premium_until if already active (avoids users
--      losing remaining time on renewal).
--   2. UPDATEs profiles.premium_until.
--   3. INSERTs user_subscriptions row (history audit trail).
--   4. Idempotent: re-call with same transaction_id returns
--      already_processed=true without re-extending.
--
-- The verify-receipt EF passes the verified transaction_id from the
-- store, so duplicate webhook calls / client retries are deduped here.

ALTER TABLE user_subscriptions
  ADD COLUMN IF NOT EXISTS transaction_id text,
  ADD COLUMN IF NOT EXISTS platform       text,
  ADD COLUMN IF NOT EXISTS plan           text;

-- LAW-06 self-heal: 0074 declared subscription_type NOT NULL but
-- credit_premium_iap_v1 (this file) and credit_premium_iap_v2 (0114)
-- only insert `plan`. Drop the NOT NULL so legacy column stays for
-- backwards reads while `plan` becomes the source of truth.
ALTER TABLE user_subscriptions
  ALTER COLUMN subscription_type DROP NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS uq_user_subscriptions_transaction
  ON user_subscriptions (transaction_id)
  WHERE transaction_id IS NOT NULL;

CREATE OR REPLACE FUNCTION credit_premium_iap_v1(
  p_user_id        uuid,
  p_product_sku    text,
  p_platform       text,
  p_transaction_id text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_existing       uuid;
  v_now            timestamptz := now();
  v_extension_days int;
  v_valid_until    timestamptz;
  v_current_until  timestamptz;
BEGIN
  -- 1. Idempotency check.
  SELECT id INTO v_existing
    FROM user_subscriptions
    WHERE transaction_id = p_transaction_id;

  IF v_existing IS NOT NULL THEN
    SELECT premium_until INTO v_current_until
      FROM profiles WHERE id = p_user_id;
    RETURN jsonb_build_object(
      'already_processed', true,
      'premium_until', v_current_until
    );
  END IF;

  -- 2. Resolve extension period from SKU.
  IF p_product_sku = 'rivala.pro.monthly' THEN
    v_extension_days := 30;
  ELSIF p_product_sku = 'rivala.pro.yearly' THEN
    v_extension_days := 365;
  ELSE
    RAISE EXCEPTION 'PRODUCT_SKU_NOT_PREMIUM';
  END IF;

  -- 3. Compute new premium_until (extend if already active).
  SELECT GREATEST(COALESCE(premium_until, v_now), v_now)
    INTO v_valid_until
    FROM profiles
    WHERE id = p_user_id;

  IF v_valid_until IS NULL THEN
    RAISE EXCEPTION 'PROFILE_NOT_FOUND';
  END IF;

  v_valid_until := v_valid_until + (v_extension_days || ' days')::interval;

  -- 4. UPDATE profiles.
  UPDATE profiles
    SET premium_until = v_valid_until
    WHERE id = p_user_id;

  -- 5. INSERT subscription audit row.
  INSERT INTO user_subscriptions (
    user_id, plan, valid_until, transaction_id, platform
  ) VALUES (
    p_user_id, p_product_sku, v_valid_until, p_transaction_id, p_platform
  );

  RETURN jsonb_build_object(
    'already_processed', false,
    'premium_until', v_valid_until,
    'plan', p_product_sku
  );
END;
$$;

REVOKE ALL ON FUNCTION credit_premium_iap_v1(uuid, text, text, text)
  FROM anon, authenticated;

COMMENT ON FUNCTION credit_premium_iap_v1(uuid, text, text, text) IS
  'D4.010 - Atomic premium entitlement update from verified IAP receipt.';
