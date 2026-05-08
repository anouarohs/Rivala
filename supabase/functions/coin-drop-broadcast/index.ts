/// <reference lib="deno.ns" />

// Edge Function: coin-drop-broadcast
// Purpose: Scheduled/admin-triggered activation for surprise coin drops.
// Claims are handled by claim_coin_drop_v1 so coin awards remain transactional.

import {
  createAdminClient,
  getFeatureFlag,
  requireInternalOrAdmin,
} from '../_shared/auth.ts'
import { errorResponse, handleCors, jsonResponse } from '../_shared/cors.ts'

type CoinDropFlag = {
  enabled: boolean
  weekly_target: number
  cooldown_hours: number
  duration_minutes: number
  reward_coins: number
  max_claims: number
  reaction: string
}

type RoomCandidate = {
  id: string
  match_id: string | null
  scope: string | null
  member_count: number | null
}

type MatchRow = {
  id: string
  status: string
  is_featured: boolean | null
  is_derby: boolean | null
  importance_score: number | null
  kickoff_at: string
  home_team_name: string
  away_team_name: string
}

const DEFAULT_FLAG: CoinDropFlag = {
  enabled: true,
  weekly_target: 3,
  cooldown_hours: 36,
  duration_minutes: 20,
  reward_coins: 50,
  max_claims: 100,
  reaction: 'fire',
}

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req)
  if (corsRes) return corsRes

  if (req.method !== 'POST') {
    return errorResponse('Method not allowed', 405)
  }

  const adminClient = createAdminClient()

  try {
    const caller = await requireInternalOrAdmin(req, adminClient)
    const body = await readJson(req)
    const force = body.force === true
    const flag = await loadFlag(adminClient)

    if (!force && !flag.enabled) {
      return jsonResponse({ triggered: false, reason: 'disabled' })
    }

    if (!force) {
      const cooldown = await hasRecentDrop(adminClient, flag.cooldown_hours)
      if (cooldown) {
        return jsonResponse({ triggered: false, reason: 'cooldown' })
      }

      const dailyProbability = Math.min(
        1,
        Math.max(0, flag.weekly_target / 7),
      )
      if (Math.random() > dailyProbability) {
        return jsonResponse({ triggered: false, reason: 'probability_gate' })
      }
    }

    const room = typeof body.room_id === 'string'
      ? await findRoomById(adminClient, body.room_id)
      : await findBestMatchRoom(adminClient)

    if (!room) {
      return jsonResponse({ triggered: false, reason: 'no_featured_room' })
    }

    const now = new Date()
    const nowIso = now.toISOString()
    const { data: existing, error: existingErr } = await adminClient
      .from('coin_drops')
      .select('id, ends_at')
      .eq('room_id', room.id)
      .eq('is_active', true)
      .lte('starts_at', nowIso)
      .gt('ends_at', nowIso)
      .maybeSingle()

    if (existingErr) throw existingErr
    if (existing) {
      return jsonResponse({
        triggered: false,
        reason: 'already_active',
        drop_id: existing.id,
        ends_at: existing.ends_at,
      })
    }

    const endsAt = new Date(
      now.getTime() + flag.duration_minutes * 60 * 1000,
    ).toISOString()

    const { data: drop, error: insertErr } = await adminClient
      .from('coin_drops')
      .insert({
        room_id: room.id,
        match_id: room.match_id,
        reaction: flag.reaction,
        reward_coins: flag.reward_coins,
        max_claims: flag.max_claims,
        starts_at: nowIso,
        ends_at: endsAt,
        trigger_source: caller.internal ? 'cron' : 'admin',
        metadata: {
          source: 'coin-drop-broadcast',
          scope: room.scope,
          forced: force,
        },
      })
      .select()
      .single()

    if (insertErr) throw insertErr

    return jsonResponse({ triggered: true, drop })
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[coin-drop-broadcast] error:', error.message)
    return errorResponse(error.message, 400)
  }
})

async function readJson(req: Request): Promise<Record<string, unknown>> {
  try {
    const parsed = await req.json()
    return parsed && typeof parsed === 'object'
      ? parsed as Record<string, unknown>
      : {}
  } catch {
    return {}
  }
}

async function loadFlag(adminClient: ReturnType<typeof createAdminClient>) {
  const raw = await getFeatureFlag<unknown>(
    adminClient,
    'coin_drop_auto',
    DEFAULT_FLAG,
  )
  const parsed = normalizeFlag(raw)
  return { ...DEFAULT_FLAG, ...parsed }
}

