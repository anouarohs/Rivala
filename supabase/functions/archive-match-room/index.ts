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

// @ts-ignore: Deno remote import
import { corsHeaders, handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'
// @ts-ignore: Deno remote import
import { createAdminClient, requireAdmin } from '../_shared/auth.ts'

// @ts-ignore: Deno is global in Supabase
Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req)
  if (corsResp) return corsResp

  if (req.method !== 'POST') {
    return errorResponse('Method not allowed', 405)
  }

  try {
    const admin = createAdminClient()

    await requireAdmin(req, admin)

    let body: { match_id: string }
    try {
      body = await req.json()
    } catch {
      return errorResponse('Invalid JSON body')
    }

    const { match_id } = body
    if (!match_id || typeof match_id !== 'string') {
      return errorResponse('match_id is required')
    }

    // ── Find the room ──
    const { data: room, error: findErr } = await admin
      .from('chat_rooms')
      .select('id, is_archived')
      .eq('match_id', match_id)
      .eq('type', 'match')
      .maybeSingle()

    if (findErr || !room) {
      return errorResponse('Room not found for this match', 404)
    }

    if (room.is_archived) {
      return jsonResponse({ room_id: room.id, archived: false, already_archived: true })
    }

    // ── Archive: read-only (is_archived=true, is_active=true so it remains readable) ──
    const { error: updateErr } = await admin
      .from('chat_rooms')
      .update({
        is_archived: true,
        archived_at: new Date().toISOString(),
      })
      .eq('id', room.id)

    if (updateErr) {
      console.error('[archive-match-room] update error:', updateErr)
      return errorResponse('Failed to archive room')
    }

    console.log(`[archive-match-room] Archived room ${room.id} for match ${match_id}`)
    return jsonResponse({ room_id: room.id, archived: true })

  } catch (err) {
    if (err instanceof Response) return err
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[archive-match-room] unhandled error:', error.message)
    return errorResponse(error.message, 500)
  }
})
