/// <reference lib="deno.ns" />

/**
 * export-user-data Edge Function (D8.017 / D8.019)
 *
 * GDPR Article 15 (right to access) + Article 20 (right to portability).
 *
 * Flow:
 *   1. Verify JWT.
 *   2. Compile a JSON archive of every user-owned table:
 *      profile, predictions, follows, bookings, badges, mission progress,
 *      notifications metadata, R-Coin transactions, etc.
 *   3. Upload the archive to private bucket user-exports/<uid>/<id>.json
 *   4. Generate a signed URL valid 24h.
 *   5. UPSERT user_export_requests row to status='completed' + export_url.
 *   6. Send email via the existing send-push-notification flow OR a
 *      direct Resend HTTP call (TBD - sprint 5).
 *   7. Return { success, request_id, status, export_url? }.
 *
 * The user can then download the archive via a one-click link in their
 * email or directly from a Settings tile that polls user_export_requests.
 *
 * Rate-limit: defence-in-depth via partial unique index in migration
 * 0082; client UI also blocks re-requests within 24h.
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";

interface ExportArchive {
  exported_at: string;
  schema_version: string;
  user: { id: string; email?: string };
  data: Record<string, unknown[]>;
}

const TABLES_TO_EXPORT: { table: string; column: string }[] = [
  { table: "profiles", column: "id" },
  { table: "predictions", column: "user_id" },
  { table: "tipster_follows", column: "follower_id" },
  { table: "tipster_profiles", column: "user_id" },
  { table: "stand_bookings", column: "tipster_user_id" },
  { table: "user_badges", column: "user_id" },
  { table: "user_mission_progress", column: "user_id" },
  { table: "user_inventory", column: "user_id" },
  { table: "avatar_inventory", column: "user_id" },
  { table: "streak_multipliers_log", column: "user_id" },
  { table: "reaction_boost_awards", column: "user_id" },
  { table: "coin_drop_claims", column: "user_id" },
  { table: "tipster_xp_transactions", column: "tipster_id" },
  { table: "wheel_logs", column: "user_id" },
  { table: "shootout_logs", column: "user_id" },
  { table: "scratch_cards", column: "user_id" },
  { table: "eula_acceptances", column: "user_id" },
  { table: "user_subscriptions", column: "user_id" },
  { table: "referrals", column: "referrer_id" },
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

  // 1. Insert pending request row. The partial unique index will reject
  // duplicate pending rows for the same user.
  const { data: requestRow, error: insertErr } = await admin
    .from("user_export_requests")
    .insert({ user_id: userId, status: "pending" })
    .select("id")
    .single();
  if (insertErr) {
    if (insertErr.code === "23505") {
      return errorCodeResponse("PENDING_REQUEST_EXISTS", 409);
    }
    console.error("[export-user-data] insert err:", insertErr.message);
    return errorCodeResponse("INSERT_FAILED", 500);
  }
  const requestId = requestRow.id as string;

  // 2. Compile archive.
  const archive: ExportArchive = {
    exported_at: new Date().toISOString(),
    schema_version: "1.0",
    user: { id: userId, email: userEmail },
    data: {},
  };
  for (const { table, column } of TABLES_TO_EXPORT) {
    const { data, error } = await admin
      .from(table)
      .select("*")
      .eq(column, userId);
    if (error) {
      console.warn(
        `[export-user-data] non-fatal ${table}.${column}=${userId}: ${error.message}`,
      );
      archive.data[table] = [];
      continue;
    }
    archive.data[table] = data ?? [];
  }

  // 3. Upload to user-exports bucket.
  const archiveJson = JSON.stringify(archive, null, 2);
  const archivePath = `${userId}/${requestId}.json`;
  const { error: uploadErr } = await admin.storage
    .from("user-exports")
    .upload(archivePath, new TextEncoder().encode(archiveJson), {
      contentType: "application/json",
      upsert: true,
    });
  if (uploadErr) {
    console.error("[export-user-data] upload err:", uploadErr.message);
    await admin
      .from("user_export_requests")
      .update({ status: "failed", failure_code: "UPLOAD_FAILED" })
      .eq("id", requestId);
    return errorCodeResponse("UPLOAD_FAILED", 500);
  }

  // 4. Signed URL valid 24h.
  const { data: signed, error: signErr } = await admin.storage
    .from("user-exports")
    .createSignedUrl(archivePath, 60 * 60 * 24);
  if (signErr || !signed) {
    console.error("[export-user-data] sign err:", signErr?.message);
    await admin
      .from("user_export_requests")
      .update({ status: "failed", failure_code: "SIGN_FAILED" })
      .eq("id", requestId);
    return errorCodeResponse("SIGN_FAILED", 500);
  }

  // 5. Mark completed.
  await admin
    .from("user_export_requests")
    .update({
      status: "completed",
      export_url: signed.signedUrl,
      completed_at: new Date().toISOString(),
    })
    .eq("id", requestId);

  // 6. Email dispatch is deferred to a separate Resend integration EF
  // in sprint 5. For now the client polls user_export_requests and
  // surfaces the URL in-app once status='completed'.

  return jsonResponse({
    success: true,
    request_id: requestId,
    status: "completed",
    export_url: signed.signedUrl,
  });
});
