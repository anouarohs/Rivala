/// <reference lib="deno.ns" />

/**
 * submit-prediction Edge Function
 *
 * Atomically:
 *   1. Verify auth
 *   2. Verify match is not locked (kickoff - 5 min)
 *   3. SELECT FOR UPDATE on profiles → debit stake_coins + booster_cost
 *   4. INSERT predictions (UNIQUE guard on user_id, match_id, pick_type)
 *   5. Append coin_transactions ledger row
 *   6. Return the new prediction
 *
 * Vocabulary: never use "bet", "betting", "odds", "wager", "gamble".
 * Coins are virtual. No cash-out. Purely skill-based challenge.
 */

import {
  corsHeaders,
  handleCors,
  jsonResponse,
  errorCodeResponse,
} from "../_shared/cors.ts";
import { requireAuth, createAdminClient } from "../_shared/auth.ts";
import { makeLogger } from "../_shared/logger.ts";

const log = makeLogger("submit-prediction");

// ─── Error envelope ───────────────────────────────────────────────────────────
// Shape on the wire: { error: { code: "CODE", details?: { ... } } }
// The client maps `code` to a localized string via errors.prediction.<CODE>.
// Never put user-facing copy here; the server is locale-agnostic.

// ─── Types ────────────────────────────────────────────────────────────────────

type PickType = "1x2" | "exact_score" | "over_under_25" | "btts";

interface RequestBody {
  match_id: string;
  pick_type: PickType;
  pick_value: Record<string, unknown>;
  stake_coins: number;
  inventory_item_id?: string; // [P11] Optional: use an item from store inventory
}

// ─── Constants ────────────────────────────────────────────────────────────────

const VALID_PICK_TYPES: PickType[] = [
  "1x2",
  "exact_score",
  "over_under_25",
  "btts",
];
// ─── Économie : replis, plus constantes ───────────────────────────────────────
//
// v18.3.59 — ces cinq valeurs étaient des constantes en dur, dans la seule
// fonction Edge de l'économie qui ne lisait aucun `feature_flags`. Elles sont
// désormais des REPLIS : le serveur fait autorité (migration 0166), et ces
// nombres ne servent que si la table est injoignable ou la clé absente.
//
// Ils valent exactement ce qu'ils valaient avant, pour que le passage au
// pilotage serveur soit une non-régression stricte et vérifiable.
const MIN_STAKE_FALLBACK = 10;
const MAX_STAKE_FALLBACK = 1000;
const LOCK_MINUTES_FALLBACK = 5;
const RATE_LIMIT_WINDOW_MINUTES_FALLBACK = 60;
const RATE_LIMIT_MAX_PREDICTIONS_FALLBACK = 20;

// `picks_per_day_limit` est semé depuis 0017 et n'avait jamais eu de lecteur :
// le plafond quotidien n'existait pas. Son repli est volontairement PERMISSIF
// (0 = désactivé) et non « 30 » : si la table de flags devient injoignable, on
// dégrade en laissant passer plutôt qu'en inventant côté client une limite que
// le founder n'a pas décidée. L'anti-flood horaire, lui, reste actif dans ce
// mode dégradé — la rafale reste couverte.
const PICKS_PER_DAY_LIMIT_FALLBACK = 0;

// Reward multipliers.
//
// S120 — en pratique ce sont les SEULS utilisés. Le code ci-dessous tente
// d'abord `getOddsForPick(..., match.odds_snapshot)`, mais cette branche est
// inerte pour deux raisons cumulées : la requête du match ne sélectionne que
// `id, status, kickoff_at`, et la table `matches` n'a de toute façon pas de
// colonne `odds_snapshot` (elle appartient à `predictions`, migration 0006).
//
// C'est ce qui rend le devis affiché par le client exact aujourd'hui : il
// recopie ces quatre valeurs (`prediction_sheet.dart`). Le jour où de vraies
// cotes arrivent, il faudra les EXPOSER au client — sinon l'app promettra un
// gain et la base en versera un autre.
const BASE_MULTIPLIERS: Record<PickType, number> = {
  "1x2": 2.0,
  exact_score: 8.0,
  over_under_25: 1.8,
  btts: 1.75,
};

// ─── Configuration serveur ────────────────────────────────────────────────────

interface EconomyConfig {
  minStake: number;
  maxStake: number;
  lockMinutes: number;
  rateWindowMinutes: number;
  rateMaxPredictions: number;
  /** 0 = plafond quotidien désactivé. */
  picksPerDayLimit: number;
}

