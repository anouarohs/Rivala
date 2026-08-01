import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

/// S120 — aiguillage de langue.
///
/// Toutes les pages vivent désormais sous `/[lang]`. Une URL sans langue
/// (`/`, `/install`, un vieux lien partagé) doit donc être redirigée, sinon
/// elle tombe en 404 — et casserait tous les liens déjà dans la nature.
///
/// La langue est devinée depuis `Accept-Language`, l'en-tête que le
/// navigateur envoie déjà. Pas de bannière « choisissez votre langue » : un
/// visiteur qui arrive sur une vitrine ne devrait pas avoir à répondre à une
/// question avant de voir le produit.
///
/// Le repli est l'ANGLAIS, pas le français — c'est la langue primaire du
/// produit. Le site était `lang="fr"` en dur, ce qui inversait exactement
/// cette règle.
const locales = ['en', 'fr', 'ar'] as const;
const defaultLocale = 'en';

/// Ce que le middleware ne doit jamais toucher : les assets, les routes
/// d'API, et les fichiers servis à la racine (favicon, manifest, robots…).
/// Les rediriger casserait le rendu ou l'indexation.
const PASSTHROUGH = /^\/(?:api|_next|.*\..*)/;

function pickLocale(header: string | null): string {
  if (!header) return defaultLocale;
  // `fr-FR;q=0.9, en;q=0.8` → on lit dans l'ordre de préférence déclaré et
  // on s'arrête à la première langue qu'on parle. Le `q` est déjà trié par
  // les navigateurs dans l'immense majorité des cas ; on ne réimplémente pas
  // la négociation complète pour trois locales.
  for (const part of header.split(',')) {
    const tag = part.split(';')[0].trim().toLowerCase();
    const base = tag.split('-')[0];
    const hit = locales.find((l) => l === base);
    if (hit) return hit;
  }
  return defaultLocale;
}

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;

  if (PASSTHROUGH.test(pathname)) return NextResponse.next();

  const hasLocale = locales.some(
    (l) => pathname === `/${l}` || pathname.startsWith(`/${l}/`),
  );
  if (hasLocale) return NextResponse.next();

  const locale = pickLocale(request.headers.get('accept-language'));
  const url = request.nextUrl.clone();
  url.pathname = pathname === '/' ? `/${locale}` : `/${locale}${pathname}`;
  // 307 et non 308 : la langue devinée peut changer d'un visiteur à l'autre
  // pour la même URL. Une redirection permanente serait mise en cache par le
  // navigateur et figerait la première langue devinée pour toujours.
  return NextResponse.redirect(url, 307);
}

export const config = {
  matcher: ['/((?!api|_next/static|_next/image|favicon.ico).*)'],
};
