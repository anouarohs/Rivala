-- ════════════════════════════════════════════════════════════════════════
-- 0122 — RLS (select auth.uid()) plan-cache wrap, tier 3 FINAL (v18.1.13)
-- ════════════════════════════════════════════════════════════════════════
-- Final tier of the RLS wrap pass started in 0120 (tier-1) and continued
-- in 0121 (tier-2). Closes GAP-09 from the v18.1.7 audit completely.
--
-- Covers ~40 remaining policies on the long-tail of user-owned tables:
-- chat sub-tables, match data, games (shootout/wheel/scratch), premium/IAP,
-- legal (eula/export), rate-limit state, battle pass, mining, user reports,
-- avatars, rate limits.
--
-- After this migration, every CREATE POLICY clause referencing auth.uid()
-- as a per-row predicate uses (select auth.uid()) and benefits from
-- Postgres InitPlan caching.
--
-- LAW-06 (append-only). Same DROP IF EXISTS + CREATE pattern, atomic
-- per Supabase implicit-transaction-per-file. Semantics ZERO change.
-- ════════════════════════════════════════════════════════════════════════

-- ── core (0004) ───────────────────────────────────────────────────────
DROP POLICY IF EXISTS "username_history_select_self" ON username_history;
CREATE POLICY "username_history_select_self" ON username_history FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "device_select_self" ON device_installations;
CREATE POLICY "device_select_self" ON device_installations FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── match_follows (0005) ──────────────────────────────────────────────
DROP POLICY IF EXISTS "match_follows_select_self" ON match_follows;
CREATE POLICY "match_follows_select_self" ON match_follows FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "match_follows_insert_self" ON match_follows;
CREATE POLICY "match_follows_insert_self" ON match_follows FOR INSERT
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "match_follows_delete_self" ON match_follows;
CREATE POLICY "match_follows_delete_self" ON match_follows FOR DELETE
  USING ((select auth.uid()) = user_id);

-- ── chat sub-tables (0008) ────────────────────────────────────────────
DROP POLICY IF EXISTS "reactions_insert_self" ON chat_reactions;
CREATE POLICY "reactions_insert_self" ON chat_reactions FOR INSERT
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "reactions_delete_self" ON chat_reactions;
CREATE POLICY "reactions_delete_self" ON chat_reactions FOR DELETE
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "mute_select_self" ON mute_history;
CREATE POLICY "mute_select_self" ON mute_history FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "blocked_select_self" ON blocked_users;
CREATE POLICY "blocked_select_self" ON blocked_users FOR SELECT
  USING ((select auth.uid()) = blocker_id);

DROP POLICY IF EXISTS "blocked_insert_self" ON blocked_users;
CREATE POLICY "blocked_insert_self" ON blocked_users FOR INSERT
  WITH CHECK ((select auth.uid()) = blocker_id AND blocker_id != blocked_id);

DROP POLICY IF EXISTS "blocked_delete_self" ON blocked_users;
CREATE POLICY "blocked_delete_self" ON blocked_users FOR DELETE
  USING ((select auth.uid()) = blocker_id);

-- ── user_badges + user_mission_progress + referrals (0011) ────────────
DROP POLICY IF EXISTS "ub_update_self" ON user_badges;
CREATE POLICY "ub_update_self" ON user_badges FOR UPDATE
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "ump_select_self" ON user_mission_progress;
CREATE POLICY "ump_select_self" ON user_mission_progress FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "ump_update_self" ON user_mission_progress;
CREATE POLICY "ump_update_self" ON user_mission_progress FOR UPDATE
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "ref_select_self" ON referrals;
CREATE POLICY "ref_select_self" ON referrals FOR SELECT
  USING ((select auth.uid()) = referrer_id OR (select auth.uid()) = referee_id);

-- ── avatars (0035) ────────────────────────────────────────────────────
DROP POLICY IF EXISTS "Users can view their own inventory" ON avatar_inventory;
CREATE POLICY "Users can view their own inventory"
    ON avatar_inventory FOR SELECT
    USING ((select auth.uid()) = user_id);

