/// <reference lib="deno.ns" />

// Edge Function: expire-follow-tiers
// Purpose: daily cron that demotes premium follow tiers whose
// `tier_active_until` has passed. The actual update lives in the
// `expire_follow_tiers_v1` PL/pgSQL helper so the demotion is atomic
// and can be exercised from psql/Retool with the same effect.
//
// Schedule (configure via Supabase scheduler):
//   0 0 * * *   (daily at 00:00 UTC)
//
// LAW-22 idempotency: re-running the cron twice in a row is safe; the
// `WHERE tier <> 'free' AND tier_active_until < now()` predicate
// matches zero rows on the second pass.
//
// LAW-23 append-only: the SQL helper appends an `auto_expire` entry to
// `tipster_follows.tier_history`; we never mutate prior transitions.
//
// Auth: this function is service-role only (cron / admin). The
// `requireInternalOrAdmin` helper rejects everything else with 401.

import {
  createAdminClient,
  requireInternalOrAdmin,
} from '../_shared/auth.ts'
import { errorResponse, handleCors, jsonResponse } from '../_shared/cors.ts'

Deno.serve(async (req: Request) => {
  const cors = handleCors(req)
  if (cors) return cors

  const auth = await requireInternalOrAdmin(req)
  if (!auth.ok) return errorResponse(auth.code, auth.status)

  const supabase = createAdminClient()

  const { data, error } = await supabase.rpc('expire_follow_tiers_v1')

  if (error) {
    console.error('expire_follow_tiers_v1 failed:', error)
    return errorResponse('RPC_FAILED', 500, { detail: error.message })
  }

  const expiredCount = typeof data === 'number' ? data : 0

  // Only emit a single batched analytics event so we don't blow up the
  // table with N rows on a quiet day. Per-tipster events would be nice
  // for the warehouse but they fight the table's append-only intent for
  // app-driven events.
  if (expiredCount > 0) {
    const { error: analyticsError } = await supabase
      .from('analytics_events')
      .insert({
        event_name: 'tipster.follow_expired',
        props: { count: expiredCount, source: 'cron' },
        platform: 'web',
      })
    if (analyticsError) {
      console.warn('analytics insert failed:', analyticsError.message)
    }
  }

  return jsonResponse({
    ok: true,
    expired: expiredCount,
    ran_at: new Date().toISOString(),
  })
})
