/// <reference lib="deno.ns" />

// Edge Function: settle-predictions

import { createAdminClient, requireInternalOrAdmin } from "../_shared/auth.ts";
import { handleCors, jsonResponse, errorResponse } from "../_shared/cors.ts";

interface Prediction {
  id: string;
  user_id: string;
  match_id: string;
  pick_type: string;
  pick_value: any;
  odds_snapshot: number;
  stake_coins: number;
  booster_multiplier: number;
  matches: {
    home_score: number | null;
    away_score: number | null;
    status: string;
  };
}

// @ts-ignore: Deno is global in Supabase
Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req);
  if (corsRes) return corsRes;

  if (req.method !== "GET" && req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  const adminClient = createAdminClient();

  try {
    await requireInternalOrAdmin(req, adminClient);

    // 0. Fetch WC2026 XP multiplier flag
    const { data: xpFlagData } = await adminClient
      .from("feature_flags")
      // v18.3.67 — voir wheel-engine : `service_role` contourne la RLS, donc
      // sans ce filtre un flag désactivé continuerait de s'appliquer ici.
      .select("value")
      .eq("key", "xp_multiplier_wc")
      .eq("is_active", true)
      .maybeSingle();
    const xpMultiplier = xpFlagData?.value === "2" ? 2 : 1;

    // 1. Fetch pending predictions for finished matches
    const { data: predictions, error } = await adminClient
      .from("predictions")
      .select(
        `
        id, user_id, match_id, pick_type, pick_value, 
        odds_snapshot, stake_coins, booster_multiplier,
        matches!inner(home_score, away_score, status)
      `,
      )
      .eq("status", "pending")
      .eq("matches.status", "finished")
      .limit(100);

    if (error) throw error;
    if (!predictions || predictions.length === 0) {
      return jsonResponse({ ok: true, message: "No predictions to settle." });
    }

    const results = [];

    for (const pred of predictions as any as Prediction[]) {
      const { home_score, away_score } = pred.matches;
      if (home_score === null || away_score === null) continue;

      let isWin = false;
      const pickType = pred.pick_type;
      const pickValue = pred.pick_value;

      // -- MATCH LOGIC --
      if (pickType === "1x2") {
        const side = pickValue.side; // 'home', 'draw', 'away'
        if (side === "home" && home_score > away_score) isWin = true;
        else if (side === "away" && away_score > home_score) isWin = true;
        else if (side === "draw" && home_score === away_score) isWin = true;
      } else if (pickType === "exact_score") {
        const predictedScore = pickValue.score; // "2-1"
        const actualScore = `${home_score}-${away_score}`;
        if (predictedScore === actualScore) isWin = true;
      } else if (pickType === "btts") {
        const answer = pickValue.answer; // 'yes', 'no'
        const actualBTTS = home_score > 0 && away_score > 0 ? "yes" : "no";
        if (answer === actualBTTS) isWin = true;
      } else if (pickType === "over_under_25") {
        const side = pickValue.side; // 'over', 'under'
        const total = home_score + away_score;
        const actualSide = total > 2.5 ? "over" : "under";
        if (side === actualSide) isWin = true;
      }

      // -- SETTLEMENT RPC --
      const status = isWin ? "won" : "lost";
      const potentialPayout = Math.floor(
        pred.stake_coins * pred.odds_snapshot * pred.booster_multiplier,
      );
      const payoutCoins = isWin ? potentialPayout : 0;
      const xpReward = (isWin ? 25 : 5) * xpMultiplier; // WC2026 multiplier applied

      const { data: settlementResult, error: rpcError } = await adminClient.rpc(
        "settle_prediction_v3",
        {
          p_prediction_id: pred.id,
          p_status: status,
          p_stake_coins: pred.stake_coins, // For cashback calculation
          p_payout_coins: payoutCoins,
          p_xp_reward: xpReward,
        },
      );
      const settlement = (settlementResult ?? {}) as {
        total_payout_coins?: number;
        bonus_coins?: number;
        multiplier?: number;
      };
      const creditedCoins = settlement.total_payout_coins ?? payoutCoins;

      // -- UPDATE RECENT FORM --
      try {
        const formChar = isWin ? "W" : "L";
        const { data: profileData } = await adminClient
          .from("profiles")
          .select("recent_form")
          .eq("id", pred.user_id)
          .single();
        const current = (profileData?.recent_form ?? "") as string;
        const updated = (formChar + current).slice(0, 10);
        await adminClient
          .from("profiles")
          .update({ recent_form: updated })
          .eq("id", pred.user_id);
      } catch (formErr) {
        console.error(
          "[settle-predictions] recentForm update failed:",
          formErr,
        );
      }

      // -- NOTIFICATION --
      try {
        const titleFr = isWin ? "Prono Gagné ! 🏆" : "Prono Terminé";
        const titleAr = isWin ? "تم فوز توقعك! 🏆" : "انتهى التوقع";
        const titleEn = isWin ? "Pick Won! 🏆" : "Pick Settled";

        const bodyFr = isWin
          ? `Félicitations ! Tu as gagné ${creditedCoins} coins.`
          : `Dommage ! Rivala Protect t'a remboursé 10% de ton défi.`;
        const bodyAr = isWin
          ? `مبروك! لقد ربحت ${creditedCoins} كوينز.`
          : `حظ أوفر! حماية ريفالا استردت لك 10% من تحديك.`;
        const bodyEn = isWin
          ? `Congrats! You won ${creditedCoins} coins.`
          : `Better luck next time! Rivala Protect refunded 10% of your challenge.`;

        await adminClient.functions.invoke("send-push-notification", {
          body: {
            user_id: pred.user_id,
            type: "pick_settled",
            title_fr: titleFr,
            title_ar: titleAr,
            title_en: titleEn,
            body_fr: bodyFr,
            body_ar: bodyAr,
            body_en: bodyEn,
            data: { match_id: pred.match_id, prediction_id: pred.id },
          },
        });
      } catch (pushErr) {
        console.error(
          "[settle-predictions] Push notification failed:",
          pushErr,
        );
      }

      results.push({
        prediction_id: pred.id,
        status,
        win: isWin,
        credited_coins: creditedCoins,
        streak_bonus_coins: settlement.bonus_coins ?? 0,
        streak_multiplier: settlement.multiplier ?? 1,
        error: rpcError?.message,
      });
    }

    // 2. [NEW] Cleanup: Refund abandoned matches (> 24h since kickoff)
    const { data: refundData, error: refundErr } = await adminClient.rpc(
      "refund_abandoned_predictions_v1",
    );
    if (refundErr) {
      console.error("[settle-predictions] refund error:", refundErr);
    }

    // 3. [v18.3.1] Settle Derby of the Day combos for finished matches.
    // Collect distinct match_ids that still have unsettled derby entries
    // AND whose match is finished, then settle each. settle_derby_combos
    // awards combo_bonus coins + streak shield to correct pickers (idempotent).
    let derbySettled = 0;
    const derbyResults: unknown[] = [];
    try {
      const { data: pendingDerby } = await adminClient
        .from("derby_combo_entries")
        .select("match_id, matches!inner(status)")
        .eq("is_settled", false)
        .eq("matches.status", "finished")
        .limit(50);

      const matchIds = [
        ...new Set(
          (pendingDerby ?? []).map((e: { match_id: string }) => e.match_id),
        ),
      ];

      for (const matchId of matchIds) {
        const { data: derbyResult, error: derbyErr } = await adminClient.rpc(
          "settle_derby_combos",
          { p_match_id: matchId },
        );
        if (derbyErr) {
          console.error(
            "[settle-predictions] derby settle error:",
            matchId,
            derbyErr.message,
          );
        } else {
          derbySettled += (derbyResult?.settled as number) ?? 0;
          derbyResults.push(derbyResult);
        }
      }
    } catch (derbyFatal) {
      // Derby settlement must never break core prediction settlement.
      console.error("[settle-predictions] derby block failed:", derbyFatal);
    }

    return jsonResponse({
      ok: true,
      processed: results.length,
      refunded: refundData?.refunded_count ?? 0,
      derby_settled: derbySettled,
      derby_results: derbyResults,
      results,
    });
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err));
    console.error("[settle-predictions] fatal:", error.message);
    return errorResponse(error.message, 500);
  }
});
