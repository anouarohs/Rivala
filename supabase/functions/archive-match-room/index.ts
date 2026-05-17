/// <reference lib="deno.ns" />

/**
 * archive-match-room Edge Function
 *
 * Archives a match room 2 hours after the match finishes.
 * Archived rooms become read-only (RLS INSERT denied on archived rooms).
 *
 * Body: { match_id: string }
 *
 * Called by the match outcome pipeline or a scheduled cron.
 */

import {
  corsHeaders,
  handleCors,
  jsonResponse,
  errorResponse,
} from "../_shared/cors.ts";
import { createAdminClient, requireInternalOrAdmin } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("archive-match-room");

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const admin = createAdminClient();

    await requireInternalOrAdmin(req, admin);

    let body: { match_id: string };
    try {
      body = await req.json();
    } catch {
      return errorResponse("Invalid JSON body");
    }

    const { match_id } = body;
    if (!match_id || typeof match_id !== "string") {
      return errorResponse("match_id is required");
    }

    // ── Find the room ──
    const { data: room, error: findErr } = await admin
      .from("chat_rooms")
      .select("id, is_archived")
      .eq("match_id", match_id)
      .eq("type", "match")
      .maybeSingle();

    if (findErr || !room) {
      return errorResponse("Room not found for this match", 404);
    }

    if (room.is_archived) {
      return jsonResponse({
        room_id: room.id,
        archived: false,
        already_archived: true,
      });
    }

    // ── Archive: read-only (is_archived=true, is_active=true so it remains readable) ──
    const { error: updateErr } = await admin
      .from("chat_rooms")
      .update({
        is_archived: true,
        archived_at: new Date().toISOString(),
      })
      .eq("id", room.id);

    if (updateErr) {
      log.error("archive_update_failed", {
        room_id: room.id,
        match_id,
        reason: updateErr.message ?? String(updateErr),
      });
      return errorResponse("Failed to archive room");
    }

    log.info("room_archived", { room_id: room.id, match_id });
    return jsonResponse({ room_id: room.id, archived: true });
  } catch (err) {
    if (err instanceof Response) return err;
    const error = err instanceof Error ? err : new Error(String(err));
    log.error("unhandled", { reason: error.message });
    return errorResponse(error.message, 500);
  }
});
