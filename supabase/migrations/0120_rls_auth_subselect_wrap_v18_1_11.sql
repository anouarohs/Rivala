-- ════════════════════════════════════════════════════════════════════════
-- 0120 — RLS (select auth.uid()) plan-cache wrap, hot-paths tier 1 (v18.1.11)
-- ════════════════════════════════════════════════════════════════════════
-- Closes GAP-09 from the v18.1.7 RLS perf audit (docs/RIVALA_v18_1_7_
-- RLS_PERF_AUDIT.md) which itself closed the v15-era 0084_rls_audit_pass
-- deferral note:
--
--   "Call sites that benefit most from (select auth.uid()) wrapping will
--    be touched in a follow-up sprint per-feature."
--
-- This migration rewrites the highest-RPS tables' policies so the bare
-- `auth.uid()` call (executed PER ROW today) becomes `(select auth.uid())`
-- — a scalar subquery Postgres evaluates ONCE per statement and caches as
-- an InitPlan. Documented effect per Supabase RLS perf guide: 100x-1000x
-- speedup on tables crossing 10k rows.
--
-- Reference:
--   https://supabase.com/docs/guides/troubleshooting/rls-performance-and-best-practices-Z5Jjwv
--
-- Scope tier 1 — the 3 highest-RPS tables in our workload:
--   1. coin_transactions   — read on every wallet open + ledger view
--   2. predictions         — read on every pick history; written on lock
--   3. chat_messages       — busiest table by row count (chat-heavy app)
--
-- Tier 2 (notifications, fcm_tokens, user_inventory, xp_transactions,
-- purchases, tipster_follows, etc.) is queued for v18.1.12 as a separate
-- file so each tier has a clean rollback boundary.
--
-- Approach: DROP POLICY IF EXISTS + CREATE POLICY in the same migration
-- file. Supabase runs each migration in an implicit transaction, so the
-- DROP and CREATE are atomic — there is no window during which a query
-- against the table sees "no policy" and gets denied. The IF EXISTS
-- guard makes the DROP idempotent across re-runs and partial-failure
-- recovery.
--
-- Semantics: ZERO change. `(select auth.uid())` and `auth.uid()` return
-- the same value within a single statement. The only difference is
-- Postgres caches the former. RLS coverage, ownership semantics, and
-- INSERT/UPDATE/DELETE permissions are pixel-identical.
--
-- LAW-06 (append-only migrations) — never edits 0002 / 0007 / 0008;
-- ships replacements with the same policy names so the v18.1.7 audit
-- documentation continues to reference valid policy identifiers.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. coin_transactions ──────────────────────────────────────────────
-- 0002 created "Users can view own transactions"; 0007 added
-- "ctx_select_self" on the same table. Both exist (Postgres OR's
-- multiple policies). We wrap BOTH so the table is fully plan-cached.

DROP POLICY IF EXISTS "Users can view own transactions" ON coin_transactions;
CREATE POLICY "Users can view own transactions"
  ON coin_transactions FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "ctx_select_self" ON coin_transactions;
CREATE POLICY "ctx_select_self" ON coin_transactions FOR SELECT
  USING ((select auth.uid()) = user_id);

COMMENT ON POLICY "ctx_select_self" ON coin_transactions IS
  'v18.1.11 — auth.uid() wrapped in (select …) for plan-cache. '
  'Same semantics as v15 0007. Read on every wallet open.';

-- ── 2. predictions ────────────────────────────────────────────────────
-- 0002 owns both policies. Wrap both.

DROP POLICY IF EXISTS "Users can view own predictions" ON predictions;
CREATE POLICY "Users can view own predictions"
  ON predictions FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can insert own predictions" ON predictions;
CREATE POLICY "Users can insert own predictions"
  ON predictions FOR INSERT
  WITH CHECK ((select auth.uid()) = user_id);

COMMENT ON POLICY "Users can view own predictions" ON predictions IS
  'v18.1.11 — auth.uid() wrapped. Hottest read path; predictions is the '
  'fact table behind the entire pick history surface.';

-- ── 3. chat_messages ──────────────────────────────────────────────────
-- 0008 owns three policies. The TOP-LEVEL `auth.uid()` predicate in each
-- gets wrapped. Inner `auth.uid()` calls inside subqueries (NOT EXISTS,
-- count(*) windows) are ALREADY plan-cached by Postgres at the subquery
-- boundary, so we leave them as-is to keep the diff minimal and the
-- semantics identical.

DROP POLICY IF EXISTS "msg_select_public" ON chat_messages;
CREATE POLICY "msg_select_public" ON chat_messages FOR SELECT
  USING (NOT is_deleted OR (select auth.uid()) = user_id);

DROP POLICY IF EXISTS "msg_insert_self_rate_limited" ON chat_messages;
CREATE POLICY "msg_insert_self_rate_limited" ON chat_messages FOR INSERT
  WITH CHECK (
    (select auth.uid()) = user_id
    AND NOT EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND (is_banned OR is_shadow_banned)
    )
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid() AND created_at > now() - interval '10 seconds'
    ) < 5
  );

DROP POLICY IF EXISTS "msg_delete_self_2min" ON chat_messages;
CREATE POLICY "msg_delete_self_2min" ON chat_messages FOR UPDATE
  USING (
    (select auth.uid()) = user_id
    AND created_at > now() - interval '2 minutes'
  )
  WITH CHECK (is_deleted = true);

COMMENT ON POLICY "msg_select_public" ON chat_messages IS
  'v18.1.11 — auth.uid() wrapped for plan-cache. Busiest read path '
  'in the app. Same semantics as v15 0008.';

-- ── Verification ──────────────────────────────────────────────────────
-- After apply, run pg_stat_statements on staging:
--   SELECT query, calls, total_exec_time, mean_exec_time
--     FROM pg_stat_statements
--    WHERE query ILIKE '%coin_transactions%' OR query ILIKE '%predictions%'
--       OR query ILIKE '%chat_messages%'
--    ORDER BY total_exec_time DESC LIMIT 20;
-- Expected: mean_exec_time on hot RLS-filtered queries drops measurably
-- once tables are >10k rows (currently ~few k, expect small delta locally).
--
-- Supabase advisor `get_advisors(type: 'performance')` should NOT flag
-- "auth_rls_initplan" for these 3 tables anymore.
--
-- Rollback: re-apply 0002 + 0007 + 0008 policy blocks (the original
-- definitions are preserved verbatim in those files). The DROP IF EXISTS
-- pattern makes this safe.
--
-- ── Next ──────────────────────────────────────────────────────────────
-- v18.1.12 will ship the tier-2 wrap on:
--   notifications, fcm_tokens, xp_transactions, purchases, iap_refunds,
--   user_inventory, item_usage_log, tipster_follows, mute_history,
--   chat_blocks, chat_reactions, eula_acceptances, user_export_requests,
--   profile pin owner clause, totw_votes voter clause, mining_blocks,
--   match_pp, user_battle_pass, ef_rate_limit_state, chat_rate_limit_state,
--   chat_cooldown_bypasses, match_follows, scratch_cards, match_room_presence.
-- That's ~25 more policies — sized for one focused sprint.
