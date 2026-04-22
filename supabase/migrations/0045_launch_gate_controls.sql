-- Migration 0045: Launch Gate Hardening

-- 1. Configuration des verrous système
INSERT INTO feature_flags (key, value, description) VALUES
('min_app_version', '"1.0.0"', 'Version minimale de l''application pour accès aux services'),
('maintenance_mode', 'false', 'Active l''écran de maintenance global'),
('trading_rate_limit_seconds', '5', 'Secondes de cooldown entre deux trades (achat/vente)')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- 2. Table de tracking des rate limits (générique)
CREATE TABLE IF NOT EXISTS rate_limit_hits (
    user_id uuid NOT NULL,
    action_key text NOT NULL,
    last_hit_at timestamptz DEFAULT now(),
    PRIMARY KEY (user_id, action_key)
);

-- 3. Fonction de vérification du rate limit
CREATE OR REPLACE FUNCTION check_rate_limit(p_user_id uuid, p_key text, p_seconds int)
RETURNS boolean AS $$
DECLARE
    v_last_hit timestamptz;
BEGIN
    SELECT last_hit_at INTO v_last_hit FROM rate_limit_hits 
    WHERE user_id = p_user_id AND action_key = p_key;

    IF v_last_hit IS NOT NULL AND v_last_hit > now() - (p_seconds || ' seconds')::interval THEN
        RETURN false;
    END IF;

    INSERT INTO rate_limit_hits (user_id, action_key, last_hit_at)
    VALUES (p_user_id, p_key, now())
    ON CONFLICT (user_id, action_key) DO UPDATE SET last_hit_at = now();

    RETURN true;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. Application du Rate Limiting aux RPC critiques

-- Durcissement buy_match_shares
CREATE OR REPLACE FUNCTION buy_match_shares(
    p_match_id uuid,
    p_outcome text,
    p_coins_to_invest int
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_current_coins bigint;
    v_odds numeric;
    v_price numeric;
    v_shares numeric;
    v_match_status text;
    v_rl_seconds int;
BEGIN
    -- Rate Limit check
    SELECT value::int INTO v_rl_seconds FROM feature_flags WHERE key = 'trading_rate_limit_seconds';
    IF NOT check_rate_limit(v_user_id, 'trading_action', COALESCE(v_rl_seconds, 5)) THEN
        RAISE EXCEPTION 'Too many transactions. Please wait a few seconds.';
    END IF;

    -- 1. Verif match status
    SELECT status, (metadata->'odds'->>p_outcome)::numeric INTO v_match_status, v_odds 
    FROM matches WHERE id = p_match_id;
    
    IF v_match_status <> 'scheduled' THEN RAISE EXCEPTION 'Match already started or invalid'; END IF;
    IF v_odds IS NULL OR v_odds = 0 THEN RAISE EXCEPTION 'Market not available for this outcome'; END IF;

    -- 2. Calculate Price (Price = 100 / Odds)
    v_price := 100 / v_odds;
    v_shares := p_coins_to_invest / v_price;

    -- 3. Debit Coins
    UPDATE profiles SET coins_balance = coins_balance - p_coins_to_invest 
    WHERE id = v_user_id AND coins_balance >= p_coins_to_invest
    RETURNING coins_balance INTO v_current_coins;

    IF NOT FOUND THEN RAISE EXCEPTION 'Insufficient coins'; END IF;

    -- 4. Log & Open Position
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, -p_coins_to_invest, v_current_coins, 'trading_buy', p_match_id);

    INSERT INTO match_positions (user_id, match_id, outcome, shares_count, avg_buy_price)
    VALUES (v_user_id, p_match_id, p_outcome, v_shares, v_price)
    ON CONFLICT (user_id, match_id, outcome, is_closed) WHERE NOT is_closed
    DO UPDATE SET 
        avg_buy_price = (match_positions.shares_count * match_positions.avg_buy_price + EXCLUDED.shares_count * EXCLUDED.avg_buy_price) / (match_positions.shares_count + EXCLUDED.shares_count),
        shares_count = match_positions.shares_count + EXCLUDED.shares_count;

    RETURN json_build_object('success', true, 'new_balance', v_current_coins);
END;
$$;

-- Durcissement sell_match_shares
CREATE OR REPLACE FUNCTION sell_match_shares(p_position_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_current_coins bigint;
    v_shares numeric;
    v_match_id uuid;
    v_outcome text;
    v_odds numeric;
    v_market_price numeric;
    v_net_payout numeric;
    v_rl_seconds int;
BEGIN
    -- Rate Limit check
    SELECT value::int INTO v_rl_seconds FROM feature_flags WHERE key = 'trading_rate_limit_seconds';
    IF NOT check_rate_limit(v_user_id, 'trading_action', COALESCE(v_rl_seconds, 5)) THEN
        RAISE EXCEPTION 'Too many transactions. Please wait a few seconds.';
    END IF;

    -- Position details
    SELECT shares_count, match_id, outcome INTO v_shares, v_match_id, v_outcome
    FROM match_positions WHERE id = p_position_id AND user_id = v_user_id AND is_closed = false;

    IF NOT FOUND THEN RAISE EXCEPTION 'Position not found'; END IF;

    -- Get market price
    SELECT (metadata->'odds'->>v_outcome)::numeric INTO v_odds FROM matches WHERE id = v_match_id;
    IF v_odds IS NULL OR v_odds = 0 THEN RAISE EXCEPTION 'Market closed'; END IF;
    
    v_market_price := 100 / v_odds;
    -- Note: Simplifying logic here, reusing original fee logic if needed or direct net here
    v_net_payout := (v_shares * v_market_price) * 0.98; -- Apply 2% tax directly for security robustness

    -- Settlement
    UPDATE profiles
       SET coins_balance = coins_balance + floor(v_net_payout)
     WHERE id = v_user_id
    RETURNING coins_balance INTO v_current_coins;
    UPDATE match_positions SET is_closed = true, closed_at = now(), closing_price = v_market_price WHERE id = p_position_id;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, floor(v_net_payout), v_current_coins, 'trading_sell', v_match_id);

    RETURN json_build_object('success', true, 'net_payout', floor(v_net_payout), 'new_balance', v_current_coins);
END;
$$;
