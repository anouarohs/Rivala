import { notFound } from 'next/navigation';

import BoostClient from './BoostClient';
import { getDictionary, isLocale } from '@/lib/i18n';

/// S120 — enveloppe serveur de la page de reservation de stand.
///
/// C'est la seule surface B2B de la vitrine : celle ou un tipster paie. Elle
/// etait entierement en francais et `"use client"` en racine, alors que les
/// tipsters vises sont MENA + francophones — donc une partie lit l'arabe et
/// une partie l'anglais. Le dictionnaire est `server-only`, d'ou la
/// frontiere ; tout l'interactif (Supabase, Stripe, formulaire) reste client.
export default async function BoostPage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);

  return <BoostClient t={t} lang={params.lang} />;
}