/// Charge l'économie depuis `feature_flags` en UNE requête.
///
/// Même patron que `wheel-engine` : un SELECT, puis un `getFlag(clé, repli)`.
/// On ne fait pas six requêtes, et on ne met pas en cache — une fonction Edge
/// est déjà éphémère, et un cache ferait mentir un changement de flag.
///
/// `value` est du `jsonb` : un flag semé `'20'` revient en nombre JS. `Number()`
/// couvre les deux formes (nombre ou chaîne) ; toute valeur non finie retombe
/// sur le repli plutôt que de propager un NaN dans une comparaison de mise —
/// `NaN` fait échouer TOUTE comparaison, ce qui aurait silencieusement ouvert
/// les vannes au lieu de les fermer.
async function loadEconomy(
  admin: ReturnType<typeof createAdminClient>,
): Promise<EconomyConfig> {
  // `is_active` est filtré EXPLICITEMENT. La politique RLS de la table
  // (`ff_select_public ... USING (is_active = true)`) ne montre aux clients
  // que les flags actifs — mais ce client-ci est `service_role`, donc il
  // contourne RLS et verrait aussi un flag désactivé. Sans ce filtre,
  // désactiver un flag ne l'éteindrait pas : sa valeur continuerait de
  // s'appliquer côté serveur pendant que le client, lui, ne le voit plus.
  // Serveur et client doivent s'accorder sur ce qui est en vigueur.
  //
  // NOTE : `wheel-engine` ne filtre pas et diverge donc ici. Je ne le change
  // pas dans ce lot — c'est un autre fichier, une autre vérification, et le
  // tri des 55 flags orphelins est le bon moment pour l'aligner.
  const { data: flags, error } = await admin
    .from("feature_flags")
    .select("key, value")
    .eq("is_active", true);

  if (error) {
    console.error(
      "[submit-prediction] feature_flags read failed:",
      error.message,
    );
  }

  const num = (key: string, fallback: number): number => {
    const raw = flags?.find((f) => f.key === key)?.value;
    if (raw === null || raw === undefined) return fallback;
    const parsed = Number(raw);
    return Number.isFinite(parsed) ? parsed : fallback;
  };

  return {
    minStake: num("prediction_min_stake", MIN_STAKE_FALLBACK),
    maxStake: num("prediction_max_stake", MAX_STAKE_FALLBACK),
    lockMinutes: num("prediction_lock_minutes", LOCK_MINUTES_FALLBACK),
    rateWindowMinutes: num(
      "prediction_rate_limit_window_minutes",
      RATE_LIMIT_WINDOW_MINUTES_FALLBACK,
    ),
    rateMaxPredictions: num(
      "prediction_rate_limit_max",
      RATE_LIMIT_MAX_PREDICTIONS_FALLBACK,
    ),
    picksPerDayLimit: num("picks_per_day_limit", PICKS_PER_DAY_LIMIT_FALLBACK),
  };
}

/// Plafond QUOTIDIEN — le garde-fou que `picks_per_day_limit` promettait
/// depuis 0017 sans que personne ne l'applique.
///
/// Distinct de l'anti-flood horaire : celui-ci arrête une rafale de 20 pronos
/// en une heure, celui-là plafonne la journée entière. Quelqu'un qui étale
/// 200 pronos sur 24 h passait sous les deux radars, puisqu'il n'y en avait
/// qu'un.
///
/// Compté sur `predictions` directement (index `idx_predictions_user` sur
/// `(user_id, created_at DESC)` déjà en place, aucun index à créer) plutôt que
/// dans une table de compteurs : la source de vérité est la seule qui ne
/// puisse pas dériver.
///
/// `refunded` est EXCLU : 0165 a ouvert une fenêtre d'annulation de 15 s, et
/// une rétractation ne doit pas brûler un slot. L'annulation ne fait que
/// rembourser — il n'y a aucun farm à fermer, seulement une fonctionnalité à
/// ne pas décourager.
///
/// Jour = jour UTC, comme `daily_claims` (`claimed_at = CURRENT_DATE`). Le
/// jour local de l'utilisateur reste à faire, et il devra l'être pour TOUS les
/// resets quotidiens à la fois, pas pour celui-ci seul.
async function checkDailyCap(
  admin: ReturnType<typeof createAdminClient>,
  userId: string,
  limit: number,
): Promise<{ allowed: boolean; used: number }> {
  if (limit <= 0) return { allowed: true, used: 0 };

  const dayStart = new Date();
  dayStart.setUTCHours(0, 0, 0, 0);

  const { count, error } = await admin
    .from("predictions")
    .select("id", { count: "exact", head: true })
    .eq("user_id", userId)
    .neq("status", "refunded")
    .gte("created_at", dayStart.toISOString());

  if (error) {
    // Fail-open, comme l'anti-flood horaire juste en dessous : une panne de
    // lecture ne doit pas empêcher de jouer. L'anti-flood reste en vigueur.
    console.error("[submit-prediction] daily cap check error:", error.message);
    return { allowed: true, used: 0 };
  }

  const used = count ?? 0;
  return { allowed: used < limit, used };
}

