-- Migration 0022: Gamification Logic for P7
-- Includes Leaderboard aggregation, Division progression, and Badge helpers

-- 1. Helper to award a badge safely
CREATE OR REPLACE FUNCTION earn_badge(p_user_id uuid, p_badge_code text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_badge_id uuid;
  v_already_earned boolean;
BEGIN
  -- Get badge ID
  SELECT id INTO v_badge_id FROM badges WHERE code = p_badge_code;
  IF v_badge_id IS NULL THEN RETURN false; END IF;

  -- Check if already earned
  SELECT EXISTS(SELECT 1 FROM user_badges WHERE user_id = p_user_id AND badge_id = v_badge_id) INTO v_already_earned;
  IF v_already_earned THEN RETURN false; END IF;

  -- Insert badge
  INSERT INTO user_badges (user_id, badge_id) VALUES (p_user_id, v_badge_id);

  -- Reward some XP for the achievement (e.g., 50 XP)
  UPDATE profiles SET xp = xp + 50 WHERE id = p_user_id;

  RETURN true;
END;
$$;

-- 2. Recalculate user stats and division tier (Activity-based)
CREATE OR REPLACE FUNCTION update_user_stats(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_win_count int;
  v_loss_count int;
  v_total_picks int;
  v_win_rate numeric(5,2);
  v_roi numeric(5,2);
  v_new_tier division_tier;
BEGIN
  -- 1. Aggregate prediction stats
  SELECT 
    COUNT(*) FILTER (WHERE status = 'won'),
    COUNT(*) FILTER (WHERE status = 'lost'),
    COUNT(*)
  INTO v_win_count, v_loss_count, v_total_picks
  FROM predictions
  WHERE user_id = p_user_id AND status IN ('won','lost');

  IF v_total_picks > 0 THEN
    v_win_rate := (v_win_count::numeric / v_total_picks::numeric) * 100;
  ELSE
    v_win_rate := 0;
  END IF;

  -- 2. Determine Division Tier based on Total Wins (Retention-focused activity logic)
  IF v_win_count >= 150 THEN v_new_tier := 'legend';
  ELSIF v_win_count >= 75 THEN v_new_tier := 'elite';
  ELSIF v_win_count >= 35 THEN v_new_tier := 'ultra';
  ELSIF v_win_count >= 15 THEN v_new_tier := 'captain';
  ELSIF v_win_count >= 5  THEN v_new_tier := 'starter';
  ELSE v_new_tier := 'rookie';
  END IF;

  -- 3. Update profile
  UPDATE profiles
  SET 
    division = v_new_tier,
    updated_at = now()
  WHERE id = p_user_id;

  -- 4. Check for division-based badges
  IF v_new_tier = 'starter' THEN PERFORM earn_badge(p_user_id, 'div_starter'); END IF;
  IF v_new_tier = 'captain' THEN PERFORM earn_badge(p_user_id, 'div_captain'); END IF;
  IF v_new_tier = 'ultra' THEN PERFORM earn_badge(p_user_id, 'div_ultra'); END IF;
  IF v_new_tier = 'elite' THEN PERFORM earn_badge(p_user_id, 'div_elite'); END IF;
  IF v_new_tier = 'legend' THEN PERFORM earn_badge(p_user_id, 'div_legend'); END IF;
END;
$$;

-- 3. Refresh Leaderboard Snapshots
-- This aggregates data into snapshots for fast retrieval
CREATE OR REPLACE FUNCTION refresh_leaderboard_snapshots(p_scope text DEFAULT 'weekly')
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_start timestamptz;
  v_end timestamptz := now();
BEGIN
  -- Define period
  IF p_scope = 'weekly' THEN
    v_start := date_trunc('week', now());
  ELSE
    v_start := '1970-01-01'::timestamptz; -- All-time
  END IF;

  -- Clear previous snapshots for this scope if they are older than 1 hour (to keep it fresh)
  DELETE FROM leaderboard_snapshots 
  WHERE scope = p_scope AND computed_at < (now() - interval '1 hour');

  -- Insert new snapshots
  INSERT INTO leaderboard_snapshots (scope, period_start, period_end, user_id, rank, points, picks_count, win_rate)
  SELECT 
    p_scope,
    v_start,
    v_end,
    p.id,
    ROW_NUMBER() OVER (ORDER BY p.xp DESC, p.trust_score DESC),
    p.xp, -- Using XP as the core ranking metric for general leaderboard
    (SELECT count(*) FROM predictions WHERE user_id = p.id AND status IN ('won','lost')),
    0 -- win_rate can be complex per period, keeping 0 for now or calculate if needed
  FROM profiles p
  WHERE NOT p.is_banned AND NOT p.is_deleted
  LIMIT 500; -- Top 500 for the snapshot
END;
$$;

-- Permissions
GRANT EXECUTE ON FUNCTION earn_badge(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION update_user_stats(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION refresh_leaderboard_snapshots(text) TO authenticated;
