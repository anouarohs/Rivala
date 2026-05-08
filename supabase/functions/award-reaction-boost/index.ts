/// <reference lib="deno.ns" />

// Edge Function: award-reaction-boost
// Purpose: Called after a user adds a chat reaction. If an admin-created
// reaction boost is active in that room, delegate the coin award to the
// transactional RPC so position/race/daily-cap rules are enforced in Postgres.

import { createAdminClient, requireAuth } from '../_shared/auth.ts'
import { handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req)
  if (corsRes) return corsRes

  if (req.method !== 'POST') {
    return errorResponse('Method not allowed', 405)
  }

  const adminClient = createAdminClient()

  try {
    const user = await requireAuth(req)
    const {
      room_id,
      message_id,
      message_created_at,
      reaction,
    } = await req.json()

    if (!room_id || !message_id || !message_created_at || !reaction) {
      return errorResponse('Missing reaction boost fields', 400)
    }

    const { data: existingReaction, error: reactionErr } = await adminClient
      .from('chat_reactions')
      .select('id')
      .eq('room_id', room_id)
      .eq('message_id', message_id)
      .eq('user_id', user.id)
      .eq('reaction', reaction)
      .maybeSingle()

    if (reactionErr) throw reactionErr
    if (!existingReaction) {
      return jsonResponse({ awarded: false, reason: 'reaction_not_found' })
    }

    const now = new Date().toISOString()
    const { data: boost, error: boostErr } = await adminClient
      .from('reaction_boosts')
      .select('id')
      .eq('room_id', room_id)
      .eq('reaction', reaction)
      .eq('is_active', true)
      .lte('starts_at', now)
      .gt('ends_at', now)
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle()

    if (boostErr) throw boostErr
    if (!boost) {
      return jsonResponse({ awarded: false, reason: 'no_active_boost' })
    }

    const { data: result, error: awardErr } = await adminClient.rpc(
      'award_reaction_boost_v1',
      {
        p_boost_id: boost.id,
        p_message_id: message_id,
        p_message_created_at: message_created_at,
        p_user_id: user.id,
        p_reaction: reaction,
      },
    )

    if (awardErr) throw awardErr
    return jsonResponse(result ?? { awarded: false, reason: 'empty_result' })
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[award-reaction-boost] error:', error.message)
    return errorResponse(error.message, 400)
  }
})