async function checkRateLimit(
  admin: ReturnType<typeof createAdminClient>,
  userId: string,
  windowMinutes: number,
  maxPredictions: number,
): Promise<boolean> {
  const windowStart = new Date();
  windowStart.setMinutes(windowStart.getMinutes() - windowMinutes);

  const { data, error } = await admin
    .from("prediction_rate_limits")
    .select("window_start, count")
    .eq("user_id", userId)
    .gte("window_start", windowStart.toISOString())
    .order("window_start", { ascending: false })
    .limit(1)
    .maybeSingle();

  if (error) {
    console.error("[submit-prediction] rate limit check error:", error.message);
    return true;
  }

  if (!data) {
    const { error: insertError } = await admin
      .from("prediction_rate_limits")
      .insert({
        user_id: userId,
        window_start: new Date().toISOString(),
        count: 1,
      });

    if (insertError) {
      console.error(
        "[submit-prediction] rate limit insert error:",
        insertError.message,
      );
    }

    return true;
  }

  if ((data.count ?? 0) >= maxPredictions) {
    return false;
  }

  const { error: updateError } = await admin
    .from("prediction_rate_limits")
    .update({ count: (data.count ?? 0) + 1 })
    .eq("user_id", userId)
    .eq("window_start", data.window_start);

  if (updateError) {
    console.error(
      "[submit-prediction] rate limit update error:",
      updateError.message,
    );
  }

  return true;
}

