/// <reference lib="deno.ns" />

// Edge Function: send-push-notification
// Purpose: Dispatches FCM push notifications to specific users.
// Logic: Fetches all active tokens for a user, resolves localized content, and calls FCM v1 API.

import { createAdminClient } from '../_shared/auth.ts'
import { handleCors, jsonResponse, errorResponse } from '../_shared/cors.ts'

// FCM v1 API Endpoint (Placeholder)
// const FCM_URL = "https://fcm.googleapis.com/v1/projects/[PROJECT_ID]/messages:send";

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req)
  if (corsRes) return corsRes

  const adminClient = createAdminClient()

  try {
    const { 
      user_id, 
      type, 
      title_fr, title_ar, title_en, 
      body_fr, body_ar, body_en, 
      data 
    } = await req.json()

    if (!user_id) throw new Error('user_id is required')

    // 1. Fetch user language profile
    const { data: profile, error: profileErr } = await adminClient
      .from('profiles')
      .select('language_pref')
      .eq('id', user_id)
      .single()

    if (profileErr) throw profileErr
    const lang = profile?.language_pref || 'fr'

    // 2. Resolve localized content
    const title = lang === 'ar' ? title_ar : (lang === 'en' ? title_en : title_fr)
    const body = lang === 'ar' ? body_ar : (lang === 'en' ? body_en : body_fr)

    // 3. Fetch active tokens
    const { data: tokens, error: tokensErr } = await adminClient
      .from('fcm_tokens')
      .select('token, platform')
      .eq('user_id', user_id)
      .eq('is_active', true)

    if (tokensErr) throw tokensErr

    if (!tokens || tokens.length === 0) {
      return jsonResponse({ ok: true, message: 'No active tokens found for user.' })
    }

    // 4. Dispatch notifications (TODO: FCM v1 OAuth2 Implementation)
    // For now, we simulate success and log the dispatch attempt.
    console.log(`[Push] Sending "${title}" to user ${user_id} (${tokens.length} devices)`)
    
    /* 
    TODO: 
    1. Obtain OAuth2 token using FIREBASE_SERVICE_ACCOUNT secret.
    2. Loop through tokens and POST to FCM_URL.
    3. Update is_active = false if FCM returns "messaging/registration-token-not-registered".
    */

    // 5. Audit in notifications table
    await adminClient.from('notifications').insert({
      user_id,
      type,
      title_fr, title_ar, title_en,
      body_fr, body_ar, body_en,
      data,
      sent_at: new Date().toISOString()
    })

    return jsonResponse({ 
      ok: true, 
      sent_to: tokens.length,
      platform_summary: tokens.reduce((acc: Record<string, number>, t: any) => {
        acc[t.platform] = (acc[t.platform] || 0) + 1
        return acc
      }, {})
    })

  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('[send-push-notification] error:', error.message)
    return errorResponse(error.message, 400)
  }
})
