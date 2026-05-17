/// <reference lib="deno.ns" />

// Edge Function: sync-live-scores
// Schedule: every 20 seconds via Supabase Realtime broadcast / external cron
// Purpose: Poll API-Football for live match updates, push changes via
//          Supabase Realtime (postgres_changes on the matches table).
//
// Smart polling strategy:
//   - If no live matches → skip API call, return empty
//   - Only update rows that actually changed (score or status)
//   - Broadcast match_event rows to trigger client reactions
//
// Deploy: supabase functions deploy sync-live-scores
// External cron: call this endpoint every 20s (e.g. pg_cron via a wrapper)

import { handleCors, jsonResponse, errorResponse } from "../_shared/cors.ts";
import {
  createAdminClient,
  getFeatureFlag,
  requireInternalOrAdmin,
} from "../_shared/auth.ts";
import {
  getApiFootballClient,
  mapApiStatusToDb,
  LIVE_STATUSES,
  type ApiFixture,
} from "../_shared/api-football.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("sync-live-scores");

// ─── Types ──────────────────────────────────────────────────────────────────

interface LiveMatchRow {
  id: string;
  external_id: string;
  home_score: number | null;
  away_score: number | null;
  status: string;
  minute: number | null;
}

interface ScoreDiff {
  match_id: string;
  external_id: string;
  old_home: number | null;
  old_away: number | null;
  new_home: number | null;
  new_away: number | null;
  old_status: string;
  new_status: string;
  minute: number | null;
}

// ─── Helper: fetch currently live matches from our DB ───────────────────────

async function getLiveMatchesFromDb(
  adminClient: ReturnType<typeof createAdminClient>,
): Promise<LiveMatchRow[]> {
  const { data, error } = await adminClient
    .from("matches")
    .select("id, external_id, home_score, away_score, status, minute")
    .eq("status", "live");

  if (error) {
    throw new Error(`DB fetch live matches: ${error.message}`);
  }
  return (data ?? []) as LiveMatchRow[];
}

// ─── Helper: fetch matches starting within next 10min (pre-live buffer) ─────

async function getImminentMatchesFromDb(
  adminClient: ReturnType<typeof createAdminClient>,
): Promise<LiveMatchRow[]> {
  const now = new Date();
  const tenMinLater = new Date(now.getTime() + 10 * 60 * 1000);

  const { data, error } = await adminClient
    .from("matches")
    .select("id, external_id, home_score, away_score, status, minute")
    .eq("status", "scheduled")
    .gte("kickoff_at", now.toISOString())
    .lte("kickoff_at", tenMinLater.toISOString());

  if (error) {
    log.warn("imminent_fetch_failed", { reason: error.message });
    return [];
  }
  return (data ?? []) as LiveMatchRow[];
}

// ─── Helper: compute score diffs ────────────────────────────────────────────

function computeDiffs(
  dbRows: LiveMatchRow[],
  apiFixtures: ApiFixture[],
): ScoreDiff[] {
  const apiById = new Map<string, ApiFixture>();
  for (const f of apiFixtures) {
    apiById.set(String(f.fixture.id), f);
  }

  const diffs: ScoreDiff[] = [];

  for (const row of dbRows) {
    const api = apiById.get(row.external_id);
    if (!api) continue;

    const newStatus = mapApiStatusToDb(api.fixture.status.short);
    const newHome = api.goals.home;
    const newAway = api.goals.away;
    const newMinute = api.fixture.status.elapsed;

    const scoreChanged =
      newHome !== row.home_score || newAway !== row.away_score;
    const statusChanged = newStatus !== row.status;

    if (scoreChanged || statusChanged) {
      diffs.push({
        match_id: row.id,
        external_id: row.external_id,
        old_home: row.home_score,
        old_away: row.away_score,
        new_home: newHome,
        new_away: newAway,
        old_status: row.status,
        new_status: newStatus,
        minute: newMinute,
      });
    }
  }

  return diffs;
}

// ─── Helper: apply updates to DB ────────────────────────────────────────────

async function applyUpdates(
  adminClient: ReturnType<typeof createAdminClient>,
  diffs: ScoreDiff[],
  apiFixtures: ApiFixture[],
): Promise<number> {
  if (diffs.length === 0) return 0;

  const apiById = new Map<string, ApiFixture>();
  for (const f of apiFixtures) {
    apiById.set(String(f.fixture.id), f);
  }

  let updated = 0;

  for (const diff of diffs) {
    const api = apiById.get(diff.external_id);
    const updatePayload: Record<string, unknown> = {
      home_score: diff.new_home,
      away_score: diff.new_away,
      status: diff.new_status,
      minute: diff.minute,
      updated_at: new Date().toISOString(),
    };

    // If match just finished, add FT scores
    if (diff.new_status === "finished" && api) {
      updatePayload.home_score_ht = api.score.halftime.home;
      updatePayload.away_score_ht = api.score.halftime.away;
    }

    // Store raw payload for debugging
    if (api) {
      updatePayload.raw_payload = api as unknown as Record<string, unknown>;
    }

    const { error } = await adminClient
      .from("matches")
      .update(updatePayload)
      .eq("id", diff.match_id);

    if (error) {
      log.error("match_update_failed", {
        match_id: diff.match_id,
        reason: error.message,
      });
    } else {
      updated++;

      // Insert goal events into match_events for goal notifications
      if (
        api &&
        (diff.new_home !== diff.old_home || diff.new_away !== diff.old_away)
      ) {
        await insertGoalEvents(adminClient, diff, api);
      }
    }
  }

  return updated;
}

