"use client";

import { useEffect, useState } from "react";

const APPLE_URL = "https://apps.apple.com/app/rivala";
const GOOGLE_URL =
  "https://play.google.com/store/apps/details?id=com.rivala.app";

export default function InstallPage() {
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
    <main className="flex min-h-screen flex-col items-center justify-center bg-background px-6 text-center">
      {target === "desktop" ? (
        <div className="max-w-md space-y-6">
          <h1 className="font-display text-h1 font-bold text-foreground">
            INSTALLER RIVALA
          </h1>
          <p className="font-body text-body text-muted-foreground">
            Scanne le QR ou clique sur le store de ton choix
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
            Redirection vers le store…
          </p>
        </div>
      )}
    </main>
  );
}
