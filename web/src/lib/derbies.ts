// v18.3.36 — Curated derby slug map, shared by /derby/[slug]/page.tsx and
// its OG image (previously duplicated knowledge: the OG card uppercased the
// raw slug instead of using the real title). Add new derbies here.
//
// S120 — `title` et `subtitle` etaient des LITTERAUX FRANCAIS. Ils
// alimentent trois surfaces indexables : la page derby, ses metadonnees et
// sa carte OpenGraph — donc le partage WhatsApp d'un « PSG × Real » sortait
// « Choc des geants » pour un anglophone. Ce sont maintenant des CLES du
// dictionnaire, resolues avec la langue de la page.
import type { Dictionary } from './i18n';

type DerbyStrings = Dictionary['derbies'];

export type DerbyMeta = {
  titleKey: keyof DerbyStrings;
  subtitleKey: keyof DerbyStrings;
  home: string;
  away: string;
  /** ISO 3166-1 alpha-2 codes rendered via <Flag> (real SVG — S92). */
  flagHome?: string;
  flagAway?: string;
};

export const DERBY_SLUGS: Record<string, DerbyMeta> = {
  'maroc-bresil': {
    titleKey: 'moroccoBrazilTitle',
    subtitleKey: 'moroccoBrazilSubtitle',
    home: 'Morocco',
    away: 'Brazil',
    flagHome: 'ma',
    flagAway: 'br',
  },
  'wydad-raja': {
    titleKey: 'wydadRajaTitle',
    subtitleKey: 'wydadRajaSubtitle',
    home: 'Wydad',
    away: 'Raja',
  },
  'psg-real': {
    titleKey: 'psgRealTitle',
    subtitleKey: 'psgRealSubtitle',
    home: 'Paris SG',
    away: 'Real Madrid',
  },
  'el-clasico': {
    titleKey: 'elClasicoTitle',
    subtitleKey: 'elClasicoSubtitle',
    home: 'Real Madrid',
    away: 'FC Barcelona',
  },
};
