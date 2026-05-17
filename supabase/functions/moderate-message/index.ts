/// <reference lib="deno.ns" />

/**
 * moderate-message Edge Function
 *
 * Called AFTER a chat message is inserted (async — best effort).
 * Triggered by the client after a successful INSERT, or via a pg_net webhook.
 *
 * Workflow:
 *   1. Load banned_keywords from feature_flags
 *   2. Check hard banned keywords → immediate 30-day ban
 *   3. Call Mistral Moderation API (FR/AR/EN aware)
 *   4. If flagged → is_flagged=true on message
 *   5. If hate/harassment → user is_shadow_banned=true + admin review
 */

import {
  corsHeaders,
  handleCors,
  jsonResponse,
  errorResponse,
} from "../_shared/cors.ts";
import {
  createAdminClient,
  hasServiceRoleAuth,
  requireAuth,
} from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("moderate-message");

// ─── Types ────────────────────────────────────────────────────────────────────

interface RequestBody {
  message_id: string;
  message_created_at: string; // ISO string for partition key
  room_id: string;
  user_id: string;
  content: string;
}

interface MistralModerationResult {
  flagged: boolean;
  categories: Record<string, boolean>;
  category_scores: Record<string, number>;
}

// ─── Handler ──────────────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const admin = createAdminClient();

    let body: RequestBody;
    try {
      body = await req.json();
    } catch {
      return errorResponse("Invalid JSON body");
    }

    const { message_id, message_created_at, room_id, user_id, content } = body;

    if (!message_id || !user_id || !content) {
      return errorResponse("message_id, user_id and content are required");
    }

    if (!hasServiceRoleAuth(req)) {
      const requester = await requireAuth(req);
      if (requester.id !== user_id) {
        return errorResponse("Forbidden", 403);
      }
    }

    // ── 1. Load banned keywords from feature_flags ──
    const { data: flagRow } = await admin
      .from("feature_flags")
      .select("value")
      .eq("key", "banned_keywords")
      .eq("is_active", true)
      .maybeSingle();

    const bannedKeywords: string[] = flagRow?.value ?? [];

    // ── 2. Hard banned keyword check (bookmaker / gambling promo) ──
    const contentLower = content.toLowerCase();
    const hasHardBannedKeyword = bannedKeywords.some((kw: string) =>
      contentLower.includes(kw.toLowerCase()),
    );

    if (hasHardBannedKeyword) {
      // 30-day ban + flag message
      await Promise.all([
        admin
          .from("chat_messages")
          .update({ is_flagged: true, is_deleted: true })
          .eq("id", message_id)
          .eq("user_id", user_id)
          .eq("created_at", message_created_at),
        admin.from("profiles").update({ is_banned: true }).eq("id", user_id),
        admin.from("mute_history").insert({
          user_id,
          muted_by: "system",
          reason: "hard_banned_keyword",
          duration_hours: 720, // 30 days
        }),
      ]);

      log.info("hard_ban_applied", { user_id, message_id });
      return jsonResponse({ action: "hard_ban", message_id });
    }

    // ── 3. Mistral Moderation API ──
    const mistralApiKey = Deno.env.get("MISTRAL_API_KEY");
    if (!mistralApiKey) {
      // Gracefully skip moderation if key not configured
      log.warn("mistral_key_missing", { message_id });
      return jsonResponse({ action: "skipped", message_id });
    }

    let moderationResult: MistralModerationResult;
    try {
      moderationResult = await callMistralModeration(content, mistralApiKey);
    } catch (err) {
      log.error("mistral_api_error", {
        message_id,
        reason: err instanceof Error ? err.message : String(err),
      });
      // Non-blocking — don't penalize user for API failure
      return jsonResponse({ action: "api_error", message_id });
    }

    // ── 4. Process moderation result ──
    const updates: Record<string, unknown> = {
      moderation_result: moderationResult,
    };

    if (moderationResult.flagged) {
      updates.is_flagged = true;

      // Count recent flags for this user (3 in 1h → auto-mute 24h)
      const oneHourAgo = new Date(Date.now() - 3600 * 1000).toISOString();
      const { count: flagCount } = await admin
        .from("chat_messages")
        .select("id", { count: "exact", head: true })
        .eq("user_id", user_id)
        .eq("is_flagged", true)
        .gte("created_at", oneHourAgo);

      if ((flagCount ?? 0) >= 3) {
        // Auto-mute 24h across all rooms
        await admin.from("mute_history").insert({
          user_id,
          muted_by: "system",
          reason: "auto_mute_3_flags_1h",
          duration_hours: 24,
        });
        log.info("auto_muted", {
          user_id,
          flags_in_window: flagCount,
          duration_hours: 24,
        });
      }
    }

    // ── 5. hate / harassment → shadow ban + admin review ──
    const isHateOrHarassment =
      moderationResult.categories?.["hate"] === true ||
      moderationResult.categories?.["harassment"] === true;

    if (isHateOrHarassment) {
      await admin
        .from("profiles")
        .update({ is_shadow_banned: true })
        .eq("id", user_id);

      // Insert admin review queue item (table may not exist in MVP — graceful)
      try {
        await admin.from("admin_review_queue").insert({
          user_id,
          message_id,
          reason: "hate_or_harassment",
          severity: "high",
        });
      } catch (_) {
        // Table not yet created — log only
        log.warn("admin_review_queue_missing", { user_id, message_id });
      }

      log.info("shadow_ban_applied", {
        user_id,
        reason: "hate_or_harassment",
      });
    }

    // ── 6. Persist moderation result on message ──
    await admin
      .from("chat_messages")
      .update(updates)
      .eq("id", message_id)
      .eq("user_id", user_id)
      .eq("created_at", message_created_at);

    return jsonResponse({
      action: moderationResult.flagged ? "flagged" : "clean",
      message_id,
      categories: moderationResult.categories,
    });
  } catch (err) {
    if (err instanceof Response) return err;
    const error = err instanceof Error ? err : new Error(String(err));
    log.error("unhandled", { reason: error.message });
    return errorResponse(error.message, 500);
  }
});

// ─── Mistral Moderation API call ──────────────────────────────────────────────

async function callMistralModeration(
  content: string,
  apiKey: string,
): Promise<MistralModerationResult> {
  const response = await fetch("https://api.mistral.ai/v1/moderations", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: "mistral-moderation-latest",
      input: content,
    }),
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`Mistral API ${response.status}: ${text}`);
  }

  const data = await response.json();

  // Mistral moderation returns results array
  const result = data.results?.[0];
  if (!result) {
    throw new Error("Unexpected Mistral response shape");
  }

  return {
    flagged: result.flagged ?? false,
    categories: result.categories ?? {},
    category_scores: result.category_scores ?? {},
  };
}
