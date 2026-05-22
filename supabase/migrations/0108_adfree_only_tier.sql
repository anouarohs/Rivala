-- v17 — Ad-Free Only standalone subscription tier (P1-1 from sim2).
--
-- Captures the segment that wants quiet (no ads) but won't pay $9.99 for
-- Premium. Per Adapty 2026 weekly+trial paywall finding (LTV +636%) and
-- Discord Nitro Basic precedent ($2.99 lighter tier). Single SKU
-- rivala.adfree.monthly @ $2.99/mo with 7d trial.
--
-- Schema is intentionally minimal: a single column on profiles tracks
-- the ad-free entitlement window. The is_ad_free helper RPC merges this
-- with the premium status (Premium = also ad-free for free).
--
-- The verify-receipt EF (v17 update) handles the SKU and calls the new
-- credit_adfree_iap_v1 RPC which extends the window.

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS ad_free_until timestamptz;

COMMENT ON COLUMN profiles.ad_free_until IS
  'v17 - Ad-free standalone tier window (rivala.adfree.monthly). NULL = no entitlement.';

-- ── credit_adfree_iap_v1 ───────────────────────────────────────────
-- Called by verify-receipt EF after StoreKit/Play Billing validates the
-- rivala.adfree.monthly SKU. Extends ad_free_until by 30 days from the
-- later of (now, current ad_free_until). Idempotent via the EF's
-- transaction_id idempotency check upstream.
CREATE OR REPLACE FUNCTION credit_adfree_iap_v1(
  p_user_id uuid,
  p_product_sku text,
  p_platform text,
  p_transaction_id text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_now timestamptz := now();
  v_existing timestamptz;
  v_new timestamptz;
BEGIN
  IF p_product_sku <> 'rivala.adfree.monthly' THEN
    RAISE EXCEPTION 'PRODUCT_SKU_NOT_ADFREE';
  END IF;

  SELECT ad_free_until INTO v_existing
    FROM profiles
   WHERE id = p_user_id
   FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'PROFILE_NOT_FOUND'; END IF;

  -- Stack on existing window if still active (renewal before expiry).
  v_new := GREATEST(COALESCE(v_existing, v_now), v_now) + INTERVAL '30 days';

  UPDATE profiles
     SET ad_free_until = v_new,
         updated_at = v_now
   WHERE id = p_user_id;

  RETURN json_build_object(
    'success', true,
    'product_sku', p_product_sku,
    'platform', p_platform,
    'transaction_id', p_transaction_id,
    'ad_free_until', v_new,
    'is_renewal', v_existing IS NOT NULL AND v_existing > v_now
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION credit_adfree_iap_v1(uuid, text, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION credit_adfree_iap_v1(uuid, text, text, text) TO service_role;

-- ── is_ad_free RPC ─────────────────────────────────────────────────
-- Single source-of-truth for ad gating. Returns true when EITHER:
--   - profiles.premium_until > NOW()  (full Premium subscriber), OR
--   - profiles.ad_free_until > NOW()  (standalone ad-free tier).
-- The Flutter client reads this via a Supabase rpc call OR the existing
-- isPremiumProvider remains the master gate; the new column extends it.
CREATE OR REPLACE FUNCTION is_ad_free(p_user_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM profiles
     WHERE id = p_user_id
       AND (
         (premium_until IS NOT NULL AND premium_until > now()) OR
         (ad_free_until IS NOT NULL AND ad_free_until > now())
       )
  );
$$;

REVOKE EXECUTE ON FUNCTION is_ad_free(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION is_ad_free(uuid) TO authenticated, service_role;

COMMENT ON FUNCTION credit_adfree_iap_v1(uuid, text, text, text) IS
  'v17 P1-1 - Extend ad_free_until window after verify-receipt confirms IAP.';
COMMENT ON FUNCTION is_ad_free(uuid) IS
  'v17 P1-1 - True if user is Premium OR has standalone ad-free entitlement.';