-- ── shootout (0036) ───────────────────────────────────────────────────
DROP POLICY IF EXISTS "Users can view their shootout stats" ON shootout_stats;
CREATE POLICY "Users can view their shootout stats" ON shootout_stats FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can view their shootout logs" ON shootout_logs;
CREATE POLICY "Users can view their shootout logs" ON shootout_logs FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── wheel (0037) ──────────────────────────────────────────────────────
DROP POLICY IF EXISTS "Users can view their wheel stats" ON wheel_stats;
CREATE POLICY "Users can view their wheel stats" ON wheel_stats FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "Users can view their wheel logs" ON wheel_logs;
CREATE POLICY "Users can view their wheel logs" ON wheel_logs FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── prediction_rate_limits (0046) ─────────────────────────────────────
DROP POLICY IF EXISTS users_own_rate_limits ON prediction_rate_limits;
CREATE POLICY users_own_rate_limits
  ON prediction_rate_limits
  FOR ALL
  USING ((select auth.uid()) = user_id);

-- ── match_room_presence (0054) ────────────────────────────────────────
DROP POLICY IF EXISTS "match_presence_select_self" ON match_room_presence;
CREATE POLICY "match_presence_select_self" ON match_room_presence
  FOR SELECT USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "match_presence_insert_self" ON match_room_presence;
CREATE POLICY "match_presence_insert_self" ON match_room_presence
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "match_presence_update_self" ON match_room_presence;
CREATE POLICY "match_presence_update_self" ON match_room_presence
  FOR UPDATE USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

-- ── coin_drop_claims (0058) ───────────────────────────────────────────
DROP POLICY IF EXISTS "coin_drop_claims_select_self" ON coin_drop_claims;
CREATE POLICY "coin_drop_claims_select_self" ON coin_drop_claims
  FOR SELECT USING ((select auth.uid()) = user_id);

-- ── tipster_xp_transactions (0059) ────────────────────────────────────
DROP POLICY IF EXISTS "txp_select_self" ON tipster_xp_transactions;
CREATE POLICY "txp_select_self" ON tipster_xp_transactions
  FOR SELECT USING ((select auth.uid()) = tipster_id);

-- ── tipster_profile_pins (0063 — OR clause) ───────────────────────────
DROP POLICY IF EXISTS "tpp_select_public_or_self" ON tipster_profile_pins;
CREATE POLICY "tpp_select_public_or_self" ON tipster_profile_pins
  FOR SELECT USING (
    moderation_status = 'approved'
    OR (select auth.uid()) = tipster_id
  );

-- ── totw_votes (0064) ─────────────────────────────────────────────────
DROP POLICY IF EXISTS "totw_votes_self_select" ON totw_votes;
CREATE POLICY "totw_votes_self_select" ON totw_votes
  FOR SELECT USING ((select auth.uid()) = voter_id);

-- ── scratch_cards (0072) ──────────────────────────────────────────────
DROP POLICY IF EXISTS "scratch_select_self" ON scratch_cards;
CREATE POLICY "scratch_select_self" ON scratch_cards
  FOR SELECT USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "scratch_insert_self" ON scratch_cards;
CREATE POLICY "scratch_insert_self" ON scratch_cards
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

-- ── user_subscriptions (0074) ─────────────────────────────────────────
DROP POLICY IF EXISTS "sub_select_self" ON user_subscriptions;
CREATE POLICY "sub_select_self" ON user_subscriptions
  FOR SELECT USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "sub_insert_self" ON user_subscriptions;
CREATE POLICY "sub_insert_self" ON user_subscriptions
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

-- ── user_reports (0076 — reporter_id with != self anti-spam) ──────────
-- Both auth.uid() calls in the INSERT predicate are wrapped: reporter_id
-- check AND the != self anti-self-report check.
DROP POLICY IF EXISTS "reports_select_own" ON user_reports;
CREATE POLICY "reports_select_own" ON user_reports FOR SELECT
  USING (reporter_id = (select auth.uid()));

