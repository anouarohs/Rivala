-- ════════════════════════════════════════════════════════════════════════
-- 0134 — Derby Double-Down sink (v18.3.8)
-- ════════════════════════════════════════════════════════════════════════
-- First real SINK from the S91 fair-economy blueprint. Lets a user spend
-- coins (derby_double_down_cost, default 500, seeded in 0133) to DOUBLE their
-- Derby of the Day reward on a CORRECT pick. Risk/reward, skill-based — NOT
-- chance-for-cash: virtual coins in, virtual coins out, on a match-outcome
-- prediction the user already made. The cost is burned at double-down time
-- (the sink); the 2× only pays out if the pick is correct.
--
-- Closes the coin loop on the daily hook: engaged users (who earn ~1,400/day
-- post-0133) now have a high-variance place to spend, and the Derby becomes
-- stickier. Cost + multiplier are feature-flag tunable.
--
-- LAW-06: net-new column + RPC; CREATE OR REPLACE on settle_derby_combos
-- (0129, latest) and get_my_derby_combo (0129, latest) — no prior file edited.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. State column ──────────────────────────────────────────────────────
ALTER TABLE derby_combo_entries
  ADD COLUMN IF NOT EXISTS doubled_down boolean NOT NULL DEFAULT false;

-- ── 2. derby_double_down RPC ─────────────────────────────────────────────
-- Spends derby_double_down_cost coins to arm the 2× on today's entry. Only
-- while the entry exists, is unsettled, the window is open, and not already
-- doubled. Debits coins_balance (same column credit_coins maintains, 0033).
CREATE OR REPLACE FUNCTION derby_double_down()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id     uuid := auth.uid();
  v_today       date := (now() AT TIME ZONE 'UTC')::date;
  v_entry       derby_combo_entries%ROWTYPE;
  v_cost        int;
  v_kickoff     timestamptz;
  v_balance     bigint;
  v_new_balance bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'DERBY_NOT_AUTHENTICATED';
  END IF;

  v_cost := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'derby_double_down_cost'),
    500
  );

  -- Lock today's entry.
  SELECT * INTO v_entry FROM derby_combo_entries
   WHERE user_id = v_user_id AND derby_date = v_today
   FOR UPDATE;

  IF v_entry.id IS NULL THEN
    RAISE EXCEPTION 'DERBY_NO_ENTRY';            -- must pick before doubling
  END IF;
  IF v_entry.is_settled THEN
    RAISE EXCEPTION 'DERBY_ALREADY_SETTLED';
  END IF;
  IF v_entry.doubled_down THEN
    RAISE EXCEPTION 'DERBY_ALREADY_DOUBLED';
  END IF;

  -- Window must still be open (kickoff in the future).
  SELECT kickoff_at INTO v_kickoff FROM matches WHERE id = v_entry.match_id;
  IF v_kickoff IS NULL OR v_kickoff <= now() THEN
    RAISE EXCEPTION 'DERBY_WINDOW_CLOSED';
  END IF;

  -- Balance check + debit (mirror buy_streak_shield / amplify_pick_v1).
  SELECT coins_balance INTO v_balance FROM profiles WHERE id = v_user_id FOR UPDATE;
  IF v_balance < v_cost THEN
    RAISE EXCEPTION 'DERBY_INSUFFICIENT_COINS:%', v_cost;
  END IF;

  UPDATE profiles
     SET coins_balance = coins_balance - v_cost,
         updated_at    = now()
   WHERE id = v_user_id
  RETURNING coins_balance INTO v_new_balance;

  -- Negative amount → auto-mine trigger (0123/0130) skips it (it's a sink).
  -- 'pick_stake' is an existing coin_tx_reason (0003) — a stake on a pick.
  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_user_id, -v_cost, v_new_balance, 'pick_stake', v_entry.id);

  UPDATE derby_combo_entries SET doubled_down = true WHERE id = v_entry.id;

  RETURN jsonb_build_object(
    'success', true,
    'cost', v_cost,
    'new_balance', v_new_balance
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION derby_double_down() FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION derby_double_down() TO authenticated;

COMMENT ON FUNCTION derby_double_down() IS
  'v18.3.8 — Spend derby_double_down_cost coins to 2× today''s Derby reward on '
  'a correct pick. Sink (cost burned now); 2× pays only if correct. Window-gated.';

-- ── 3. settle_derby_combos — apply the 2× (CREATE OR REPLACE of 0129) ────
CREATE OR REPLACE FUNCTION settle_derby_combos(p_match_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_home_score   int;
  v_away_score   int;
  v_result       text;
  v_base_bonus   int;
  v_shield       int;
  v_mult_2       numeric;
  v_mult_3       numeric;
  v_mult_5       numeric;
  v_mult_7       numeric;
  v_settled_cnt  int := 0;
  v_correct_cnt  int := 0;
  v_streak       int;
  v_mult         numeric;
  v_final_bonus  int;
  r              record;
BEGIN
  SELECT home_score, away_score INTO v_home_score, v_away_score
    FROM matches WHERE id = p_match_id AND status = 'finished';
  IF v_home_score IS NULL OR v_away_score IS NULL THEN
    RETURN jsonb_build_object('success', false, 'reason', 'match_not_finished');
  END IF;

  v_result := CASE
    WHEN v_home_score > v_away_score THEN 'home'
    WHEN v_home_score < v_away_score THEN 'away'
    ELSE 'draw'
  END;

  v_base_bonus := COALESCE((SELECT (value::text)::int     FROM feature_flags WHERE key='derby_combo_bonus'), 500);
  v_shield     := COALESCE((SELECT (value::text)::int     FROM feature_flags WHERE key='derby_combo_shield'), 1);
  v_mult_2     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_streak_mult_2'), 1.25);
  v_mult_3     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_streak_mult_3'), 1.50);
  v_mult_5     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_streak_mult_5'), 2.00);
  v_mult_7     := COALESCE((SELECT (value::text)::numeric FROM feature_flags WHERE key='derby_streak_mult_7'), 3.00);

  FOR r IN
    SELECT * FROM derby_combo_entries
     WHERE match_id = p_match_id AND is_settled = false
     FOR UPDATE
  LOOP
    v_settled_cnt := v_settled_cnt + 1;
    IF r.pick = v_result THEN
      v_correct_cnt := v_correct_cnt + 1;

      -- Mark correct FIRST so the streak helper counts this entry.
      UPDATE derby_combo_entries
         SET is_settled = true, is_correct = true, settled_at = now()
       WHERE id = r.id;

      -- Compute the streak ending at this entry's date, derive multiplier.
      v_streak := derby_current_streak(r.user_id, r.derby_date);
      v_mult := CASE
        WHEN v_streak >= 7 THEN v_mult_7
        WHEN v_streak >= 5 THEN v_mult_5
        WHEN v_streak >= 3 THEN v_mult_3
        WHEN v_streak >= 2 THEN v_mult_2
        ELSE 1.0
      END;
      v_final_bonus := ROUND(v_base_bonus * v_mult)::int;

      -- v18.3.8: double-down doubles the reward on a correct pick. The coin
      -- cost was already burned at derby_double_down() time (the sink).
      IF r.doubled_down THEN
        v_final_bonus := v_final_bonus * 2;
      END IF;

      -- Award escalated bonus + shield.
      PERFORM credit_coins(r.user_id, v_final_bonus, 'mission_reward', NULL);
      IF v_shield > 0 THEN
        UPDATE profiles
           SET streak_shield_count = COALESCE(streak_shield_count, 0) + v_shield
         WHERE id = r.user_id;
      END IF;

      UPDATE derby_combo_entries
         SET bonus_coins = v_final_bonus, streak_at_settle = v_streak
       WHERE id = r.id;
    ELSE
      UPDATE derby_combo_entries
         SET is_settled = true, is_correct = false,
             settled_at = now(), streak_at_settle = 0
       WHERE id = r.id;
    END IF;
  END LOOP;

  RETURN jsonb_build_object(
    'success', true,
    'result', v_result,
    'settled', v_settled_cnt,
    'correct', v_correct_cnt,
    'base_bonus', v_base_bonus
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION settle_derby_combos(uuid) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION settle_derby_combos(uuid) TO service_role;

COMMENT ON FUNCTION settle_derby_combos(uuid) IS
  'v18.3.8 — Settles Derby combos: base × streak escalator (×1→×3), then ×2 '
  'if the entry was doubled-down. Awards coins + streak shield. Idempotent.';

-- ── 4. get_my_derby_combo — expose doubled_down + cost (CREATE OR REPLACE) ─
CREATE OR REPLACE FUNCTION get_my_derby_combo()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
DECLARE
  v_user_id  uuid := auth.uid();
  v_today    date := (now() AT TIME ZONE 'UTC')::date;
  v_derby    record;
  v_entry    record;
  v_streak   int;
  v_dd_cost  int;
BEGIN
  SELECT * INTO v_derby FROM v_derby_of_the_day;
  IF v_derby.id IS NULL THEN
    RETURN jsonb_build_object('has_derby', false);
  END IF;

  SELECT * INTO v_entry FROM derby_combo_entries
   WHERE user_id = v_user_id AND derby_date = v_today;

  v_streak := derby_current_streak(v_user_id, v_today - 1);

  v_dd_cost := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'derby_double_down_cost'),
    500
  );

  RETURN jsonb_build_object(
    'has_derby',   true,
    'match_id',    v_derby.id,
    'kickoff_at',  v_derby.kickoff_at,
    'score',       v_derby.score,
    'is_derby',    v_derby.is_derby,
    'is_marquee',  v_derby.is_marquee,
    'window_open', v_derby.kickoff_at > now(),
    'my_pick',     v_entry.pick,
    'entered',     (v_entry.id IS NOT NULL),
    'is_settled',  COALESCE(v_entry.is_settled, false),
    'is_correct',  v_entry.is_correct,
    'bonus_coins', COALESCE(v_entry.bonus_coins, 0),
    'current_streak', v_streak,
    'doubled_down',    COALESCE(v_entry.doubled_down, false),
    'double_down_cost', v_dd_cost
  );
END;
$$;

GRANT EXECUTE ON FUNCTION get_my_derby_combo() TO authenticated;

COMMENT ON FUNCTION get_my_derby_combo() IS
  'v18.3.8 — Now also returns doubled_down + double_down_cost for the '
  'Double-Down CTA on the Derby card.';
