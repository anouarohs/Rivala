import type { Metadata, Viewport } from "next";
import { notFound } from "next/navigation";

import { getDictionary, isLocale, isRtl, locales } from "@/lib/i18n";
import {
  Archivo,
  Inter,
  JetBrains_Mono,
  Space_Grotesk,
} from "next/font/google";

import "../../styles/globals.css";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
});

// S100 — Archivo VARIABLE (wght + wdth axes, italics): the sports-
// editorial display engine. Condensed-heavy = scoreboard numerals,
// expanded black = swagger caps, italic = the Speed Slant grammar.
const archivo = Archivo({
  subsets: ["latin"],
  style: ["normal", "italic"],
  axes: ["wdth"],
  variable: "--font-archivo",
});

const spaceGrotesk = Space_Grotesk({
  subsets: ["latin"],
  variable: "--font-space-grotesk",
});

const jetbrainsMono = JetBrains_Mono({
  subsets: ["latin"],
  variable: "--font-jetbrains-mono",
});

// S120 — les métadonnées deviennent fonction de la langue.
//
// Elles étaient en dur en français : titre, description, `og:locale: fr_FR`,
// carte Twitter. Un partage sur X ou WhatsApp par un anglophone repartait
// donc en français, et l'indexation ne connaissait qu'une seule langue.
//
// `alternates.languages` publie les `hreflang` : c'est ce qui dit à un
// moteur que /en, /fr et /ar sont la MÊME page en trois langues, au lieu de
// trois pages qui se cannibalisent.
export async function generateMetadata(
  props: {
    params: Promise<{ lang: string }>;
  }
): Promise<Metadata> {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const ogLocale = { en: "en_US", fr: "fr_FR", ar: "ar_MA" }[params.lang];

  return {
    title: t.meta.title,
    description: t.meta.description,
    keywords: [
      "football",
      "soccer",
      "predictions",
      "live scores",
      "tipsters",
      "MENA",
    ],
    metadataBase: new URL("https://rivala.app"),
    alternates: {
      canonical: `/${params.lang}`,
      languages: Object.fromEntries(
        locales.map((l) => [l, `/${l}`]),
      ),
    },
    openGraph: {
      title: t.meta.title,
      description: t.meta.ogDescription,
      url: `https://rivala.app/${params.lang}`,
      siteName: "Rivala",
      locale: ogLocale,
      type: "website",
      images: [
        {
          url: "/og-image.png",
          width: 1200,
          height: 630,
          alt: "Rivala - Football Social Network",
        },
      ],
    },
    twitter: {
      card: "summary_large_image",
      title: t.meta.title,
      description: t.meta.twitterDescription,
      images: ["/og-image.png"],
      site: "@rivalapp",
    },
    icons: {
      icon: [
        { url: "/favicon.svg", type: "image/svg+xml" },
        { url: "/favicon.ico", sizes: "any" },
      ],
      apple: [
        { url: "/apple-touch-icon.svg", type: "image/svg+xml" },
        { url: "/apple-touch-icon.png", sizes: "180x180" },
      ],
      shortcut: "/favicon.svg",
    },
    manifest: "/site.webmanifest",
    robots: { index: true, follow: true },
  };
}

export const viewport: Viewport = {
  themeColor: "#050E12",
  colorScheme: "dark",
  width: "device-width",
  initialScale: 1,
  maximumScale: 5,
};

// Les trois langues sont générées statiquement : chaque URL est une page
// pré-rendue, pas un rendu à la demande. C'est tout l'intérêt du segment
// plutôt qu'un cookie.
export function generateStaticParams() {
  return locales.map((lang) => ({ lang }));
}

// Next 15 — `params` est une PROMESSE dans les layouts, pages, metadata et
// route handlers. Le codemod officiel a rendu cette fonction `async` et posé
// le `await`, mais a laissé le TYPE en objet nu : il ne convertit que les
// signatures qu'il sait reconnaître, et un layout non-async n'en fait pas
// partie. Corrigé à la main — `tsc` seul ne l'aurait pas vu non plus, la
// contrainte vit dans les types de routes générés au BUILD.
export default async function RootLayout(
  props: Readonly<{
    children: React.ReactNode;
    params: Promise<{ lang: string }>;
  }>
) {
  const params = await props.params;
  const { children } = props;

  if (!isLocale(params.lang)) notFound();
  return (
    // `dir` autant que `lang` : sans lui, l'arabe s'afficherait de gauche à
    // droite. C'est la même leçon que côté app, où un harnais de test sans
    // `GlobalWidgetsLocalizations` rendait l'arabe en LTR et faisait passer
    // des « tests RTL » qui ne vérifiaient rien.
    <html
      lang={params.lang}
      dir={isRtl(params.lang) ? "rtl" : "ltr"}
      className="dark"
    >
      <body
        className={`${inter.variable} ${archivo.variable} ${spaceGrotesk.variable} ${jetbrainsMono.variable} font-body bg-background text-foreground antialiased`}
      >
        {/* Site-wide ambient depth: stadium aurora + film grain (see
            globals.css) — the same layering the app gets from AuroraBg. */}
        {/* Les 4 couches de COLORS.md, dans l'ordre : ancre (body) → aurore
            → trame hexagonale → grain. La trame manquait ; sans elle une
            grande surface sombre se lit comme un aplat, ce que la doctrine
            interdit explicitement (« jamais un aplat »). */}
        <div className="rivala-aurora" aria-hidden />
        <div className="rivala-weave" aria-hidden />
        <div className="rivala-grain" aria-hidden />
        {children}
      </body>
    </html>
  );
}