DROP POLICY IF EXISTS "reports_insert_self" ON user_reports;
CREATE POLICY "reports_insert_self" ON user_reports FOR INSERT
  WITH CHECK (
    reporter_id = (select auth.uid())
    AND reported_user_id != (select auth.uid())
  );

-- ── eula_acceptances (0081) ───────────────────────────────────────────
DROP POLICY IF EXISTS "eula_select_self" ON eula_acceptances;
CREATE POLICY "eula_select_self" ON eula_acceptances
  FOR SELECT USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "eula_upsert_self" ON eula_acceptances;
CREATE POLICY "eula_upsert_self" ON eula_acceptances
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "eula_update_self" ON eula_acceptances;
CREATE POLICY "eula_update_self" ON eula_acceptances
  FOR UPDATE USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

-- ── user_export_requests (0082) ───────────────────────────────────────
DROP POLICY IF EXISTS "uer_select_self" ON user_export_requests;
CREATE POLICY "uer_select_self" ON user_export_requests
  FOR SELECT USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "uer_insert_self" ON user_export_requests;
CREATE POLICY "uer_insert_self" ON user_export_requests
  FOR INSERT WITH CHECK ((select auth.uid()) = user_id);

-- ── chat_rate_limit_state (0093) ──────────────────────────────────────
DROP POLICY IF EXISTS "chat_rate_limit_select_own" ON chat_rate_limit_state;
CREATE POLICY "chat_rate_limit_select_own"
  ON chat_rate_limit_state FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

-- ── chat_cooldown_bypasses (0094 — OR gifted_by) ──────────────────────
DROP POLICY IF EXISTS "chat_bypasses_select_own" ON chat_cooldown_bypasses;
CREATE POLICY "chat_bypasses_select_own"
  ON chat_cooldown_bypasses FOR SELECT
  TO authenticated
  USING (
    user_id = (select auth.uid())
    OR gifted_by = (select auth.uid())
  );

-- ── ef_rate_limit_state (0096) ────────────────────────────────────────
DROP POLICY IF EXISTS "ef_rate_limit_select_own" ON ef_rate_limit_state;
CREATE POLICY "ef_rate_limit_select_own"
  ON ef_rate_limit_state FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

-- ── user_battle_pass (0106) ───────────────────────────────────────────
DROP POLICY IF EXISTS "user_bp_select_own" ON user_battle_pass;
CREATE POLICY "user_bp_select_own" ON user_battle_pass
  FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "user_bp_insert_own" ON user_battle_pass;
CREATE POLICY "user_bp_insert_own" ON user_battle_pass
  FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

-- ── match_power_pack_purchases (0109) ─────────────────────────────────
DROP POLICY IF EXISTS "match_pp_select_own" ON match_power_pack_purchases;
CREATE POLICY "match_pp_select_own"
  ON match_power_pack_purchases
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

-- ── mining_blocks (0115) ──────────────────────────────────────────────
DROP POLICY IF EXISTS "mining_blocks_select_own" ON mining_blocks;
CREATE POLICY "mining_blocks_select_own" ON mining_blocks
  FOR SELECT TO authenticated
  USING (user_id = (select auth.uid()));

-- ════════════════════════════════════════════════════════════════════════
-- Closure note
-- ════════════════════════════════════════════════════════════════════════
-- After 0120 (tier-1, 7 policies) + 0121 (tier-2, 20 policies) + this
-- file (tier-3, ~40 policies) = ~67 policy wraps total.
--
-- Remaining unwrapped auth.uid() references in migrations are either:
--   1. Inside RPC function bodies (`v_user_id := auth.uid()`) — these
--      execute ONCE per call, no per-row issue.
--   2. Inside subqueries (`SELECT … WHERE id = auth.uid()`) — Postgres
--      already plan-caches at subquery boundaries.
--   3. Inside admin-bypass clauses (`is_rivala_admin(auth.uid())`) — same
--      subquery semantics, low call volume.
--
-- GAP-09 from the v18.1.7 audit doc is now CLOSED.
--
-- After apply, run Supabase advisor `get_advisors(type: 'performance')`
-- — expect zero `auth_rls_initplan` hits on any wrapped table.
-- ════════════════════════════════════════════════════════════════════════
