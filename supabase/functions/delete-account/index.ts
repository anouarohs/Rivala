/// <reference lib="deno.ns" />

/**
 * delete-account Edge Function (D7.042 / D7.043 / D8.018)
 *
 * Hard-deletes the authenticated user's account per Apple App Review
 * 5.1.1(v) and GDPR Article 17 ("right to erasure").
 *
 * Flow:
 *   1. Verify JWT + extract user_id.
 *   2. Cascade-delete every user-owned row across known tables. Where
 *      ON DELETE CASCADE is already in place at the schema level, the
 *      DELETE on profiles + auth.users is sufficient; we still execute
 *      explicit deletes on tables without FK cascade for defence in
 *      depth.
 *   3. INSERT into audit_logs (action='account_deletion').
 *   4. DELETE FROM auth.users via service_role (final step).
 *   5. Return { success: true } or structured error envelope.
 *
 * Once auth.users row is gone the JWT is invalidated server-side; the
 * client signs out locally and routes to /onboarding.
 *
 * Idempotent: re-calling with the same JWT after a successful run
 * returns 401 because the user no longer exists.
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("delete-account");

// Tables that carry a user_id (or equivalent FK) and may not all have
// ON DELETE CASCADE. Listed in dependency order so a server-side audit
// can confirm coverage without diffing every migration.
const USER_OWNED_TABLES: { table: string; column: string }[] = [
  { table: "predictions", column: "user_id" },
  { table: "tipster_follows", column: "follower_id" },
  { table: "tipster_follows", column: "tipster_id" },
  { table: "stand_bookings", column: "tipster_user_id" },
  { table: "moderation_reports", column: "reporter_id" },
  { table: "moderation_reports", column: "reported_user_id" },
  { table: "fcm_tokens", column: "user_id" },
  { table: "analytics_events", column: "user_id" },
  { table: "notifications", column: "user_id" },
  { table: "user_inventory", column: "user_id" },
  { table: "user_badges", column: "user_id" },
  { table: "user_mission_progress", column: "user_id" },
  { table: "streak_multipliers_log", column: "user_id" },
  { table: "reaction_boost_awards", column: "user_id" },
  { table: "coin_drop_claims", column: "user_id" },
  { table: "tipster_xp_transactions", column: "tipster_id" },
  { table: "profile_views", column: "viewed_user_id" },
  { table: "profile_views", column: "viewer_user_id" },
  { table: "external_link_clicks", column: "tipster_user_id" },
  { table: "wheel_stats", column: "user_id" },
  { table: "wheel_logs", column: "user_id" },
  { table: "shootout_stats", column: "user_id" },
  { table: "shootout_logs", column: "user_id" },
  { table: "avatar_inventory", column: "user_id" },
  { table: "item_usage_log", column: "user_id" },
  { table: "scratch_cards", column: "user_id" },
  { table: "scratch_stats", column: "user_id" },
  { table: "prediction_rate_limits", column: "user_id" },
  { table: "match_room_presence", column: "user_id" },
  { table: "quiz_answers", column: "user_id" },
  { table: "referrals", column: "referrer_id" },
  { table: "referrals", column: "referee_id" },
  { table: "user_subscriptions", column: "user_id" },
  { table: "eula_acceptances", column: "user_id" },
  { table: "tipster_profiles", column: "user_id" },
];

Deno.serve(async (req: Request) => {
  const cors = handleCors(req);
  if (cors) return cors;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  let userId: string;
  let userEmail: string | undefined;
  try {
    const auth = await requireAuth(req);
    userId = auth.id;
    userEmail = auth.email;
  } catch (e) {
    if (e instanceof Response) return e;
    return errorCodeResponse("UNAUTHORIZED", 401);
  }

  const admin = createAdminClient();

  log.info("cascade_started", { user_id: userId });

  // 1. Defence-in-depth deletes (some tables may be missing CASCADE).
  for (const { table, column } of USER_OWNED_TABLES) {
    const { error } = await admin.from(table).delete().eq(column, userId);
    if (error) {
      // Log + continue - missing tables (e.g. dropped) shouldn't abort.
      log.warn("delete_table_failed", {
        user_id: userId,
        table,
        column,
        reason: error.message,
      });
    }
  }

  // 2. Audit log BEFORE profile delete so actor_id FK is still valid.
  const { error: auditErr } = await admin.from("audit_logs").insert({
    actor_id: userId,
    action: "account_deletion",
    meta: { email: userEmail ?? null, source: "delete-account-ef" },
  });
  if (auditErr) {
    log.error("audit_log_insert_failed", {
      user_id: userId,
      reason: auditErr.message,
    });
    // Still proceed - we cannot block deletion on audit failure.
  }

  // 3. Profile row.
  const { error: profileErr } = await admin
    .from("profiles")
    .delete()
    .eq("id", userId);
  if (profileErr) {
    log.error("profile_delete_failed", {
      user_id: userId,
      reason: profileErr.message,
    });
    return errorCodeResponse("PROFILE_DELETE_FAILED", 500, {
      reason: profileErr.message,
    });
  }

  // 4. auth.users row - final step, invalidates the JWT.
  const { error: authErr } = await admin.auth.admin.deleteUser(userId);
  if (authErr) {
    log.error("auth_user_delete_failed", {
      user_id: userId,
      reason: authErr.message,
    });
    return errorCodeResponse("AUTH_DELETE_FAILED", 500, {
      reason: authErr.message,
    });
  }

  log.info("cascade_completed", { user_id: userId });
  return jsonResponse({ success: true });
});
