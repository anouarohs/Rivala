-- Migration 0051: chat block helpers + report convenience
-- Version: 1.0.0
-- Date: 2026-04-25
-- Pass: S70 E.2 (UGC report/block compliance — App Review 1.2)
--
-- Scope: ADDS two RPCs on top of existing tables. No schema alter, no new
-- tables, no policy change.
--
--  1. `block_user_v1(p_blocked uuid)` — idempotent UPSERT into
--     `blocked_users (blocker_id, blocked_id)`. Returns void. Caller is
--     authenticated; blocker_id is forced to auth.uid() server-side.
--  2. `unblock_user_v1(p_blocked uuid)` — DELETE from blocked_users
--     scoped to auth.uid(). Returns void.
--
-- These wrap the table that already exists in 0008_chat.sql so the client
-- never has to compute blocker_id (defense in depth: even with RLS the RPC
-- guarantees the row can never name another user as blocker).
--
-- LAW-12 idempotency: PRIMARY KEY (blocker_id, blocked_id) means a duplicate
-- block_user_v1 call is a no-op. unblock_user_v1 is naturally idempotent.

-- ── block_user_v1 ───────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION block_user_v1(p_blocked uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_blocker uuid := auth.uid();
BEGIN
  IF v_blocker IS NULL THEN
    RAISE EXCEPTION 'unauthenticated' USING ERRCODE = '28000';
  END IF;
  IF p_blocked IS NULL OR p_blocked = v_blocker THEN
    RAISE EXCEPTION 'cannot_block_self' USING ERRCODE = '22023';
  END IF;
  INSERT INTO blocked_users (blocker_id, blocked_id)
  VALUES (v_blocker, p_blocked)
  ON CONFLICT (blocker_id, blocked_id) DO NOTHING;
END;
$$;

REVOKE ALL ON FUNCTION block_user_v1(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION block_user_v1(uuid) TO authenticated;

-- ── unblock_user_v1 ─────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION unblock_user_v1(p_blocked uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_blocker uuid := auth.uid();
BEGIN
  IF v_blocker IS NULL THEN
    RAISE EXCEPTION 'unauthenticated' USING ERRCODE = '28000';
  END IF;
  DELETE FROM blocked_users
   WHERE blocker_id = v_blocker
     AND blocked_id = p_blocked;
END;
$$;

REVOKE ALL ON FUNCTION unblock_user_v1(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION unblock_user_v1(uuid) TO authenticated;
