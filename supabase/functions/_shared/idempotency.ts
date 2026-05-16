// v15.D7.015 - Idempotency wrapper for state-changing Edge Functions.
//
// Pattern: callers pass an Idempotency-Key header (UUID, client-generated).
// withIdempotency(...) checks the keys table; on cache hit returns the
// stored response. On cache miss, runs the handler and stores its
// response (status + body) before returning. Subsequent retries with
// the same key get the same response without re-running the handler.
//
// 24h TTL is enforced by a daily cron in Supabase that DELETEs from
// idempotency_keys WHERE created_at < now() - interval '24 hours'.
// See docs/PERF_MONITORING.md for the cron schedule.

import { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { errorResponse } from "./error.ts";

interface CachedResponse {
  status: number;
  body: unknown;
}

export async function withIdempotency(
  admin: SupabaseClient,
  fn: string,
  req: Request,
  userId: string | null,
  handler: () => Promise<Response>,
): Promise<Response> {
  const key = req.headers.get("Idempotency-Key");
  if (!key) {
    // No key, no idempotency. The handler runs as usual.
    return handler();
  }

  // 1. Lookup.
  const { data: existing } = await admin
    .from("idempotency_keys")
    .select("response, status")
    .eq("key", key)
    .maybeSingle();

  if (existing) {
    return new Response(JSON.stringify(existing.response), {
      status: existing.status,
      headers: { "Content-Type": "application/json" },
    });
  }

  // 2. Run handler.
  let response: Response;
  try {
    response = await handler();
  } catch (e) {
    // Surface internal errors as 500; never cache a 500 (one-off
    // failures should be retryable).
    console.error(`[idempotency] handler threw: ${e}`);
    return errorResponse("INTERNAL_ERROR", 500);
  }

  // 3. Cache 2xx responses only.
  if (response.status >= 200 && response.status < 300) {
    let bodyClone: unknown = null;
    try {
      bodyClone = await response.clone().json();
    } catch (_) {
      // Non-JSON body; skip caching.
      return response;
    }
    await admin.from("idempotency_keys").upsert({
      key,
      fn,
      user_id: userId,
      response: bodyClone,
      status: response.status,
    });
  }

  return response;
}
