import { ImageResponse } from "next/og";

// v18.0.2 — Dynamic OG image for /match/[id]. Renders the match meta in
// Anton-italic wordmark + teal accent band so a Telegram / X / WhatsApp
// share looks branded instead of falling back to the generic site og.
//
// Static today: shows generic Rivala panel. Plug in real match data in
// v18.1 once /api/match/[id] is wired (matches table is RLS-public).
//
// Next.js 14 App Router convention: file name is opengraph-image.tsx and
// returns an ImageResponse. Edge runtime, sub-50ms.

export const runtime = "edge";
export const alt = "Rivala — Live football, predictions, tipsters";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default async function Image({ params }: { params: { id: string } }) {
  const matchId = params.id ?? "";
  return new ImageResponse(
    <div
      style={{
        width: "100%",
        height: "100%",
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "center",
        background:
          "linear-gradient(135deg, #050E12 0%, #071018 60%, #0D1924 100%)",
        color: "#E6EAEE",
        fontFamily: "system-ui, sans-serif",
      }}
    >
      {/* Teal accent strip top */}
      <div
        style={{
          position: "absolute",
          top: 0,
          left: 0,
          right: 0,
          height: 8,
          background:
            "linear-gradient(90deg, #14E7B8 0%, #1FD5FF 50%, #14E7B8 100%)",
        }}
      />
      {/* Wordmark */}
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
      {/* Match label */}
      <div
        style={{
          fontSize: 36,
          fontWeight: 700,
          color: "#E6EAEE",
          marginBottom: 12,
        }}
      >
        MATCH LIVE
      </div>
      <div
        style={{
          fontSize: 20,
          color: "#B8C2CC",
          fontFamily: "monospace",
        }}
      >
        {matchId.length > 0 ? `#${matchId.slice(0, 8)}` : ""}
      </div>
      {/* Bottom strip */}
      <div
        style={{
          position: "absolute",
          bottom: 32,
          left: 0,
          right: 0,
          display: "flex",
          justifyContent: "center",
          color: "#5A6470",
          fontSize: 18,
          letterSpacing: "0.2em",
        }}
      >
        JOIN THE RIVALRY
      </div>
    </div>,
    { ...size },
  );
}
