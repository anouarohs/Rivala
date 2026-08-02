/// S120 — la partie CLIENT-COMPATIBLE de l'i18n.
///
/// Pourquoi ce fichier est séparé de `i18n.ts`
/// -------------------------------------------
/// `i18n.ts` commence par `import 'server-only'` — à raison : les
/// dictionnaires ne doivent pas partir dans le bundle client, c'est tout
/// l'intérêt de les charger côté serveur. Mais `localePath()` y vivait
/// aussi, donc **aucun composant client ne pouvait l'appeler** : l'importer
/// aurait cassé le build.
///
/// Conséquence observée, pas supposée : le pied de page de la home pointait
/// sur `/privacy`, `/terms`, `/support` — sans langue. Un anglophone qui
/// cliquait « Privacy policy » repartait au middleware, qui redevine la
/// langue depuis `Accept-Language`. Le choix explicite de l'utilisateur
/// était perdu au premier clic, et un lecteur arabe repassait en LTR.
///
/// Ces constantes n'ont aucun coût de bundle (trois chaînes et deux
/// fonctions pures) et servent des deux côtés de la frontière.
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

/// Préfixe un chemin interne de la langue courante.
///
/// Sans ça, un lien `/install` renverrait un anglophone sur la version par
/// défaut et lui ferait perdre sa langue au premier clic.
export function localePath(locale: Locale, path: string): string {
  if (path === '/') return `/${locale}`;
  return `/${locale}${path.startsWith('/') ? path : `/${path}`}`;
}
