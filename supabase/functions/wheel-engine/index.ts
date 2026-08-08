/// <reference lib="deno.ns" />

/**
 * wheel-engine Edge Function (P24)
 *
 * Secure logic for "The Rival Wheel"
 * 1. Auth check
 * 2. Eligibility check (72h cooldown)
 * 3. Coin deduction if not free (100 coins)
 * 4. Calculate weighted result
 * 5. Update stats & log
 * 6. Return prize details
 */

import {
  corsHeaders,
  handleCors,
  jsonResponse,
  errorResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") return errorResponse("Method not allowed", 405);

  try {
    const user = await requireAuth(req);
    const admin = createAdminClient();

    // ── 1. Load Feature Flags ──
    const { data: flags } = await admin
      .from("feature_flags")
      // v18.3.67 — `is_active` filtré. La RLS (`ff_select_public ... USING
      // (is_active = true)`) ne montre aux clients que les flags actifs, mais
      // ce client-ci est `service_role` et contourne la RLS : sans ce filtre,
      // désactiver un flag ne l'éteindrait pas ici. Or `is_active = false` est
      // devenu le MÉCANISME de retrait du projet (0170/0171/0173), donc un
      // lecteur qui l'ignore rend le retrait silencieusement inopérant.
      .select("key, value")
      .eq("is_active", true);
    const getFlag = (k: string, def: string) =>
      flags?.find((f) => f.key === k)?.value ?? def;

    const spinCost = parseInt(getFlag("wheel_spin_cost", "100"));
    const jackpotValue = parseInt(getFlag("wheel_jackpot_value", "1000"));
    const cooldownH = parseInt(getFlag("wheel_free_cooldown_hours", "72"));

    // Opt-in "▶ ad → extra spin" (B11): the client asserts a rewarded ad was
    // watched. Server-capped per day via try_consume_ad_game_bonus.
    let useAdBonus = false;
    try {
      const body = await req.json();
      useAdBonus = body?.ad_bonus === true;
    } catch {
      // no / invalid body → normal spin
    }

    // ── 2. Check Eligibility ──
    const { data: eligibility, error: eErr } = await admin.rpc(
      "get_user_wheel_eligibility",
      { u_id: user.id },
    );
    if (eErr || !eligibility)
      return errorCodeResponse("WHEEL_ELIGIBILITY_ERROR", 400);

    let isPaid = false;
    let currentBalance = 0;

    if (eligibility.can_spin_free) {
      // Consume the free daily spin.
      await admin
        .from("wheel_stats")
        .update({
          last_free_spin_at: new Date().toISOString(),
        })
        .eq("user_id", user.id);
    } else if (useAdBonus) {
      // ▶ Ad-granted free spin (B11): consume one bonus under the daily cap.
      // No coins charged; the free-daily-spin timer is left untouched.
      const { data: granted } = await admin.rpc("try_consume_ad_game_bonus", {
        p_user_id: user.id,
        p_slot: "wheel_extra_spin",
        p_cap: parseInt(getFlag("ad_wheel_extra_spin_cap", "2")),
      });
      if (granted !== true) {
        return errorCodeResponse("WHEEL_AD_BONUS_CAP_REACHED", 400);
      }
    } else {
      // Must pay the spin cost.
      const { data: profile } = await admin
        .from("profiles")
        .select("coins_balance")
        .eq("id", user.id)
        .single();
      currentBalance = profile?.coins_balance ?? 0;

      if (currentBalance < spinCost) {
        return errorCodeResponse("WHEEL_INSUFFICIENT_COINS", 400, {
          required: spinCost,
          current: currentBalance,
        });
      }

      const { data: bAfter, error: bErr } = await admin.rpc(
        "debit_coins_for_prediction",
        {
          p_user_id: user.id,
          p_amount: spinCost,
          p_match_id: null,
        },
      );
      if (bErr) return errorCodeResponse("WHEEL_DEBIT_FAILED", 500);

      isPaid = true;
      currentBalance = bAfter as number;
    }

    // ── 3. Calculate Weighted Prize (flag-driven) ──
    // Lit `wheel_probability_table` depuis feature_flags ; le repli
    // `_defaultSegments()` ne sert QUE si le flag est absent ou illisible.
    //
    // S120 — le commentaire precedent annoncait « EV: ~150 coins ». C'etait
    // le chiffre de S80, jamais mis a jour : la table en vigueur (0112) a
    // une esperance de **44,2 coins**, soit 3,4x moins. Un commentaire
    // d'economie faux est pire qu'absent — on raisonne dessus.
    const probTableRaw = getFlag("wheel_probability_table", "");
    let segments: Array<{ pct: number; type: string; value: number }>;

    if (probTableRaw) {
      try {
        const parsed = JSON.parse(probTableRaw);
        segments = Object.keys(parsed)
          .sort()
          .map((k) => parsed[k]);
      } catch {
        segments = _defaultSegments();
      }
    } else {
      segments = _defaultSegments();
    }

    const rng = Math.random() * 100;
    let segmentIndex = 0;
    let prizeType = "coins";
    let prizeValue = 25;
    let cumulative = 0;

    for (let i = 0; i < segments.length; i++) {
      cumulative += segments[i].pct;
      if (rng < cumulative) {
        segmentIndex = i;
        prizeType = segments[i].type;
        prizeValue = segments[i].value;
        break;
      }
    }

    // ── 4. Process Prize ──
    if (prizeType === "coins" || prizeType === "jackpot") {
      const { data: bAfter } = await admin.rpc("credit_coins", {
        p_user_id: user.id,
        p_amount: prizeValue,
        p_reason: "wheel_win",
        p_reference_id: null,
      });
      currentBalance = bAfter as number;
    } else if (prizeType === "xp_boost") {
      // Logic for XP boost (to be implemented in P25 - Missions expansion)
    }

    // ── 5. Update Lifetime Stats & Log ──
    const { data: stats } = await admin
      .from("wheel_stats")
      .select("total_spins_lifetime")
      .eq("user_id", user.id)
      .single();
    await admin
      .from("wheel_stats")
      .update({
        total_spins_lifetime: (stats?.total_spins_lifetime ?? 0) + 1,
      })
      .eq("user_id", user.id);

    const { data: log } = await admin
      .from("wheel_logs")
      .insert({
        user_id: user.id,
        prize_type: prizeType,
        prize_value: prizeValue,
        is_paid: isPaid,
      })
      .select()
      .single();

    // ── 6. Audit the paid spin COST only (B5) ──
    // The prize is already recorded + auto-mined by credit_coins above (the
    // single faucet). debit_coins_for_prediction writes NO coin_transactions
    // row, so the paid cost is logged here. Re-logging the prize would create a
    // second coin_transactions row AND double-mint it into mining_blocks.
    if (isPaid) {
      await admin.from("coin_transactions").insert({
        user_id: user.id,
        amount: -spinCost,
        balance_after: currentBalance,
        reason: "cosmetic_purchase",
        reference_id: log.id,
        metadata: { game: "wheel", prizeType, prizeValue, spinCost },
      });
    }

    return jsonResponse({
      segment_index: segmentIndex,
      prize_type: prizeType,
      prize_value: prizeValue,
      is_paid: isPaid,
      balance_after: currentBalance,
    });
  } catch (err) {
    console.error("[wheel-engine] Error:", err);
    return errorCodeResponse("WHEEL_INTERNAL_ERROR", 500);
  }
});

