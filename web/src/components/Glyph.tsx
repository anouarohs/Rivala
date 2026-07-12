// v18.0.2 — Brand glyph icons (mono-stroke, currentColor, 24x24 viewBox).
// Replaces emoji literals (🔴 ⚡ 🏆) on the landing page. Lucide-inspired,
// matches the Flutter shared/primitives glyph library 1:1 so the brand
// language is identical across web + mobile.

import type { SVGProps } from "react";

const base: SVGProps<SVGSVGElement> = {
  viewBox: "0 0 24 24",
  fill: "none",
  stroke: "currentColor",
  strokeWidth: 1.8,
  strokeLinecap: "round",
  strokeLinejoin: "round",
  width: 24,
  height: 24,
};

export function GlyphLive(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="Live">
      <circle cx="12" cy="12" r="3" fill="currentColor" />
      <circle cx="12" cy="12" r="6" />
      <circle cx="12" cy="12" r="10" opacity="0.4" />
    </svg>
  );
}

export function GlyphCheck(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="Inclus">
      <path d="M4 12.5l5 5L20 6.5" />
    </svg>
  );
}

export function GlyphBolt(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="Predictions">
      <path d="M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z" />
    </svg>
  );
}

export function GlyphCoin(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="R-Coins">
      <circle cx="12" cy="12" r="9" />
      <circle cx="12" cy="12" r="5.5" opacity="0.5" />
      <path d="M10 9.5h2.2a1.6 1.6 0 0 1 0 3.2H10zM10 9.5V15M12.4 12.7 14 15" />
    </svg>
  );
}

export function GlyphFlame(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="Streak">
      <path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3 1.072-2.143 2.5-3.5 4.5-4.5-.5 2.5.5 4 2 5.5 1.5 1.5 2 3 2 4.5a5.5 5.5 0 1 1-11 0c0-1 .5-2.5 1-3.5z" />
    </svg>
  );
}

export function GlyphTrophy(props: SVGProps<SVGSVGElement>) {
  return (
    <svg {...base} {...props} role="img" aria-label="Tipsters">
      <path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6" />
      <path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18" />
      <path d="M4 22h16" />
      <path d="M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22" />
      <path d="M14 14.66V17c0 .55.47.98.97 1.21C16.15 18.75 17 20.24 17 22" />
      <path d="M18 2H6v7a6 6 0 0 0 12 0z" />
    </svg>
  );
}
