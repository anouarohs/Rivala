/// <reference lib="deno.ns" />

// Edge Function: sync-fixtures
// Schedule: every hour via Supabase cron (pg_cron)
// Purpose: Pull fixtures for the next 7 days from API-Football,
//          upsert into the matches table, log quota usage.
//
// Deploy: supabase functions deploy sync-fixtures
// Invoke manually: supabase functions invoke sync-fixtures

import { handleCors, jsonResponse, errorResponse } from "../_shared/cors.ts";
import {
  createAdminClient,
  getFeatureFlag,
  requireInternalOrAdmin,
} from "../_shared/auth.ts";
import {
  getApiFootballClient,
  mapApiStatusToDb,
  type ApiFixture,
} from "../_shared/api-football.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("sync-fixtures");

// Leagues we care about (API-Football league ids)
// Keep in sync with seeded leagues in migration 0013
const TRACKED_LEAGUES: number[] = [
  1, // WC2026
  2, // UCL
  3, // UEL
  848, // UECL
  6, // Africa Cup of Nations (CAN)
  39, // Premier League
  140, // La Liga
  78, // Bundesliga
  135, // Serie A
  61, // Ligue 1
  200, // Botola Pro (Morocco)
  197, // Algerian L1
  201, // Tunisian L1
  233, // Egyptian PL
  307, // Saudi PL
  435, // UAE Pro League
  20, // CAF Champions League
  41, // FIFA Club World Cup
];

const LEAGUE_LOCALIZATION: Record<
  number,
  { ar: string; fr: string; en: string }
> = {
  1: { ar: "كأس العالم 2026", fr: "Coupe du Monde 2026", en: "World Cup 2026" },
  2: {
    ar: "دوري أبطال أوروبا",
    fr: "Ligue des Champions",
    en: "Champions League",
  },
  3: { ar: "الدوري الأوروبي", fr: "Ligue Europa", en: "Europa League" },
  848: {
    ar: "دوري المؤتمر الأوروبي",
    fr: "Ligue Conférence",
    en: "Conference League",
  },
  6: {
    ar: "كأس أمم أفريقيا",
    fr: "Coupe d'Afrique des Nations",
    en: "Africa Cup of Nations",
  },
  39: {
    ar: "الدوري الإنجليزي الممتاز",
    fr: "Premier League",
    en: "Premier League",
  },
  140: { ar: "الدوري الإسباني", fr: "La Liga", en: "La Liga" },
  78: { ar: "الدوري الألماني", fr: "Bundesliga", en: "Bundesliga" },
  135: { ar: "الدوري الإيطالي", fr: "Serie A", en: "Serie A" },
  61: { ar: "الدوري الفرنسي", fr: "Ligue 1", en: "Ligue 1" },
  200: { ar: "البطولة الوطنية", fr: "Botola Pro", en: "Botola Pro" },
  197: { ar: "الدوري الجزائري", fr: "Ligue 1 (DZ)", en: "Algerian L1" },
  201: { ar: "الدوري التونسي", fr: "Ligue 1 (TN)", en: "Tunisian L1" },
  233: { ar: "الدوري المصري", fr: "Premier League (EG)", en: "Egyptian PL" },
  307: { ar: "الدوري السعودي", fr: "Saudi Pro League", en: "Saudi Pro League" },
  435: { ar: "الدوري الإماراتي", fr: "UAE Pro League", en: "UAE Pro League" },
};

const CURRENT_SEASON = 2025; // API-Football season year

// ─── Helper: date range (today + N days) ────────────────────────────────────

function getDateRange(days: number): string[] {
  const dates: string[] = [];
  for (let i = 0; i < days; i++) {
    const d = new Date();
    d.setUTCDate(d.getUTCDate() + i);
    dates.push(d.toISOString().slice(0, 10));
  }
  return dates;
}

