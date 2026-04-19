-- Migration 0042 : Match Trading Infrastructure
-- P63 Match Marketplace & Trading

-- 1. Feature Flag
INSERT INTO feature_flags (key, value, description) VALUES
('match_trading_enabled', 'false', 'Active le marketplace de trading sur les matchs'),
('trading_fee_percent', '2', 'Pourcent de commission de l''Arène sur les ventes de parts')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- 2. Table des positions de trading
CREATE TABLE IF NOT EXISTS match_positions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    match_id uuid NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
    outcome text NOT NULL CHECK (outcome IN ('home', 'draw', 'away')),
    shares_count numeric(20,4) NOT NULL CHECK (shares_count > 0),
    avg_buy_price numeric(10,2) NOT NULL, -- Prix payé par part (en Coins)
    purchased_at timestamptz DEFAULT now(),
    is_closed boolean DEFAULT false,
    closed_at timestamptz,
    closing_price numeric(10,2),
    UNIQUE(user_id, match_id, outcome, is_closed)
);

CREATE INDEX idx_match_positions_user ON match_positions(user_id) WHERE NOT is_closed;

-- 3. RPC : Exécuter un trade (Achat)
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
BEGIN
    -- 1. Verif match status
    SELECT status, (metadata->'odds'->>p_outcome)::numeric INTO v_match_status, v_odds 
    FROM matches WHERE id = p_match_id;
    
    IF v_match_status <> 'scheduled' THEN RAISE EXCEPTION 'Match already started or invalid'; END IF;
    IF v_odds IS NULL OR v_odds = 0 THEN RAISE EXCEPTION 'Market not available for this outcome'; END IF;

    -- 2. Calculate Price (Price = 100 / Odds) - Standard Betting Exchange style
    v_price := 100 / v_odds;
    v_shares := p_coins_to_invest / v_price;

    -- 3. Debit Coins
    UPDATE profiles SET coins = coins - p_coins_to_invest 
    WHERE id = v_user_id AND coins >= p_coins_to_invest
    RETURNING coins INTO v_current_coins;

    IF NOT FOUND THEN RAISE EXCEPTION 'Insufficient coins for this trade'; END IF;

    -- 4. Log Transaction
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, -p_coins_to_invest, v_current_coins, 'trading_buy', p_match_id);

    -- 5. Open Position (Upsert increment if existing open position)
    INSERT INTO match_positions (user_id, match_id, outcome, shares_count, avg_buy_price)
    VALUES (v_user_id, p_match_id, p_outcome, v_shares, v_price)
    ON CONFLICT (user_id, match_id, outcome, is_closed) WHERE NOT is_closed
    DO UPDATE SET 
        avg_buy_price = (match_positions.shares_count * match_positions.avg_buy_price + EXCLUDED.shares_count * EXCLUDED.avg_buy_price) / (match_positions.shares_count + EXCLUDED.shares_count),
        shares_count = match_positions.shares_count + EXCLUDED.shares_count;

    RETURN json_build_object(
        'success', true,
        'shares_bought', v_shares,
        'avg_price', v_price,
        'coins_spent', p_coins_to_invest,
        'new_balance', v_current_coins
    );
END;
$$;

-- RPC : Exécuter un trade (Vente/Close)
CREATE OR REPLACE FUNCTION sell_match_shares(
    p_position_id uuid
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_user_id uuid := auth.uid();
    v_current_coins bigint;
    v_shares numeric;
    v_avg_buy_price numeric;
    v_match_id uuid;
    v_outcome text;
    v_odds numeric;
    v_market_price numeric;
    v_gross_payout numeric;
    v_fee_percent int;
    v_fee numeric;
    v_net_payout numeric;
BEGIN
    -- 1. Get position details
    SELECT shares_count, avg_buy_price, match_id, outcome 
    INTO v_shares, v_avg_buy_price, v_match_id, v_outcome
    FROM match_positions 
    WHERE id = p_position_id AND user_id = v_user_id AND is_closed = false;

    IF NOT FOUND THEN RAISE EXCEPTION 'Position not found or already closed'; END IF;

    -- 2. Get current market price (Index = 100 / Odds)
    SELECT (metadata->'odds'->>v_outcome)::numeric INTO v_odds 
    FROM matches WHERE id = v_match_id;
    
    IF v_odds IS NULL OR v_odds = 0 THEN RAISE EXCEPTION 'Market closed or odds unavailable'; END IF;
    
    v_market_price := 100 / v_odds;
    v_gross_payout := v_shares * v_market_price;

    -- 3. Calculate Fee
    SELECT value::int INTO v_fee_percent FROM feature_flags WHERE key = 'trading_fee_percent';
    v_fee := v_gross_payout * (v_fee_percent / 100.0);
    v_net_payout := v_gross_payout - v_fee;

    -- 4. Credit Coins
    UPDATE profiles SET coins = coins + floor(v_net_payout) 
    WHERE id = v_user_id
    RETURNING coins INTO v_current_coins;

    -- 5. Close Position
    UPDATE match_positions SET 
        is_closed = true,
        closed_at = now(),
        closing_price = v_market_price
    WHERE id = p_position_id;

    -- 6. Log Transaction
    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (v_user_id, floor(v_net_payout), v_current_coins, 'trading_sell', v_match_id);

    RETURN json_build_object(
        'success', true,
        'shares_sold', v_shares,
        'sell_price', v_market_price,
        'gross_payout', v_gross_payout,
        'fee_paid', v_fee,
        'net_payout', floor(v_net_payout),
        'new_balance', v_current_coins
    );
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION buy_match_shares(uuid, text, int) TO authenticated;
GRANT EXECUTE ON FUNCTION sell_match_shares(uuid) TO authenticated;

-- 4. Vue pour la profondeur de marché (Social Depth)
CREATE OR REPLACE VIEW match_market_depth AS
SELECT 
    match_id,
    outcome,
    SUM(shares_count) as total_shares,
    COUNT(DISTINCT user_id) as unique_traders
FROM match_positions
WHERE is_closed = false
GROUP BY match_id, outcome;

-- RLS pour la vue
ALTER VIEW match_market_depth OWNER TO postgres;
GRANT SELECT ON match_market_depth TO authenticated;
