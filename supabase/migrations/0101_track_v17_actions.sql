-- v17 DE-015 / Phase 1.2 — track_activity actions for v17 daily tasks.
--
-- Adds 3 helper RPCs the Flutter client can call to credit progress on
-- the new v17 daily tasks (0100):
--   * track_ad_watched(p_user_id) — called after rewarded ad earns
--   * track_share(p_user_id)      — called after Share.shareXFiles success
--   * track_v17_daily_all5(p_user_id) — internal: triggered by progress update
--
-- The 'all-5' detection is a stored procedure scanned after every progress
-- update to user_mission_progress. When all 5 v17_daily_* tasks are
-- complete for the same period_key, the all5 row is auto-completed.

CREATE OR REPLACE FUNCTION track_ad_watched(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM track_activity(p_user_id, 'ad_watched', 1);
END;
$$;

CREATE OR REPLACE FUNCTION track_share(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Mirrors to both action keys so legacy daily_share + v17_daily_share
  -- progress in lockstep. share_prediction is the legacy 0030 key.
  PERFORM track_activity(p_user_id, 'share', 1);
  PERFORM track_activity(p_user_id, 'share_prediction', 1);
END;
$$;

REVOKE EXECUTE ON FUNCTION track_ad_watched(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION track_ad_watched(uuid) TO authenticated, service_role;

REVOKE EXECUTE ON FUNCTION track_share(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION track_share(uuid) TO authenticated, service_role;

-- ──────────────────────────────────────────────────────────────────────
-- All-5 detection trigger.
--
-- Fires AFTER an UPDATE on user_mission_progress that marks any v17_daily_*
-- task as completed. Counts the user's completed v17_daily_{pick,follow,
-- chat,watch_ad,share} for the current period_key. When 5 are complete,
-- it issues track_activity('v17_daily_all5') which then increments the
-- all5 mission progress to its target (1) and the existing claim flow
-- can credit the +50 R-Coins bonus.
-- ──────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION trg_check_v17_all5()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_completed_count int;
  v_mission_code text;
BEGIN
  -- Only react when a v17 daily task transitions to completed.
  IF NEW.is_completed IS NOT TRUE OR OLD.is_completed IS TRUE THEN
    RETURN NEW;
  END IF;

  SELECT code INTO v_mission_code FROM missions WHERE id = NEW.mission_id;
  IF v_mission_code IS NULL THEN RETURN NEW; END IF;

  -- Only react for the 5 base v17 tasks (skip the all5 itself to avoid loops).
  IF v_mission_code NOT IN (
    'v17_daily_pick', 'v17_daily_follow', 'v17_daily_chat',
    'v17_daily_watch_ad', 'v17_daily_share'
  ) THEN
    RETURN NEW;
  END IF;

  SELECT COUNT(*) INTO v_completed_count
    FROM user_mission_progress ump
    JOIN missions m ON m.id = ump.mission_id
   WHERE ump.user_id = NEW.user_id
     AND ump.period_key = NEW.period_key
     AND ump.is_completed = true
     AND m.code IN (
       'v17_daily_pick', 'v17_daily_follow', 'v17_daily_chat',
       'v17_daily_watch_ad', 'v17_daily_share'
     );

  IF v_completed_count >= 5 THEN
    PERFORM track_activity(NEW.user_id, 'v17_daily_all5', 1);
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_v17_all5_detector ON user_mission_progress;
CREATE TRIGGER trg_v17_all5_detector
  AFTER UPDATE ON user_mission_progress
  FOR EACH ROW
  EXECUTE FUNCTION trg_check_v17_all5();

COMMENT ON FUNCTION trg_check_v17_all5() IS
  'v17 DE-017 - Auto-completes v17_daily_all5 when 5 base v17 dailies are done in the same period_key.';
