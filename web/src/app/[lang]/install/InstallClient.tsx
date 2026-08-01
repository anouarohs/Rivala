"use client";

import { useEffect, useState } from "react";

import { PhoneMockup } from "@/components/PhoneMockup";

import type { Dictionary } from "@/lib/i18n";

const APPLE_URL = "https://apps.apple.com/app/rivala";
const GOOGLE_URL =
  "https://play.google.com/store/apps/details?id=com.rivala.app";

export default function InstallClient({ t }: { t: Dictionary }) {
  const [target, setTarget] = useState<string | null>(null);

  useEffect(() => {
    // UA detection (client-side only)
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
  }, []);

  return (
    <main className="relative flex min-h-screen flex-col items-center justify-center overflow-hidden bg-background px-6 text-center">
      {/* Ambient brand glow */}
      <div
        className="pointer-events-none absolute left-1/2 top-1/3 h-[480px] w-[480px] -translate-x-1/2 rounded-full opacity-[0.10]"
        style={{
          background: "radial-gradient(circle, #14E7B8 0%, transparent 70%)",
          filter: "blur(80px)",
        }}
      />

      {target === "desktop" ? (
        <div className="relative flex max-w-4xl flex-col items-center gap-12 lg:flex-row lg:text-left">
          {/* S102 — the real product next to the store badges: people
              install what they can already see running. */}
          <div className="hidden shrink-0 lg:block">
            <PhoneMockup />
          </div>
          <div className="max-w-md space-y-6">
          <p className="font-display text-h3 font-bold text-primary">RIVALA</p>
          <h1 className="font-display text-h1 font-bold text-foreground">
            INSTALLER RIVALA
          </h1>
          <p className="font-body text-body text-muted-foreground">
            Prédis. Mine. Règne. Ouvre ce lien sur ton téléphone, ou choisis
            ton store :
          </p>
          <div className="flex flex-col items-center gap-3 sm:flex-row sm:justify-center">
            <a href={APPLE_URL} aria-label={t.install.appStoreAria}>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/store/app-store-badge.svg"
                alt="{t.install.appStore}"
                width={180}
                height={60}
                className="h-[56px] w-auto transition-opacity hover:opacity-90"
              />
            </a>
            <a href={GOOGLE_URL} aria-label={t.install.playAria}>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/store/google-play-badge.svg"
                alt="{t.install.play}"
                width={180}
                height={60}
                className="h-[56px] w-auto transition-opacity hover:opacity-90"
              />
            </a>
          </div>
          <p className="font-body text-micro text-muted-foreground/50">
            Coins virtuels uniquement · Pas d&apos;argent réel · 18+
          </p>
          </div>
        </div>
      ) : (
        <div className="relative text-center">
          <div className="mx-auto h-12 w-12 animate-spin rounded-full border-4 border-primary/20 border-t-primary" />
          <p className="mt-6 font-body text-caption text-muted-foreground">
            Redirection vers le store…
          </p>
          {/* Fallback: if the store didn't open (in-app browsers, blockers),
              the user is never stuck on a spinner. */}
          <div className="mt-8 flex flex-col items-center gap-2">
            <p className="font-body text-micro text-muted-foreground/60">
              Rien ne s&apos;ouvre ?
            </p>
            <a
              href={target === APPLE_URL ? APPLE_URL : GOOGLE_URL}
              className="rounded-xl bg-primary px-6 py-3 font-display text-caption font-bold text-background hover:bg-primary/90"
            >
              OUVRIR LE STORE
            </a>
          </div>
        </div>
      )}
    </main>
  );
}
