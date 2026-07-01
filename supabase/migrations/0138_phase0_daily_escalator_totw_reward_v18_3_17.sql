-- ════════════════════════════════════════════════════════════════════════
-- 0138 — Phase-0 launch-blockers: daily escalator (B8) + TOTW reward (B12)
-- ════════════════════════════════════════════════════════════════════════
-- From RIVALA_S94_QA_AUDIT_MASTER.md. Append-only (LAW-23); CREATE OR REPLACE
-- on two shipped functions (their prior bodies are kept verbatim + extended).
--
-- [B8] claim_daily_bonus paid a FLAT 25c and ignored the daily_login_escalator
--   flag (0073: day1=10 → day30=200). The retention escalator never fired.
--   Fix: reward now scales with profiles.streak_days per the escalator, with a
--   flat fallback. Returns streak + amount so the client can show a progress
--   ring + multiplier badge.
--
-- [B12] close_totw_voting_v1 awarded the epic badge but NEVER wrote the free
--   7-day homepage_hero stand its own header (0064:19) promised — the winner
--   was shortchanged. Fix: book the hero slot (leaderboard_stands, the
--   editorial/reward table, idempotent per week) + a coin_drop reward + a
--   trilingual notification. No emojis in branded copy (the badge is the crown).
-- ════════════════════════════════════════════════════════════════════════

-- ── config: TOTW winner coin reward ──────────────────────────────────────
INSERT INTO feature_flags (key, value, description) VALUES
  ('totw_winner_coin_reward', '1000',
   'v18.3.17 B12: coins dropped to the Tipster-of-the-Week winner (on top of the epic badge + 7-day free homepage_hero stand).')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ── [B8] claim_daily_bonus with the real escalator ───────────────────────
CREATE OR REPLACE FUNCTION claim_daily_bonus(u_id uuid)
RETURNS json AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_streak int;
  v_esc jsonb;
  v_bonus bigint;
  v_already_claimed boolean;
  v_new_balance bigint;
BEGIN
  IF v_user_id IS NULL OR v_user_id <> u_id THEN
    RAISE EXCEPTION 'Unauthorized daily claim';
  END IF;

  SELECT EXISTS(
    SELECT 1 FROM daily_claims
     WHERE user_id = v_user_id AND claimed_at = CURRENT_DATE
  ) INTO v_already_claimed;
  IF v_already_claimed THEN
    RETURN json_build_object('success', false, 'message', 'Déjà réclamé aujourd''hui');
  END IF;

  SELECT COALESCE(streak_days, 0) INTO v_streak FROM profiles WHERE id = v_user_id;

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
    'success', true, 'amount', v_bonus, 'new_balance', v_new_balance, 'streak', v_streak
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ── [B12] close_totw_voting_v1 — add the hero stand + coin drop + notif ───
CREATE OR REPLACE FUNCTION close_totw_voting_v1()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_week_id uuid;
  v_winner uuid;
  v_total_weight bigint;
  v_year int;
  v_week int;
  v_badge_id uuid;
  v_badge_code text;
  v_hero_slot uuid;          -- v18.3.17 B12
  v_reward int;              -- v18.3.17 B12
  v_week_start date := date_trunc('week', now())::date;  -- v18.3.17 B12
