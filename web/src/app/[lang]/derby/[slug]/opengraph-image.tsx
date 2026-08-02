import { ImageResponse } from "next/og";

import { brandFonts } from "@/lib/og-fonts";

import { defaultLocale, getDictionary, isLocale } from "@/lib/i18n";

import { DERBY_SLUGS } from "@/lib/derbies";

// v18.0.2 → v18.3.36 — Dynamic OG image for /derby/[slug].
// Now uses the shared curated map (real title "MAROC × BRÉSIL" instead of an
// uppercased raw slug) and the BRAND fonts (Space Grotesk / JetBrains Mono,
// static TTFs vendored from the official GitHub repos — satori can't use
// variable fonts or system-ui).

export const runtime = "edge";
export const alt = "Rivala derby preview";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";


export default async function Image(props: {
  params: Promise<{ lang: string; slug: string }>;
}) {
  // Next 15 — `params` est une PROMESSE ici AUSSI. Le codemod officiel ne
  // transforme pas les routes d'image de metadonnees, et le build ne les
  // type-verifie pas comme les pages : le defaut serait passe silencieux.
  // Sans `await`, `params.lang` vaut `undefined`, `isLocale` echoue, et la
  // carte repart sur le repli — donc TOUJOURS en anglais, quelle que soit
  // l'URL partagee. C'est exactement le bug que ce lot corrige, qu'une
  // montee de version aurait rendu a la vie sans un mot.
  const params = await props.params;
  // La carte partagee suit la langue de l'URL partagee ; hors des trois
  // locales connues, on retombe sur l'anglais (la langue primaire) plutot
  // que sur le francais.
  const lang = isLocale(params.lang) ? params.lang : defaultLocale;
  const t = await getDictionary(lang);
  const meta = DERBY_SLUGS[params.slug];
  const title = meta
    ? t.derbies[meta.titleKey]
    : (params.slug ?? "").replace(/-/g, " ").toUpperCase();
  const subtitle = meta ? t.derbies[meta.subtitleKey] : "";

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
            "radial-gradient(ellipse at center, #1A0A0A 0%, #050E12 100%)",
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
            background:
              "linear-gradient(90deg, #FF4757 0%, #E0455B 50%, #FF4757 100%)",
          }}
        />
        <div
          style={{
            display: "flex",
            fontSize: 30,
            color: "#FF4757",
            letterSpacing: "0.32em",
            marginBottom: 18,
            fontFamily: "'JetBrains Mono'",
          }}
        >
          DERBY
        </div>
        <div
          style={{
            display: "flex",
            fontSize: 84,
            fontWeight: 700,
            color: "#E6EAEE",
            textAlign: "center",
            lineHeight: 1.05,
            maxWidth: 1000,
            marginBottom: 14,
          }}
        >
          {title || "RIVALRY"}
        </div>
        {subtitle ? (
          <div
            style={{
              display: "flex",
              fontSize: 28,
              color: "#B8C2CC",
              marginBottom: 30,
            }}
          >
            {subtitle}
          </div>
        ) : null}
        <div
          style={{
            display: "flex",
            fontSize: 48,
            fontWeight: 700,
            color: "#14E7B8",
            letterSpacing: "-0.04em",
            textShadow: "0 0 30px rgba(20, 231, 184, 0.4)",
          }}
        >
          RIVALA
        </div>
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
