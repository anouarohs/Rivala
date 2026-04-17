// Typed API-Football client for Edge Functions
// Single source of truth for all API-Football calls
// Quota: 7500 req/day (tracked via feature flag api_football_daily_quota)

const API_FOOTBALL_BASE = 'https://v3.football.api-sports.io'

// ─── Types ─────────────────────────────────────────────────────────────────

export interface ApiFootballResponse<T> {
  get: string
  parameters: Record<string, string>
  errors: string[] | Record<string, string>
  results: number
  paging: { current: number; total: number }
  response: T[]
}

export interface ApiFixture {
  fixture: {
    id: number
    referee: string | null
    timezone: string
    date: string // ISO 8601
    timestamp: number
    periods: { first: number | null; second: number | null }
    venue: { id: number | null; name: string | null; city: string | null }
    status: {
      long: string
      short: string // NS / 1H / HT / 2H / ET / BT / P / SUSP / INT / FT / AET / PEN / PST / CANC / ABD / AWD / WO / LIVE
      elapsed: number | null
    }
  }
  league: {
    id: number
    name: string
    country: string
    logo: string
    flag: string | null
    season: number
    round: string
  }
  teams: {
    home: { id: number; name: string; logo: string; winner: boolean | null }
    away: { id: number; name: string; logo: string; winner: boolean | null }
  }
  goals: { home: number | null; away: number | null }
  score: {
    halftime: { home: number | null; away: number | null }
    fulltime: { home: number | null; away: number | null }
    extratime: { home: number | null; away: number | null }
    penalty: { home: number | null; away: number | null }
  }
}

export interface ApiFixtureEvents {
  time: { elapsed: number; extra: number | null }
  team: { id: number; name: string; logo: string }
  player: { id: number | null; name: string | null }
  assist: { id: number | null; name: string | null }
  type: 'Goal' | 'Card' | 'subst' | 'Var'
  detail: string
  comments: string | null
}

export interface ApiOdds {
  league: { id: number; name: string; country: string; logo: string; flag: string | null; season: number }
  fixture: { id: number; timezone: string; date: string; timestamp: number }
  update: string
  bookmakers: Array<{
    id: number
    name: string
    bets: Array<{
      id: number
      name: string
      values: Array<{ value: string; odd: string }>
    }>
  }>
}

export interface ApiLeague {
  league: { id: number; name: string; type: string; logo: string }
  country: { name: string; code: string | null; flag: string | null }
  seasons: Array<{ year: number; start: string; end: string; current: boolean; coverage: Record<string, unknown> }>
}

export interface ApiTeam {
  team: { id: number; name: string; code: string | null; country: string; founded: number | null; national: boolean; logo: string }
  venue: { id: number | null; name: string | null; address: string | null; city: string | null; capacity: number | null; surface: string | null; image: string | null }
}

// ─── Client ────────────────────────────────────────────────────────────────

export class ApiFootballClient {
  private readonly apiKey: string
  private readonly baseUrl: string

  constructor(apiKey?: string) {
    const key = apiKey ?? Deno.env.get('API_FOOTBALL_KEY')
    if (!key) {
      throw new Error('Missing API_FOOTBALL_KEY')
    }
    this.apiKey = key
    this.baseUrl = API_FOOTBALL_BASE
  }

  private async fetch<T>(
    endpoint: string,
    params: Record<string, string | number | boolean> = {}
  ): Promise<ApiFootballResponse<T>> {
    const url = new URL(`${this.baseUrl}/${endpoint}`)
    for (const [k, v] of Object.entries(params)) {
      url.searchParams.set(k, String(v))
    }

    const res = await fetch(url.toString(), {
      headers: {
        'x-apisports-key': this.apiKey,
        'x-rapidapi-key': this.apiKey,
        'x-rapidapi-host': 'v3.football.api-sports.io',
      },
    })

    if (!res.ok) {
      throw new Error(`API-Football ${endpoint}: HTTP ${res.status}`)
    }

    const json = await res.json() as ApiFootballResponse<T>

    // Surface API-level errors
    if (Array.isArray(json.errors) && json.errors.length > 0) {
      throw new Error(`API-Football error: ${JSON.stringify(json.errors)}`)
    }
    if (!Array.isArray(json.errors) && Object.keys(json.errors).length > 0) {
      throw new Error(`API-Football error: ${JSON.stringify(json.errors)}`)
    }

    return json
  }

