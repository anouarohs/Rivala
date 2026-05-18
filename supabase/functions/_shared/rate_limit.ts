// v16.ASL-001 / PRC-007 — Generic per-user rate limit helper.
//
// Reusable across all mutating Edge Functions to enforce per-user request
// budgets without duplicating the sliding-window logic that lives inline
// in submit-prediction. Each EF passes its own `endpoint` key so caps can
// be tuned per-endpoint.
//
// Storage: shared `ef_rate_limit_state` table (created in 0096_ef_rate_limit.sql).
// The check is non-transactional; for hot paths that need atomic guards
// (predictions, IAP), prefer a row-level lock or pgmq queue. For chat
// cooldown specifically, use chat_rate_limit_state (0093) which carries
// extra fields (bypass_until, room_id).
//
// Usage:
//   const limit = await checkRateLimit(admin, userId, "send-chat-message", {
//     windowSeconds: 60,
//     maxRequests: 20,
//   });
//   if (!limit.allowed) {
//     return errorResponse("RATE_LIMIT_ACTIVE", 429, {
//       retry_after_seconds: limit.retryAfterSeconds,
//     });
//   }

import { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

export interface RateLimitConfig {
  /** Sliding window length in seconds. */
  windowSeconds: number;
  /** Max requests allowed within the window. */
  maxRequests: number;
}

export interface RateLimitResult {
  allowed: boolean;
  /** Current request count in the window. */
  current: number;
  /** Seconds until the oldest request in the window expires. */
  retryAfterSeconds: number;
}

/**
 * Sliding-window rate limit check + increment.
 *
 * Algorithm:
 *   1. SELECT the row for (user_id, endpoint).
 *   2. If window_start < now() - windowSeconds, reset count to 1.
 *   3. Else if count >= maxRequests, return allowed=false with retryAfter.
 *   4. Else increment count and return allowed=true.
 *
 * Race condition note: two concurrent calls can both read count<max and
 * both increment, producing count=max+1 transiently. Acceptable for chat
 * (20 msgs/min cap is soft); not acceptable for IAP (use submit-prediction's
 * UPDATE-with-WHERE pattern instead).
 */
export async function checkRateLimit(
  admin: SupabaseClient,
  userId: string,
  endpoint: string,
  config: RateLimitConfig,
): Promise<RateLimitResult> {
  const now = new Date();
  const windowStart = new Date(now.getTime() - config.windowSeconds * 1000);

  const { data: existing } = await admin
    .from("ef_rate_limit_state")
    .select("window_start, count")
    .eq("user_id", userId)
    .eq("endpoint", endpoint)
    .maybeSingle();

  if (!existing || new Date(existing.window_start) < windowStart) {
    // New window or expired window: reset to 1.
    await admin.from("ef_rate_limit_state").upsert(
      {
        user_id: userId,
        endpoint,
        window_start: now.toISOString(),
        count: 1,
        updated_at: now.toISOString(),
      },
      { onConflict: "user_id,endpoint" },
    );
    return { allowed: true, current: 1, retryAfterSeconds: 0 };
  }

  const count = (existing.count as number) ?? 0;
  if (count >= config.maxRequests) {
    const elapsedMs = now.getTime() - new Date(existing.window_start).getTime();
    const retryAfterSeconds = Math.max(
      1,
      Math.ceil((config.windowSeconds * 1000 - elapsedMs) / 1000),
    );
    return { allowed: false, current: count, retryAfterSeconds };
  }

  await admin
    .from("ef_rate_limit_state")
    .update({ count: count + 1, updated_at: now.toISOString() })
    .eq("user_id", userId)
    .eq("endpoint", endpoint);

  return {
    allowed: true,
    current: count + 1,
    retryAfterSeconds: 0,
  };
}

/**
 * Convenience wrapper: returns null on allowed, or a 429 Response on blocked.
 *
 * Usage:
 *   const blocked = await guardRateLimit(admin, userId, "send-chat-message", {
 *     windowSeconds: 60, maxRequests: 20,
 *   });
 *   if (blocked) return blocked;
 */
export async function guardRateLimit(
  admin: SupabaseClient,
  userId: string,
  endpoint: string,
  config: RateLimitConfig,
): Promise<Response | null> {
  const result = await checkRateLimit(admin, userId, endpoint, config);
  if (result.allowed) return null;

  // Use the legacy errorResponse shape from cors.ts to match existing client expectations.
  const { errorCodeResponse } = await import("./cors.ts");
  return errorCodeResponse("RATE_LIMIT_ACTIVE", 429, {
    retry_after_seconds: result.retryAfterSeconds,
    endpoint,
  });
}

/**
 * Default rate limit configs per endpoint family.
 * Override in EF if a tighter or looser cap is needed.
 */
export const RATE_LIMIT_PRESETS = {
  /** Chat send: 20 messages per minute (tier-aware refinement happens in chat_rate_limit_state). */
  chatSend: { windowSeconds: 60, maxRequests: 20 } as RateLimitConfig,
  /** Mini-game (wheel/scratch/shootout): 5 per minute soft cap. */
  miniGame: { windowSeconds: 60, maxRequests: 5 } as RateLimitConfig,
  /** Mutation default: 30 per minute. */
  mutation: { windowSeconds: 60, maxRequests: 30 } as RateLimitConfig,
  /** Reward claim (ads, missions): 10 per minute. */
  rewardClaim: { windowSeconds: 60, maxRequests: 10 } as RateLimitConfig,
} as const;
