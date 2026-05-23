import { ImageResponse } from "next/og";

// v18.0.2 — Dynamic OG image for /derby/[slug].

export const runtime = "edge";
export const alt = "Rivala derby preview";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default async function Image({ params }: { params: { slug: string } }) {
  const slug = (params.slug ?? "").replace(/-/g, " ").toUpperCase();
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
          "radial-gradient(ellipse at center, #1A0A0A 0%, #050E12 100%)",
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
            "linear-gradient(90deg, #FF4757 0%, #E0455B 50%, #FF4757 100%)",
        }}
      />
      <div
        style={{
          fontSize: 32,
          color: "#FF4757",
          letterSpacing: "0.32em",
          marginBottom: 16,
        }}
      >
        DERBY NIGHT
      </div>
      <div
        style={{
          fontSize: 80,
          fontWeight: 900,
          color: "#E6EAEE",
          textAlign: "center",
          lineHeight: 1.05,
          maxWidth: 1000,
          marginBottom: 32,
        }}
      >
        {slug || "RIVALRY"}
      </div>
      <div
        style={{
          fontSize: 56,
          fontStyle: "italic",
          fontWeight: 900,
          color: "#14E7B8",
          letterSpacing: "-0.04em",
        }}
      >
        RIVALA
      </div>
      <div
        style={{
          position: "absolute",
          bottom: 40,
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
