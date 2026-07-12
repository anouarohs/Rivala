/// <reference lib="deno.ns" />

/**
 * apply-referral Edge Function (D4.032 / D9.021)
 *
 * Wires the referee to a referrer via the referrer's 8-char
 * profiles.referral_code. Awards are deferred until the referee
 * settles their first prediction (status='completed' transition lives
 * in settle-predictions).
 *
 * This EF only:
 *   1. Validates the code and the referee identity.
 *   2. Inserts a referrals row with status='pending'.
 *   3. Returns { success, referral_id }.
 *
 * It is idempotent: a second call with the same referee_id returns
 * the existing row (or 409 if the code has changed since).
 */

import { handleCors, jsonResponse } from "../_shared/cors.ts";
import { errorResponse, HttpStatus } from "../_shared/error.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

interface ApplyBody {
  code?: string;
}

const log = makeLogger("apply-referral");

/// v18.3.48 — S104 B17 : populate the referee's signup_ip_hash so the
/// 0132 ip_cluster anti-farm check (dead until now — the column was never
/// written) catches burner farms signing up from one café IP. The apply
/// happens shortly after signup, so the request IP ≈ the signup IP.
/// One-way SHA-256, salted for privacy (IPv4 space is brute-forceable
/// unsalted). Comparison is equality-only, so any stable hash works.
/// Set a real secret in Supabase (IP_HASH_SALT) to rotate; the fallback
/// pepper is not a secret, just raises the casual-reversal bar.
async function ipHash(req: Request): Promise<string | null> {
  const fwd = req.headers.get("x-forwarded-for");
  const ip = (fwd ? fwd.split(",")[0] : "").trim();
  if (!ip) return null;
  const salt = Deno.env.get("IP_HASH_SALT") ?? "rivala-ref-v1";
  const bytes = new TextEncoder().encode(`${salt}:${ip}`);
  const buf = await crypto.subtle.digest("SHA-256", bytes);
  const view = new Uint8Array(buf);
  let hex = "";
  for (let i = 0; i < view.length; i++) {
    hex += view[i].toString(16).padStart(2, "0");
  }
  return hex;
}

Deno.serve(async (req: Request) => {
  const cors = handleCors(req);
  if (cors) return cors;

  if (req.method !== "POST") {
    return errorResponse("METHOD_NOT_ALLOWED", HttpStatus.BadRequest);
  }

  let userId: string;
  try {
    const auth = await requireAuth(req);
    userId = auth.id;
  } catch (e) {
    if (e instanceof Response) return e;
    return errorResponse("UNAUTHORIZED", HttpStatus.Unauthorized);
  }

  let body: ApplyBody;
  try {
    body = (await req.json()) as ApplyBody;
  } catch {
    return errorResponse("INVALID_BODY", HttpStatus.BadRequest);
  }

  const code = (body.code ?? "").trim().toUpperCase();
  if (!/^[A-Z0-9]{8}$/.test(code)) {
    return errorResponse("INVALID_CODE_FORMAT", HttpStatus.BadRequest);
  }

  const admin = createAdminClient();

  // 1. Resolve referrer.
  const { data: referrer, error: refErr } = await admin
    .from("profiles")
    .select("id")
    .eq("referral_code", code)
    .maybeSingle();
  if (refErr) {
    log.error("lookup_failed", { code, err: refErr.message });
    return errorResponse("LOOKUP_FAILED", HttpStatus.InternalServerError);
  }
  if (!referrer) {
    return errorResponse("CODE_NOT_FOUND", HttpStatus.NotFound);
  }
  if (referrer.id === userId) {
    return errorResponse("SELF_REFERRAL", HttpStatus.Conflict);
  }

  // 2. Idempotency: refuse if referee already has a row.
  const { data: existing } = await admin
    .from("referrals")
    .select("id, referrer_id, status")
    .eq("referee_id", userId)
    .maybeSingle();
  if (existing) {
    if (existing.referrer_id === referrer.id) {
      log.info("already_applied", { referee: userId, referrer: referrer.id });
      return jsonResponse({
        success: true,
        referral_id: existing.id,
        status: existing.status,
        already_applied: true,
      });
    }
    return errorResponse("ALREADY_REFERRED_OTHER", HttpStatus.Conflict);
  }

  // 3. Insert pending row.
  const { data: inserted, error: insertErr } = await admin
    .from("referrals")
    .insert({
      referrer_id: referrer.id,
      referee_id: userId,
      referral_code: code,
      status: "pending",
    })
    .select("id")
    .single();
  if (insertErr) {
    log.error("insert_failed", { err: insertErr.message });
    return errorResponse("INSERT_FAILED", HttpStatus.InternalServerError, {
      reason: insertErr.message,
    });
  }

  // 4. Best-effort: stamp the referee's signup_ip_hash (only if unset) so
  // the 0132 ip_cluster anti-farm check has data. NEVER blocks the
  // referral — a missing/failed hash just leaves the velocity gate as the
  // sole guard (the pre-B17 behaviour).
  try {
    const hash = await ipHash(req);
    if (hash) {
      await admin
        .from("profiles")
        .update({ signup_ip_hash: hash })
        .eq("id", userId)
        .is("signup_ip_hash", null);
    }
  } catch (e) {
    log.warn("ip_hash_skip", { err: e instanceof Error ? e.message : "?" });
  }

  log.info("applied", {
    referee: userId,
    referrer: referrer.id,
    referral_id: inserted.id,
  });

  return jsonResponse({
    success: true,
    referral_id: inserted.id,
    status: "pending",
  });
});