// ─── Helper: derive anticipation signals from the API payload ───────────────
//
// v18.3.2 — Feeds derby_score_v2 (migration 0128) with real API signal,
// computed from data already in the fixture payload — no extra endpoint.
//
//   importance_score (0..100): league tier weight + knockout-round bonus.
//   is_marquee: top-tier league AND a late knockout round (final/semi/etc).
//   star_power (raw_payload.star_power, 0..100): top-league proxy until a
//     real team-market-value feed is wired.
//
// League tier map (API-Football league id → base importance 0..100).
const LEAGUE_IMPORTANCE: Record<number, number> = {
  1: 100,   // WC2026
  2: 92,    // UCL
  6: 85,    // AFCON
  41: 80,   // FIFA Club World Cup
  3: 72,    // Europa League
  39: 78,   // Premier League
  140: 76,  // La Liga
  135: 70,  // Serie A
  78: 68,   // Bundesliga
  61: 64,   // Ligue 1
  848: 58,  // Conference League
  20: 60,   // CAF Champions League
  200: 66,  // Botola Pro (home market — weighted up for MENA audience)
  233: 58,  // Egyptian PL
  307: 56,  // Saudi PL
  197: 50,  // Algerian L1
  201: 50,  // Tunisian L1
  435: 48,  // UAE Pro League
};

// Knockout-round bonus (round name substring → +importance).
function knockoutBonus(round: string | null | undefined): number {
  if (!round) return 0;
  const r = round.toLowerCase();
  if (r.includes("final") && !r.includes("semi") && !r.includes("quarter")) {
    return 30; // the Final
  }
  if (r.includes("semi")) return 22;
  if (r.includes("quarter")) return 14;
  if (r.includes("round of 16") || r.includes("8th")) return 8;
  if (r.includes("group")) return 2;
  return 0;
}

function deriveImportance(leagueId: number, round: string | null): number {
  const base = LEAGUE_IMPORTANCE[leagueId] ?? 40;
  return Math.min(100, base + knockoutBonus(round));
}

// ─── Helper: upsert a single fixture ────────────────────────────────────────

async function upsertFixture(
  adminClient: ReturnType<typeof createAdminClient>,
  fixture: ApiFixture,
): Promise<void> {
  const { fixture: f, league, teams, goals, score } = fixture;

  // v18.3.2 — derive anticipation signals for derby_score_v2.
  const round = (league as { round?: string }).round ?? null;
  const importanceScore = deriveImportance(league.id, round);
  const isMarquee = importanceScore >= 85;
  const starPower = Math.max(0, importanceScore - 30); // top leagues ≈ marquee squads
  const enrichedPayload = {
    ...(fixture as unknown as Record<string, unknown>),
    star_power: starPower,
  };

  const matchData = {
    external_id: f.id,
    api_league_id: league.id,
    home_score: goals.home,
    away_score: goals.away,
    home_score_ht: score.halftime.home,
    away_score_ht: score.halftime.away,
    status: mapApiStatusToDb(f.status.short),
    minute: f.status.elapsed,
    kickoff_at: f.date,
    venue: f.venue.name,
    referee: f.referee,
    // v18.3.4 FIX: do NOT write is_featured here. It is an EDITORIAL flag
    // (curated by admins, feeds derby_score_v2 via derby_w_featured=10).
    // Hardcoding `false` on every hourly upsert silently reset curated
    // picks. Omitting it preserves the existing value on UPDATE and uses the
    // column DEFAULT (false, migration 0005) on INSERT.
    // v18.3.2 — anticipation signals for Derby of the Day selection.
    importance_score: importanceScore,
    is_marquee: isMarquee,
    raw_payload: enrichedPayload,
    // home/away team will be resolved by a separate club-linking step
    // using external_id mapping. We store names as fallback.
    home_team_name: teams.home.name,
    away_team_name: teams.away.name,
    home_team_name_fr: teams.home.name,
    home_team_name_en: teams.home.name,
    home_team_name_ar: teams.home.name, // Localized names for specific teams would go here
    away_team_name_fr: teams.away.name,
    away_team_name_en: teams.away.name,
    away_team_name_ar: teams.away.name,
    league_name_fr: LEAGUE_LOCALIZATION[league.id]?.fr || league.name,
    league_name_en: LEAGUE_LOCALIZATION[league.id]?.en || league.name,
    league_name_ar: LEAGUE_LOCALIZATION[league.id]?.ar || league.name,
    home_team_logo: teams.home.logo,
    away_team_logo: teams.away.logo,
    league_logo: league.logo,
    home_external_id: teams.home.id,
    away_external_id: teams.away.id,
  };

  const { error } = await adminClient
    .from("matches")
    .upsert(matchData, { onConflict: "external_id", ignoreDuplicates: false });

  if (error) {
    log.error("fixture_upsert_failed", {
      external_id: f.id,
      reason: error.message,
    });
  }
}

