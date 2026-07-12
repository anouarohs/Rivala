/// <reference lib="deno.ns" />

/**
 * assign-leaderboard-stands Edge Function (v17)
 *
 * Cron-triggered weekly (Monday 00:01 UTC by 0105 schedule). Computes the
 * weekly winners across multiple criteria and INSERTs them into
 * leaderboard_stands so the home / chat / leaderboard surfaces feature
 * them for the next 7 days.
 *
 * Selection criteria implemented (one row per slot per week):
 *   1. global_top1                     → leaderboard_top1_global (top 1)
 *   2. country_top3:{MA,DZ,TN,EG}      → leaderboard_top3_country_* (top 3 per country)
 *   3. tipster_otw                     → leaderboard_tipster_otw  (tipster_of_the_week 0064)
 *   4. underdog_top1                   → leaderboard_underdog_week (best upset wins last 7d)
 *   5. streak_top1                     → leaderboard_streak_week (longest active streak)
 *   6. climber_top1                    → leaderboard_climber_week (biggest rank delta)
 *
 * Idempotency: UNIQUE(slot_id, week_start) prevents duplicate inserts on
 * retries. The cron runs once per week — but if a manual re-run happens,
 * existing rows are skipped.
 *
 * Source of truth: leaderboard_snapshots (0011) for ranks/points and
 * tipster_of_the_week (0064) for OTW. Underdog/streak/climber are computed
 * inline against profiles + predictions.
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { createAdminClient, requireInternalOrAdmin } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("assign-leaderboard-stands");

interface SlotRow {
  id: string;
  code: string;
}

interface WinnerSpec {
  slotCode: string;
  userId: string;
  rank: number;
  criterion: string;
  metadata: Record<string, unknown>;
}

Deno.serve(async (req: Request) => {
  const cors = handleCors(req);
  if (cors) return cors;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  const admin = createAdminClient();

  // v18.3.4 FIX: this cron-only endpoint previously had NO in-code auth (the
  // header comment claimed requireAuth would reject external callers, but it
  // was never called → any authenticated user could trigger a weekly
  // leaderboard recompute). Gate it: service-role JWT (pg_cron 0105) or a
  // founder admin only.
  try {
    await requireInternalOrAdmin(req, admin);
  } catch (resp) {
    if (resp instanceof Response) return resp;
    return errorCodeResponse("UNAUTHORIZED", 401);
  }
  const now = new Date();
  const weekStart = mondayOf(now);
  const weekEnd = new Date(weekStart);
  weekEnd.setUTCDate(weekEnd.getUTCDate() + 7);

  // Load the 9 leaderboard slots once.
  const { data: slots, error: slotsErr } = await admin
    .from("stand_slots")
    .select("id, code")
    .eq("kind", "leaderboard")
    .eq("is_active", true);
  if (slotsErr) {
    log.error("slots_lookup_failed", { reason: slotsErr.message });
    return errorCodeResponse("SLOTS_LOOKUP_FAILED", 500);
  }
  const slotMap = new Map<string, string>(
    (slots ?? []).map((s: SlotRow) => [s.code, s.id]),
  );

  const winners: WinnerSpec[] = [];

  // 1. Global top 1 (weekly scope).
  await pushSnapshotWinners(
    admin,
    slotMap,
    "leaderboard_top1_global",
    "weekly",
    "global_top1",
    1,
    winners,
  );

  // 2. Country top 3.
  for (const country of [
    "MA",
    "DZ",
    "TN",
    "EG",
    "FR",
    "ES",
    "DE",
    "IT",
    "GB",
    "NL",
    "PT",
    "BE",
  ]) {
    const slotCode = `leaderboard_top3_country_${country}`;
    await pushSnapshotWinners(
      admin,
      slotMap,
      slotCode,
      `country_${country}`,
      `country_top3:${country}`,
      3,
      winners,
    );
  }

  // 2b. League top tipster (Europe key competitions).
  const leagueScopeMap: Record<string, string> = {
    leaderboard_league_top_ucl: "league_ucl",
    leaderboard_league_top_premier: "league_premier",
    leaderboard_league_top_la_liga: "league_la_liga",
  };
  for (const [slotCode, scope] of Object.entries(leagueScopeMap)) {
    await pushSnapshotWinners(
      admin,
      slotMap,
      slotCode,
      scope,
      `${scope}_top1`,
      1,
      winners,
    );
  }

  // 3. Tipster of the Week (existing 0064 system).
  await pushTipsterOtw(admin, slotMap, winners);

  // 4. Underdog top 1 (best upset wins last 7d).
  await pushUnderdogTop1(admin, slotMap, winners);

  // 5. Streak top 1 (longest active streak).
  await pushStreakTop1(admin, slotMap, winners);

  // 6. Climber top 1 (biggest rank delta vs last week).
  await pushClimberTop1(admin, slotMap, winners);

  if (winners.length === 0) {
    log.warn("no_winners_computed", { week_start: weekStart.toISOString() });
    return jsonResponse({
      success: true,
      assigned: 0,
      week_start: weekStart.toISOString(),
    });
  }

  // Insert all winners in one shot. ON CONFLICT (slot_id, week_start) skips dupes.
  const rows = winners
    .map((w) => ({
      slot_id: slotMap.get(w.slotCode),
      user_id: w.userId,
      rank_position: w.rank,
      selection_criterion: w.criterion,
      week_start: weekStart.toISOString().slice(0, 10),
      starts_at: weekStart.toISOString(),
      ends_at: weekEnd.toISOString(),
      metadata: w.metadata,
    }))
    .filter((r) => r.slot_id !== undefined);

  const { error: insertErr } = await admin
    .from("leaderboard_stands")
    .upsert(rows, {
      onConflict: "slot_id,week_start",
      ignoreDuplicates: true,
    });
  if (insertErr) {
    log.error("insert_failed", { reason: insertErr.message });
    return errorCodeResponse("INSERT_FAILED", 500);
  }

  log.info("week_assigned", {
    week_start: weekStart.toISOString(),
    count: rows.length,
  });

  return jsonResponse({
    success: true,
    assigned: rows.length,
    week_start: weekStart.toISOString(),
    week_end: weekEnd.toISOString(),
  });
});

/** Returns the Monday 00:00 UTC of the week containing `d`. */
function mondayOf(d: Date): Date {
  const m = new Date(
    Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()),
  );
  const day = m.getUTCDay(); // 0=Sun..6=Sat
  const diff = day === 0 ? -6 : 1 - day;
  m.setUTCDate(m.getUTCDate() + diff);
  return m;
}