  /**
   * Get fixtures for a given date (YYYY-MM-DD)
   */
  async getFixturesByDate(date: string, timezone = 'UTC'): Promise<ApiFixture[]> {
    const res = await this.fetch<ApiFixture>('fixtures', { date, timezone })
    return res.response
  }

  /**
   * Get fixtures for a league + season
   */
  async getFixturesByLeague(leagueId: number, season: number): Promise<ApiFixture[]> {
    const res = await this.fetch<ApiFixture>('fixtures', { league: leagueId, season })
    return res.response
  }

  /**
   * Get a single fixture by its API-Football id
   */
  async getFixtureById(fixtureId: number): Promise<ApiFixture | null> {
    const res = await this.fetch<ApiFixture>('fixtures', { id: fixtureId })
    return res.response[0] ?? null
  }

  /**
   * Get all live fixtures (status=LIVE)
   */
  async getLiveFixtures(): Promise<ApiFixture[]> {
    const res = await this.fetch<ApiFixture>('fixtures', { live: 'all' })
    return res.response
  }

  /**
   * Get live fixtures for specific leagues (comma-separated ids)
   */
  async getLiveFixturesByLeagues(leagueIds: number[]): Promise<ApiFixture[]> {
    const res = await this.fetch<ApiFixture>('fixtures', { live: leagueIds.join('-') })
    return res.response
  }

  /**
   * Get events (goals, cards, subs) for a fixture
   */
  async getFixtureEvents(fixtureId: number): Promise<ApiFixtureEvents[]> {
    const res = await this.fetch<ApiFixtureEvents>('fixtures/events', { fixture: fixtureId })
    return res.response
  }

  /**
   * Get odds (pre-match, market = Match Winner = bookie bet id 1)
   */
  async getMatchOdds(fixtureId: number): Promise<ApiOdds | null> {
    const res = await this.fetch<ApiOdds>('odds', { fixture: fixtureId, bookmaker: 8 }) // bet365 id=8
    return res.response[0] ?? null
  }

  /**
   * Get league info
   */
  async getLeague(leagueId: number, season: number): Promise<ApiLeague | null> {
    const res = await this.fetch<ApiLeague>('leagues', { id: leagueId, season })
    return res.response[0] ?? null
  }

  /**
   * Get team info
   */
  async getTeam(teamId: number): Promise<ApiTeam | null> {
    const res = await this.fetch<ApiTeam>('teams', { id: teamId })
    return res.response[0] ?? null
  }

  /**
   * Check remaining quota from response headers (call head only)
   */
  async getRemainingQuota(): Promise<{ remaining: number; limit: number; reset: string } | null> {
    const url = new URL(`${this.baseUrl}/status`)
    const res = await fetch(url.toString(), {
      method: 'HEAD',
      headers: {
        'x-apisports-key': this.apiKey,
      },
    })
    const remaining = res.headers.get('x-ratelimit-requests-remaining')
    const limit = res.headers.get('x-ratelimit-requests-limit')
    const reset = res.headers.get('x-ratelimit-requests-reset')
    if (!remaining || !limit) return null
    return {
      remaining: parseInt(remaining, 10),
      limit: parseInt(limit, 10),
      reset: reset ?? '',
    }
  }
}

// ─── Live status helpers ────────────────────────────────────────────────────

/** Short statuses that count as "live" */
export const LIVE_STATUSES = new Set(['1H', 'HT', '2H', 'ET', 'BT', 'P', 'LIVE'])

/** Short statuses that count as "finished" */
export const FINISHED_STATUSES = new Set(['FT', 'AET', 'PEN'])

/** Short statuses that count as "not started" */
export const NOT_STARTED_STATUSES = new Set(['NS', 'TBD'])

/** Short statuses that count as "postponed / cancelled" */
export const CANCELLED_STATUSES = new Set(['PST', 'CANC', 'ABD', 'SUSP'])

export function mapApiStatusToDb(short: string): string {
  if (LIVE_STATUSES.has(short)) return 'live'
  if (FINISHED_STATUSES.has(short)) return 'finished'
  if (NOT_STARTED_STATUSES.has(short)) return 'scheduled'
  if (CANCELLED_STATUSES.has(short)) return 'cancelled'
  return 'scheduled'
}

// ─── Singleton factory ──────────────────────────────────────────────────────

let _client: ApiFootballClient | null = null

export function getApiFootballClient(): ApiFootballClient {
  if (!_client) {
    _client = new ApiFootballClient()
  }
  return _client
}
