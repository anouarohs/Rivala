"use client";

import { useEffect, useState } from "react";

/**
 * D9.024 / D9.021 - Universal referral landing page.
 *
 * URL pattern: https://rivala.app/r/<CODE>
 *
 * Behavior:
 *  1. Capture the 8-char referral code from the path.
 *  2. Store it in localStorage under `rivala_referral_pending` so the
 *     app reads it on first cold start (deeplink fallback).
 *  3. UA-detect + redirect to the App Store / Google Play.
 *  4. Desktop fallback: show both store buttons + the code, copyable.
 */

const APPLE_URL = "https://apps.apple.com/app/rivala";
const GOOGLE_URL =
  "https://play.google.com/store/apps/details?id=com.rivala.app";

interface PageProps {
  params: { code: string };
}

export default function ReferralLandingPage({ params }: PageProps) {
  const code = (params.code ?? "").toUpperCase();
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

  return (
    <main className="flex min-h-screen flex-col items-center justify-center bg-background px-6 text-center">
      {target === "desktop" ? (
        <div className="max-w-md space-y-6">
          <h1 className="font-display text-h1 font-bold text-foreground">
            INVITATION RIVALA
          </h1>
          {code && (
            <p className="font-mono text-h3 font-bold text-primary tracking-widest">
              {code}
            </p>
          )}
          <p className="font-body text-body text-muted-foreground">
            Tu as ete invite par un ami sur Rivala. Installe l app et utilise ce
            code au moment de l onboarding pour recevoir{" "}
            <strong className="text-foreground">+200 R-Coins</strong>.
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
            Redirection vers le store...
          </p>
          {code && (
            <p className="mt-2 font-mono text-micro text-muted-foreground">
              Code: {code}
            </p>
          )}
        </div>
      )}
    </main>
  );
}
