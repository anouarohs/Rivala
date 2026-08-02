import { notFound } from 'next/navigation';

import ReferralClient from './ReferralClient';
import { getDictionary, isLocale } from '@/lib/i18n';

/// S120 — enveloppe serveur de la page de parrainage.
///
/// Le fichier portait `"use client"` en première ligne et tout son texte en
/// français. C'est pourtant la page d'atterrissage d'une invitation : la
/// toute première chose qu'un filleul voit de Rivala, souvent depuis un lien
/// WhatsApp. Le dictionnaire est `server-only`, donc la traduction imposait
/// cette frontière — l'interactivité (localStorage + redirection selon l'UA)
/// vit dans `ReferralClient`.

export default async function ReferralLandingPage(
  props: {
    params: Promise<{ lang: string; code: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const code = (params.code ?? '').toUpperCase();

  return <ReferralClient code={code} t={t} />;
}