// ─── Handler ──────────────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  // CORS preflight
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") {
    return errorCodeResponse("METHOD_NOT_ALLOWED", 405);
  }

  try {
    // ── 1. Auth ──
    const user = await requireAuth(req);
    const admin = createAdminClient();

    // ── 1bis. Économie serveur (0166) ──
    // Chargée AVANT tout garde-fou : les plafonds eux-mêmes en dépendent.
    const econ = await loadEconomy(admin);

    // Plafond quotidien d'abord : c'est le refus le plus explicite pour
    // l'utilisateur (« reviens demain ») et le moins coûteux à évaluer.
    const daily = await checkDailyCap(admin, user.id, econ.picksPerDayLimit);
    if (!daily.allowed) {
      return errorCodeResponse("PICKS_PER_DAY_LIMIT_REACHED", 429, {
        limit: econ.picksPerDayLimit,
        used: daily.used,
      });
    }

    const allowed = await checkRateLimit(
      admin,
      user.id,
      econ.rateWindowMinutes,
      econ.rateMaxPredictions,
    );
    if (!allowed) {
      return errorCodeResponse("RATE_LIMIT_EXCEEDED", 429, {
        retry_after: Math.round(econ.rateWindowMinutes * 60),
      });
    }

    // ── 2. Parse + validate body ──
    let body: RequestBody;
    try {
      body = await req.json();
    } catch {
      return errorCodeResponse("INVALID_JSON", 400);
    }

    const { match_id, pick_type, pick_value, stake_coins, inventory_item_id } =
      body;

    if (!match_id || typeof match_id !== "string") {
      return errorCodeResponse("MATCH_ID_REQUIRED", 400);
    }
    if (!VALID_PICK_TYPES.includes(pick_type)) {
      return errorCodeResponse("INVALID_PICK_TYPE", 400, {
        valid: VALID_PICK_TYPES,
      });
    }
    if (
      !Number.isInteger(stake_coins) ||
      stake_coins < econ.minStake ||
      stake_coins > econ.maxStake
    ) {
      return errorCodeResponse("INVALID_STAKE", 400, {
        min: econ.minStake,
        max: econ.maxStake,
      });
    }

    // ── 3. Handle Booster from Inventory ──
    let boosterMultiplier = 1.0;
    let boosterInventory: { id: string; quantity: number } | null = null;
    if (inventory_item_id) {
      // Validate ownership and type without mutating inventory yet.
      const { data: inv, error: invErr } = await admin
        .from("user_inventory")
        .select("id, quantity, store_items(item_type, metadata)")
        .eq("id", inventory_item_id)
        .eq("user_id", user.id)
        .single();

      if (invErr || !inv || inv.quantity <= 0) {
        return errorCodeResponse("BOOSTER_NOT_FOUND", 404);
      }
      if (inv.store_items.item_type !== "booster") {
        return errorCodeResponse("BOOSTER_WRONG_TYPE", 400);
      }

      boosterMultiplier = (inv.store_items.metadata as any).multiplier ?? 1.0;
      boosterInventory = { id: inv.id, quantity: inv.quantity };
    }

    // ── 4. Validate pick_value shape ──
    const pickError = validatePickValue(pick_type, pick_value);
    if (pickError) {
      return errorCodeResponse(
        "PICK_VALUE_INVALID",
        400,
        pickError as Record<string, unknown>,
      );
    }

    // ── 5. Load match ──
    const { data: match, error: matchErr } = await admin
      .from("matches")
      .select("id, status, kickoff_at")
      .eq("id", match_id)
      .single();

    if (matchErr || !match) {
      return errorCodeResponse("MATCH_NOT_FOUND", 404);
    }
    if (match.status === "finished" || match.status === "cancelled") {
      return errorCodeResponse("MATCH_CLOSED", 409);
    }

    const kickoffAt = new Date(match.kickoff_at);
    const lockTime = new Date(
      kickoffAt.getTime() - econ.lockMinutes * 60 * 1000,
    );
    if (new Date() >= lockTime) {
      return errorCodeResponse("MATCH_LOCKED", 409, {
        lock_minutes: econ.lockMinutes,
      });
    }

    // ── 6. Atomic debit ──
    const { data: debitResult, error: debitErr } = await admin.rpc(
      "debit_coins_for_prediction",
      {
        p_user_id: user.id,
        p_amount: stake_coins,
        p_match_id: match_id,
      },
    );

    if (debitErr) {
      return errorCodeResponse("INSUFFICIENT_COINS", 400);
    }

    const balanceAfter: number = debitResult as number;

    // ── 7. Compute reward ──
    const oddsSnapshot = (match as Record<string, unknown>)[
      "odds_snapshot"
    ] as Record<string, number> | null;
    const baseMultiplier =
      getOddsForPick(pick_type, pick_value, oddsSnapshot) ??
      BASE_MULTIPLIERS[pick_type];
    const potentialReward = Math.round(
      stake_coins * baseMultiplier * boosterMultiplier,
    );
    const difficultyScore = 1 - 1 / baseMultiplier;

    // ── 8. Insert prediction ──
    const { data: prediction, error: predErr } = await admin
      .from("predictions")
      .insert({
        user_id: user.id,
        match_id,
        pick_type,
        pick_value,
        stake_coins,
        booster_multiplier: boosterMultiplier,
        potential_reward: potentialReward,
        difficulty_score: difficultyScore,
        odds_snapshot: baseMultiplier,
        source_line_provider: "internal",
        locked_at: lockTime.toISOString(),
        is_public: true,
        status: "pending",
      })
      .select()
      .single();

    if (predErr) {
      await refundStake(admin, user.id, stake_coins, match_id);
      // Unique constraint violation → duplicate pick
      if (predErr.code === "23505") {
        return errorCodeResponse("DUPLICATE_PREDICTION", 409);
      }
      log.error("insert_prediction_failed", {
        user_id: user.id,
        match_id,
        pick_type,
        err: predErr.message,
      });
      return errorCodeResponse("PREDICTION_WRITE_FAILED", 500);
    }

    // ── 8. Append coin_transactions ledger entry ──
    const { error: ledgerErr } = await admin.from("coin_transactions").insert({
      user_id: user.id,
      amount: -stake_coins,
      balance_after: balanceAfter,
      reason: "pick_stake",
      reference_id: prediction.id,
      metadata: {
        pick_type,
        stake_coins,
        booster_multiplier: boosterMultiplier,
        match_id,
      },
    });

    if (ledgerErr) {
      log.error("ledger_insert_failed", {
        user_id: user.id,
        prediction_id: prediction.id,
        err: ledgerErr.message,
      });
      await Promise.allSettled([
        refundStake(admin, user.id, stake_coins, prediction.id),
        admin
          .from("predictions")
          .delete()
          .eq("id", prediction.id)
          .eq("user_id", user.id),
      ]);
      return errorCodeResponse("LEDGER_WRITE_FAILED", 500);
    }

    if (boosterInventory) {
      const consumeQuery =
        boosterInventory.quantity > 1
          ? admin
              .from("user_inventory")
              .update({ quantity: boosterInventory.quantity - 1 })
              .eq("id", boosterInventory.id)
              .eq("user_id", user.id)
          : admin
              .from("user_inventory")
              .delete()
              .eq("id", boosterInventory.id)
              .eq("user_id", user.id);

      const { error: consumeErr } = await consumeQuery;
      if (consumeErr) {
        console.error("[submit-prediction] booster consume error:", consumeErr);
        await Promise.allSettled([
          refundStake(admin, user.id, stake_coins, prediction.id),
          admin
            .from("predictions")
            .delete()
            .eq("id", prediction.id)
            .eq("user_id", user.id),
        ]);
        return errorCodeResponse("BOOSTER_CONSUME_FAILED", 500);
      }
    }

    return jsonResponse({ prediction });
  } catch (err) {
    if (err instanceof Response) return err;
    const error = err instanceof Error ? err : new Error(String(err));
    log.error("unhandled", { err: error.message });
    return errorCodeResponse("INTERNAL_ERROR", 500);
  }
});