BEGIN
  SELECT id, year_iso, week_iso
    INTO v_week_id, v_year, v_week
    FROM totw_weeks
   WHERE status = 'voting' AND voting_close_at < now()
   ORDER BY voting_close_at DESC
   LIMIT 1;

  IF v_week_id IS NULL THEN
    RETURN jsonb_build_object('success', false, 'code', 'NO_PENDING_WEEK');
  END IF;

  SELECT tipster_id, total_weight INTO v_winner, v_total_weight
    FROM totw_nominations
   WHERE week_id = v_week_id
   ORDER BY total_weight DESC, votes_count DESC, position ASC
   LIMIT 1;

  IF v_winner IS NULL THEN
    UPDATE totw_weeks SET status = 'archived', winner_announced_at = now() WHERE id = v_week_id;
    RETURN jsonb_build_object('success', true, 'week_id', v_week_id, 'winner', null, 'reason', 'no_votes');
  END IF;

  v_badge_code := format('totw_%s_w%s', v_year, lpad(v_week::text, 2, '0'));

  INSERT INTO badges (code, name_fr, name_en, name_ar, description_fr, rarity, is_active, unlock_condition)
  VALUES (
    v_badge_code,
    format('Tipster de la semaine · S%s', v_week),
    format('Tipster of the Week · W%s', v_week),
    format('خبير الأسبوع · أ%s', v_week),
    'Élu par la communauté pour cette semaine.',
    'epic', true,
    jsonb_build_object('description_en', 'Voted by the community for this week.',
                       'description_ar', 'انتخبه المجتمع لهذا الأسبوع.')
  )
  ON CONFLICT (code) DO UPDATE SET is_active = true
  RETURNING id INTO v_badge_id;

  INSERT INTO user_badges (user_id, badge_id, is_showcased)
  VALUES (v_winner, v_badge_id, true)
  ON CONFLICT (user_id, badge_id) DO NOTHING;

  UPDATE totw_weeks
     SET status = 'announced', winner_announced_at = now(),
         winner_user_id = v_winner, winner_badge_id = v_badge_id,
         winner_total_weight = v_total_weight
   WHERE id = v_week_id;

  -- ── v18.3.17 B12: the promised reward (was badge-only) ─────────────────
  -- 1) FREE 7-day homepage_hero stand via the editorial/reward table
  --    (idempotent per week — if the editorial cron already took the slot
  --    this week, skip; the badge + coins still land).
  SELECT id INTO v_hero_slot FROM stand_slots WHERE code = 'homepage_hero' AND is_active = true;
  IF v_hero_slot IS NOT NULL THEN
    INSERT INTO leaderboard_stands
      (slot_id, user_id, rank_position, selection_criterion, week_start, starts_at, ends_at, metadata)
    VALUES
      (v_hero_slot, v_winner, 1, 'totw_winner', v_week_start, now(), now() + interval '7 days',
       jsonb_build_object('week_iso', v_week, 'year_iso', v_year, 'total_weight', v_total_weight))
    ON CONFLICT (slot_id, week_start) DO NOTHING;
  END IF;

  -- 2) Coin drop (auto-mined into the ledger; 'coin_drop' enum from 0058).
  v_reward := COALESCE((SELECT (value::text)::int FROM feature_flags WHERE key = 'totw_winner_coin_reward'), 1000);
  PERFORM credit_coins(v_winner, v_reward, 'coin_drop', NULL);

  -- 3) Trilingual notification (no emoji in branded copy — the badge is the crown).
  INSERT INTO notifications (user_id, type, title_fr, title_en, title_ar, body_fr, body_en, body_ar, data)
  VALUES (
    v_winner, 'totw_winner',
    'Tipster de la Semaine', 'Tipster of the Week', 'خبير الأسبوع',
    format('Élu par la communauté : badge épique + %s coins + une semaine en vedette sur l''accueil.', v_reward),
    format('Voted by the community: epic badge + %s coins + a week featured on the home hero.', v_reward),
    format('انتخبك المجتمع: شارة ملحمية + %s كوين + أسبوع في واجهة الاستقبال.', v_reward),
    jsonb_build_object('week_id', v_week_id, 'badge_code', v_badge_code)
  );

  RETURN jsonb_build_object(
    'success', true, 'week_id', v_week_id, 'year_iso', v_year, 'week_iso', v_week,
    'winner_user_id', v_winner, 'winner_total_weight', v_total_weight,
    'badge_id', v_badge_id, 'badge_code', v_badge_code,
    'hero_stand_booked', (v_hero_slot IS NOT NULL), 'coin_reward', v_reward
  );
END;
$$;

GRANT EXECUTE ON FUNCTION close_totw_voting_v1() TO service_role;

COMMENT ON FUNCTION close_totw_voting_v1() IS
  'v18.3.17 B12 — awards the epic badge AND the promised reward: a free 7-day '
  'homepage_hero stand + a coin drop + a trilingual notification.';
