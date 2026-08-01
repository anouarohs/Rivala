import 'server-only';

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
export const locales = ['en', 'fr', 'ar'] as const;
export type Locale = (typeof locales)[number];

/// L'anglais d'abord — c'est la langue primaire, pas un repli.
export const defaultLocale: Locale = 'en';

export function isLocale(value: string): value is Locale {
  return (locales as readonly string[]).includes(value);
}

/// L'arabe se lit de droite à gauche. Le reste du layout suit via `dir`.
export function isRtl(locale: Locale): boolean {
  return locale === 'ar';
}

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

/// Préfixe un chemin interne de la langue courante.
///
/// Sans ça, un lien `/install` renverrait un anglophone sur la version par
/// défaut et lui ferait perdre sa langue au premier clic.
export function localePath(locale: Locale, path: string): string {
  if (path === '/') return `/${locale}`;
  return `/${locale}${path.startsWith('/') ? path : `/${path}`}`;
}