// ─── Helper: insert match_events for goals ───────────────────────────────────

async function insertGoalEvents(
  adminClient: ReturnType<typeof createAdminClient>,
  diff: ScoreDiff,
  api: ApiFixture | undefined,
): Promise<void> {
  if (!api) return;

  const homeGoalsDelta = (diff.new_home ?? 0) - (diff.old_home ?? 0);
  const awayGoalsDelta = (diff.new_away ?? 0) - (diff.old_away ?? 0);

  if (homeGoalsDelta <= 0 && awayGoalsDelta <= 0) return;

  const eventsToInsert: Record<string, unknown>[] = [];

  if (homeGoalsDelta > 0) {
    eventsToInsert.push({
      match_id: diff.match_id,
      type: "goal",
      team_id: api.teams.home.id,
      minute: diff.minute,
      detail: "Normal Goal",
      created_at: new Date().toISOString(),
    });
  }

  if (awayGoalsDelta > 0) {
    eventsToInsert.push({
      match_id: diff.match_id,
      type: "goal",
      team_id: api.teams.away.id,
      minute: diff.minute,
      detail: "Normal Goal",
      created_at: new Date().toISOString(),
    });
  }

  if (eventsToInsert.length > 0) {
    const { error } = await adminClient
      .from("match_events")
      .insert(eventsToInsert);
    if (error) {
      log.warn("match_events_insert_failed", { reason: error.message });
    }
  }
}

// ─── Helper: flip imminent matches to live if API says so ────────────────────

async function syncImminentMatches(
  adminClient: ReturnType<typeof createAdminClient>,
  api: ReturnType<typeof getApiFootballClient>,
  imminentRows: LiveMatchRow[],
  alreadyFetchedByExt: Map<string, ApiFixture>,
): Promise<number> {
  if (imminentRows.length === 0) return 0;

  let flipped = 0;
  for (const row of imminentRows) {
    let apiFixture = alreadyFetchedByExt.get(row.external_id);
    if (!apiFixture) {
      // Not in the live response — fetch individually (costs quota)
      try {
        apiFixture =
          (await api.getFixtureById(parseInt(row.external_id, 10))) ??
          undefined;
      } catch {
        continue;
      }
    }

    if (!apiFixture) continue;

    const newStatus = mapApiStatusToDb(apiFixture.fixture.status.short);
    if (newStatus === "live") {
      const { error } = await adminClient
        .from("matches")
        .update({ status: "live", minute: apiFixture.fixture.status.elapsed })
        .eq("id", row.id);
      if (!error) flipped++;
    }
  }
  return flipped;
}

// ─── Main handler ────────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req);
  if (corsRes) return corsRes;

  if (req.method !== "POST" && req.method !== "GET") {
    return errorResponse("Method not allowed", 405);
  }

  const adminClient = createAdminClient();
  const apiClient = getApiFootballClient();

  try {
    await requireInternalOrAdmin(req, adminClient);

    // Feature flag guard
    const syncEnabled = await getFeatureFlag(
      adminClient,
      "api_football_sync_enabled",
      true,
    );
    if (!syncEnabled) {
      return jsonResponse({ ok: true, skipped: true, reason: "sync disabled" });
    }

    // Get sync interval from feature flag
    const intervalSeconds = await getFeatureFlag<number>(
      adminClient,
      "sync_live_interval_seconds",
      20,
    );

    // Step 1: check our DB for live matches
    const [liveRows, imminentRows] = await Promise.all([
      getLiveMatchesFromDb(adminClient),
      getImminentMatchesFromDb(adminClient),
    ]);

    const totalToWatch = liveRows.length + imminentRows.length;

    // No live or imminent matches → skip API call (quota savings)
    if (totalToWatch === 0) {
      return jsonResponse({
        ok: true,
        live_matches: 0,
        updates: 0,
        skipped: true,
        reason: "no_live_matches",
        interval_seconds: intervalSeconds,
      });
    }

    // Step 2: fetch all live fixtures from API-Football
    const apiLiveFixtures = await apiClient.getLiveFixtures();

    // Build lookup map
    const apiByExtId = new Map<string, ApiFixture>();
    for (const f of apiLiveFixtures) {
      apiByExtId.set(String(f.fixture.id), f);
    }

    // Step 3: compute diffs for currently live matches
    const diffs = computeDiffs(liveRows, apiLiveFixtures);

    // Step 4: apply updates
    const updated = await applyUpdates(adminClient, diffs, apiLiveFixtures);

    // Step 5: handle imminent matches (flip to live if needed)
    const flipped = await syncImminentMatches(
      adminClient,
      apiClient,
      imminentRows,
      apiByExtId,
    );

    log.info("sync_summary", {
      live: liveRows.length,
      imminent: imminentRows.length,
      api_returned: apiLiveFixtures.length,
      diffs: diffs.length,
      updated,
      flipped,
    });

    return jsonResponse({
      ok: true,
      live_matches_in_db: liveRows.length,
      imminent_matches: imminentRows.length,
      api_live_returned: apiLiveFixtures.length,
      score_diffs: diffs.length,
      updated,
      flipped_to_live: flipped,
      interval_seconds: intervalSeconds,
    });
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err));
    log.error("fatal", { reason: error.message });
    return errorResponse(`Live sync failed: ${error.message}`, 500);
  }
});
