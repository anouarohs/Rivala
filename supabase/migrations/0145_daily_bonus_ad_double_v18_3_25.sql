-- ════════════════════════════════════════════════════════════════════════
-- 0145 — Daily-bonus ad-double: "▶ ad → 2× today's daily bonus" (B11, v18.3.25)
-- ════════════════════════════════════════════════════════════════════════
-- Fourth B11 slot (first RPC-based one). ad_daily_bonus_double_cap (0136) was
-- config-only. This ships the highest-traffic revenue moment: right after the
-- user claims their daily login bonus, a "▶ watch ad → double it" offer.
--
-- Reuses the 0144 shared primitive (try_consume_ad_game_bonus) so the double is
-- server-capped per day, and credits the SAME amount again through the single
-- faucet (credit_coins → coin_transactions → auto-mine). No new daily_claims
-- row is written, so the "already claimed" guard and the cap together prevent
-- any re-double. Farming-loop only; never the skill core.
-- LAW-06 append-only.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION double_daily_bonus_with_ad(u_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id    uuid := auth.uid();
  v_cap        int;
  v_amount     bigint;
  v_new_balance bigint;
  v_granted    boolean;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized daily double';
  END IF;

  -- Must have claimed today's bonus first (nothing to double otherwise).
  SELECT coins_amount INTO v_amount
    FROM daily_claims
   WHERE user_id = v_user_id AND claimed_at = CURRENT_DATE
   LIMIT 1;

  IF v_amount IS NULL THEN
    RETURN json_build_object('success', false, 'message', 'no_daily_claim');
  END IF;

  -- Consume one ad-double bonus under the daily cap (client-asserted ad watch).
  v_cap := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'ad_daily_bonus_double_cap'),
    1
  );
  v_granted := try_consume_ad_game_bonus(v_user_id, 'daily_bonus_double', v_cap);
  IF NOT v_granted THEN
    RETURN json_build_object('success', false, 'message', 'cap_reached');
  END IF;

  -- Credit the same amount again (2x total) via the single faucet → the extra
  -- emission is auto-mined under 'daily_login' like the original claim.
  v_new_balance := credit_coins(v_user_id, v_amount::int, 'daily_login', NULL);

  RETURN json_build_object(
    'success', true,
    'amount', v_amount,
    'new_balance', v_new_balance,
    'total_today', v_amount * 2
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION double_daily_bonus_with_ad(uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION double_daily_bonus_with_ad(uuid) TO authenticated;

COMMENT ON FUNCTION double_daily_bonus_with_ad(uuid) IS
  'v18.3.25 B11 — after the daily claim, credits the same amount again (2x) for '
  'a watched ad, capped by ad_daily_bonus_double_cap via try_consume_ad_game_bonus.';
