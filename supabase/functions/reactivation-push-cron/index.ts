/// <reference lib="deno.ns" />

// Edge Function: reactivation-push-cron
//
// Purpose: Re-engage churning users with localized push at H+18 and D+3
// after their last login. Sim2 1000-user run flagged D+1 churn (28%) as
// the single biggest unsupported leak — this fan-out closes that gap.
//
// Schedule (configure in Supabase Dashboard > Database > Cron):
//   */30 * * * *   POST /functions/v1/reactivation-push-cron
//
// Strategy:
//   - Window 1: 18-19h since last_login_at  (H+18 nudge)
//   - Window 2: 3d-3d6h since last_login_at (D+3 win-back)
//   - Each user receives at most one of each variant via the
//     notifications.type idempotency check (`reactivation_h18_<date>`).
//
// LAW-22: idempotent. Re-running within the same hour matches zero rows.
// LAW-27: i18n parity fr/en/ar.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";
import { errorResponse, handleCors, jsonResponse } from "../_shared/cors.ts";
import { requireInternalOrAdmin } from "../_shared/auth.ts";

interface PushVariant {
  variant: "h18" | "d3";
  title_fr: string;
  title_en: string;
  title_ar: string;
  body_fr: string;
  body_en: string;
  body_ar: string;
}

const VARIANTS: Record<"h18" | "d3", PushVariant> = {
  h18: {
    variant: "h18",
    title_fr: "On joue ce soir ?",
    title_en: "Playing tonight?",
    title_ar: "نلعب الليلة؟",
    body_fr: "Ton streak attend — pose ton pick avant le coup d’envoi.",
    body_en: "Your streak is waiting — drop a pick before kickoff.",
    body_ar: "سلسلتك تنتظرك — ضع توقعك قبل الانطلاق.",
  },
  d3: {
    variant: "d3",
    title_fr: "Tu nous manques 👀",
    title_en: "We miss you 👀",
    title_ar: "افتقدناك 👀",
    body_fr: "+150 R-Coins t’attendent + le Pass WC2026 démarre bientôt.",
    body_en: "+150 R-Coins waiting + WC2026 Pass starts soon.",
    body_ar: "+150 عملة تنتظرك + باس مونديال 2026 ينطلق قريباً.",
  },
};

// S118 — the `localizedCopy` helper here used to pre-resolve per profile
// language, but send-push-notification does that itself (indexes into the
// 6 title/body locale fields with the profile's language_pref). Having two
// resolvers was the very bug F6 called out: the pre-resolved copy was
// passed under `title`/`body` keys the receiver didn't read, and every
// notification row landed with NULL copy across all 6 columns.

interface Profile {
  id: string;
  language_pref: string | null;
  last_login_at: string | null;
}

async function fetchTargets(
  admin: ReturnType<typeof createClient>,
  variant: "h18" | "d3",
): Promise<Profile[]> {
  const now = Date.now();
  let lo: Date;
  let hi: Date;
  if (variant === "h18") {
    lo = new Date(now - 19 * 3600 * 1000);
    hi = new Date(now - 18 * 3600 * 1000);
  } else {
    lo = new Date(now - 3 * 24 * 3600 * 1000 - 6 * 3600 * 1000);
    hi = new Date(now - 3 * 24 * 3600 * 1000);
  }
  const { data, error } = await admin
    .from("profiles")
    .select("id, language_pref, last_login_at")
    .gte("last_login_at", lo.toISOString())
    .lt("last_login_at", hi.toISOString())
    .eq("is_banned", false)
    .is("deleted_at", null)
    .limit(2000);
  if (error) throw new Error(`fetch_targets_failed: ${error.message}`);
  return (data ?? []) as Profile[];
}

async function alreadyNotified(
  admin: ReturnType<typeof createClient>,
  userId: string,
  notifKey: string,
): Promise<boolean> {
  const { data } = await admin
    .from("notifications")
    .select("id")
    .eq("user_id", userId)
    .eq("type", notifKey)
    .limit(1)
    .maybeSingle();
  return data != null;
}

async function dispatchPush(
  admin: ReturnType<typeof createClient>,
  profile: Profile,
  variant: PushVariant,
  notifKey: string,
): Promise<boolean> {
  try {
    // S118 (F6) — was passing pre-resolved `title: copy.title`, but
    // send-push-notification expects the six raw locale fields
    // (title_fr/en/ar + body_fr/en/ar). The old shape sent `undefined`
    // through the resolver → FCM got empty push AND the notifications
    // row was persisted with all 6 locale columns NULL, so the in-app
    // inbox showed a blank card too. Passing the raw variant fields
    // lets send-push resolve per profile and persist a real audit row.
    const res = await admin.functions.invoke("send-push-notification", {
      body: {
        user_id: profile.id,
        title_fr: variant.title_fr,
        title_en: variant.title_en,
        title_ar: variant.title_ar,
        body_fr: variant.body_fr,
        body_en: variant.body_en,
        body_ar: variant.body_ar,
        data: { kind: "reactivation", variant: variant.variant },
        type: notifKey,
      },
    });
    if (res.error) {
      console.warn("[reactivation-push-cron] push_failed", {
        user_id: profile.id,
        reason: res.error.message,
      });
      return false;
    }
    return true;
  } catch (e) {
    console.warn("[reactivation-push-cron] push_threw", {
      user_id: profile.id,
      err: String(e),
    });
    return false;
  }
}

Deno.serve(async (req) => {
  const corsRes = handleCors(req);
  if (corsRes) return corsRes;
  if (req.method !== "POST" && req.method !== "GET") {
    return errorResponse("method_not_allowed", 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  // v18.3.4 FIX: this push fan-out (up to 2000 users/run) had NO in-code
  // auth and used the service-role key — any authenticated user could
  // trigger a mass reactivation blast. Gate it: service-role JWT (cron) or
  // founder admin only.
  try {
    await requireInternalOrAdmin(req, admin);
  } catch (resp) {
    if (resp instanceof Response) return resp;
    return errorResponse("unauthorized", 401);
  }

  const dateKey = new Date().toISOString().slice(0, 10);
  const summary: Record<string, unknown> = {
    ran_at: new Date().toISOString(),
    h18_sent: 0,
    h18_skipped: 0,
    d3_sent: 0,
    d3_skipped: 0,
  };

  for (const variantKey of ["h18", "d3"] as const) {
    const variant = VARIANTS[variantKey];
    const notifKey = `reactivation_${variantKey}_${dateKey}`;
    let targets: Profile[];
    try {
      targets = await fetchTargets(admin, variantKey);
    } catch (e) {
      console.error("[reactivation-push-cron] fetch_failed", {
        variant: variantKey,
        err: String(e),
      });
      continue;
    }
    for (const p of targets) {
      const dup = await alreadyNotified(admin, p.id, notifKey);
      if (dup) {
        summary[`${variantKey}_skipped`] =
          (summary[`${variantKey}_skipped`] as number) + 1;
        continue;
      }
      const ok = await dispatchPush(admin, p, variant, notifKey);
      if (ok) {
        summary[`${variantKey}_sent`] =
          (summary[`${variantKey}_sent`] as number) + 1;
      }
    }
  }

  return jsonResponse({ ok: true, ...summary });
});