// ─── Pick value validation ────────────────────────────────────────────────────

/**
 * Structured validation result. On failure, `field` identifies which subkey of
 * pick_value failed and `expected` describes what was expected. The client
 * localizes the message; the server stays locale-agnostic.
 */
interface PickValueValidationError {
  field: string;
  expected: string | string[];
}

function validatePickValue(
  pickType: PickType,
  pickValue: Record<string, unknown>,
): PickValueValidationError | null {
  if (!pickValue || typeof pickValue !== "object") {
    return { field: "pick_value", expected: "object" };
  }

  switch (pickType) {
    case "1x2": {
      const side = pickValue["side"];
      if (!["home", "draw", "away"].includes(side as string)) {
        return { field: "side", expected: ["home", "draw", "away"] };
      }
      return null;
    }
    case "exact_score": {
      const score = pickValue["score"];
      if (typeof score !== "string" || !/^\d-\d$/.test(score)) {
        return { field: "score", expected: 'H-A (e.g. "2-1")' };
      }
      return null;
    }
    case "over_under_25": {
      const side = pickValue["side"];
      if (!["over", "under"].includes(side as string)) {
        return { field: "side", expected: ["over", "under"] };
      }
      return null;
    }
    case "btts": {
      const answer = pickValue["answer"];
      if (!["yes", "no"].includes(answer as string)) {
        return { field: "answer", expected: ["yes", "no"] };
      }
      return null;
    }
  }
}

// ─── Odds resolution ─────────────────────────────────────────────────────────
// If the match has a real odds_snapshot from API-Football, use it.
// Otherwise fall back to BASE_MULTIPLIERS.

function getOddsForPick(
  pickType: PickType,
  pickValue: Record<string, unknown>,
  oddsSnapshot: Record<string, number> | null | undefined,
): number | null {
  if (!oddsSnapshot) return null;

  switch (pickType) {
    case "1x2": {
      const side = pickValue["side"] as string;
      if (side === "home") return oddsSnapshot["home"] ?? null;
      if (side === "draw") return oddsSnapshot["draw"] ?? null;
      if (side === "away") return oddsSnapshot["away"] ?? null;
      return null;
    }
    case "over_under_25": {
      const side = pickValue["side"] as string;
      if (side === "over") return oddsSnapshot["over_25"] ?? null;
      if (side === "under") return oddsSnapshot["under_25"] ?? null;
      return null;
    }
    case "btts": {
      const answer = pickValue["answer"] as string;
      if (answer === "yes") return oddsSnapshot["btts_yes"] ?? null;
      if (answer === "no") return oddsSnapshot["btts_no"] ?? null;
      return null;
    }
    case "exact_score":
      // Exact score odds not typically available — use base
      return null;
  }
}

async function refundStake(
  admin: ReturnType<typeof createAdminClient>,
  userId: string,
  amount: number,
  referenceId: string,
): Promise<void> {
  await admin
    .rpc("credit_coins", {
      p_user_id: userId,
      p_amount: amount,
      p_reason: "pick_refund",
      p_reference_id: referenceId,
    })
    .catch((err: unknown) => {
      console.error("[submit-prediction] stake refund failed:", err);
    });
}
