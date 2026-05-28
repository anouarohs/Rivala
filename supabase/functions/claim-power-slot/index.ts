import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.43.0";

/**
 * claim-power-slot — Edge Function for POWER mining claims.
 *
 * POST body: { slot_idx: 1|2|3, watched_ad: boolean }
 * Returns: { reward, new_balance, combo, streak_days, next_slot_at, block_hash, triple_awarded }
 *
 * The RPC `claim_power_slot` handles all validation (slot window, idempotency,
 * reward computation, mining ledger append). This EF is a thin auth-gated proxy
 * so mobile clients call functions.invoke() instead of raw RPC (allows rate
 * limiting, logging, and future middleware like fraud scoring).
 */
serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Headers":
          "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "method_not_allowed" }), {
      status: 405,
      headers: { "Content-Type": "application/json" },
    });
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY")!;

  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const {
    data: { user },
    error: userErr,
  } = await supabase.auth.getUser();
  if (userErr || !user) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  let body: { slot_idx?: number; watched_ad?: boolean };
  try {
    body = await req.json();
  } catch {
    return new Response(JSON.stringify({ error: "invalid_body" }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    });
  }

  const { slot_idx, watched_ad } = body;

  if (![1, 2, 3].includes(slot_idx ?? 0)) {
    return new Response(
      JSON.stringify({
        error: "invalid_slot_idx",
        detail: "Must be 1, 2, or 3",
      }),
      {
        status: 400,
        headers: { "Content-Type": "application/json" },
      },
    );
  }

  const { data, error } = await supabase.rpc("claim_power_slot", {
    p_user_id: user.id,
    p_ad_watched: watched_ad ?? false,
  });

  if (error) {
    const status = error.message.includes("POWER_COOLDOWN")
      ? 429
      : error.message.includes("POWER_CYCLE_COMPLETE")
        ? 409
        : error.message.includes("POWER_DISABLED")
          ? 503
          : 400;

    return new Response(JSON.stringify({ error: error.message }), {
      status,
      headers: { "Content-Type": "application/json" },
    });
  }

  // ── v18.2.10 P0.6 — Apply network boost (from migration 0124) ──────
  // profiles.mining_network_boost is recomputed nightly by
  // cron_refresh_mining_boost() and ranges 1.000..1.500 (capped at +50%).
  // We post-process after the RPC succeeds because:
  //   1. LAW-06: 0117 claim_power_slot RPC stays untouched
  //   2. The extra credit gets its own coin_transactions row → auto-mined
  //      by the 0123 trigger as a separate mining_blocks entry, so the
  //      user can see the boost contribution in their Match Log
  //   3. If the boost credit fails, the base claim still succeeded — no
  //      rollback needed, partial success acceptable
  try {
    const baseReward = (data as { reward?: number })?.reward ?? 0;
    const cycleRef = (data as { cycle_ref?: string })?.cycle_ref;

    if (baseReward > 0) {
      const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
      if (serviceKey) {
        const admin = createClient(supabaseUrl, serviceKey);

        // Single round-trip: read boost from profiles.
        const { data: profileData } = await admin
          .from("profiles")
          .select("mining_network_boost")
          .eq("id", user.id)
          .single();

        const boost =
          (profileData?.mining_network_boost as number | undefined) ?? 1.0;

        if (boost > 1.0) {
          const delta = Math.round(baseReward * (boost - 1.0));
          if (delta > 0) {
            // v18.2.11 P0.11 — Use dedicated 'network_boost' reason
            // (added in migration 0125) so the auto-mine trigger maps it
            // to action_type='network_boost' → Match Log shows
            // "BONUS RÉSEAU" instead of generic "PERFORMANCE".
            const { data: newBalance } = await admin.rpc("credit_coins", {
              p_user_id: user.id,
              p_amount: delta,
              p_reason: "network_boost",
              p_reference_id: null,
            });

            // Augment response so the client can render the boost.
            const augmented = data as Record<string, unknown>;
            augmented.network_boost_applied = boost;
            augmented.network_boost_delta = delta;
            augmented.reward = baseReward + delta;
            if (typeof newBalance === "number") {
              augmented.new_balance = newBalance;
            }
            // Mirror cycle_ref into a derived boost ref for analytics.
            if (cycleRef) {
              augmented.network_boost_ref = `${cycleRef}_boost`;
            }
          }
        }
      }
    }
  } catch (boostErr) {
    // Boost is best-effort. Log via response header but never fail the
    // base claim. The user gets their core POWER reward regardless.
    console.error("[claim-power-slot] network boost failed:", boostErr);
  }

  return new Response(JSON.stringify(data), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});
