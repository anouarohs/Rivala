/// <reference lib="deno.ns" />

// Edge Function: send-push-notification
// Purpose: Dispatches FCM v1 push notifications to specific users.
// Uses FIREBASE_SERVICE_ACCOUNT secret (JSON key) for OAuth2 token generation.

import { createAdminClient, requireInternalOrAdmin } from "../_shared/auth.ts";
import { handleCors, jsonResponse, errorResponse } from "../_shared/cors.ts";

const FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging";

// ─── OAuth2 token via service account ────────────────────────────────────────

async function getFcmAccessToken(): Promise<string> {
  const serviceAccountJson = Deno.env.get("FIREBASE_SERVICE_ACCOUNT");
  if (!serviceAccountJson)
    throw new Error("FIREBASE_SERVICE_ACCOUNT secret not set");

  const sa = JSON.parse(serviceAccountJson);
  const now = Math.floor(Date.now() / 1000);

  const header = { alg: "RS256", typ: "JWT" };
  const payload = {
    iss: sa.client_email,
    scope: FCM_SCOPE,
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  };

  const encode = (obj: object) =>
    btoa(JSON.stringify(obj))
      .replace(/=/g, "")
      .replace(/\+/g, "-")
      .replace(/\//g, "_");

  const signingInput = `${encode(header)}.${encode(payload)}`;

  // Import private key
  const pemKey = sa.private_key as string;
  const pemBody = pemKey.replace(
    /-----BEGIN PRIVATE KEY-----|-----END PRIVATE KEY-----|\n/g,
    "",
  );
  const keyBuffer = Uint8Array.from(atob(pemBody), (c) => c.charCodeAt(0));

  const cryptoKey = await crypto.subtle.importKey(
    "pkcs8",
    keyBuffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    cryptoKey,
    new TextEncoder().encode(signingInput),
  );

  const sigB64 = btoa(String.fromCharCode(...new Uint8Array(signature)))
    .replace(/=/g, "")
    .replace(/\+/g, "-")
    .replace(/\//g, "_");

  const jwt = `${signingInput}.${sigB64}`;

  // Exchange JWT for access token
  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${jwt}`,
  });

  if (!tokenRes.ok) {
    const err = await tokenRes.text();
    throw new Error(`FCM OAuth2 token error: ${err}`);
  }

  const tokenData = await tokenRes.json();
  return tokenData.access_token as string;
}

// ─── Send single FCM message ──────────────────────────────────────────────────

async function sendFcmMessage(
  accessToken: string,
  projectId: string,
  token: string,
  title: string,
  body: string,
  data?: Record<string, string>,
): Promise<{ success: boolean; shouldDeactivate: boolean }> {
  const url = `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`;

  const message: Record<string, unknown> = {
    message: {
      token,
      notification: { title, body },
      data: data ?? {},
      android: {
        priority: "high",
        notification: { sound: "default", channel_id: "rivala_default" },
      },
      apns: {
        payload: { aps: { sound: "default", badge: 1 } },
      },
    },
  };

  const res = await fetch(url, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${accessToken}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(message),
  });

  if (res.ok) return { success: true, shouldDeactivate: false };

  const errBody = await res.json().catch(() => ({}));
  const errCode = errBody?.error?.details?.[0]?.errorCode ?? "";

  // Token is stale — mark for deactivation
  if (errCode === "UNREGISTERED" || errCode === "INVALID_ARGUMENT") {
    return { success: false, shouldDeactivate: true };
  }

  console.error(
    `[FCM] send error for token ${token.slice(0, 20)}...:`,
    errBody,
  );
  return { success: false, shouldDeactivate: false };
}

// ─── Handler ──────────────────────────────────────────────────────────────────

Deno.serve(async (req: Request) => {
  const corsRes = handleCors(req);
  if (corsRes) return corsRes;

  const adminClient = createAdminClient();

  try {
    if (req.method !== "POST") {
      return errorResponse("Method not allowed", 405);
    }

    await requireInternalOrAdmin(req, adminClient);

    const {
      user_id,
      type,
      template_id,
      title_fr,
      title_ar,
      title_en,
      body_fr,
      body_ar,
      body_en,
      data,
    } = await req.json();

    if (!user_id) throw new Error("user_id is required");

    // S75.2: Smart batching — rate limit check
    // Rules: ≤3 notifications/hour outside live match windows.
    // match_start, match_goal, match_end are exempt during live games.
    const isLiveExempt = ["match_start", "match_goal", "match_end"].includes(
      template_id ?? type ?? "",
    );

    if (!isLiveExempt) {
      const oneHourAgo = new Date(Date.now() - 60 * 60 * 1000).toISOString();
      const { count } = await adminClient
        .from("notifications")
        .select("id", { count: "exact", head: true })
        .eq("user_id", user_id)
        .gte("sent_at", oneHourAgo);

      if ((count ?? 0) >= 3) {
        return jsonResponse({
          ok: true,
          batched: true,
          message: "Rate limit: ≤3/hour. Notification queued silently.",
        });
      }
    }

    // Welcome back: max 1 per 48h
    if ((template_id ?? type) === "welcome_back") {
      const twoDaysAgo = new Date(
        Date.now() - 48 * 60 * 60 * 1000,
      ).toISOString();
      const { count } = await adminClient
        .from("notifications")
        .select("id", { count: "exact", head: true })
        .eq("user_id", user_id)
        .eq("type", "welcome_back")
        .gte("sent_at", twoDaysAgo);

      if ((count ?? 0) >= 1) {
        return jsonResponse({
          ok: true,
          batched: true,
          message: "welcome_back: max 1 per 48h.",
        });
      }
    }

    // 1. Fetch user language preference
    const { data: profile, error: profileErr } = await adminClient
      .from("profiles")
      .select("language_pref")
      .eq("id", user_id)
      .single();

    if (profileErr) throw profileErr;
    const lang = profile?.language_pref || "fr";

    // 2. Resolve localized content
    const title =
      lang === "ar" ? title_ar : lang === "en" ? title_en : title_fr;
    const body = lang === "ar" ? body_ar : lang === "en" ? body_en : body_fr;

    // 3. Fetch active tokens
    const { data: tokens, error: tokensErr } = await adminClient
      .from("fcm_tokens")
      .select("id, token, platform")
      .eq("user_id", user_id)
      .eq("is_active", true);

    if (tokensErr) throw tokensErr;

    if (!tokens || tokens.length === 0) {
      return jsonResponse({
        ok: true,
        message: "No active tokens found for user.",
      });
    }

    // 4. Get FCM project ID and access token
    const projectId = Deno.env.get("FIREBASE_PROJECT_ID");
    if (!projectId) throw new Error("FIREBASE_PROJECT_ID secret not set");

    const accessToken = await getFcmAccessToken();

    // 5. Dispatch to all tokens, collect stale ones
    const staleTokenIds: string[] = [];
    let sentCount = 0;

    await Promise.all(
      tokens.map(async (t: { id: string; token: string; platform: string }) => {
        const result = await sendFcmMessage(
          accessToken,
          projectId,
          t.token,
          title,
          body,
          data
            ? Object.fromEntries(
                Object.entries(data).map(([k, v]) => [k, String(v)]),
              )
            : undefined,
        );
        if (result.success) sentCount++;
        if (result.shouldDeactivate) staleTokenIds.push(t.id);
      }),
    );

    // 6. Deactivate stale tokens
    if (staleTokenIds.length > 0) {
      await adminClient
        .from("fcm_tokens")
        .update({ is_active: false })
        .in("id", staleTokenIds);
    }

    // 7. Audit in notifications table
    await adminClient.from("notifications").insert({
      user_id,
      type,
      title_fr,
      title_ar,
      title_en,
      body_fr,
      body_ar,
      body_en,
      data,
      sent_at: new Date().toISOString(),
    });

    return jsonResponse({
      ok: true,
      sent: sentCount,
      stale_deactivated: staleTokenIds.length,
      total_tokens: tokens.length,
    });
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err));
    console.error("[send-push-notification] error:", error.message);
    return errorResponse(error.message, 400);
  }
});