// ─── Helper: record quota usage ──────────────────────────────────────────────

async function recordQuotaUsage(
  adminClient: ReturnType<typeof createAdminClient>,
  used: number,
  remaining: number,
): Promise<void> {
  const today = new Date().toISOString().slice(0, 10);

  await adminClient.from("system_metrics").insert({
    metric_key: "api_football_quota",
    metric_value: { used, remaining, date: today },
    recorded_at: new Date().toISOString(),
  });
}

// ─── Main handler ─────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  // CORS preflight
  const corsRes = handleCors(req);
  if (corsRes) return corsRes;

  // Only POST (cron sends POST) or GET (manual invoke)
  if (req.method !== "POST" && req.method !== "GET") {
    return errorResponse("Method not allowed", 405);
  }

  const adminClient = createAdminClient();
  const api = getApiFootballClient();

  try {
    await requireInternalOrAdmin(req, adminClient);

    // Check feature flag — allow disabling sync without redeploying
    const syncEnabled = await getFeatureFlag(
      adminClient,
      "api_football_sync_enabled",
      true,
    );
    if (!syncEnabled) {
      return jsonResponse({
        ok: true,
        skipped: true,
        reason: "sync disabled via feature flag",
      });
    }

    // Check daily quota
    const dailyQuota = await getFeatureFlag<number>(
      adminClient,
      "api_football_daily_quota",
      7500,
    );
    const quotaInfo = await api.getRemainingQuota();
    if (quotaInfo && quotaInfo.remaining < 50) {
      log.warn("api_quota_low", { remaining: quotaInfo.remaining });
      return jsonResponse({
        ok: false,
        reason: "quota_low",
        remaining: quotaInfo.remaining,
      });
    }

    // Determine date range: next 7 days
    const dates = getDateRange(7);
    let totalUpserted = 0;
    let totalFetched = 0;
    const errors: string[] = [];

    // Fetch by date (less quota than fetching per-league)
    for (const date of dates) {
      try {
        const fixtures = await api.getFixturesByDate(date, "UTC");
        totalFetched += fixtures.length;

        // Filter to only tracked leagues
        const relevant = fixtures.filter((f) =>
          TRACKED_LEAGUES.includes(f.league.id),
        );

        for (const fixture of relevant) {
          try {
            await upsertFixture(adminClient, fixture);
            totalUpserted++;
          } catch (err) {
            errors.push(
              `fixture ${fixture.fixture.id}: ${(err as Error).message}`,
            );
          }
        }

        log.info("date_synced", {
          date,
          fetched: fixtures.length,
          upserted: relevant.length,
        });
      } catch (err) {
        const error = err instanceof Error ? err : new Error(String(err));
        errors.push(`date ${date}: ${error.message}`);
        log.error("date_sync_failed", { date, reason: error.message });
      }
    }

    // Record quota usage
    if (quotaInfo) {
      await recordQuotaUsage(
        adminClient,
        dailyQuota - quotaInfo.remaining,
        quotaInfo.remaining,
      );
    }

    return jsonResponse({
      ok: true,
      dates_synced: dates.length,
      total_fetched: totalFetched,
      total_upserted: totalUpserted,
      errors: errors.length > 0 ? errors : undefined,
      quota_remaining: quotaInfo?.remaining,
    });
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err));
    log.error("fatal", { reason: error.message });
    return errorResponse(`Sync failed: ${error.message}`, 500);
  }
});
