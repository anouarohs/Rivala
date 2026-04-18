-- ─── Migration 0020 — RLS: tipster_profiles + tipster_follows ───────────────
-- Adds RLS policies for public tipster discovery and follow/unfollow mechanics.

-- ─── tipster_profiles ─────────────────────────────────────────────────────────

ALTER TABLE tipster_profiles ENABLE ROW LEVEL SECURITY;

-- Public read: any authenticated user can browse tipster profiles
CREATE POLICY "tipster_profiles_select_public"
  ON tipster_profiles FOR SELECT
  TO authenticated
  USING (true);

-- Self insert: activate tipster mode (7-day minimum enforced by app layer)
CREATE POLICY "tipster_profiles_insert_self"
  ON tipster_profiles FOR INSERT
  TO authenticated
  WITH CHECK (user_id = auth.uid());

-- Self update: only own profile (pitch, links)
CREATE POLICY "tipster_profiles_update_self"
  ON tipster_profiles FOR UPDATE
  TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- ─── tipster_follows ──────────────────────────────────────────────────────────

ALTER TABLE tipster_follows ENABLE ROW LEVEL SECURITY;

-- Read own follows
CREATE POLICY "tipster_follows_select_self"
  ON tipster_follows FOR SELECT
  TO authenticated
  USING (follower_id = auth.uid());

-- Follow: insert own row (can't follow yourself enforced via CHECK)
CREATE POLICY "tipster_follows_insert_self"
  ON tipster_follows FOR INSERT
  TO authenticated
  WITH CHECK (
    follower_id = auth.uid()
    AND follower_id != tipster_id
  );

-- Unfollow: delete own row
CREATE POLICY "tipster_follows_delete_self"
  ON tipster_follows FOR DELETE
  TO authenticated
  USING (follower_id = auth.uid());

-- ─── leaderboard_snapshots ────────────────────────────────────────────────────

ALTER TABLE leaderboard_snapshots ENABLE ROW LEVEL SECURITY;

-- Public read: leaderboard is fully public
CREATE POLICY "leaderboard_snapshots_select_public"
  ON leaderboard_snapshots FOR SELECT
  TO authenticated
  USING (true);

-- ─── tipster_stats_snapshots ──────────────────────────────────────────────────

ALTER TABLE tipster_stats_snapshots ENABLE ROW LEVEL SECURITY;

CREATE POLICY "tipster_stats_select_public"
  ON tipster_stats_snapshots FOR SELECT
  TO authenticated
  USING (true);

-- ─── RPC: follow_tipster (atomic counter + insert) ───────────────────────────

CREATE OR REPLACE FUNCTION follow_tipster(p_tipster_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Insert follow (UNIQUE guard: follower_id, tipster_id)
  INSERT INTO tipster_follows (follower_id, tipster_id, created_at)
  VALUES (auth.uid(), p_tipster_id, now())
  ON CONFLICT (follower_id, tipster_id) DO NOTHING;

  -- Increment counter
  UPDATE tipster_profiles
  SET followers_count = followers_count + 1
  WHERE user_id = p_tipster_id
    AND NOT EXISTS (
      SELECT 1 FROM tipster_follows
      WHERE follower_id = auth.uid()
        AND tipster_id = p_tipster_id
        AND created_at < now() - interval '1 second'
    );
END;
$$;

CREATE OR REPLACE FUNCTION unfollow_tipster(p_tipster_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  _deleted int;
BEGIN
  DELETE FROM tipster_follows
  WHERE follower_id = auth.uid()
    AND tipster_id = p_tipster_id;

  GET DIAGNOSTICS _deleted = ROW_COUNT;

  IF _deleted > 0 THEN
    UPDATE tipster_profiles
    SET followers_count = GREATEST(0, followers_count - 1)
    WHERE user_id = p_tipster_id;
  END IF;
END;
$$;

-- Grant execute to authenticated users
GRANT EXECUTE ON FUNCTION follow_tipster(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION unfollow_tipster(uuid) TO authenticated;
