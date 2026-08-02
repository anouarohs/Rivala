import { notFound } from 'next/navigation';

import InstallClient from './InstallClient';
import { getDictionary, isLocale } from '@/lib/i18n';

/// S120 — enveloppe serveur.
///
/// Le dictionnaire est `server-only` : une page cliente ne peut pas le
/// charger. On sépare donc ce qui doit rester interactif (détection d'UA,
/// redirection vers le bon store) de ce qui ne l'est pas. C'est aussi ce
/// que recommande la doc Next : `"use client"` le plus bas possible dans
/// l'arbre, jamais sur la page entière.
export default async function InstallPage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  return <InstallClient t={t} />;
}
