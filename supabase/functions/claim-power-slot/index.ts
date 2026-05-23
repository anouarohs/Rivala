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

  return new Response(JSON.stringify(data), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
});
