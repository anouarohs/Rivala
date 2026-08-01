import type { MetadataRoute } from "next";

const BASE = "https://rivala.app";

/// S120 — le plan de site listait des URL SANS langue (`/install`,
/// `/privacy`…). Toutes les pages vivent maintenant sous `/[lang]`, donc ces
/// URL n'existent plus telles quelles : le sitemap aurait pointé vers des
/// redirections, ce qu'un moteur traite au mieux comme du bruit.
///
/// Chaque chemin est désormais publié UNE FOIS PAR LANGUE, avec ses
/// `alternates` — c'est ce qui dit à un moteur que /en/install et
/// /ar/install sont la même page en deux langues, au lieu de deux pages qui
/// se cannibalisent.
const LOCALES = ["en", "fr", "ar"] as const;

type Entry = {
  path: string;
  changeFrequency: MetadataRoute.Sitemap[number]["changeFrequency"];
  priority: number;
};

const PATHS: Entry[] = [
  { path: "", changeFrequency: "weekly", priority: 1.0 },
  { path: "/leaderboard", changeFrequency: "hourly", priority: 0.9 },
  { path: "/install", changeFrequency: "monthly", priority: 0.8 },
  { path: "/boost", changeFrequency: "monthly", priority: 0.8 },
  // Pages de derby (sélection éditoriale)
  { path: "/derby/maroc-bresil", changeFrequency: "daily", priority: 0.9 },
  { path: "/derby/wydad-raja", changeFrequency: "daily", priority: 0.7 },
  { path: "/derby/psg-real", changeFrequency: "daily", priority: 0.7 },
  { path: "/derby/el-clasico", changeFrequency: "daily", priority: 0.7 },
  { path: "/privacy", changeFrequency: "yearly", priority: 0.4 },
  { path: "/terms", changeFrequency: "yearly", priority: 0.4 },
  { path: "/support", changeFrequency: "monthly", priority: 0.5 },
];

export default function sitemap(): MetadataRoute.Sitemap {
  const now = new Date();
  return PATHS.flatMap(({ path, changeFrequency, priority }) =>
    LOCALES.map((lang) => ({
      url: `${BASE}/${lang}${path}`,
      lastModified: now,
      changeFrequency,
      priority,
      alternates: {
        languages: Object.fromEntries(
          LOCALES.map((l) => [l, `${BASE}/${l}${path}`]),
        ),
      },
    })),
  );
}
