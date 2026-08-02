import { ImageResponse } from "next/og";

import { defaultLocale, getDictionary, isLocale } from "@/lib/i18n";

import { getSupabaseServer } from "@/lib/supabase";

// v18.0.2 → v18.3.36 — Dynamic OG image for /match/[id].
// NOW WIRED TO REAL DATA (the v18.1 TODO): fetches the match (RLS-public
// matches table, anon key, edge-safe fetch client) and renders a true
// scorecard — teams, score or kickoff, status chip, league — so every
// WhatsApp / Telegram / X share is a living match card, not a generic
// panel with a raw UUID. Falls back to the branded generic panel if the
// match can't be fetched (share must never break).
//
// Next.js 14 App Router convention: opengraph-image.tsx → ImageResponse.
// Edge runtime; ImageResponse JSX is flexbox-only (display:flex required
// on every multi-child div).

export const runtime = "edge";
export const alt = "Rivala — Live football, predictions, tipsters";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

// Brand fonts — static TTFs vendored from the official GitHub repos
// (satori supports neither variable fonts nor system-ui).
const spaceGrotesk = fetch(
  new URL("../../../../fonts/SpaceGrotesk-Bold.ttf", import.meta.url),
).then((res) => res.arrayBuffer());
const jetbrainsMono = fetch(
  new URL("../../../../fonts/JetBrainsMono-Bold.ttf", import.meta.url),
).then((res) => res.arrayBuffer());

async function brandFonts() {
  return [
    {
      name: "Space Grotesk",
      data: await spaceGrotesk,
      weight: 700 as const,
      style: "normal" as const,
    },
    {
      name: "JetBrains Mono",
      data: await jetbrainsMono,
      weight: 700 as const,
      style: "normal" as const,
    },
  ];
}

type OgMatch = {
  home_team_name: string;
  away_team_name: string;
  home_score: number | null;
  away_score: number | null;
  status: string;
  kickoff_at: string;
  league_name_fr: string | null;
  league_name_en: string | null;
};

async function fetchMatch(id: string): Promise<OgMatch | null> {
  if (!id) return null;
  try {
    const supabase = getSupabaseServer();
    const { data } = await supabase
      .from("matches")
      .select(
        "home_team_name, away_team_name, home_score, away_score, status, kickoff_at, league_name_fr, league_name_en",
      )
      .eq("id", id)
      .maybeSingle();
    return (data as OgMatch) ?? null;
  } catch {
    return null;
  }
}

const bg = {
  width: "100%",
  height: "100%",
  display: "flex" as const,
  flexDirection: "column" as const,
  alignItems: "center" as const,
  justifyContent: "center" as const,
  background: "linear-gradient(135deg, #050E12 0%, #071018 60%, #0D1924 100%)",
  color: "#E6EAEE",
  fontFamily: "'Space Grotesk'",
};

const accentStrip = {
  position: "absolute" as const,
  top: 0,
  left: 0,
  right: 0,
  height: 8,
  background: "linear-gradient(90deg, #14E7B8 0%, #1FD5FF 50%, #14E7B8 100%)",
};

const footer = {
  position: "absolute" as const,
  bottom: 32,
  left: 0,
  right: 0,
  display: "flex" as const,
  justifyContent: "center" as const,
  color: "#5A6470",
  fontSize: 18,
  letterSpacing: "0.2em",
  fontFamily: "'JetBrains Mono'",
};

