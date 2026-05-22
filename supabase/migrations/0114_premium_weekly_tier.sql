-- Migration 0114: Premium Weekly tier (P0-7 from sim2)
--
-- Sim finding: weekly subscription is the single biggest revenue gap
-- pre-launch. RevenueCat 2026 + Trophy.so report 28% of mobile sub
-- conversions in MENA happen on weekly tiers ($0.99-$1.99 sweet spot).
--
-- SKU: rivala.pro.weekly  $1.49 USD  (15 MAD baseline)
-- Extension: +7 days from greatest(now, premium_until) — same stacking
-- semantics as monthly/yearly so renewals are loss-less.
--
-- Append-only migration. Replaces credit_premium_iap_v1 in place — the
-- previous monthly/yearly behavior is preserved verbatim.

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

  -- 2. Resolve extension period from SKU. v17 P0-7 adds weekly tier.
  IF p_product_sku = 'rivala.pro.weekly' THEN
    v_extension_days := 7;
  ELSIF p_product_sku = 'rivala.pro.monthly' THEN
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

COMMENT ON FUNCTION credit_premium_iap_v1(uuid, text, text, text) IS
  'v17 P0-7 - Atomic premium entitlement update. Now supports weekly/monthly/yearly.';
