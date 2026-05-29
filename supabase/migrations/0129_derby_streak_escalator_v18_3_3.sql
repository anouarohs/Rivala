-- ════════════════════════════════════════════════════════════════════════
-- 0129 — Derby combo streak escalator (v18.3.3)
-- ════════════════════════════════════════════════════════════════════════
-- Deepens the Derby of the Day daily habit with a consecutive-correct
-- streak escalator — the "Reward of the Self" per HOOK_MODEL §3. The more
-- consecutive derbies you nail, the bigger the bonus. This is the single
-- strongest retention compound: missing one day breaks the streak and
-- resets the multiplier, creating loss-aversion pressure to return.
--
-- Escalator (multiplier on the base derby_combo_bonus):
--   streak 1  → ×1.0   (base 500)
--   streak 2  → ×1.25  (625)
--   streak 3  → ×1.5   (750)
--   streak 5  → ×2.0   (1000)
--   streak 7+ → ×3.0   (1500, capped)
--
-- The streak is computed from contiguous correct entries ending at the
-- one being settled. A wrong combo OR a skipped day breaks it (skipped
-- day = no entry for a derby_date, detected by gap in the sequence).
--
-- LAW-06: CREATE OR REPLACE settle_derby_combos (replacement, not file
-- edit). Adds a streak column to derby_combo_entries for display + audit.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Streak tracking column ────────────────────────────────────────
ALTER TABLE derby_combo_entries
  ADD COLUMN IF NOT EXISTS streak_at_settle int NOT NULL DEFAULT 0;

COMMENT ON COLUMN derby_combo_entries.streak_at_settle IS
  'v18.3.3 — Consecutive-correct derby streak at settlement time (1 = '
  'first correct, escalates the bonus). 0 = not settled / wrong.';

-- ── 2. Escalator multiplier feature flags (tunable) ──────────────────
INSERT INTO feature_flags(key, value) VALUES
  ('derby_streak_mult_2', '1.25'),
  ('derby_streak_mult_3', '1.50'),
  ('derby_streak_mult_5', '2.00'),
  ('derby_streak_mult_7', '3.00')
ON CONFLICT (key) DO NOTHING;

-- ── 3. Streak computation helper ─────────────────────────────────────
-- Counts contiguous correct derby entries for a user ending at (and
-- including) the given entry's date. A wrong/missing prior day stops it.
CREATE OR REPLACE FUNCTION derby_current_streak(p_user_id uuid, p_up_to date)
RETURNS int
LANGUAGE plpgsql
STABLE
SET search_path = public
AS $$
DECLARE
  v_streak int := 0;
  r        record;
  v_prev   date := NULL;
BEGIN
  -- Walk settled entries newest-first from p_up_to backwards.
  FOR r IN
    SELECT derby_date, is_correct
    FROM derby_combo_entries
    WHERE user_id = p_user_id
      AND is_settled = true
      AND derby_date <= p_up_to
    ORDER BY derby_date DESC
  LOOP
    -- First iteration anchors; subsequent must be the immediately
    -- preceding day (no gap) to keep the chain.
    IF v_prev IS NOT NULL AND r.derby_date <> v_prev - 1 THEN
      EXIT; -- gap → chain broken
    END IF;
    IF r.is_correct THEN
      v_streak := v_streak + 1;
      v_prev := r.derby_date;
    ELSE
      EXIT; -- wrong → chain broken
    END IF;
  END LOOP;
  RETURN v_streak;
END;
$$;

COMMENT ON FUNCTION derby_current_streak(uuid, date) IS
  'v18.3.3 — Consecutive-correct derby combo streak for a user up to a '
  'date. Breaks on a wrong combo or a skipped day (date gap).';

-- ── 4. settle_derby_combos with escalator (CREATE OR REPLACE) ────────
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
  'v18.3.3 — Settles Derby combos with a consecutive-correct streak '
  'escalator (×1.0→×3.0). Bonus = base × streak multiplier. Awards coins '
  '+ streak shield to correct pickers. Idempotent. service_role.';

-- ── 5. Expose streak in get_my_derby_combo ───────────────────────────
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
BEGIN
  SELECT * INTO v_derby FROM v_derby_of_the_day;
  IF v_derby.id IS NULL THEN
    RETURN jsonb_build_object('has_derby', false);
  END IF;

  SELECT * INTO v_entry FROM derby_combo_entries
   WHERE user_id = v_user_id AND derby_date = v_today;

  -- Current live streak (settled correct chain up to yesterday).
  v_streak := derby_current_streak(v_user_id, v_today - 1);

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
    'current_streak', v_streak
  );
END;
$$;

GRANT EXECUTE ON FUNCTION get_my_derby_combo() TO authenticated;

COMMENT ON FUNCTION get_my_derby_combo() IS
  'v18.3.3 — Now also returns current_streak (consecutive-correct derby '
  'chain up to yesterday) for the escalator UI hint.';

-- ── 6. Verification (manual) ─────────────────────────────────────────
-- SELECT derby_current_streak('<user>', current_date);
-- SELECT get_my_derby_combo();  -- includes current_streak
