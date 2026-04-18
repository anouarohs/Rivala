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

import { corsHeaders, handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'
import { requireAuth, createAdminClient } from '../_shared/auth.ts'

// ─── Types ────────────────────────────────────────────────────────────────────

type PickType = 'pred_1x2' | 'pred_exact_score' | 'pred_ou25' | 'pred_btts'

interface RequestBody {
  match_id: string
  pick_type: PickType
  pick_value: Record<string, unknown>
  stake_coins: number
  inventory_item_id?: string // [P11] Optional: use an item from store inventory
}

// ─── Constants ────────────────────────────────────────────────────────────────

const VALID_PICK_TYPES: PickType[] = ['pred_1x2', 'pred_exact_score', 'pred_ou25', 'pred_btts']
const MIN_STAKE = 10
const MAX_STAKE = 1000
const LOCK_MINUTES = 5

// Approximate reward multipliers
const BASE_MULTIPLIERS: Record<PickType, number> = {
  pred_1x2: 2.0,
  pred_exact_score: 8.0,
  pred_ou25: 1.8,
  pred_btts: 1.75,
}

// ─── Handler ──────────────────────────────────────────────────────────────────

// @ts-ignore: Deno is global in Supabase
Deno.serve(async (req: Request) => {
  // CORS preflight
  const corsResp = handleCors(req)
  if (corsResp) return corsResp

  if (req.method !== 'POST') {
    return errorResponse('Method not allowed', 405)
  }

  try {
    // ── 1. Auth ──
    const user = await requireAuth(req)
    const admin = createAdminClient()

    // ── 2. Parse + validate body ──
    let body: RequestBody
    try {
      body = await req.json()
    } catch {
      return errorResponse('Invalid JSON body')
    }

    const { match_id, pick_type, pick_value, stake_coins, inventory_item_id } = body

    if (!match_id || typeof match_id !== 'string') {
      return errorResponse('match_id requis')
    }
    if (!VALID_PICK_TYPES.includes(pick_type)) {
      return errorResponse(`pick_type invalide. Valeurs acceptées: ${VALID_PICK_TYPES.join(', ')}`)
    }
    if (!Number.isInteger(stake_coins) || stake_coins < MIN_STAKE || stake_coins > MAX_STAKE) {
      return errorResponse(`stake_coins doit être entre ${MIN_STAKE} et ${MAX_STAKE}`)
    }

    // ── 3. Handle Booster from Inventory ──
    let boosterMultiplier = 1.0;
    if (inventory_item_id) {
       // Validate ownership and type
       const { data: inv, error: invErr } = await admin
         .from('user_inventory')
         .select('id, quantity, store_items(item_type, metadata)')
         .eq('id', inventory_item_id)
         .eq('user_id', user.id)
         .single();
       
       if (invErr || !inv || inv.quantity <= 0) {
         return errorResponse('Booster introuvable dans ton inventaire');
       }
       if (inv.store_items.item_type !== 'booster') {
         return errorResponse("Cet objet n'est pas un booster");
       }
       
       boosterMultiplier = (inv.store_items.metadata as any).multiplier ?? 1.0;
       
       // Consume item
       if (inv.quantity > 1) {
         await admin.from('user_inventory').update({ quantity: inv.quantity - 1 }).eq('id', inv.id);
       } else {
         await admin.from('user_inventory').delete().eq('id', inv.id);
       }
    }

    // ── 4. Validate pick_value shape ──
    const pickError = validatePickValue(pick_type, pick_value)
    if (pickError) return errorResponse(pickError)

    // ── 5. Load match ──
    const { data: match, error: matchErr } = await admin
      .from('matches')
      .select('id, status, kickoff_at')
      .eq('id', match_id)
      .single()

    if (matchErr || !match) {
      return errorResponse('Match introuvable', 404)
    }
    if (match.status === 'finished' || match.status === 'cancelled') {
      return errorResponse('Les prédictions sont fermées pour ce match')
    }

    const kickoffAt = new Date(match.kickoff_at)
    const lockTime = new Date(kickoffAt.getTime() - LOCK_MINUTES * 60 * 1000)
    if (new Date() >= lockTime) {
      return errorResponse('Les prédictions sont fermées (moins de 5 min avant le coup d\'envoi)')
    }

    // ── 6. Atomic debit ──
    const { data: debitResult, error: debitErr } = await admin.rpc('debit_coins_for_prediction', {
      p_user_id: user.id,
      p_amount: stake_coins,
      p_match_id: match_id,
    })

    if (debitErr) {
      return errorResponse('Solde de pièces insuffisant')
    }

    const balanceAfter: number = debitResult as number

    // ── 7. Compute reward ──
    const oddsSnapshot = (match as Record<string, unknown>)['odds_snapshot'] as Record<string, number> | null
    const baseMultiplier = getOddsForPick(pick_type, pick_value, oddsSnapshot) ?? BASE_MULTIPLIERS[pick_type]
    const potentialReward = Math.round(stake_coins * baseMultiplier * boosterMultiplier)
    const difficultyScore = 1 - (1 / baseMultiplier)

    // ── 8. Insert prediction ──
    const { data: prediction, error: predErr } = await admin
      .from('predictions')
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
        source_line_provider: 'internal',
        locked_at: lockTime.toISOString(),
        is_public: true,
        status: 'pending',
      })
      .select()
      .single()

    if (predErr) {
      // Unique constraint violation → duplicate pick
      if (predErr.code === '23505') {
        return errorResponse('Tu as déjà une prédiction pour ce type sur ce match')
      }
      console.error('[submit-prediction] insert prediction error:', predErr)
      // Attempt to refund stake
      await admin.rpc('credit_coins', {
        p_user_id: user.id,
        p_amount: stake_coins,
        p_reason: 'refund_prediction_insert_failed',
        p_reference_id: null,
      }).catch(() => {})
      return errorResponse('Erreur lors de l\'enregistrement de la prédiction')
    }

    // ── 8. Append coin_transactions ledger entry ──
    await admin.from('coin_transactions').insert({
      user_id: user.id,
      amount: -stake_coins,
      balance_after: balanceAfter,
      reason: 'pick_stake',
      reference_id: prediction.id,
      metadata: {
        pick_type,
        stake_coins,
        booster_multiplier: boosterMultiplier,
        match_id,
      },
    })

    return jsonResponse({ prediction })

  } catch (err) {
    if (err instanceof Response) return err
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[submit-prediction] unhandled error:', error.message)
    return errorResponse('Erreur interne du serveur', 500)
  }
})

