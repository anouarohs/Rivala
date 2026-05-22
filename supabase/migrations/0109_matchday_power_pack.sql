-- v17 P1-3 — Match-Day Power Pack (Live-Time Offer for marquee matches).
--
-- $1.99 consumable IAP shown 30min before kickoff on flagged "marquee"
-- matches (Maroc-Brésil, derbies, knockout games). Single SKU
-- rivala.matchday.power_pack.
--
-- Pack contents (flat, non-RNG per Apple 5.3.4):
--   - 200 R-Coins
--   - 1× free amplification 6h (existing 0062 amplify_pick mechanic)
--   - 1× live pick boost (1.5x reward on next live pick)
--
-- The "marquee" flag lives on matches.is_marquee (added here). The
-- web companion / Flutter UI checks profiles.country_code + match
-- league + match.is_marquee to decide whether to surface the LTO.
-- Window: T-30min to T-0 of kickoff. Single purchase per user per
-- match (idempotent via match_power_pack_purchases).

-- ── 1. Marquee flag on matches ─────────────────────────────────────
ALTER TABLE matches
  ADD COLUMN IF NOT EXISTS is_marquee boolean NOT NULL DEFAULT false;

CREATE INDEX IF NOT EXISTS idx_matches_marquee_kickoff
  ON matches (kickoff_at)
  WHERE is_marquee = true;

COMMENT ON COLUMN matches.is_marquee IS
  'v17 - Marquee match flag (derbies / KO / Maroc games). Triggers Match-Day Power Pack LTO offer.';

-- ── 2. Receipts ledger ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS match_power_pack_purchases (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         uuid NOT NULL REFERENCES profiles ON DELETE CASCADE,
  match_id        uuid NOT NULL REFERENCES matches ON DELETE CASCADE,
  iap_tx_id       text NOT NULL,
  platform        text NOT NULL CHECK (platform IN ('ios','android','web')),
  coins_credited  int NOT NULL DEFAULT 200,
  amp_token_used  boolean NOT NULL DEFAULT false,
  boost_used      boolean NOT NULL DEFAULT false,
  purchased_at    timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT match_pp_unique UNIQUE(user_id, match_id)
);

CREATE INDEX IF NOT EXISTS idx_match_pp_user
  ON match_power_pack_purchases (user_id, purchased_at DESC);

ALTER TABLE match_power_pack_purchases ENABLE ROW LEVEL SECURITY;

CREATE POLICY "match_pp_select_own"
  ON match_power_pack_purchases
  FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

-- Writes via service_role only (verify-receipt EF).

COMMENT ON TABLE match_power_pack_purchases IS
  'v17 P1-3 - Match-Day Power Pack purchase ledger. UNIQUE per (user, match) for idempotency.';

-- ── 3. credit_match_power_pack_v1 RPC ──────────────────────────────
-- Called by verify-receipt EF after StoreKit/Play validates the LTO
-- purchase. Atomic: credits 200 R-Coins via credit_coins, marks the
-- ledger row, and returns the 2 unspent tokens (amp + boost) for the
-- client to consume. Idempotent via UNIQUE constraint above.
CREATE OR REPLACE FUNCTION credit_match_power_pack_v1(
  p_user_id uuid,
  p_match_id uuid,
  p_iap_tx_id text,
  p_platform text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_existing record;
  v_balance bigint;
BEGIN
  IF p_platform NOT IN ('ios','android','web') THEN
    RAISE EXCEPTION 'PLATFORM_UNSUPPORTED';
  END IF;

  -- Idempotency: same (user, match) returns the existing receipt.
  SELECT * INTO v_existing
    FROM match_power_pack_purchases
   WHERE user_id = p_user_id AND match_id = p_match_id;

  IF v_existing IS NOT NULL THEN
    RETURN json_build_object(
      'success', true,
      'already_purchased', true,
      'coins_credited', v_existing.coins_credited,
      'amp_token_used', v_existing.amp_token_used,
      'boost_used', v_existing.boost_used,
      'iap_tx_id', v_existing.iap_tx_id
    );
  END IF;

  -- Validate match exists.
  PERFORM 1 FROM matches WHERE id = p_match_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'MATCH_NOT_FOUND'; END IF;

  -- Credit 200 R-Coins via canonical RPC.
  v_balance := credit_coins(p_user_id, 200, 'iap_purchase', p_match_id);

  INSERT INTO match_power_pack_purchases (
    user_id, match_id, iap_tx_id, platform, coins_credited
  ) VALUES (
    p_user_id, p_match_id, p_iap_tx_id, p_platform, 200
  );

  RETURN json_build_object(
    'success', true,
    'already_purchased', false,
    'coins_credited', 200,
    'new_balance', v_balance,
    'amp_token_available', true,
    'boost_token_available', true
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION credit_match_power_pack_v1(uuid, uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION credit_match_power_pack_v1(uuid, uuid, text, text) TO service_role;

COMMENT ON FUNCTION credit_match_power_pack_v1(uuid, uuid, text, text) IS
  'v17 P1-3 - Atomic credit for Match-Day Power Pack LTO. Idempotent on (user_id, match_id).';

-- ── 4. consume_match_power_pack_token RPC ──────────────────────────
-- Called by Flutter when user uses one of the 2 tokens (amp / boost).
-- Marks the corresponding flag on the receipt to prevent double-use.
CREATE OR REPLACE FUNCTION consume_match_power_pack_token(
  p_user_id uuid,
  p_match_id uuid,
  p_token text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_state record;
BEGIN
  IF p_token NOT IN ('amp','boost') THEN
    RAISE EXCEPTION 'INVALID_TOKEN';
  END IF;

  SELECT * INTO v_state
    FROM match_power_pack_purchases
   WHERE user_id = p_user_id AND match_id = p_match_id
     FOR UPDATE;
  IF v_state IS NULL THEN RAISE EXCEPTION 'NOT_PURCHASED'; END IF;

  IF p_token = 'amp' THEN
    IF v_state.amp_token_used THEN RAISE EXCEPTION 'ALREADY_USED:amp'; END IF;
    UPDATE match_power_pack_purchases
       SET amp_token_used = true
     WHERE id = v_state.id;
  ELSE
    IF v_state.boost_used THEN RAISE EXCEPTION 'ALREADY_USED:boost'; END IF;
    UPDATE match_power_pack_purchases
       SET boost_used = true
     WHERE id = v_state.id;
  END IF;

  RETURN json_build_object('success', true, 'token', p_token);
END;
$$;

REVOKE EXECUTE ON FUNCTION consume_match_power_pack_token(uuid, uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION consume_match_power_pack_token(uuid, uuid, text) TO authenticated, service_role;

COMMENT ON FUNCTION consume_match_power_pack_token(uuid, uuid, text) IS
  'v17 P1-3 - Marks one of the 2 LTO tokens as used. Anti-double-spend via FOR UPDATE.';
