-- ════════════════════════════════════════════════════════════════════════
-- 0152 — B15: the login-streak ENGINE (nothing ever maintained streaks)
--        + B8.2 grace-day via the existing shields (v18.3.38)
-- ════════════════════════════════════════════════════════════════════════
-- FOUND while implementing the founder's grace-day ask. Verified facts:
--   * profiles.last_login_at is NEVER written anywhere (grep: only read) —
--     so the `streak_days + 1 WHERE last_login_at > now()-24h` increments
--     (0029/0030/0033 settle/quiz paths) can never fire for anyone.
--   * NOTHING resets streak_days, and NOTHING consumes streak_shield_count —
--     shields are SOLD (buy_streak_shield, 200c) and EARNED (derby 0127/0129/
--     0134) yet protect nothing. A paid feature doing nothing (B3 class).
--   * Net: the whole streak surface is engineless — banner frozen, the 0138
--     escalator pays day-1 forever, the POWER streak multipliers (×1.2/×1.5/
--     ×2) never engage.
--
-- THE ENGINE — touch_login_streak(), called from claim_daily_bonus (which
-- auto-claims on app open via the router shell = the natural daily heartbeat):
--   gap = today − last_login date
--   gap 0  → no-op (already touched today)
--   gap 1  → streak_days + 1 (consecutive)
--   gap 2  → exactly ONE missed day: if streak_shield_count > 0 → CONSUME a
--            shield, streak continues (+1) — the shield finally does its job
--            (grace-day). Else → reset to 1.
--   gap >2 → multi-day break: reset to 1 (shields cover single misses only;
--            kept for next time).
--   First touch ever → streak = 1.
--
-- CTO DECISION (grace-day design): shields ARE the grace mechanic. Making the
-- paid+earned feature finally work beats adding a free bypass that would
-- cannibalize a shipped sink. Free players earn shields via the Derby loop.
-- LAW-06 append-only: claim_daily_bonus recreated (0138 body + the touch
-- prepended + shield_used surfaced in the response for the UI toast).
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION touch_login_streak(p_user_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_last   date;
  v_today  date := (now() AT TIME ZONE 'UTC')::date;
  v_gap    int;
  v_streak int;
  v_shields int;
  v_shield_used boolean := false;
BEGIN
  SELECT last_login_at::date, COALESCE(streak_days, 0),
         COALESCE(streak_shield_count, 0)
    INTO v_last, v_streak, v_shields
    FROM profiles WHERE id = p_user_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'message', 'profile_not_found');
  END IF;

  IF v_last IS NULL THEN
    v_streak := 1;                                   -- first touch ever
  ELSE
    v_gap := v_today - v_last;
    IF v_gap <= 0 THEN
      -- Already touched today: refresh the timestamp only.
      UPDATE profiles SET last_login_at = now() WHERE id = p_user_id;
      RETURN jsonb_build_object(
        'success', true, 'streak', v_streak, 'shield_used', false
      );
    ELSIF v_gap = 1 THEN
      v_streak := v_streak + 1;                      -- consecutive day
    ELSIF v_gap = 2 AND v_shields > 0 THEN
      v_shield_used := true;                         -- grace-day: shield burns
      v_streak := v_streak + 1;
    ELSE
      v_streak := 1;                                 -- broken: reset
    END IF;
  END IF;

  UPDATE profiles
     SET streak_days = v_streak,
         streak_shield_count = CASE WHEN v_shield_used
                                    THEN streak_shield_count - 1
                                    ELSE streak_shield_count END,
         last_login_at = now(),
         updated_at = now()
   WHERE id = p_user_id;

  RETURN jsonb_build_object(
    'success', true, 'streak', v_streak, 'shield_used', v_shield_used
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION touch_login_streak(uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION touch_login_streak(uuid) TO service_role;

COMMENT ON FUNCTION touch_login_streak(uuid) IS
  'v18.3.38 B15 — THE streak engine: consecutive +1, exactly-one-missed-day '
  'consumes a streak shield (grace-day), else reset to 1. Called from '
  'claim_daily_bonus (the daily heartbeat). Nothing maintained streaks before.';

-- ── claim_daily_bonus: 0138 body + the streak touch prepended ────────────
CREATE OR REPLACE FUNCTION claim_daily_bonus(u_id uuid)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_streak int;
  v_esc jsonb;
  v_bonus bigint;
  v_already_claimed boolean;
  v_new_balance bigint;
  v_touch jsonb;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized daily claim';
  END IF;

  -- v18.3.38 B15 — maintain the streak BEFORE reading it for the escalator.
  v_touch := touch_login_streak(v_user_id);

  SELECT EXISTS(
    SELECT 1 FROM daily_claims
     WHERE user_id = v_user_id AND claimed_at = CURRENT_DATE
  ) INTO v_already_claimed;
  IF v_already_claimed THEN
    RETURN json_build_object('success', false, 'message', 'Déjà réclamé aujourd''hui');
  END IF;

  v_streak := COALESCE((v_touch->>'streak')::int, 0);

  -- v18.3.17 B8: reward scales with the login streak per daily_login_escalator
  -- (0073). Tiered like the flag's breakpoints. Flat fallback if absent.
  SELECT (value::jsonb) INTO v_esc FROM feature_flags WHERE key = 'daily_login_escalator';
  IF v_esc IS NOT NULL THEN
    v_bonus := CASE
      WHEN v_streak >= 30 THEN (v_esc->>'day_30')::bigint
      WHEN v_streak >= 14 THEN (v_esc->>'day_14')::bigint
      WHEN v_streak >= 7  THEN (v_esc->>'day_7')::bigint
      WHEN v_streak >= 3  THEN (v_esc->>'day_3')::bigint
      ELSE (v_esc->>'day_1')::bigint
    END;
  END IF;
  v_bonus := COALESCE(
    v_bonus,
    (SELECT (value::bigint) FROM feature_flags WHERE key = 'daily_login_bonus'),
    25
  );

  INSERT INTO daily_claims (user_id, coins_amount) VALUES (v_user_id, v_bonus);

  UPDATE profiles
     SET coins_balance = coins_balance + v_bonus, updated_at = now()
   WHERE id = v_user_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, metadata)
  VALUES (v_user_id, v_bonus, v_new_balance, 'daily_login',
          json_build_object('date', CURRENT_DATE, 'streak', v_streak));

  RETURN json_build_object(
    'success', true, 'amount', v_bonus, 'new_balance', v_new_balance,
    'streak', v_streak,
    'shield_used', COALESCE((v_touch->>'shield_used')::boolean, false)
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
