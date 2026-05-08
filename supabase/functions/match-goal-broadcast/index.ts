/// <reference lib="deno.ns" />

// Edge Function: match-goal-broadcast
// Purpose: Deduplicate freshly inserted goal events and fan out localized
// push notifications to users who predicted the match or are present in its
// match hub. Foreground clients still react through Realtime postgres changes
// on match_events, so this function is intentionally push/audit focused.

import { createAdminClient, requireInternalOrAdmin } from '../_shared/auth.ts'
import { handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'

interface GoalEventRow {
  id: string
  match_id: string
  minute: number | null
  team_id: number | null
  player_name: string | null
  created_at: string
  matches?: MatchRow | MatchRow[]
}

interface MatchRow {
  home_team_id: number | null
  away_team_id: number | null
  home_team_name: string | null
  away_team_name: string | null
  home_score: number | null
  away_score: number | null
}

interface UserRow {
  user_id: string
}

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req)
  if (corsRes) return corsRes

  if (req.method !== 'POST' && req.method !== 'GET') {
    return errorResponse('Method not allowed', 405)
  }

  const adminClient = createAdminClient()

  try {
    await requireInternalOrAdmin(req, adminClient)

    const body = req.method === 'POST'
      ? await req.json().catch(() => ({}))
      : {}
    const lookbackSeconds = clampNumber(body.lookback_seconds, 45, 5, 300)
    const since = new Date(Date.now() - lookbackSeconds * 1000).toISOString()

    const { data: events, error: eventsErr } = await adminClient
      .from('match_events')
      .select(`
        id,
        match_id,
        minute,
        team_id,
        player_name,
        created_at,
        matches (
          home_team_id,
          away_team_id,
          home_team_name,
          away_team_name,
          home_score,
          away_score
        )
      `)
      .eq('type', 'goal')
      .gte('created_at', since)
      .order('created_at', { ascending: true })

    if (eventsErr) throw eventsErr

    const results = []
    for (const event of (events ?? []) as GoalEventRow[]) {
      const match = normalizeMatch(event.matches)
      if (!match) continue

      const inserted = await reserveBroadcast(adminClient, event)
      if (!inserted) {
        results.push({ event_id: event.id, skipped: 'already_broadcasted' })
        continue
      }

      const recipients = await getRecipients(adminClient, event.match_id)
      let sent = 0
      await Promise.all(
        [...recipients].map(async (userId) => {
          try {
            const { error } = await adminClient.functions.invoke(
              'send-push-notification',
              {
                body: buildPushBody(userId, event, match),
              },
            )
            if (!error) sent++
          } catch (err) {
            console.warn(
              `[match-goal-broadcast] push failed for ${userId}:`,
              err instanceof Error ? err.message : String(err),
            )
          }
        }),
      )

      await adminClient
        .from('match_goal_broadcasts')
        .update({
          recipient_count: recipients.size,
          push_sent_count: sent,
        })
        .eq('event_id', event.id)

      results.push({
        event_id: event.id,
        match_id: event.match_id,
        recipients: recipients.size,
        push_sent: sent,
      })
    }

    return jsonResponse({
      ok: true,
      lookback_seconds: lookbackSeconds,
      scanned: events?.length ?? 0,
      results,
    })
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[match-goal-broadcast] error:', error.message)
    return errorResponse(error.message, 400)
  }
})

async function reserveBroadcast(
  adminClient: ReturnType<typeof createAdminClient>,
  event: GoalEventRow,
): Promise<boolean> {
  const { error } = await adminClient.from('match_goal_broadcasts').insert({
    event_id: event.id,
    match_id: event.match_id,
  })

  if (!error) return true
  if (error.code === '23505') return false
  throw error
}

async function getRecipients(
  adminClient: ReturnType<typeof createAdminClient>,
  matchId: string,
): Promise<Set<string>> {
  const activeCutoff = new Date(Date.now() - 2 * 60 * 1000).toISOString()

  const [predictionsRes, presenceRes] = await Promise.all([
    adminClient
      .from('predictions')
      .select('user_id')
      .eq('match_id', matchId),
    adminClient
      .from('match_room_presence')
      .select('user_id')
      .eq('match_id', matchId)
      .eq('is_active', true)
      .gte('last_seen_at', activeCutoff),
  ])

  if (predictionsRes.error) throw predictionsRes.error
  if (presenceRes.error) throw presenceRes.error

  const recipients = new Set<string>()
  for (const row of (predictionsRes.data ?? []) as UserRow[]) {
    recipients.add(row.user_id)
  }
  for (const row of (presenceRes.data ?? []) as UserRow[]) {
    recipients.add(row.user_id)
  }
  return recipients
}

function buildPushBody(userId: string, event: GoalEventRow, match: MatchRow) {
  const home = match.home_team_name ?? 'Home'
  const away = match.away_team_name ?? 'Away'
  const scoringTeam = event.team_id === match.away_team_id ? away : home
  const score = `${match.home_score ?? 0}-${match.away_score ?? 0}`
  const minute = event.minute == null ? '' : ` - ${event.minute}'`
  const scorer = event.player_name ? ` - ${event.player_name}` : ''
  const body = `${home} ${score} ${away}${minute}${scorer}`

  return {
    user_id: userId,
    type: 'match_goal',
    title_en: `GOAL - ${scoringTeam}!`,
    title_fr: `BUT - ${scoringTeam} !`,
    title_ar: `هدف - ${scoringTeam}!`,
    body_en: body,
    body_fr: body,
    body_ar: body,
    data: {
      type: 'match_goal',
      match_id: event.match_id,
      event_id: event.id,
    },
  }
}

function normalizeMatch(raw: MatchRow | MatchRow[] | undefined): MatchRow | null {
  if (Array.isArray(raw)) return raw[0] ?? null
  return raw ?? null
}

function clampNumber(
  value: unknown,
  fallback: number,
  min: number,
  max: number,
): number {
  const parsed = typeof value === 'number' ? value : Number(value)
  if (!Number.isFinite(parsed)) return fallback
  return Math.min(max, Math.max(min, Math.floor(parsed)))
}
