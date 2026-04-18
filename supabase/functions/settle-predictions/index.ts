// Edge Function: settle-predictions
// Purpose: Automated resolution of pending predictions based on match results.
// Deploy: supabase functions deploy settle-predictions

import { createAdminClient } from '../_shared/auth.ts'
import { handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'

interface Prediction {
  id: string
  user_id: string
  match_id: string
  pick_type: string
  pick_value: any
  odds_snapshot: number
  stake_coins: number
  booster_multiplier: number
  matches: {
    home_score: number | null
    away_score: number | null
    status: string
  }
}

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req)
  if (corsRes) return corsRes

  const adminClient = createAdminClient()

  try {
    // 1. Fetch pending predictions for finished matches
    const { data: predictions, error } = await adminClient
      .from('predictions')
      .select(`
        id, user_id, match_id, pick_type, pick_value, 
        odds_snapshot, stake_coins, booster_multiplier,
        matches!inner(home_score, away_score, status)
      `)
      .eq('status', 'pending')
      .eq('matches.status', 'finished')
      .limit(100)

    if (error) throw error
    if (!predictions || predictions.length === 0) {
      return jsonResponse({ ok: true, message: 'No predictions to settle.' })
    }

    const results = []

    for (const pred of predictions as any as Prediction[]) {
      const { home_score, away_score } = pred.matches
      if (home_score === null || away_score === null) continue

      let isWin = false
      const pickType = pred.pick_type
      const pickValue = pred.pick_value

      // -- MATCH LOGIC --
      if (pickType === '1x2') {
        const side = pickValue.side // 'home', 'draw', 'away'
        if (side === 'home' && home_score > away_score) isWin = true
        else if (side === 'away' && away_score > home_score) isWin = true
        else if (side === 'draw' && home_score === away_score) isWin = true
      } 
      else if (pickType === 'exact_score') {
        const predictedScore = pickValue.score // "2-1"
        const actualScore = `${home_score}-${away_score}`
        if (predictedScore === actualScore) isWin = true
      } 
      else if (pickType === 'btts') {
        const answer = pickValue.answer // 'yes', 'no'
        const actualBTTS = home_score > 0 && away_score > 0 ? 'yes' : 'no'
        if (answer === actualBTTS) isWin = true
      } 
      else if (pickType === 'over_under_25') {
        const side = pickValue.side // 'over', 'under'
        const total = home_score + away_score
        const actualSide = total > 2.5 ? 'over' : 'under'
        if (side === actualSide) isWin = true
      }

      // -- SETTLEMENT RPC --
      const status = isWin ? 'won' : 'lost'
      const potentialPayout = Math.floor(pred.stake_coins * pred.odds_snapshot * pred.booster_multiplier)
      const payoutCoins = isWin ? potentialPayout : 0
      const xpReward = isWin ? 20 : 5 // Small XP for activity even if lost

      const { error: rpcError } = await adminClient.rpc('settle_prediction', {
        p_prediction_id: pred.id,
        p_status: status,
        p_payout_coins: payoutCoins,
        p_xp_reward: xpReward
      })

      results.push({
        prediction_id: pred.id,
        status,
        win: isWin,
        error: rpcError?.message
      })
    }

    return jsonResponse({
      ok: true,
      processed: results.length,
      results
    })

  } catch (err) {
    console.error('[settle-predictions] fatal:', err.message)
    return errorResponse(err.message, 500)
  }
})
