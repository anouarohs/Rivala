import { ImageResponse } from "next/og";

// v18.0.2 — Dynamic OG image for /tipsters/[username].

export const runtime = "edge";
export const alt = "Rivala tipster profile";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default async function Image({
  params,
}: {
  params: { username: string };
}) {
  const username = params.username ?? "tipster";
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
          "linear-gradient(135deg, #050E12 0%, #0D1924 50%, #1F1F1F 100%)",
        color: "#E6EAEE",
        fontFamily: "system-ui, sans-serif",
      }}
    >
      <div
        style={{
          position: "absolute",
          top: 0,
          left: 0,
          right: 0,
          height: 8,
          background:
            "linear-gradient(90deg, #F5C518 0%, #FFE36A 50%, #F5C518 100%)",
        }}
      />
      <div
        style={{
          fontSize: 56,
          fontStyle: "italic",
          fontWeight: 900,
          color: "#14E7B8",
          letterSpacing: "-0.04em",
          marginBottom: 16,
        }}
      >
        RIVALA
      </div>
      <div
        style={{
          fontSize: 28,
          color: "#B8C2CC",
          letterSpacing: "0.2em",
          marginBottom: 32,
        }}
      >
        VERIFIED TIPSTER
      </div>
      <div
        style={{
          fontSize: 88,
          fontWeight: 800,
          color: "#E6EAEE",
          marginBottom: 24,
          display: "flex",
          alignItems: "center",
        }}
      >
        @{username}
      </div>
      <div
        style={{
          position: "absolute",
          bottom: 40,
          display: "flex",
          gap: 32,
          color: "#B8C2CC",
          fontSize: 20,
          fontFamily: "monospace",
        }}
      >
        <span>FOLLOW · DISCUSS · LEARN</span>
      </div>
    </div>,
    { ...size },
  );
}
