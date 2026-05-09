/// <reference lib="deno.ns" />

// Edge Function: totw-cron
// Purpose: Drives the "Tipster of the Week" lifecycle. Two service-role
// modes, dispatched via the `?mode=` query param so we can wire them as
// separate scheduled jobs in the Supabase scheduler:
//
//   * `?mode=nominate` — Sunday 23:00 UTC
//       Calls `nominate_totw_weekly_v1()`. Picks the top-5 trust_score
//       tipsters with ≥10 settled picks this ISO week and flips the
//       week's lifecycle to 'voting'.
//
//   * `?mode=close` — Thursday 00:00 UTC
//       Calls `close_totw_voting_v1()`. Picks the winner by total
//       weighted votes, awards the `totw_<year>_w<NN>` badge, and fans
//       out a localized push notification to the winner via the
//       existing `send-push-notification` EF.
//
// Schedule (configure via Supabase scheduler dashboard):
//   0 23 * * 0   → POST /functions/v1/totw-cron?mode=nominate
//   0  0 * * 4   → POST /functions/v1/totw-cron?mode=close
//
// LAW-22 idempotency: both RPCs are UPSERT-safe. Re-running either job
// twice in a row matches zero rows on the second pass. The push side
// is idempotent against the same (winner_user_id, week_id) tuple
// because the notifications.type carries `totw_winner_<week_id>`.
//
// LAW-26 server-as-truth: client never computes nominees, weight, or
// winner. Everything lives in the SQL helpers from migration 0064.
//
// Auth: service-role only (admin schedulers / cron). The
// `requireInternalOrAdmin` helper rejects everything else with 401/403.

import {
  createAdminClient,
  requireInternalOrAdmin,
} from '../_shared/auth.ts'
import { errorResponse, handleCors, jsonResponse } from '../_shared/cors.ts'

// ─── Localized push copy (en/fr/ar parity per LAW-27) ────────────────────────

interface PushCopy {
  title_fr: string
  title_en: string
  title_ar: string
  body_fr: string
  body_en: string
  body_ar: string
}

function winnerPushCopy(args: { weekIso: number }): PushCopy {
  return {
    title_fr: 'Tipster de la semaine 🏆',
    title_en: 'Tipster of the Week 🏆',
    title_ar: 'خبير الأسبوع 🏆',
    body_fr:
      `La communauté t'a élu Tipster de la semaine ${args.weekIso}. Ton badge t'attend dans ton profil.`,
    body_en:
      `The community voted you Tipster of the Week ${args.weekIso}. Your badge is waiting in your profile.`,
    body_ar: `صوّت لك المجتمع كخبير الأسبوع ${args.weekIso}. شارة جديدة في ملفك الشخصي.`,
  }
}

// ─── Handler ─────────────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  const cors = handleCors(req)
  if (cors) return cors

  if (req.method !== 'POST' && req.method !== 'GET') {
    return errorResponse('Method not allowed', 405)
  }

  const adminClient = createAdminClient()

  try {
    await requireInternalOrAdmin(req, adminClient)
  } catch (resp) {
    if (resp instanceof Response) return resp
    return errorResponse('Unauthorized', 401)
  }

  const url = new URL(req.url)
  const mode = (url.searchParams.get('mode') ?? '').toLowerCase()

  if (mode !== 'nominate' && mode !== 'close') {
    return errorResponse(
      "Query param `mode` must be 'nominate' or 'close'",
      400,
    )
  }

  // ── 1. nominate ────────────────────────────────────────────────────
  if (mode === 'nominate') {
    const { data, error } = await adminClient.rpc(
      'nominate_totw_weekly_v1',
    )
    if (error) {
      console.error('[totw-cron] nominate failed:', error)
      return errorResponse(`RPC_FAILED: ${error.message}`, 500)
    }

    const payload = (data ?? {}) as Record<string, unknown>
    const inserted = Number(payload.nominees_inserted ?? 0)

    // Best-effort analytics breadcrumb. We never block the cron on this.
    if (inserted > 0) {
      const { error: aErr } = await adminClient
        .from('analytics_events')
        .insert({
          event_name: 'tipster.totw_banner_seen',
          props: {
            source: 'cron',
            week_id: payload.week_id,
            year_iso: payload.year_iso,
            week_iso: payload.week_iso,
            nominees_inserted: inserted,
            phase: 'nominated',
          },
          platform: 'web',
        })
      if (aErr) console.warn('[totw-cron] analytics insert failed:', aErr.message)
    }

    return jsonResponse({
      ok: true,
      mode: 'nominate',
      ...payload,
      ran_at: new Date().toISOString(),
    })
  }

  // ── 2. close ───────────────────────────────────────────────────────
  const { data, error } = await adminClient.rpc('close_totw_voting_v1')
  if (error) {
    console.error('[totw-cron] close failed:', error)
    return errorResponse(`RPC_FAILED: ${error.message}`, 500)
  }

  const payload = (data ?? {}) as Record<string, unknown>
  const winnerId =
    typeof payload.winner_user_id === 'string'
      ? (payload.winner_user_id as string)
      : null
  const weekIso =
    typeof payload.week_iso === 'number' ? (payload.week_iso as number) : 0

  // Push fan-out — only if we actually have a winner. The migration's
  // `close_totw_voting_v1` returns winner=null + reason='no_votes' when
  // the week ended without a single vote; in that case we just record
  // an analytics breadcrumb and exit.
  let pushSent = false
  if (winnerId !== null) {
    const copy = winnerPushCopy({ weekIso })
    try {
      const pushRes = await adminClient.functions.invoke(
        'send-push-notification',
        {
          body: {
            user_id: winnerId,
            type: `totw_winner_${payload.week_id}`,
            ...copy,
            data: {
              kind: 'totw_winner',
              week_id: String(payload.week_id ?? ''),
              week_iso: String(weekIso),
              year_iso: String(payload.year_iso ?? ''),
              badge_code: String(payload.badge_code ?? ''),
              deeplink: '/explore',
            },
          },
        },
      )
      if (pushRes.error) {
        console.warn(
          '[totw-cron] push fan-out failed:',
          pushRes.error.message,
        )
      } else {
        pushSent = true
      }
    } catch (e) {
      console.warn('[totw-cron] push fan-out threw:', String(e))
    }

    // Analytics breadcrumb for the announcement.
    const { error: aErr } = await adminClient
      .from('analytics_events')
      .insert({
        user_id: winnerId,
        event_name: 'tipster.totw_winner_announced',
        props: {
          source: 'cron',
          week_id: payload.week_id,
          year_iso: payload.year_iso,
          week_iso: weekIso,
          badge_code: payload.badge_code,
          winner_total_weight: payload.winner_total_weight,
          push_sent: pushSent,
        },
        platform: 'web',
      })
    if (aErr) console.warn('[totw-cron] analytics insert failed:', aErr.message)
  }

  return jsonResponse({
    ok: true,
    mode: 'close',
    push_sent: pushSent,
    ...payload,
    ran_at: new Date().toISOString(),
  })
})
