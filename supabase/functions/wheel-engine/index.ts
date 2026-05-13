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
      .select("key, value");
    const getFlag = (k: string, def: string) =>
      flags?.find((f) => f.key === k)?.value ?? def;

    const spinCost = parseInt(getFlag("wheel_spin_cost", "100"));
    const jackpotValue = parseInt(getFlag("wheel_jackpot_value", "1000"));
    const cooldownH = parseInt(getFlag("wheel_free_cooldown_hours", "72"));

    // ── 2. Check Eligibility ──
    const { data: eligibility, error: eErr } = await admin.rpc(
      "get_user_wheel_eligibility",
      { u_id: user.id },
    );
    if (eErr || !eligibility)
      return errorCodeResponse("WHEEL_ELIGIBILITY_ERROR", 400);

    let isPaid = false;
    let currentBalance = 0;

    if (!eligibility.can_spin_free) {
      // Must pay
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
    } else {
      // Consume free spin
      await admin
        .from("wheel_stats")
        .update({
          last_free_spin_at: new Date().toISOString(),
        })
        .eq("user_id", user.id);
    }

    // ── 3. Calculate Weighted Prize ──
    // 8 Segments logic:
    // 0: Small Coins (50) - 30%
    // 1: Medium Coins (100) - 20%
    // 2: XP Boost (2x 1h) - 15%
    // 3: Energy Refill - 15%
    // 4: Large Coins (250) - 10%
    // 5: Mystery Item - 7%
    // 6: Mega Coins (500) - 2%
    // 7: JACKPOT (1000) - 1%

    const rng = Math.random() * 100;
    let segmentIndex = 0;
    let prizeType = "coins";
    let prizeValue = 50;

    if (rng < 1) {
      segmentIndex = 7;
      prizeType = "jackpot";
      prizeValue = jackpotValue;
    } else if (rng < 3) {
      segmentIndex = 6;
      prizeType = "coins";
      prizeValue = 500;
    } else if (rng < 10) {
      segmentIndex = 5;
      prizeType = "item";
      prizeValue = 1;
    } else if (rng < 20) {
      segmentIndex = 4;
      prizeType = "coins";
      prizeValue = 250;
    } else if (rng < 35) {
      segmentIndex = 3;
      prizeType = "energy";
      prizeValue = 100;
    } else if (rng < 50) {
      segmentIndex = 2;
      prizeType = "xp_boost";
      prizeValue = 1;
    } else if (rng < 70) {
      segmentIndex = 1;
      prizeType = "coins";
      prizeValue = 100;
    } else {
      segmentIndex = 0;
      prizeType = "coins";
      prizeValue = 50;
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

    // ── 6. Audit transaction ──
    if (isPaid || prizeType === "coins" || prizeType === "jackpot") {
      await admin.from("coin_transactions").insert({
        user_id: user.id,
        amount: isPaid ? -spinCost : prizeValue,
        balance_after: currentBalance,
        reason: isPaid ? "cosmetic_purchase" : "mission_reward",
        reference_id: log.id,
        metadata: { game: "wheel", prizeType, prizeValue },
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