function normalizeFlag(raw: unknown): Partial<CoinDropFlag> {
  if (!raw) return {}
  if (typeof raw === 'string') {
    try {
      return normalizeFlag(JSON.parse(raw))
    } catch {
      return {}
    }
  }
  if (typeof raw !== 'object') return {}
  const value = raw as Record<string, unknown>
  const parsed: Partial<CoinDropFlag> = {}
  const enabled = asBool(value.enabled)
  const weeklyTarget = asNumber(value.weekly_target)
  const cooldownHours = asNumber(value.cooldown_hours)
  const durationMinutes = asNumber(value.duration_minutes)
  const rewardCoins = asNumber(value.reward_coins)
  const maxClaims = asNumber(value.max_claims)
  if (enabled !== undefined) parsed.enabled = enabled
  if (weeklyTarget !== undefined) parsed.weekly_target = weeklyTarget
  if (cooldownHours !== undefined) parsed.cooldown_hours = cooldownHours
  if (durationMinutes !== undefined) parsed.duration_minutes = durationMinutes
  if (rewardCoins !== undefined) parsed.reward_coins = rewardCoins
  if (maxClaims !== undefined) parsed.max_claims = maxClaims
  if (typeof value.reaction === 'string') parsed.reaction = value.reaction
  return parsed
}

function asBool(value: unknown): boolean | undefined {
  if (typeof value === 'boolean') return value
  if (typeof value === 'string') return value === 'true'
  return undefined
}

function asNumber(value: unknown): number | undefined {
  if (typeof value === 'number' && Number.isFinite(value)) return value
  if (typeof value === 'string') {
    const parsed = Number(value)
    if (Number.isFinite(parsed)) return parsed
  }
  return undefined
}

async function hasRecentDrop(
  adminClient: ReturnType<typeof createAdminClient>,
  cooldownHours: number,
) {
  const since = new Date(
    Date.now() - cooldownHours * 60 * 60 * 1000,
  ).toISOString()
  const { data, error } = await adminClient
    .from('coin_drops')
    .select('id')
    .gte('created_at', since)
    .limit(1)
    .maybeSingle()

  if (error) throw error
  return Boolean(data)
}

async function findRoomById(
  adminClient: ReturnType<typeof createAdminClient>,
  roomId: string,
): Promise<RoomCandidate | null> {
  const { data, error } = await adminClient
    .from('chat_rooms')
    .select('id, match_id, scope, member_count')
    .eq('id', roomId)
    .eq('is_active', true)
    .eq('is_archived', false)
    .maybeSingle()

  if (error) throw error
  return data as RoomCandidate | null
}

async function findBestMatchRoom(
  adminClient: ReturnType<typeof createAdminClient>,
): Promise<RoomCandidate | null> {
  const { data: rooms, error: roomsErr } = await adminClient
    .from('chat_rooms')
    .select('id, match_id, scope, member_count')
    .eq('type', 'match')
    .eq('is_active', true)
    .eq('is_archived', false)
    .not('match_id', 'is', null)
    .order('member_count', { ascending: false })
    .limit(24)

  if (roomsErr) throw roomsErr
  const candidates = (rooms ?? []) as RoomCandidate[]
  if (candidates.length === 0) return null

  const matchIds = candidates
    .map((room) => room.match_id)
    .filter((id): id is string => Boolean(id))

  const { data: matches, error: matchesErr } = await adminClient
    .from('matches')
    .select(`
      id,
      status,
      is_featured,
      is_derby,
      importance_score,
      kickoff_at,
      home_team_name,
      away_team_name
    `)
    .in('id', matchIds)

  if (matchesErr) throw matchesErr
  const matchesById = new Map<string, MatchRow>(
    ((matches ?? []) as MatchRow[]).map((match) => [match.id, match]),
  )

  const now = Date.now()
  const scored = candidates
    .map((room) => {
      const match = room.match_id ? matchesById.get(room.match_id) : null
      if (!match) return { room, score: -1 }
      const kickoff = Date.parse(match.kickoff_at)
      const nearKickoff = Number.isFinite(kickoff) &&
        Math.abs(kickoff - now) <= 3 * 60 * 60 * 1000
      const score =
        (match.status === 'live' ? 1000 : 0) +
        (match.is_derby ? 250 : 0) +
        (match.is_featured ? 180 : 0) +
        (nearKickoff ? 80 : 0) +
        (match.importance_score ?? 0) +
        Math.min(room.member_count ?? 0, 100)
      return { room, score }
    })
    .filter((entry) => entry.score >= 100)
    .sort((a, b) => b.score - a.score)

  return scored[0]?.room ?? null
}
