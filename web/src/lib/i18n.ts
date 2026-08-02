import 'server-only';

import type { Locale } from './locale';

/// S120 — l'i18n de la web compagnon.
///
/// Elle n'en avait AUCUNE : `<html lang="fr">` en dur et 56 chaînes
/// françaises dans le JSX, alors que **l'anglais est la langue primaire du
/// produit** et que ce site est le PREMIER CONTACT d'un utilisateur qui n'a
/// pas encore l'app. L'app mobile porte 1246 clés × 3 locales ; la vitrine
/// était monolingue.
///
/// ## Pourquoi un segment d'URL et pas un cookie
/// Un cookie aurait été plus rapide à poser, mais il rend les pages
/// dynamiques (le rendu dépend de la requête), casse la mise en cache CDN
/// des 10 pages statiques, et surtout ne donne **aucune URL par langue** :
/// pas de `hreflang`, donc pas d'indexation par langue. Sur une vitrine dont
/// tout le travail est d'être trouvée, c'est le sujet.
///
/// Le segment `[lang]` est le motif documenté par Next : une URL par langue,
/// génération statique pour chacune, et `hreflang` gratuit.
///
/// ## Ce fichier est `server-only`, et c'est voulu
/// Les dictionnaires ne partent jamais dans le bundle client. Les helpers
/// qui doivent servir DES DEUX CÔTÉS (`localePath`, `isRtl`, la liste des
/// langues) vivent donc dans `./locale`, sans la barrière — ils y sont
/// réexportés ci-dessous pour que le code serveur garde un seul import.
export {
  locales,
  defaultLocale,
  isLocale,
  isRtl,
  localePath,
} from './locale';
export type { Locale } from './locale';

/// Les imports sont des fonctions, donc chargés à la demande : une page en
/// anglais n'embarque jamais le dictionnaire arabe.
const dictionaries = {
  en: () => import('@/dictionaries/en.json').then((m) => m.default),
  fr: () => import('@/dictionaries/fr.json').then((m) => m.default),
  ar: () => import('@/dictionaries/ar.json').then((m) => m.default),
} as const;

export type Dictionary = Awaited<ReturnType<(typeof dictionaries)['en']>>;

export async function getDictionary(locale: Locale): Promise<Dictionary> {
  return dictionaries[locale]();
}
