/// <reference lib="deno.ns" />

/**
 * chat-bypass-purchase Edge Function (v16 CDC-016 / PRC-009)
 *
 * Lets a user spend R-Coins (or claim a free daily / rewarded-ad token)
 * to bypass the chat cooldown for a fixed duration.
 *
 * Tiers (CDC-019):
 *   '5min'  : 20 R-Coins  · 300s
 *   '30min' : 80 R-Coins  · 1800s   (40% discount vs 5×20)
 *   '2h'    : 200 R-Coins · 7200s
 *
 * Stand Day/Week/Month tiers go through StoreKit IAP (verify-receipt EF),
 * not this endpoint — they grant 24h+ bypasses indirectly via the
 * profiles.premium_until + chat_rate_limit_state tier resolution.
 *
 * Bypass windows are STACKABLE: if the user already has an active bypass,
 * the new duration is added on top of `MAX(existing.bypass_until, NOW())`.
 *
 * Sources:
 *   - 0094_chat_bypass.sql (chat_cooldown_bypasses table)
 *   - 0093_chat_rate_limit.sql (chat_rate_limit_state.bypass_until column)
 *   - credit_coins / debit_coins RPCs (existing economy)
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

interface BypassRequest {
  /** Tier code: '5min' | '30min' | '2h'. */
  tier?: string;
  /** Optional source: 'rcoin' (default) | 'rewarded_ad' | 'free_daily'. */
  source?: string;
  /** Optional room context. */
  room_id?: string;
  /** Optional ad reward token (signed by AdMob SSV) when source=rewarded_ad. */
  ad_reward_token?: string;
}

interface TierConfig {
  durationSeconds: number;
  costRcoin: number;
}

const TIERS: Record<string, TierConfig> = {
  "5min": { durationSeconds: 300, costRcoin: 20 },
  "30min": { durationSeconds: 1800, costRcoin: 80 },
  "2h": { durationSeconds: 7200, costRcoin: 200 },
};

const log = makeLogger("chat-bypass-purchase");

Deno.serve(async (req: Request) => {
  const cors = handleCors(req);
  if (cors) return cors;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  let userId: string;
  try {
    const auth = await requireAuth(req);
    userId = auth.id;
  } catch (e) {
    if (e instanceof Response) return e;
    return errorCodeResponse("UNAUTHORIZED", 401);
  }

  let body: BypassRequest;
  try {
    body = (await req.json()) as BypassRequest;
  } catch {
    return errorCodeResponse("INVALID_BODY", 400);
  }

  const tier = (body.tier ?? "").trim();
  const tierConfig = TIERS[tier];
  if (!tierConfig) {
    return errorCodeResponse("INVALID_TIER", 400, {
      valid_tiers: Object.keys(TIERS),
    });
  }

  const source = (body.source ?? "rcoin").trim();
  if (!["rcoin", "rewarded_ad", "free_daily"].includes(source)) {
    return errorCodeResponse("INVALID_SOURCE", 400);
  }

  const admin = createAdminClient();

  // 1. Source-specific validation.
  let actualCost = tierConfig.costRcoin;
  if (source === "rewarded_ad" || source === "free_daily") {
    actualCost = 0;
  }

  if (source === "free_daily") {
    // Check user hasn't claimed today.
    const startOfDay = new Date();
    startOfDay.setUTCHours(0, 0, 0, 0);
    const { count } = await admin
      .from("chat_cooldown_bypasses")
      .select("id", { count: "exact", head: true })
      .eq("user_id", userId)
      .eq("source", "free_daily")
      .gte("created_at", startOfDay.toISOString());
    if ((count ?? 0) >= 1) {
      return errorCodeResponse("DAILY_FREE_ALREADY_CLAIMED", 429);
    }
  }

  if (source === "rewarded_ad") {
    // For now require a non-empty token; real SSV validation happens in a
    // separate verify-ad-reward EF (ADX-035 future work).
    if (!body.ad_reward_token || body.ad_reward_token.length < 8) {
      return errorCodeResponse("AD_TOKEN_REQUIRED", 400);
    }
  }

  // 2. R-Coin debit (atomic) when paying.
  if (source === "rcoin" && actualCost > 0) {
    const { error: debitErr } = await admin.rpc("debit_coins", {
      p_user_id: userId,
      p_amount: actualCost,
      p_reason: "chat_bypass",
      p_reference_id: null,
    });
    if (debitErr) {
      const msg = debitErr.message ?? "";
      if (msg.toLowerCase().includes("insufficient")) {
        return errorCodeResponse("INSUFFICIENT_COINS", 402, {
          required: actualCost,
        });
      }
      log.error("debit_failed", { reason: msg });
      return errorCodeResponse("DEBIT_FAILED", 500);
    }
  }

  // 3. Compute new bypass window — stackable.
  const now = new Date();
  const { data: existingState } = await admin
    .from("chat_rate_limit_state")
    .select("bypass_until")
    .eq("user_id", userId)
    .maybeSingle();

  let baseTs = now.getTime();
  if (existingState?.bypass_until) {
    const existingTs = new Date(existingState.bypass_until).getTime();
    if (existingTs > baseTs) baseTs = existingTs;
  }
  const expiresAt = new Date(baseTs + tierConfig.durationSeconds * 1000);

  // 4. Insert bypass receipt.
  const { data: receipt, error: insertErr } = await admin
    .from("chat_cooldown_bypasses")
    .insert({
      user_id: userId,
      room_id: body.room_id ?? null,
      cost_rcoin: actualCost,
      duration_seconds: tierConfig.durationSeconds,
      activated_at: now.toISOString(),
      expires_at: expiresAt.toISOString(),
      source,
    })
    .select("id, expires_at, cost_rcoin, duration_seconds")
    .single();

  if (insertErr) {
    log.error("receipt_insert_failed", { reason: insertErr.message });
    // Refund the debit if we already debited.
    if (source === "rcoin" && actualCost > 0) {
      await admin.rpc("credit_coins", {
        p_user_id: userId,
        p_amount: actualCost,
        p_reason: "chat_bypass_refund",
        p_reference_id: null,
      });
    }
    return errorCodeResponse("RECEIPT_FAILED", 500);
  }

  // 5. Mirror bypass_until on the rate limit state row (single source for fast EF reads).
  await admin.from("chat_rate_limit_state").upsert(
    {
      user_id: userId,
      bypass_until: expiresAt.toISOString(),
      updated_at: now.toISOString(),
    },
    { onConflict: "user_id" },
  );

  log.info("bypass_purchased", {
    user_id: userId,
    tier,
    source,
    cost: actualCost,
    duration_s: tierConfig.durationSeconds,
    expires_at: expiresAt.toISOString(),
  });

  return jsonResponse({
    success: true,
    receipt_id: receipt.id,
    expires_at: receipt.expires_at,
    duration_seconds: receipt.duration_seconds,
    cost_rcoin: receipt.cost_rcoin,
    source,
  });
});