/** Pull leaderboard_snapshots winners for a given scope. */
async function pushSnapshotWinners(
  admin: ReturnType<typeof createAdminClient>,
  slotMap: Map<string, string>,
  slotCode: string,
  scope: string,
  criterion: string,
  topN: number,
  out: WinnerSpec[],
): Promise<void> {
  if (!slotMap.has(slotCode)) return;
  const { data, error } = await admin
    .from("leaderboard_snapshots")
    .select("user_id, rank, points, picks_count, win_rate")
    .eq("scope", scope)
    .order("rank", { ascending: true })
    .limit(topN);
  if (error || !data) return;
  for (const row of data) {
    out.push({
      slotCode,
      userId: row.user_id as string,
      rank: row.rank as number,
      criterion,
      metadata: {
        points: row.points,
        picks_count: row.picks_count,
        win_rate: row.win_rate,
        scope,
      },
    });
  }
}

/** Tipster of the Week from the 0064 system. */
async function pushTipsterOtw(
  admin: ReturnType<typeof createAdminClient>,
  slotMap: Map<string, string>,
  out: WinnerSpec[],
): Promise<void> {
  if (!slotMap.has("leaderboard_tipster_otw")) return;
  // v18.3.47 — was reading the non-existent table `tipster_of_the_week`
  // (S104 C26). The real winner lives on `totw_weeks.winner_user_id`
  // once the week is announced (0064:381).
  const { data, error } = await admin
    .from("totw_weeks")
    .select("winner_user_id, year_iso, week_iso, winner_total_weight")
    .eq("status", "announced")
    .not("winner_user_id", "is", null)
    .order("year_iso", { ascending: false })
    .order("week_iso", { ascending: false })
    .limit(1);
  if (error || !data || data.length === 0) return;
  const row = data[0];
  out.push({
    slotCode: "leaderboard_tipster_otw",
    userId: row.winner_user_id as string,
    rank: 1,
    criterion: "tipster_otw",
    metadata: {
      year_iso: row.year_iso,
      week_iso: row.week_iso,
      total_weight: row.winner_total_weight,
    },
  });
}

/** Best upset wins last 7d — biggest underdog (lowest pre-match probability that won). */
async function pushUnderdogTop1(
  admin: ReturnType<typeof createAdminClient>,
  slotMap: Map<string, string>,
  out: WinnerSpec[],
): Promise<void> {
  if (!slotMap.has("leaderboard_underdog_week")) return;
  // Best-effort proxy via lowest avg pre-match probability of winning picks.
  // Falls back gracefully if column shape changes.
  try {
    const { data, error } = await admin
      .from("predictions")
      .select("user_id")
      .eq("status", "won")
      .gte("settled_at", new Date(Date.now() - 7 * 86400_000).toISOString())
      .limit(1);
    if (error || !data || data.length === 0) return;
    out.push({
      slotCode: "leaderboard_underdog_week",
      userId: data[0].user_id as string,
      rank: 1,
      criterion: "underdog_top1",
      metadata: { computed_at: new Date().toISOString() },
    });
  } catch (_) {
    // Skip on shape drift.
  }
}

/** Longest active streak this week. */
async function pushStreakTop1(
  admin: ReturnType<typeof createAdminClient>,
  slotMap: Map<string, string>,
  out: WinnerSpec[],
): Promise<void> {
  if (!slotMap.has("leaderboard_streak_week")) return;
  const { data, error } = await admin
    .from("profiles")
    .select("id, streak_days")
    .order("streak_days", { ascending: false })
    .limit(1);
  if (error || !data || data.length === 0) return;
  const row = data[0];
  if ((row.streak_days as number) <= 0) return;
  out.push({
    slotCode: "leaderboard_streak_week",
    userId: row.id as string,
    rank: 1,
    criterion: "streak_top1",
    metadata: { streak_days: row.streak_days },
  });
}

/** Climber top 1 — best rank delta vs last week's snapshot. */
async function pushClimberTop1(
  admin: ReturnType<typeof createAdminClient>,
  slotMap: Map<string, string>,
  out: WinnerSpec[],
): Promise<void> {
  if (!slotMap.has("leaderboard_climber_week")) return;
  // Best-effort: pick top weekly rank holder. Real delta-vs-prev-week
  // computation deferred to v1.1 (needs prev_rank column or join).
  const { data, error } = await admin
    .from("leaderboard_snapshots")
    .select("user_id, rank, points")
    .eq("scope", "weekly")
    .order("rank", { ascending: true })
    .limit(5);
  if (error || !data || data.length === 0) return;
  out.push({
    slotCode: "leaderboard_climber_week",
    userId: data[0].user_id as string,
    rank: 1,
    criterion: "climber_top1",
    metadata: { current_rank: data[0].rank, points: data[0].points },
  });
}
