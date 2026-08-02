"use client";

import { useEffect, useState } from "react";

import type { Dictionary } from "@/lib/i18n";

/**
 * D9.024 / D9.021 - Universal referral landing page.
 *
 * URL pattern: https://rivala.app/<lang>/r/<CODE>
 *
 * Behavior:
 *  1. Capture the 8-char referral code from the path.
 *  2. Store it in localStorage under `rivala_referral_pending` so the
 *     app reads it on first cold start (deeplink fallback).
 *  3. UA-detect + redirect to the App Store / Google Play.
 *  4. Desktop fallback: show both store buttons + the code, copyable.
 *
 * S120 — la partie interactive a été isolée ici pour que la page puisse
 * charger le dictionnaire côté serveur : elle était entièrement en français
 * alors que c'est la page d'atterrissage d'une invitation, donc la première
 * chose que voit un filleul.
 */

const APPLE_URL = "https://apps.apple.com/app/rivala";
const GOOGLE_URL =
  "https://play.google.com/store/apps/details?id=com.rivala.app";

export default function ReferralClient({
  code,
  t,
}: {
  code: string;
  t: Dictionary;
}) {
  const [target, setTarget] = useState<string | null>(null);

  useEffect(() => {
    // 1. Persist for the cold-start handoff.
    if (/^[A-Z0-9]{8}$/.test(code)) {
      try {
        window.localStorage.setItem("rivala_referral_pending", code);
      } catch {
        // localStorage blocked - degrade gracefully.
      }
    }

    // 2. UA-detect + redirect.
    const ua = navigator.userAgent.toLowerCase();
    const isIos = /iphone|ipad|ipod/.test(ua);
    const isAndroid = /android/.test(ua);

    if (isIos) {
      setTarget(APPLE_URL);
      window.location.replace(APPLE_URL);
    } else if (isAndroid) {
      setTarget(GOOGLE_URL);
      window.location.replace(GOOGLE_URL);
    } else {
      setTarget("desktop");
    }
  }, [code]);

  // Le montant du bonus est en GRAS au milieu de la phrase. Le découper en
  // « début » + <strong> + « fin » aurait figé l'ordre des mots du français :
  // en arabe le complément ne tombe pas au même endroit. La phrase reste donc
  // une seule clé avec un jeton `{bonus}`, et c'est le rendu qui la scinde.
  const [beforeBonus, afterBonus] = t.referral.body.split("{bonus}");

  return (
    <main className="flex min-h-screen flex-col items-center justify-center bg-background px-6 text-center">
      {target === "desktop" ? (
        <div className="max-w-md space-y-6">
          <h1 className="font-display text-h1 font-bold text-foreground">
            {t.referral.title}
          </h1>
          {code && (
            <p className="font-mono text-h3 font-bold tracking-widest text-primary">
              {code}
            </p>
          )}
          <p className="font-body text-body text-muted-foreground">
            {beforeBonus}
            <strong className="text-foreground">{t.referral.bonus}</strong>
            {afterBonus}
          </p>
          <div className="flex flex-col gap-3 sm:flex-row sm:justify-center">
            <a
              href={APPLE_URL}
              className="rounded-xl border border-white/15 bg-surface-2 px-6 py-3 font-display text-body font-bold text-foreground hover:border-white/30"
            >
              App Store
            </a>
            <a
              href={GOOGLE_URL}
              className="rounded-xl border border-white/15 bg-surface-2 px-6 py-3 font-display text-body font-bold text-foreground hover:border-white/30"
            >
              Google Play
            </a>
          </div>
        </div>
      ) : (
        <div className="text-center">
          <div className="mx-auto h-12 w-12 animate-spin rounded-full border-4 border-primary/20 border-t-primary" />
          <p className="mt-6 font-body text-caption text-muted-foreground">
            {t.referral.redirecting}
          </p>
          {code && (
            <p className="mt-2 font-mono text-micro text-muted-foreground">
              {t.referral.code} {code}
            </p>
          )}
        </div>
      )}
    </main>
  );
}
