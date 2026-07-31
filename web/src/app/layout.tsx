import type { Metadata, Viewport } from "next";
import {
  Archivo,
  Inter,
  JetBrains_Mono,
  Space_Grotesk,
} from "next/font/google";

import "../styles/globals.css";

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

export const metadata: Metadata = {
  title: "Rivala - Le foot, en live, entre rivaux",
  description:
    "Le réseau social foot où les rivaux se mesurent. Prédictions, scores en direct, chat et marketplace tipsters.",
  keywords: [
    "football",
    "soccer",
    "predictions",
    "live scores",
    "tipsters",
    "MENA",
  ],
  metadataBase: new URL("https://rivala.app"),
  openGraph: {
    title: "Rivala - Le foot, en live, entre rivaux",
    description:
      "Prédictions sociales, scores en direct, chat football et marketplace tipsters. Coins virtuels uniquement.",
    url: "https://rivala.app",
    siteName: "Rivala",
    locale: "fr_FR",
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
    title: "Rivala - Le foot, en live, entre rivaux",
    description:
      "Prédictions sociales, scores en direct, chat football et marketplace tipsters.",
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
  robots: {
    index: true,
    follow: true,
  },
};

export const viewport: Viewport = {
  themeColor: "#050E12",
  colorScheme: "dark",
  width: "device-width",
  initialScale: 1,
  maximumScale: 5,
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="fr" className="dark">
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