// ─── Pick value validation ────────────────────────────────────────────────────

function validatePickValue(
  pickType: PickType,
  pickValue: Record<string, unknown>,
): string | null {
  if (!pickValue || typeof pickValue !== 'object') {
    return 'pick_value invalide'
  }

  switch (pickType) {
    case 'pred_1x2': {
      const p = pickValue['pick']
      if (!['1', 'X', '2'].includes(p as string)) {
        return 'pick_value.pick doit être "1", "X" ou "2"'
      }
      return null
    }
    case 'pred_exact_score': {
      const home = pickValue['home']
      const away = pickValue['away']
      if (
        !Number.isInteger(home) || !Number.isInteger(away) ||
        (home as number) < 0 || (away as number) < 0 ||
        (home as number) > 9 || (away as number) > 9
      ) {
        return 'pick_value.home et pick_value.away doivent être des entiers entre 0 et 9'
      }
      return null
    }
    case 'pred_ou25': {
      const p = pickValue['pick']
      if (!['over', 'under'].includes(p as string)) {
        return 'pick_value.pick doit être "over" ou "under"'
      }
      return null
    }
    case 'pred_btts': {
      const p = pickValue['pick']
      if (!['yes', 'no'].includes(p as string)) {
        return 'pick_value.pick doit être "yes" ou "no"'
      }
      return null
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
  if (!oddsSnapshot) return null

  switch (pickType) {
    case 'pred_1x2': {
      const pick = pickValue['pick'] as string
      if (pick === '1') return oddsSnapshot['home'] ?? null
      if (pick === 'X') return oddsSnapshot['draw'] ?? null
      if (pick === '2') return oddsSnapshot['away'] ?? null
      return null
    }
    case 'pred_ou25': {
      const pick = pickValue['pick'] as string
      if (pick === 'over') return oddsSnapshot['over_25'] ?? null
      if (pick === 'under') return oddsSnapshot['under_25'] ?? null
      return null
    }
    case 'pred_btts': {
      const pick = pickValue['pick'] as string
      if (pick === 'yes') return oddsSnapshot['btts_yes'] ?? null
      if (pick === 'no') return oddsSnapshot['btts_no'] ?? null
      return null
    }
    case 'pred_exact_score':
      // Exact score odds not typically available — use base
      return null
  }
}