// ── Default segments (fallback if feature flag not set) ──
/// Repli utilise UNIQUEMENT si `wheel_probability_table` est absent ou
/// illisible.
///
/// ## Ce qui n'allait pas, et le principe qui en sort
///
/// Ce repli portait encore la table de `0073` : esperance **52,5** coins,
/// jackpot **2000**. Or la table en vigueur est celle de `0112` :
/// esperance **44,2**, jackpot **1000**. Le repli etait donc **19 % PLUS
/// GENEREUX** que la configuration reelle, et doublait le jackpot.
///
/// Le sens de la panne etait le mauvais : supprimer le flag, le desactiver
/// ou casser son JSON rendait la roue plus rentable. Une panne devenait un
/// robinet — exactement le genre de chose qu'on ne decouvre qu'apres.
///
/// **INVARIANT a tenir : ce repli ne doit JAMAIS avoir une esperance
/// superieure a la table semee.** En cas de doute, le rendre plus avare, pas
/// plus genereux : un joueur lese par une panne se rembourse, une inflation
/// silencieuse ne se reprend pas.
///
/// Valeurs alignees sur `0112_wheel_rebalance_v17.sql`. Si cette table
/// bouge en base, mettre celle-ci a jour dans le meme lot.
function _defaultSegments() {
  return [
    { pct: 42, type: "coins", value: 25 },
    { pct: 22, type: "coins", value: 50 },
    { pct: 15, type: "xp_boost", value: 1 },
    { pct: 10, type: "energy", value: 1 },
    { pct: 5, type: "coins", value: 100 },
    { pct: 2, type: "coins", value: 250 },
    { pct: 1.5, type: "coins", value: 500 },
    { pct: 0.5, type: "jackpot", value: 1000 },
    { pct: 2, type: "coins", value: 10 },
  ];
}
