-- Phase P20 — Rival Logic & Rank Change Detection
-- This migration implements the RPC needed for the 'compute-rival-alerts' engagement function.

CREATE OR REPLACE FUNCTION get_recent_rank_overtakes()
RETURNS TABLE (
    user_id uuid,
    rival_id uuid,
    old_rank int,
    new_rank int
) AS $$
DECLARE
    latest_snapshot_time timestamptz;
    previous_snapshot_time timestamptz;
BEGIN
    -- 1. Get the most recent snapshot time for 'weekly' scope
    SELECT MAX(computed_at) INTO latest_snapshot_time 
    FROM leaderboard_snapshots 
    WHERE scope = 'weekly';

    -- 2. Get the previous snapshot time (e.g., from the previous hour/run)
    SELECT MAX(computed_at) INTO previous_snapshot_time 
    FROM leaderboard_snapshots 
    WHERE scope = 'weekly' 
    AND computed_at < latest_snapshot_time;

    -- If we don't have enough data, return nothing
    IF latest_snapshot_time IS NULL OR previous_snapshot_time IS NULL THEN
        RETURN;
    END IF;

    -- 3. Identify overtakes
    -- A user U overtakes a rival R if:
    -- In previous: U.rank > R.rank
    -- In latest: U.rank < R.rank
    RETURN QUERY
    WITH latest AS (
        SELECT ls.user_id, ls.rank
        FROM leaderboard_snapshots ls
        WHERE ls.computed_at = latest_snapshot_time
        AND ls.scope = 'weekly'
    ),
    previous AS (
        SELECT ls.user_id, ls.rank
        FROM leaderboard_snapshots ls
        WHERE ls.computed_at = previous_snapshot_time
        AND ls.scope = 'weekly'
    )
    SELECT 
        l.user_id,
        p_rival.user_id as rival_id,
        p_user.rank as old_rank,
        l.rank as new_rank
    FROM latest l
    JOIN previous p_user ON l.user_id = p_user.user_id
    JOIN previous p_rival ON p_rival.rank = l.rank -- The rival who WAS at the rank our user is NOW at
    JOIN latest l_rival ON p_rival.user_id = l_rival.user_id
    WHERE l.rank < p_user.rank -- User moved UP
    AND l.rank <= p_rival.rank -- User is now ahead or at same level as previous rank-holder
    AND l_rival.rank > l.rank -- Rival is now BEHIND the user
    LIMIT 50; -- Avoid notification storm
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execution to service_role (used by Edge Functions)
GRANT EXECUTE ON FUNCTION get_recent_rank_overtakes() TO service_role;
