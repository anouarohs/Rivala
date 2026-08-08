/// <reference lib="deno.ns" />

/**
 * shootout-engine Edge Function (P23)
 *
 * Logic:
 * 1. Verify User Auth
 * 2. Check/Reset daily free shots (5) using check_and_reset_shootout_stats
 * 3. If free shots <= 0, deduct 50 coins (shootout_paid_cost)
 * 4. Calculate result:
 *    - User picks target_zone (1-9)
 *    - GK picks gk_zone (1-9)
 *    - IF user_zone == gk_zone THEN 'save'
 *    - ELSE 90% chance 'goal', 10% chance 'miss' (hit post/out)
 * 5. Update stats (total_shots, total_goals)
 * 6. Insert log
 * 7. Return outcome + gk_zone
 */

import {
  corsHeaders,
  handleCors,
  jsonResponse,
  errorResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";

interface RequestBody {
  target_zone: number; // 1 to 9
  ad_bonus?: boolean;
}

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") return errorResponse("Method not allowed", 405);

  try {
    const user = await requireAuth(req);
    const admin = createAdminClient();

    const body: RequestBody = await req.json();
    const { target_zone } = body;
    const useAdBonus = body.ad_bonus === true;

    if (!target_zone || target_zone < 1 || target_zone > 9) {
      return errorCodeResponse("SHOOTOUT_INVALID_ZONE", 400);
    }

    // ── 1. Load Feature Flags for Pricing ──
    const { data: flags } = await admin
      .from("feature_flags")
      // v18.3.67 — voir wheel-engine : `service_role` contourne la RLS, donc
      // sans ce filtre un flag désactivé continuerait de s'appliquer ici.
      .select("key, value")
      .eq("is_active", true);
    const getFlag = (k: string, def: string) =>
      flags?.find((f) => f.key === k)?.value ?? def;

    const paidCost = parseInt(getFlag("shootout_paid_cost", "50"));
    const goalReward = parseInt(getFlag("shootout_goal_reward", "75"));
    const freeCapPerDay = parseInt(getFlag("shootout_free_cap_per_day", "3"));

    // ── 2. Check/Reset Stats ──
    const { data: stats, error: statsErr } = await admin.rpc(
      "check_and_reset_shootout_stats",
      { u_id: user.id },
    );
    if (statsErr || !stats)
      return errorCodeResponse("SHOOTOUT_STATS_ERROR", 500);

    // S80.0: enforce feature-flag cap (may be lower than DB reset value)
    const effectiveFreeShots = Math.min(stats.free_shots_today, freeCapPerDay);

    let isPaid = false;
    let currentBalance = 0;

    // ── 3. Deduct Coins if needed ──
    if (effectiveFreeShots <= 0) {
      // ▶ ad → extra shot (B11): consume one shootout_extra_shots bonus under
      // the daily cap for a FREE shot; otherwise fall through to the paid path.
      let adShot = false;
      if (useAdBonus) {
        const { data: granted } = await admin.rpc("try_consume_ad_game_bonus", {
          p_user_id: user.id,
          p_slot: "shootout_extra_shots",
          p_cap: parseInt(getFlag("ad_shootout_extra_shots", "2")),
        });
        adShot = granted === true;
      }

      if (!adShot) {
        const { data: profile } = await admin
          .from("profiles")
          .select("coins_balance")
          .eq("id", user.id)
          .single();
        currentBalance = profile?.coins_balance ?? 0;

        if (currentBalance < paidCost) {
          return errorCodeResponse("SHOOTOUT_INSUFFICIENT_COINS", 400, {
            required: paidCost,
            current: currentBalance,
          });
        }

        const { data: bAfter, error: bErr } = await admin.rpc(
          "debit_coins_for_prediction",
          {
            p_user_id: user.id,
            p_amount: paidCost,
            p_match_id: null, // Not a match prediction
          },
        );
        if (bErr) return errorCodeResponse("SHOOTOUT_DEBIT_FAILED", 500);

        isPaid = true;
        currentBalance = bAfter as number;
      }
    } else {
      // Consume free shot
      await admin
        .from("shootout_stats")
        .update({
          free_shots_today: stats.free_shots_today - 1,
          last_shot_at: new Date().toISOString(),
        })
        .eq("user_id", user.id);
    }

    // ── 4. Calculate Outcome ──
    const gk_zone = Math.floor(Math.random() * 9) + 1;
    let outcome: "goal" | "save" | "miss" = "goal";
    let coinsWon = 0;

    if (target_zone === gk_zone) {
      outcome = "save";
    } else {
      // Small chance to miss even if GK doesn't save
      const rng = Math.random();
      if (rng < 0.1) {
        outcome = "miss";
      } else {
        outcome = "goal";
        coinsWon = goalReward;
      }
    }

    // ── 5. Process Reward ──
    if (coinsWon > 0) {
      const { data: bAfter } = await admin.rpc("credit_coins", {
        p_user_id: user.id,
        p_amount: coinsWon,
        p_reason: "shootout_win",
        p_reference_id: null,
      });
      currentBalance = bAfter as number;
    }

    // ── 6. Update Stats & Log ──
    await admin
      .from("shootout_stats")
      .update({
        total_shots_lifetime: stats.total_shots_lifetime + 1,
        total_goals_lifetime:
          stats.total_goals_lifetime + (outcome === "goal" ? 1 : 0),
      })
      .eq("user_id", user.id);

    const { data: log } = await admin
      .from("shootout_logs")
      .insert({
        user_id: user.id,
        outcome,
        coins_won: coinsWon,
        is_paid: isPaid,
        target_zone,
        gk_zone,
      })
      .select()
      .single();

    // ── 7. Audit the paid shot COST only (B5) ──
    // The goal reward is already recorded + auto-mined by credit_coins above;
    // debit_coins_for_prediction writes no ledger row, so the paid cost is
    // logged here. Re-logging the reward would duplicate the coin_transactions
    // row AND double-mint it into mining_blocks.
    if (isPaid) {
      await admin.from("coin_transactions").insert({
        user_id: user.id,
        amount: -paidCost,
        balance_after: currentBalance,
        reason: "cosmetic_purchase",
        reference_id: log.id,
        metadata: { game: "shootout", outcome, paidCost },
      });
    }

    return jsonResponse({
      outcome,
      gk_zone,
      coins_won: coinsWon,
      is_paid: isPaid,
      remaining_free: isPaid ? 0 : effectiveFreeShots - 1,
    });
  } catch (err) {
    console.error("[shootout-engine] Error:", err);
    return errorCodeResponse("SHOOTOUT_INTERNAL_ERROR", 500);
  }
});
