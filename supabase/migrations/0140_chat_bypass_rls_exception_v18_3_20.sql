-- ════════════════════════════════════════════════════════════════════════
-- 0140 — Chat bypass RLS exception: make the paid "no slowdown" actually work
--        (B5→B3, v18.3.20)
-- ════════════════════════════════════════════════════════════════════════
-- S94 B3: the paid chat-cooldown bypass (0094 / 0097 economy, purchased via
-- the chat-bypass-purchase EF) was INERT. Two rate-limiters guard chat_messages
-- inserts and they disagreed:
--
--   1. enforce_chat_rate_limit() — BEFORE INSERT trigger (0098). Tier-aware AND
--      bypass-aware: if chat_rate_limit_state.bypass_until > now() it returns
--      immediately with no cooldown (and no per-minute enforcement).
--   2. msg_insert_self_rate_limited — the RLS INSERT policy (0008 → 0044 →
--      last redefined in 0120). A HARD burst cap of "< 5 messages / 10s" with
--      ZERO bypass/premium/tier awareness.
--
-- So a bypass buyer sailed through the trigger but was still throttled to
-- 5 msgs / 10s (~30/min) by the RLS policy — far below the 0093 bypass spec of
-- "0s between · 100/min hard cap (anti-bot)". They paid for "no slowdown" and
-- kept getting slowed down.
--
-- FIX: make the RLS burst ceiling bypass-aware. Normal users keep the 5/10s
-- anti-spam cap (unchanged). Users with an active bypass window get a raised
-- ceiling of 16/10s (~96/min) — honoring the paid feature while KEEPING a hard
-- anti-bot ceiling in RLS (defense-in-depth; the trigger does not cap bypass
-- users' per-minute rate at all, so this is their only ceiling).
--
-- Premium users need no exception: the trigger paces them at 3s (~20/min),
-- which is already below the 5/10s cap, so they never hit it.
--
-- bypass_until source: chat_rate_limit_state.bypass_until, upserted by the
-- chat-bypass-purchase EF ("single source for fast reads") and read by the
-- 0098 trigger — the same column, so the two limiters now agree.
--
-- Style mirrors 0120: top-level auth.uid() wrapped in (select ...) for the
-- plan cache; nested subquery auth.uid() left bare to keep semantics identical
-- to the policy this replaces.
-- LAW-06 append-only: no edit to 0008/0044/0120 — this DROP+CREATE supersedes.
-- ════════════════════════════════════════════════════════════════════════

DROP POLICY IF EXISTS "msg_insert_self_rate_limited" ON chat_messages;
CREATE POLICY "msg_insert_self_rate_limited" ON chat_messages FOR INSERT
  WITH CHECK (
    (select auth.uid()) = user_id
    AND NOT EXISTS (
      SELECT 1 FROM profiles
      WHERE id = auth.uid() AND (is_banned OR is_shadow_banned)
    )
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid()
        AND created_at > now() - interval '10 seconds'
    ) < CASE
          WHEN EXISTS (
            SELECT 1 FROM chat_rate_limit_state s
            WHERE s.user_id = auth.uid() AND s.bypass_until > now()
          )
          THEN 16   -- paid bypass: ~96/min anti-bot ceiling (0093 "100/min")
          ELSE 5    -- default anti-spam burst cap (unchanged)
        END
  );

COMMENT ON POLICY "msg_insert_self_rate_limited" ON chat_messages IS
  'v18.3.20 B3 — self-insert + not-banned + burst cap. Cap is bypass-aware: '
  '16/10s (~96/min) when chat_rate_limit_state.bypass_until is active, else '
  '5/10s. Honors the paid cooldown bypass while keeping a hard anti-bot ceiling.';
