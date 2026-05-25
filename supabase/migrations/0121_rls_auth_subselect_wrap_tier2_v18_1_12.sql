-- ════════════════════════════════════════════════════════════════════════
-- 0121 — RLS (select auth.uid()) plan-cache wrap, tier 2 (v18.1.12)
-- ════════════════════════════════════════════════════════════════════════
-- Continuation of 0120 (v18.1.11) tier-1. Wraps bare auth.uid() with
-- (select auth.uid()) on the user-data + identity + tipster + notification
-- surfaces — the second-busiest cluster after coin_transactions / predictions
-- / chat_messages.
--
-- 20 policies recreated across 10 tables:
--   • profiles (2)               — every profile update + insert at signup
--   • xp_transactions (1)        — every XP history scroll
--   • purchases (1)              — every wallet IAP receipt view
--   • iap_refunds (1)            — every refund audit read
--   • fcm_tokens (3)             — every push-token register / update
--   • notifications (2)          — every notification center open
--   • user_inventory (1)         — every cosmetic / consumable check
--   • item_usage_log (1)         — every usage history read
--   • tipster_profiles (3)       — tipster mode activate + edit
--   • tipster_follows (5)        — every follow/unfollow toggle
--
-- Same approach as 0120: DROP POLICY IF EXISTS + CREATE POLICY in one
-- migration file. Supabase runs each migration in an implicit transaction
-- so the swap is atomic. Semantics are ZERO change — only the per-row
-- auth.uid() call becomes a plan-cached InitPlan.
--
-- Tier 3 (chat sub-tables, match, premium, games, idempotency) queued
-- for v18.1.13.
-- ════════════════════════════════════════════════════════════════════════

-- ── profiles (0002) ───────────────────────────────────────────────────
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING ((select auth.uid()) = id);

DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;
CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK ((select auth.uid()) = id);

-- ── xp_transactions (0007) ────────────────────────────────────────────
DROP POLICY IF EXISTS "xp_select_self" ON xp_transactions;
CREATE POLICY "xp_select_self" ON xp_transactions FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── purchases (0007) ──────────────────────────────────────────────────
DROP POLICY IF EXISTS "purchases_select_self" ON purchases;
CREATE POLICY "purchases_select_self" ON purchases FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── iap_refunds (0007) ────────────────────────────────────────────────
DROP POLICY IF EXISTS "iap_refunds_select_self" ON iap_refunds;
CREATE POLICY "iap_refunds_select_self" ON iap_refunds FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── fcm_tokens (0012) ─────────────────────────────────────────────────
DROP POLICY IF EXISTS "fcm_select_self" ON fcm_tokens;
CREATE POLICY "fcm_select_self" ON fcm_tokens FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "fcm_insert_self" ON fcm_tokens;
CREATE POLICY "fcm_insert_self" ON fcm_tokens FOR INSERT
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "fcm_update_self" ON fcm_tokens;
CREATE POLICY "fcm_update_self" ON fcm_tokens FOR UPDATE
  USING ((select auth.uid()) = user_id);

-- ── notifications (0012) ──────────────────────────────────────────────
DROP POLICY IF EXISTS "notif_select_self" ON notifications;
CREATE POLICY "notif_select_self" ON notifications FOR SELECT
  USING ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "notif_update_self" ON notifications;
CREATE POLICY "notif_update_self" ON notifications FOR UPDATE
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

-- ── user_inventory (0028) ─────────────────────────────────────────────
DROP POLICY IF EXISTS "inventory_select_self" ON user_inventory;
CREATE POLICY "inventory_select_self" ON user_inventory FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── item_usage_log (0028) ─────────────────────────────────────────────
DROP POLICY IF EXISTS "usage_select_self" ON item_usage_log;
CREATE POLICY "usage_select_self" ON item_usage_log FOR SELECT
  USING ((select auth.uid()) = user_id);

-- ── tipster_profiles (0009 + 0020 — duplicate policies on same table) ─
-- 0009 created tipster_update_self; 0020 created tipster_profiles_*.
-- Both exist (Postgres OR's policies) — wrap all so the table is fully
-- plan-cached regardless of which one ends up serving a given query.

DROP POLICY IF EXISTS "tipster_update_self" ON tipster_profiles;
CREATE POLICY "tipster_update_self" ON tipster_profiles FOR UPDATE
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

DROP POLICY IF EXISTS "tipster_profiles_insert_self" ON tipster_profiles;
CREATE POLICY "tipster_profiles_insert_self"
  ON tipster_profiles FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

DROP POLICY IF EXISTS "tipster_profiles_update_self" ON tipster_profiles;
CREATE POLICY "tipster_profiles_update_self"
  ON tipster_profiles FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

-- ── tipster_follows (0009 + 0020 — same dup pattern) ──────────────────

DROP POLICY IF EXISTS "tf_insert_self" ON tipster_follows;
CREATE POLICY "tf_insert_self" ON tipster_follows FOR INSERT
  WITH CHECK ((select auth.uid()) = follower_id);

DROP POLICY IF EXISTS "tf_delete_self" ON tipster_follows;
CREATE POLICY "tf_delete_self" ON tipster_follows FOR DELETE
  USING ((select auth.uid()) = follower_id);

DROP POLICY IF EXISTS "tipster_follows_select_self" ON tipster_follows;
CREATE POLICY "tipster_follows_select_self"
  ON tipster_follows FOR SELECT
  TO authenticated
  USING (follower_id = (select auth.uid()));

DROP POLICY IF EXISTS "tipster_follows_insert_self" ON tipster_follows;
CREATE POLICY "tipster_follows_insert_self"
  ON tipster_follows FOR INSERT
  TO authenticated
  WITH CHECK (
    follower_id = (select auth.uid())
    AND follower_id != tipster_id
  );

DROP POLICY IF EXISTS "tipster_follows_delete_self" ON tipster_follows;
CREATE POLICY "tipster_follows_delete_self"
  ON tipster_follows FOR DELETE
  TO authenticated
  USING (follower_id = (select auth.uid()));

-- ── Verification ──────────────────────────────────────────────────────
-- Same as 0120 — run pg_stat_statements + Supabase advisor on staging.
-- Tables to spot-check: profiles, notifications, tipster_follows
-- (hottest after the tier-1 set).
--
-- ── Tier 3 queue (v18.1.13) ───────────────────────────────────────────
-- Remaining ~25 policies on:
--   chat_reactions, mute_history, chat_blocks (0008)
--   match_follows (0005)
--   username_history, device_installations (0004)
--   shootout_stats, shootout_logs (0036)
--   wheel_stats, wheel_logs (0037)
--   tipster_xp_transactions (0059)
--   coin_drop_claims (0058)
--   reaction_boost_awards (0055)
--   streak_multipliers_log (0056)
--   match_room_presence (0054)
--   totw_votes (0064)
--   tipster_profile_pins (0063 — complex OR clause, careful wrap)
--   eula_acceptances (0081)
--   user_export_requests (0082)
--   chat_rate_limit_state (0093)
--   chat_cooldown_bypasses (0094 — OR gifted_by, careful wrap)
--   ef_rate_limit_state (0096)
--   user_battle_pass (0106)
--   match_pp (0109)
--   mining_blocks (0115)
--   user_reports (0076 — reporter_id)
--   scratch_cards (0072)
--   premium_subscription/user_subscriptions (0074 + 0087)
--   avatars (0035)
