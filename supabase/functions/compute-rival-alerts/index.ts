/// <reference lib="deno.ns" />

// Edge Function: compute-rival-alerts
// Purpose: Trigger notifications for rival rank changes and streak dangers.
// Trigger: Hourly cron (pg_cron or external scheduler)

import { createAdminClient, requireInternalOrAdmin } from '../_shared/auth.ts'
import { handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req)
  if (corsResp) return corsResp

  if (req.method !== 'GET' && req.method !== 'POST') {
    return errorResponse('Method not allowed', 405)
  }

  const adminClient = createAdminClient()

  try {
    await requireInternalOrAdmin(req, adminClient)

    // --- 1. RIVAL OVERTAKE LOGIC ---
    // Logique: Identifier les utilisateurs dont le rang a reculé (pénalité psychologique)
    // Nous récupérons les snapshots récents pour voir les changements de rang.
    // Note: Pour le MVP, nous nous concentrons sur les Streaks en priorité.
    
    // --- 2. STREAK DANGER LOGIC (20h Window) ---
    // On cherche les utilisateurs n'ayant pas loggé depuis 20h mais ayant une streak active.
    const now = new Date();
    const twentyHoursAgo = new Date(now.getTime() - 20 * 60 * 60 * 1000);
    const twentyFourHoursAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000);

    const { data: usersAtRisk, error: streakErr } = await adminClient
      .from('profiles')
      .select('id, username, streak_days, last_login_at')
      .gt('streak_days', 0)
      .lt('last_login_at', twentyHoursAgo.toISOString())
      .gt('last_login_at', twentyFourHoursAgo.toISOString());

    if (streakErr) throw streakErr;

    const results = [];

    // Notifications pour Streak
    for (const user of usersAtRisk || []) {
      const { error: pushErr } = await adminClient.functions.invoke('send-push-notification', {
        body: {
          user_id: user.id,
          type: 'streak_danger',
          title_fr: '🔥 Streak en danger !',
          title_ar: '🔥 سلسلة الانتصارات في خطر!',
          title_en: '🔥 Streak in Danger!',
          body_fr: `Ta flamme de ${user.streak_days} jours s'éteint dans 4h — Reviens !`,
          body_ar: `سلسلتك المكونة من ${user.streak_days} أيام ستنتهي خلال 4 ساعات — عد الآن!`,
          body_en: `Your ${user.streak_days}-day streak expires in 4h — Come back!`,
          data: { action: 'open_app' }
        }
      });
      results.push({ user_id: user.id, type: 'streak', ok: !pushErr });
    }

    return jsonResponse({
      ok: true,
      processed_streaks: results.length,
      rival_logic: 'ready_for_next_batch',
    });

  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[rival-alerts] fatal:', error.message)
    return errorResponse(error.message, 500)
  }
})
