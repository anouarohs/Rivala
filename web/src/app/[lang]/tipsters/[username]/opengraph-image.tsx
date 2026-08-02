import { ImageResponse } from "next/og";

import { brandFonts } from "@/lib/og-fonts";

import { getSupabaseServer } from "@/lib/supabase";

// v18.0.2 → v18.3.36 — Dynamic OG image for /tipsters/[username].
// NOW WIRED TO REAL DATA: win rate + followers from the RLS-public
// tipster_profiles row, and the VERIFIED badge only when is_verified is
// actually true (the old card claimed "VERIFIED TIPSTER" for everyone —
// a credibility lie on every share). Brand fonts (Space Grotesk /
// JetBrains Mono, static TTFs vendored from the official GitHub repos).

export const runtime = "edge";
export const alt = "Rivala tipster profile";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";


type OgTipster = {
  is_verified: boolean;
  win_rate_lifetime: number | null;
  followers_count: number | null;
};

async function fetchTipster(username: string): Promise<OgTipster | null> {
  if (!username) return null;
  try {
    const supabase = getSupabaseServer();
    const { data } = await supabase
      .from("profiles")
      .select(
        "username, tipster_profiles(is_verified, win_rate_lifetime, followers_count)",
      )
      .eq("username", username)
      .maybeSingle();
    const tp = (data as { tipster_profiles?: OgTipster[] | OgTipster | null })
      ?.tipster_profiles;
    if (!tp) return null;
    return Array.isArray(tp) ? (tp[0] ?? null) : tp;
  } catch {
    return null;
  }
}

function StatPill({ label, value }: { label: string; value: string }) {
  return (
    <div
      style={{
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        padding: "16px 32px",
        borderRadius: 20,
        border: "1px solid rgba(255,255,255,0.10)",
        background: "rgba(255,255,255,0.04)",
      }}
    >
      <div
        style={{
          display: "flex",
          fontSize: 44,
          fontWeight: 700,
          color: "#14E7B8",
          fontFamily: "'JetBrains Mono'",
        }}
      >
        {value}
      </div>
      <div
        style={{
          display: "flex",
          fontSize: 18,
          color: "#B8C2CC",
          letterSpacing: "0.14em",
          marginTop: 6,
        }}
      >
        {label}
      </div>
    </div>
  );
}

export default async function Image(props: {
  params: Promise<{ lang: string; username: string }>;
}) {
  // Next 15 — `params` est une PROMESSE ici AUSSI. Le codemod officiel ne
  // transforme pas les routes d'image de metadonnees, et le build ne les
  // type-verifie pas comme les pages : le defaut serait passe silencieux.
  // Sans `await`, `params.lang` vaut `undefined`, `isLocale` echoue, et la
  // carte repart sur le repli — donc TOUJOURS en anglais, quelle que soit
  // l'URL partagee. C'est exactement le bug que ce lot corrige, qu'une
  // montee de version aurait rendu a la vie sans un mot.
  const params = await props.params;
  const username = params.username ?? "tipster";
  const tipster = await fetchTipster(username);
  const winRate = tipster?.win_rate_lifetime;
  const followers = tipster?.followers_count;

  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          justifyContent: "center",
          background:
            "linear-gradient(135deg, #050E12 0%, #0D1924 50%, #1F1F1F 100%)",
          color: "#E6EAEE",
          fontFamily: "'Space Grotesk'",
        }}
      >
        <div
          style={{
            position: "absolute",
            top: 0,
            left: 0,
            right: 0,
            height: 8,
            background: tipster?.is_verified
              ? "linear-gradient(90deg, #F5C518 0%, #FFE36A 50%, #F5C518 100%)"
              : "linear-gradient(90deg, #14E7B8 0%, #1FD5FF 50%, #14E7B8 100%)",
          }}
        />
        <div
          style={{
            display: "flex",
            fontSize: 48,
            fontWeight: 700,
            color: "#14E7B8",
            letterSpacing: "-0.04em",
            marginBottom: 14,
            textShadow: "0 0 30px rgba(20, 231, 184, 0.4)",
          }}
        >
          RIVALA
        </div>
        {tipster?.is_verified ? (
          <div
            style={{
              display: "flex",
              alignItems: "center",
              padding: "8px 24px",
              borderRadius: 999,
              border: "2px solid rgba(245,197,24,0.5)",
              background: "rgba(245,197,24,0.12)",
              color: "#F5C518",
              fontSize: 22,
              letterSpacing: "0.2em",
              marginBottom: 26,
              fontFamily: "'JetBrains Mono'",
            }}
          >
            TIPSTER VÉRIFIÉ
          </div>
        ) : (
          <div
            style={{
              display: "flex",
              fontSize: 24,
              color: "#B8C2CC",
              letterSpacing: "0.2em",
              marginBottom: 26,
              fontFamily: "'JetBrains Mono'",
            }}
          >
            TIPSTER
          </div>
        )}
        <div
          style={{
            display: "flex",
            fontSize: 84,
            fontWeight: 700,
            color: "#E6EAEE",
            marginBottom: 34,
          }}
        >
          @{username}
        </div>
        {(typeof winRate === "number" || typeof followers === "number") && (
          <div style={{ display: "flex", gap: 24 }}>
            {typeof winRate === "number" && (
              <StatPill label="WIN RATE" value={`${Math.round(winRate)}%`} />
            )}
            {typeof followers === "number" && (
              <StatPill label="FOLLOWERS" value={`${followers}`} />
            )}
          </div>
        )}
        <div
          style={{
            position: "absolute",
            bottom: 40,
            display: "flex",
            color: "#5A6470",
            fontSize: 18,
            letterSpacing: "0.2em",
            fontFamily: "'JetBrains Mono'",
          }}
        >
          JOIN THE RIVALRY
        </div>
      </div>
    ),
    {
      ...size,
      fonts: await brandFonts(),
    },
  );
}
