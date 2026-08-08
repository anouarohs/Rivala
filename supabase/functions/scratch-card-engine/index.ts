/// <reference lib="deno.ns" />

/**
 * scratch-card-engine Edge Function (S75.6)
 *
 * LAW-39: Result is PROBABILISTIC, SERVER-COMPUTED, never client-decided.
 * Probability table:
 *   30% zero (0 coins)
 *   40% small (10-50 coins)
 *   20% medium (100-300 coins)
 *   9% large (500-2000 coins)
 *   1% jackpot (5000 coins)
 *
 * Idempotency via UNIQUE(user_id, session_id).
 */

import {
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";

interface RequestBody {
  session_id: string;
  is_free: boolean;
  ad_bonus?: boolean;
}

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  try {
    const user = await requireAuth(req);
    const admin = createAdminClient();
    const body: RequestBody = await req.json();
    const { session_id, is_free } = body;
    const useAdBonus = body.ad_bonus === true;

    if (!session_id || session_id.length < 8) {
      return errorCodeResponse("SCRATCH_INVALID_SESSION", 400);
    }

    // ── 1. Load Feature Flags ──
    const { data: flags } = await admin
      .from("feature_flags")
      // v18.3.67 — voir wheel-engine : `service_role` contourne la RLS, donc
      // sans ce filtre un flag désactivé continuerait de s'appliquer ici.
      .select("key, value")
      .eq("is_active", true);
    const getFlag = (k: string, def: string) =>
      flags?.find((f: any) => f.key === k)?.value ?? def;

    const cooldownH = parseInt(getFlag("scratch_free_cooldown_hours", "4"));
    const paidCost = parseInt(getFlag("scratch_paid_cost", "200"));

    // ── 2. Idempotency check ──
    const { data: existing } = await admin
      .from("scratch_cards")
      .select("*")
      .eq("user_id", user.id)
      .eq("session_id", session_id)
      .maybeSingle();

    if (existing) {
      // Already scratched this session — return same result
      return jsonResponse({
        tier: existing.tier,
        coins_won: existing.result_coins,
        already_scratched: true,
      });
    }

    // ── 3. Eligibility ──
    // Ensure scratch_stats row exists
    await admin
      .from("scratch_stats")
      .upsert(
        { user_id: user.id },
        { onConflict: "user_id", ignoreDuplicates: true },
      );

    let currentBalance = 0;

    if (is_free) {
      // Check cooldown
      const { data: stats } = await admin
        .from("scratch_stats")
        .select("last_free_scratch_at")
        .eq("user_id", user.id)
        .single();

      const lastFree = stats?.last_free_scratch_at
        ? new Date(stats.last_free_scratch_at)
        : new Date(0);
      const now = new Date();
      const hoursSince =
        (now.getTime() - lastFree.getTime()) / (1000 * 60 * 60);

      if (hoursSince < cooldownH) {
        // Cooldown active → offer the ▶ ad → skip-cooldown bonus (B11),
        // server-capped per day. On grant we scratch now WITHOUT resetting the
        // normal free-scratch timer (purely additive, capped).
        let skipped = false;
        if (useAdBonus) {
          const { data: granted } = await admin.rpc(
            "try_consume_ad_game_bonus",
            {
              p_user_id: user.id,
              p_slot: "scratch_skip_cooldown",
              p_cap: parseInt(getFlag("ad_scratch_skip_cooldown_cap", "1")),
            },
          );
          skipped = granted === true;
        }
        if (!skipped) {
          return errorCodeResponse("SCRATCH_COOLDOWN_ACTIVE", 429, {
            next_free_in_minutes: Math.ceil((cooldownH - hoursSince) * 60),
          });
        }
      } else {
        // Normal free scratch → consume (reset the cooldown timer).
        await admin
          .from("scratch_stats")
          .update({ last_free_scratch_at: now.toISOString() })
          .eq("user_id", user.id);
      }
    } else {
      // Paid scratch — debit coins
      const { data: profile } = await admin
        .from("profiles")
        .select("coins_balance")
        .eq("id", user.id)
        .single();
      currentBalance = profile?.coins_balance ?? 0;

      if (currentBalance < paidCost) {
        return errorCodeResponse("SCRATCH_INSUFFICIENT_COINS", 400, {
          required: paidCost,
          current: currentBalance,
        });
      }

      const { data: bAfter, error: bErr } = await admin.rpc(
        "debit_coins_for_prediction",
        {
          p_user_id: user.id,
          p_amount: paidCost,
          p_match_id: null,
        },
      );
      if (bErr) return errorCodeResponse("SCRATCH_DEBIT_FAILED", 500);
      currentBalance = bAfter as number;
    }

    // ── 4. Compute result (LAW-39: probabilistic, server-side) ──
    const rng = Math.random() * 100;
    let tier: string;
    let coinsWon: number;

    if (rng < 1) {
      tier = "jackpot";
      coinsWon = 5000;
    } else if (rng < 10) {
      tier = "large";
      coinsWon = 500 + Math.floor(Math.random() * 1501); // 500-2000
    } else if (rng < 30) {
      tier = "medium";
      coinsWon = 100 + Math.floor(Math.random() * 201); // 100-300
    } else if (rng < 70) {
      tier = "small";
      coinsWon = 10 + Math.floor(Math.random() * 41); // 10-50
    } else {
      tier = "zero";
      coinsWon = 0;
    }

    // ── 5. Credit coins if won ──
    if (coinsWon > 0) {
      const { data: bAfter } = await admin.rpc("credit_coins", {
        p_user_id: user.id,
        p_amount: coinsWon,
        p_reason: "mission_reward",
        p_reference_id: null,
      });
      currentBalance = bAfter as number;
    }

    // ── 6. Insert scratch card record ──
    await admin.from("scratch_cards").insert({
      user_id: user.id,
      session_id,
      is_free,
      cost_coins: is_free ? 0 : paidCost,
      result_coins: coinsWon,
      tier,
    });

    // ── 7. Update lifetime stats ──
    const { data: stats } = await admin
      .from("scratch_stats")
      .select("total_scratches_lifetime, total_coins_won_lifetime")
      .eq("user_id", user.id)
      .single();

    await admin
      .from("scratch_stats")
      .update({
        total_scratches_lifetime: (stats?.total_scratches_lifetime ?? 0) + 1,
        total_coins_won_lifetime:
          (stats?.total_coins_won_lifetime ?? 0) + coinsWon,
      })
      .eq("user_id", user.id);

    // ── 8. Audit the paid scratch COST only (B5) ──
    // credit_coins already logged + auto-mined the win; the debit RPC writes no
    // ledger row, so we record the paid cost here. Re-logging the win would
    // duplicate the coin_transactions row and double-mint into mining_blocks.
    if (!is_free) {
      await admin.from("coin_transactions").insert({
        user_id: user.id,
        amount: -paidCost,
        balance_after: currentBalance,
        reason: "cosmetic_purchase",
        metadata: { game: "scratch_card", tier, session_id, paidCost },
      });
    }

    return jsonResponse({
      tier,
      coins_won: coinsWon,
      balance_after: currentBalance,
      already_scratched: false,
    });
  } catch (err) {
    console.error("[scratch-card-engine] Error:", err);
    return errorCodeResponse("SCRATCH_INTERNAL_ERROR", 500);
  }
});
