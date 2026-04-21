import type { Metadata } from "next";
import { Inter, JetBrains_Mono, Space_Grotesk } from "next/font/google";

import "../styles/globals.css";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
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
    "Le reseau social foot ou les rivaux se mesurent. Predictions, live scores, chat et marketplace tipsters.",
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
      "Predictions sociales, scores en direct, chat football et marketplace tipsters. Coins virtuels uniquement.",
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
      "Predictions sociales, scores en direct, chat football et marketplace tipsters.",
    images: ["/og-image.png"],
    site: "@rivalapp",
  },
  icons: {
    icon: "/favicon.ico",
    apple: "/apple-touch-icon.png",
  },
  robots: {
    index: true,
    follow: true,
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="fr" className="dark">
      <body
        className={`${inter.variable} ${spaceGrotesk.variable} ${jetbrainsMono.variable} font-body bg-background text-foreground antialiased`}
      >
        {children}
      </body>
    </html>
  );
}
