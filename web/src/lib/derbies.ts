// v18.3.36 — Curated derby slug map, shared by /derby/[slug]/page.tsx and
// its OG image (previously duplicated knowledge: the OG card uppercased the
// raw slug instead of using the real title). Add new derbies here.

export type DerbyMeta = {
  title: string;
  subtitle: string;
  home: string;
  away: string;
  /** ISO 3166-1 alpha-2 codes rendered via <Flag> (real SVG — S92). */
  flagHome?: string;
  flagAway?: string;
};

export const DERBY_SLUGS: Record<string, DerbyMeta> = {
  "maroc-bresil": {
    title: "MAROC × BRÉSIL",
    subtitle: "L'affiche internationale",
    home: "Morocco",
    away: "Brazil",
    flagHome: "ma",
    flagAway: "br",
  },
  "wydad-raja": {
    title: "WYDAD × RAJA",
    subtitle: "Le derby de Casablanca",
    home: "Wydad",
    away: "Raja",
  },
  "psg-real": {
    title: "PSG × REAL MADRID",
    subtitle: "Champions League · Choc des géants",
    home: "Paris SG",
    away: "Real Madrid",
  },
  "el-clasico": {
    title: "EL CLÁSICO",
    subtitle: "Real Madrid × FC Barcelona",
    home: "Real Madrid",
    away: "FC Barcelona",
  },
};
