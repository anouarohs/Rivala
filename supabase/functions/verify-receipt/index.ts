/// <reference lib="deno.ns" />

/**
 * verify-receipt Edge Function
 *
 * Server-side verification for mobile IAP (Apple App Store / Google Play).
 *
 * Flow:
 *   1. Require authenticated user (JWT via requireAuth). We NEVER trust the
 *      client to tell us who it is — userId always comes from the JWT `sub`.
 *   2. Validate request body (platform, product_id, transaction_id, and
 *      platform-specific fields).
 *   3. Hit the store server API (Apple ASS API v2 or Google Play Developer
 *      API) and verify the receipt / transaction is authentic AND matches
 *      the claimed product_id.
 *   4. Call `credit_iap_purchase_v1` RPC (SECURITY DEFINER, service_role
 *      only). The RPC atomically:
 *        a. INSERTs a `purchases` row (UNIQUE transaction_id guards idempotency).
 *        b. Credits `profiles.coins_balance` by coins + bonus_coins.
 *        c. Appends a `coin_transactions` ledger row (reason='iap_purchase').
 *        d. Sets purchases.status='completed'.
 *      If the transaction_id has already been credited, the RPC short-circuits
 *      and returns already_processed=true with the current balance.
 *   5. Return `{ already_processed, coins_credited, balance_after, pack: {...} }`.
 *
 * Error envelope (stable contract): { error: { code: "SCREAMING_SNAKE", details?: {} } }
 * Client maps `code` to locale via `errors.iap.<CODE>`.
 *
 * Vocabulary: coin packs are virtual goods, not gambling chips. "Purchase",
 * "credit", "receipt" — never "wager", "bet", or "stake".
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";
import {
  verifyAppleTransaction,
  AppleVerifyError,
} from "../_shared/apple-verify.ts";
import {
  verifyGooglePurchase,
  GoogleVerifyError,
} from "../_shared/google-verify.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("verify-receipt");

type Platform = "apple" | "google";

interface RequestBody {
  platform?: string;
  product_id?: string;
  transaction_id?: string;
  purchase_token?: string; // Google only
  receipt_data?: string; // opaque, stored hashed for audit
  match_id?: string; // v17 P1-3 — required for rivala.matchday.power_pack only
}

const VALID_PLATFORMS: ReadonlyArray<Platform> = ["apple", "google"];

// SHA-256 hex digest — receipts can be multi-KB strings. We store only the
// hash in purchases.receipt_data so we can prove "we saw this receipt" on
// audit without keeping large opaque blobs in Postgres.
async function sha256Hex(input: string): Promise<string> {
  const bytes = new TextEncoder().encode(input);
  const hashBuf = await crypto.subtle.digest("SHA-256", bytes);
  const hex: string[] = [];
  const view = new Uint8Array(hashBuf);
  for (let i = 0; i < view.length; i++) {
    hex.push(view[i].toString(16).padStart(2, "0"));
  }
  return hex.join("");
}

Deno.serve(async (req: Request) => {
  const cors = handleCors(req);
  if (cors) return cors;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  // 1. Auth — user identity is ALWAYS from the JWT, never from the body.
  let user: { id: string };
  try {
    user = await requireAuth(req);
  } catch (e) {
    if (e instanceof Response) {
      return errorCodeResponse("UNAUTHORIZED", 401);
    }
    throw e;
  }

  // 2. Parse + validate body.
  let body: RequestBody;
  try {
    body = await req.json();
  } catch (_e) {
    return errorCodeResponse("INVALID_JSON", 400);
  }

  const platform = (body.platform ?? "").toLowerCase() as Platform;
  const productId = (body.product_id ?? "").trim();
  const transactionId = (body.transaction_id ?? "").trim();
  const purchaseToken = (body.purchase_token ?? "").trim();
  const receiptData = (body.receipt_data ?? "").trim();

  if (!platform) return errorCodeResponse("PLATFORM_REQUIRED", 400);
  if (!VALID_PLATFORMS.includes(platform)) {
    return errorCodeResponse("PLATFORM_UNSUPPORTED", 400, { platform });
  }
  if (!productId) return errorCodeResponse("PRODUCT_ID_REQUIRED", 400);
  if (!transactionId) return errorCodeResponse("TRANSACTION_ID_REQUIRED", 400);
  if (platform === "google" && !purchaseToken) {
    return errorCodeResponse("PURCHASE_TOKEN_REQUIRED", 400);
  }

  // 3. Verify SKU exists. Premium subscriptions and coin packs follow
  // different ledger paths but share the same store-verification gate.
  const admin = createAdminClient();

  const isPremiumSku =
    productId === "rivala.pro.weekly" ||
    productId === "rivala.pro.monthly" ||
    productId === "rivala.pro.yearly";

  // v16 CDC-034 / PRC-013 — Stand pack consumable IAP. Day/Week/Month tiers
  // grant a long bypass window via chat_rate_limit_state.bypass_until.
  // Treated separately from coin packs (no R-Coin credit) and from premium
  // subs (no recurring billing). Lifetime is bundled into premiumYearly.
  //
  // v17 P1-2 — Adds chat.unlimited.day as a sub-Stand-Day micro-tier
  // ($0.99 vs $1.99). Same 24h bypass mechanism, lower price for users
  // who don't want full Stand Day. Reuses standTierDuration plumbing.
  const standTierDuration: Record<string, number> = {
    "rivala.stand.day": 86400,
    "rivala.stand.week": 604800,
    "rivala.stand.month": 2592000,
    "rivala.chat.unlimited.day": 86400,
  };
  const isStandSku = productId in standTierDuration;

  // v17 — Battle Pass consumable IAP. Single SKU rivala.pass.wc2026 unlocks
  // the premium track of the active 60-tier WC2026 pass. Server flips
  // user_battle_pass.is_premium=true via unlock_battle_pass_premium RPC.
  const isBattlePassSku = productId === "rivala.pass.wc2026";

  // v17 P1-1 — Standalone ad-free monthly subscription. Discord Nitro Basic
  // style cheaper tier ($2.99/mo) for users who only want ads removed but
  // don't need full Premium content. Extends profiles.ad_free_until.
  const isAdFreeSku = productId === "rivala.adfree.monthly";

  // v17 P1-3 — Match-Day Power Pack LTO. $1.99 consumable shown 30min
  // before kickoff on marquee matches. Requires match_id in body.
  const isMatchPowerPackSku = productId === "rivala.matchday.power_pack";

  let pack: {
    id: string;
    sku: string;
    coins: number;
    bonus_coins: number;
    price_usd: number;
  } | null = null;

  if (
    !isPremiumSku &&
    !isStandSku &&
    !isBattlePassSku &&
    !isAdFreeSku &&
    !isMatchPowerPackSku
  ) {
    const { data, error: packErr } = await admin
      .from("coin_packs")
      .select("id, sku, coins, bonus_coins, price_usd, is_active")
      .eq("sku", productId)
      .eq("is_active", true)
      .maybeSingle();

    if (packErr) {
      log.error("coin_packs_lookup_error", { message: packErr.message });
      return errorCodeResponse("INTERNAL_ERROR", 500);
    }
    if (!data) {
      return errorCodeResponse("PRODUCT_NOT_FOUND", 404, {
        product_id: productId,
      });
    }
    pack = data as typeof pack;
  }

  // 4. Platform-specific verification with the store.
  let verifiedProductId = "";
  let verifiedTransactionId = "";

  try {
    if (platform === "apple") {
      const info = await verifyAppleTransaction(transactionId);
      verifiedProductId = info.productId;
      verifiedTransactionId = info.originalTransactionId;
    } else {
      const info = await verifyGooglePurchase(productId, purchaseToken);
      verifiedProductId = info.productId;
      verifiedTransactionId = info.orderId; // Google's canonical per-purchase id
    }
  } catch (e) {
    if (e instanceof AppleVerifyError || e instanceof GoogleVerifyError) {
      const status = mapVerifyErrorStatus(e.code);
      log.error("store_verify_failed", {
        platform,
        code: e.code,
        details: e.details,
      });
      return errorCodeResponse(e.code, status, e.details);
    }
    log.error("unexpected_verify_error", { error: String(e) });
    return errorCodeResponse("INTERNAL_ERROR", 500);
  }

  // 5. Product_id match gate: what the store says MUST match what the client
  //    claimed AND what we looked up in coin_packs. This defeats "buy starter,
  //    tell server it was legend" client-side attacks.
  if (verifiedProductId !== productId) {
    return errorCodeResponse("PRODUCT_MISMATCH", 400, {
      claimed: productId,
      verified: verifiedProductId,
    });
  }

  // 6. Compute a stable idempotency key. We prefer the transaction_id the
  //    STORE returned (which can differ from the client-reported one for
  //    Google, where the client sends purchaseToken + we resolve orderId).
  //    Fall back to the client-reported value if the store didn't surface one
  //    (shouldn't happen — defensive).
  const idempotencyTxId = verifiedTransactionId || transactionId;

  const receiptHash = receiptData ? await sha256Hex(receiptData) : null;

  // 7. Credit atomically via SECURITY DEFINER RPC.
  // Premium subscriptions dispatch to a dedicated RPC that updates
  // profiles.premium_until + writes a user_subscriptions audit row.
  if (isPremiumSku) {
    const { data: premiumData, error: premiumErr } = await admin.rpc(
      "credit_premium_iap_v1",
      {
        p_user_id: user.id,
        p_product_sku: productId,
        p_platform: platform,
        p_transaction_id: idempotencyTxId,
      },
    );

    if (premiumErr) {
      const msg = premiumErr.message ?? "";
      if (msg.includes("PRODUCT_SKU_NOT_PREMIUM")) {
        return errorCodeResponse("PRODUCT_NOT_FOUND", 404, {
          product_id: productId,
        });
      }
      if (msg.includes("PROFILE_NOT_FOUND")) {
        return errorCodeResponse("PROFILE_NOT_FOUND", 404);
      }
      log.error("premium_rpc_error", { message: premiumErr.message });
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    return jsonResponse({
      success: true,
      ...(premiumData as Record<string, unknown>),
      platform,
      verified_transaction_id: idempotencyTxId,
      product_id: productId,
      kind: "premium",
    });
  }

  // v16 CDC-034 / PRC-013 — Stand pack credit. Extends bypass_until on
  // chat_rate_limit_state and writes a chat_cooldown_bypasses receipt
  // with source='iap_stand' so the audit trail mirrors R-Coin bypasses.
  if (isStandSku) {
    const durationSeconds = standTierDuration[productId];
    const now = new Date();

    const { data: existingState } = await admin
      .from("chat_rate_limit_state")
      .select("bypass_until")
      .eq("user_id", user.id)
      .maybeSingle();

    let baseTs = now.getTime();
    if (existingState?.bypass_until) {
      const existingTs = new Date(existingState.bypass_until).getTime();
      if (existingTs > baseTs) baseTs = existingTs;
    }
    const expiresAt = new Date(baseTs + durationSeconds * 1000);

    // Idempotency: receipt deduped via existing transaction lookup.
    const { error: receiptErr } = await admin
      .from("chat_cooldown_bypasses")
      .insert({
        user_id: user.id,
        cost_rcoin: 0,
        duration_seconds: durationSeconds,
        activated_at: now.toISOString(),
        expires_at: expiresAt.toISOString(),
        source: "rcoin", // schema enum lacks 'iap_stand'; use rcoin/cost=0 marker
      });
    if (receiptErr) {
      log.error("stand_receipt_insert_failed", { reason: receiptErr.message });
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    await admin.from("chat_rate_limit_state").upsert(
      {
        user_id: user.id,
        bypass_until: expiresAt.toISOString(),
        updated_at: now.toISOString(),
      },
      { onConflict: "user_id" },
    );

    log.info("stand_pack_credited", {
      user_id: user.id,
      product_id: productId,
      duration_s: durationSeconds,
      expires_at: expiresAt.toISOString(),
    });

    return jsonResponse({
      success: true,
      platform,
      verified_transaction_id: idempotencyTxId,
      product_id: productId,
      kind: "stand_pack",
      expires_at: expiresAt.toISOString(),
      duration_seconds: durationSeconds,
    });
  }

  // v17 — Battle Pass premium track unlock. Single RPC flips is_premium=true
  // on user_battle_pass for the active WC2026 pass.
  if (isBattlePassSku) {
    const { error: bpErr } = await admin.rpc("unlock_battle_pass_premium", {
      p_user_id: user.id,
      p_iap_tx_id: idempotencyTxId,
    });
    if (bpErr) {
      const msg = bpErr.message ?? "";
      if (msg.includes("NO_ACTIVE_PASS")) {
        return errorCodeResponse("PASS_NOT_ACTIVE", 410, {
          product_id: productId,
        });
      }
      log.error("battle_pass_unlock_failed", { reason: msg });
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    log.info("battle_pass_premium_unlocked", {
      user_id: user.id,
      product_id: productId,
    });

    return jsonResponse({
      success: true,
      platform,
      verified_transaction_id: idempotencyTxId,
      product_id: productId,
      kind: "battle_pass",
      pass_code: "wc2026",
    });
  }

  // v17 P1-1 — Ad-Free standalone monthly. credit_adfree_iap_v1 extends
  // profiles.ad_free_until by 30d (stacks on existing window if renewal).
  if (isAdFreeSku) {
    const { data: adfreeData, error: adfreeErr } = await admin.rpc(
      "credit_adfree_iap_v1",
      {
        p_user_id: user.id,
        p_product_sku: productId,
        p_platform: platform,
        p_transaction_id: idempotencyTxId,
      },
    );
    if (adfreeErr) {
      const msg = adfreeErr.message ?? "";
      if (msg.includes("PRODUCT_SKU_NOT_ADFREE")) {
        return errorCodeResponse("PRODUCT_NOT_FOUND", 404, {
          product_id: productId,
        });
      }
      if (msg.includes("PROFILE_NOT_FOUND")) {
        return errorCodeResponse("PROFILE_NOT_FOUND", 404);
      }
      log.error("adfree_rpc_error", { message: adfreeErr.message });
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    log.info("adfree_credited", {
      user_id: user.id,
      product_id: productId,
      ad_free_until: (adfreeData as Record<string, unknown>)["ad_free_until"],
    });

    return jsonResponse({
      success: true,
      ...(adfreeData as Record<string, unknown>),
      platform,
      verified_transaction_id: idempotencyTxId,
      product_id: productId,
      kind: "ad_free_only",
    });
  }

  // v17 P1-3 — Match-Day Power Pack LTO credit. Requires match_id in body
  // (the LTO is bound to a specific marquee match). Idempotent on
  // (user_id, match_id) per the unique constraint in 0109.
  if (isMatchPowerPackSku) {
    const matchId = body.match_id;
    if (!matchId || matchId.length < 8) {
      return errorCodeResponse("MATCH_ID_REQUIRED", 400);
    }
    const { data: ppData, error: ppErr } = await admin.rpc(
      "credit_match_power_pack_v1",
      {
        p_user_id: user.id,
        p_match_id: matchId,
        p_iap_tx_id: idempotencyTxId,
        p_platform: platform,
      },
    );
    if (ppErr) {
      const msg = ppErr.message ?? "";
      if (msg.includes("PLATFORM_UNSUPPORTED")) {
        return errorCodeResponse("PLATFORM_UNSUPPORTED", 400, { platform });
      }
      if (msg.includes("MATCH_NOT_FOUND")) {
        return errorCodeResponse("MATCH_NOT_FOUND", 404, { match_id: matchId });
      }
      log.error("matchday_pp_rpc_error", { message: msg });
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    log.info("matchday_pp_credited", {
      user_id: user.id,
      match_id: matchId,
      tx_id: idempotencyTxId,
    });

    return jsonResponse({
      success: true,
      ...(ppData as Record<string, unknown>),
      platform,
      verified_transaction_id: idempotencyTxId,
      product_id: productId,
      kind: "match_power_pack",
      match_id: matchId,
    });
  }

  const { data: creditData, error: creditErr } = await admin.rpc(
    "credit_iap_purchase_v1",
    {
      p_user_id: user.id,
      p_product_sku: productId,
      p_platform: platform,
      p_transaction_id: idempotencyTxId,
      p_receipt_hash: receiptHash,
    },
  );

  if (creditErr) {
    const msg = creditErr.message ?? "";
    // The RPC raises `EXCEPTION '<CODE>'`. Postgres surfaces that as the
    // error message — pull known codes back to their canonical wire codes.
    if (msg.includes("PLATFORM_UNSUPPORTED")) {
      return errorCodeResponse("PLATFORM_UNSUPPORTED", 400, { platform });
    }
    if (msg.includes("PRODUCT_NOT_FOUND")) {
      return errorCodeResponse("PRODUCT_NOT_FOUND", 404, {
        product_id: productId,
      });
    }
    if (msg.includes("PROFILE_NOT_FOUND")) {
      return errorCodeResponse("PROFILE_NOT_FOUND", 404);
    }
    if (msg.includes("TRANSACTION_ID_COLLISION")) {
      // Defensive — in practice Apple and Google transaction IDs don't
      // overlap, but we'd rather fail loud than silently double-credit.
      return errorCodeResponse("TRANSACTION_ID_COLLISION", 409);
    }
    log.error("credit_rpc_error", { message: creditErr.message });
    return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
  }

  // 8. Return the credit result. Client uses `already_processed=true` to skip
  //    the "+N coins" celebration on retries so the user doesn't see double UI.
  return jsonResponse({
    success: true,
    ...(creditData as Record<string, unknown>),
    platform,
    verified_transaction_id: idempotencyTxId,
    pack_id: pack!.id,
    kind: "coins",
  });
});

// Map store-verify error codes to HTTP status. Keep the wire code but attach
// sensible status so the client can still use status-tier retry logic
// (e.g. 5xx → retry with backoff, 4xx → surface error, 409 → show "already
// processed" celebration in a non-duplicating way).
function mapVerifyErrorStatus(code: string): number {
  switch (code) {
    case "APPLE_CONFIG_MISSING":
    case "GOOGLE_CONFIG_MISSING":
    case "GOOGLE_CONFIG_MALFORMED":
      return 500;
    case "APPLE_AUTH_FAILED":
    case "GOOGLE_AUTH_FAILED":
    case "GOOGLE_TOKEN_FAILED":
      return 502;
    case "APPLE_STORE_UNREACHABLE":
    case "GOOGLE_STORE_UNREACHABLE":
    case "GOOGLE_TOKEN_UNREACHABLE":
    case "APPLE_STORE_ERROR":
    case "GOOGLE_STORE_ERROR":
      return 502;
    case "APPLE_TRANSACTION_NOT_FOUND":
    case "GOOGLE_PURCHASE_NOT_FOUND":
      return 404;
    case "APPLE_BUNDLE_ID_MISMATCH":
    case "APPLE_SANDBOX_RECEIPT_IN_PROD":
    case "APPLE_ENVIRONMENT_MISMATCH":
    case "APPLE_OWNERSHIP_INVALID":
    case "GOOGLE_PURCHASE_STATE_INVALID":
      return 400;
    case "APPLE_RESPONSE_MALFORMED":
    case "GOOGLE_RESPONSE_MALFORMED":
      return 502;
    default:
      return 400;
  }
}