export default async function Image({
  params,
}: {
  params: { lang: string; id: string };
}) {
  // S120 — cette image est ce qu'un partage WhatsApp ou X affiche. Elle
  // portait sa baseline en francais en dur et ne SELECTIONNAIT meme pas la
  // colonne anglaise du nom de ligue : quelle que soit la langue du lien
  // partage, la carte sortait en francais.
  const lang = isLocale(params.lang) ? params.lang : defaultLocale;
  const t = await getDictionary(lang);
  const match = await fetchMatch(params.id ?? "");
  const leagueName =
    (lang === "fr"
      ? match?.league_name_fr ?? match?.league_name_en
      : match?.league_name_en ?? match?.league_name_fr) ?? null;

  // Fallback: branded generic panel (never a raw UUID).
  if (!match) {
    return new ImageResponse(
      (
        <div style={bg}>
          <div style={accentStrip} />
          <div
            style={{
              fontSize: 96,
              fontStyle: "italic",
              fontWeight: 900,
              letterSpacing: "-0.04em",
              color: "#14E7B8",
              textShadow: "0 0 40px rgba(20, 231, 184, 0.4)",
              marginBottom: 24,
            }}
          >
            RIVALA
          </div>
          <div style={{ fontSize: 36, fontWeight: 700, color: "#E6EAEE" }}>
            {t.match.ogTagline}
          </div>
          <div style={footer}>JOIN THE RIVALRY</div>
        </div>
      ),
      { ...size, fonts: await brandFonts() },
    );
  }

  const isLive = match.status === "live" || match.status === "ht";
  const isFinished = match.status === "finished";
  const hasScore = isLive || isFinished;
  const kickoff = new Date(match.kickoff_at);
  const kickoffLabel = kickoff.toLocaleDateString("fr-FR", {
    day: "numeric",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
  });

  return new ImageResponse(
    (
      <div style={bg}>
        <div style={accentStrip} />

        {/* Wordmark */}
        <div
          style={{
            fontSize: 44,
            fontStyle: "italic",
            fontWeight: 900,
            letterSpacing: "-0.04em",
            color: "#14E7B8",
            textShadow: "0 0 30px rgba(20, 231, 184, 0.4)",
            marginBottom: 8,
          }}
        >
          RIVALA
        </div>

        {/* Status chip */}
        <div
          style={{
            display: "flex",
            alignItems: "center",
            padding: "8px 20px",
            borderRadius: 999,
            border: isLive
              ? "2px solid rgba(224,69,91,0.6)"
              : "2px solid rgba(20,231,184,0.4)",
            background: isLive
              ? "rgba(224,69,91,0.15)"
              : "rgba(20,231,184,0.10)",
            color: isLive ? "#E0455B" : "#14E7B8",
            fontSize: 22,
            fontWeight: 800,
            letterSpacing: "0.15em",
            marginBottom: 28,
            fontFamily: "'JetBrains Mono'",
          }}
        >
          {isLive ? "EN DIRECT" : isFinished ? "TERMINÉ" : kickoffLabel}
        </div>

        {/* Scoreline */}
        <div
          style={{
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            gap: 40,
            width: "100%",
            padding: "0 60px",
          }}
        >
          <div
            style={{
              display: "flex",
              flex: 1,
              justifyContent: "flex-end",
              fontSize: 52,
              fontWeight: 900,
              textAlign: "right" as const,
            }}
          >
            {match.home_team_name}
          </div>
          <div
            style={{
              display: "flex",
              fontSize: 72,
              fontWeight: 900,
              color: hasScore ? "#E6EAEE" : "#5A6470",
              fontFamily: "'JetBrains Mono'",
            }}
          >
            {hasScore
              ? `${match.home_score ?? 0} - ${match.away_score ?? 0}`
              : "VS"}
          </div>
          <div
            style={{
              display: "flex",
              flex: 1,
              justifyContent: "flex-start",
              fontSize: 52,
              fontWeight: 900,
            }}
          >
            {match.away_team_name}
          </div>
        </div>

        {/* League */}
        {leagueName ? (
          <div
            style={{
              display: "flex",
              marginTop: 28,
              color: "#B8C2CC",
              fontSize: 24,
              letterSpacing: "0.1em",
            }}
          >
            {leagueName.toUpperCase()}
          </div>
        ) : null}

        <div style={footer}>JOIN THE RIVALRY</div>
      </div>
    ),
    { ...size, fonts: await brandFonts() },
  );
}
