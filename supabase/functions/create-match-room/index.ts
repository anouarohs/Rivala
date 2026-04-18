/**
 * create-match-room Edge Function
 *
 * Auto-creates a match chat room 24h before kickoff.
 * Called by a scheduled job or by the match ingestion pipeline.
 *
 * Body: { match_id: string }
 *
 * - Idempotent: if room already exists for match, returns existing room.
 * - Sets name from match home/away team names.
 * - Activates 30min before kickoff (handled client-side or by a separate cron).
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

    // Require admin/founder role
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

    // ── 1. Check if room already exists ──
    const { data: existing } = await admin
      .from('chat_rooms')
      .select('id, scope, is_active, is_archived')
      .eq('match_id', match_id)
      .eq('type', 'match')
      .maybeSingle()

    if (existing) {
      return jsonResponse({ room: existing, created: false })
    }

    // ── 2. Load match details ──
    const { data: match, error: matchErr } = await admin
      .from('matches')
      .select('id, home_team_name, away_team_name, kickoff_at, league_name')
      .eq('id', match_id)
      .single()

    if (matchErr || !match) {
      return errorResponse('Match not found', 404)
    }

    const homeName = match.home_team_name ?? 'Domicile'
    const awayName = match.away_team_name ?? 'Extérieur'

    const nameFr = `${homeName} – ${awayName}`
    const nameAr = `${homeName} ضد ${awayName}`
    const nameEn = `${homeName} vs ${awayName}`
    const scope = `match:${match_id}`

    // ── 3. Create the room ──
    const { data: room, error: insertErr } = await admin
      .from('chat_rooms')
      .insert({
        type: 'match',
        scope,
        name_fr: nameFr,
        name_ar: nameAr,
        name_en: nameEn,
        match_id,
        is_active: true,
        is_archived: false,
        max_members: 100000,
      })
      .select()
      .single()

    if (insertErr) {
      // Race condition: another invocation created it
      if (insertErr.code === '23505') {
        const { data: raceRoom } = await admin
          .from('chat_rooms')
          .select()
          .eq('match_id', match_id)
          .eq('type', 'match')
          .single()
        return jsonResponse({ room: raceRoom, created: false })
      }
      console.error('[create-match-room] insert error:', insertErr)
      return errorResponse('Failed to create room')
    }

    console.log(`[create-match-room] Created room ${room.id} for match ${match_id}`)
    return jsonResponse({ room, created: true })

  } catch (err) {
    if (err instanceof Response) return err
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[create-match-room] unhandled error:', error.message)
    return errorResponse(error.message, 500)
  }
})
