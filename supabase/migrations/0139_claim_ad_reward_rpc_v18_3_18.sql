-- ════════════════════════════════════════════════════════════════════════
-- 0139 — claim_ad_reward RPC: the rewarded-ad revenue loop (B6, v18.3.18)
-- ════════════════════════════════════════════════════════════════════════
-- S94 found 0136 was FLAGS-ONLY: no server crediting + no cap enforcement for
-- the "▶ watch ad → +coins" loop — the founder's revenue engine had no backend.
-- This ships it: a per-UTC-day counter table + a secure RPC that credits
-- ad_reward_coins_base (25) and enforces ad_reward_daily_cap (8) server-side.
--
-- Ads gate the FARMING loop only — never predictions/tipster (the skill core).
-- The reward mints into the mining_blocks ledger under a dedicated 'ad_reward'
-- reason (separable ad-minted supply for the future airdrop).
--
-- HONEST SCOPE: this is the client-callable version, capped at N/day so a
-- faked call can mint at most cap×base coins/day (no ad shown = no revenue, but
-- coin exposure is bounded). The airtight version is **AdMob SSV** (the ad
-- network POSTs a signed callback to an Edge Function which verifies + credits)
-- — Phase-2 hardening; until then, ad_reward supply should be treated as
-- "unverified" by the airdrop snapshot (B9).
-- LAW-23 append-only. Enum add is additive (used only at runtime, not in this tx).
-- ════════════════════════════════════════════════════════════════════════

ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'ad_reward';

-- ── per-day counter (server-authoritative cap) ───────────────────────────
CREATE TABLE IF NOT EXISTS ad_reward_claims (
  user_id    uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  claimed_on date NOT NULL DEFAULT (now() AT TIME ZONE 'UTC')::date,
  count      int  NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, claimed_on)
);

ALTER TABLE ad_reward_claims ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "ad_reward_claims_select_own" ON ad_reward_claims;
CREATE POLICY "ad_reward_claims_select_own" ON ad_reward_claims
  FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

-- Only the SECURITY DEFINER RPC writes this table.
REVOKE INSERT, UPDATE, DELETE ON ad_reward_claims FROM authenticated, anon;

COMMENT ON TABLE ad_reward_claims IS
  'v18.3.18 — per-UTC-day rewarded-ad claim counter. Enforces ad_reward_daily_cap.';

-- ── the RPC ──────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION claim_ad_reward()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid   uuid := auth.uid();
  v_today date := (now() AT TIME ZONE 'UTC')::date;
  v_cap   int;
  v_base  int;
  v_count int;
  v_new_balance bigint;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AD_NOT_AUTHENTICATED';
  END IF;

  v_cap  := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key = 'ad_reward_daily_cap'), 8);
  v_base := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key = 'ad_reward_coins_base'), 25);

  -- Atomic upsert-increment of today's counter (the PK row is locked on
  -- conflict, so concurrent claims serialize correctly).
  INSERT INTO ad_reward_claims (user_id, claimed_on, count)
  VALUES (v_uid, v_today, 1)
  ON CONFLICT (user_id, claimed_on)
    DO UPDATE SET count = ad_reward_claims.count + 1, updated_at = now()
  RETURNING count INTO v_count;

  IF v_count > v_cap THEN
    -- Over cap → undo the increment, reject.
    UPDATE ad_reward_claims
       SET count = count - 1
     WHERE user_id = v_uid AND claimed_on = v_today;
    RAISE EXCEPTION 'AD_DAILY_CAP_REACHED:%', v_cap;
  END IF;

  v_new_balance := credit_coins(v_uid, v_base, 'ad_reward', NULL);

  RETURN jsonb_build_object(
    'success', true,
    'amount', v_base,
    'new_balance', v_new_balance,
    'claimed_today', v_count,
    'daily_cap', v_cap,
    'remaining', GREATEST(0, v_cap - v_count)
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION claim_ad_reward() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION claim_ad_reward() TO authenticated;

COMMENT ON FUNCTION claim_ad_reward() IS
  'v18.3.18 B6 — credits ad_reward_coins_base for a watched rewarded ad, '
  'server-capped at ad_reward_daily_cap/day. Client-callable MVP; harden with '
  'AdMob SSV before counting ad_reward supply toward any airdrop.';
