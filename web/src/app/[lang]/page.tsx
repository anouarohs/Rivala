import { notFound } from 'next/navigation';

import HomeClient from './HomeClient';
import { getDictionary, isLocale } from '@/lib/i18n';

/// S120 — la page d'accueil devient un COMPOSANT SERVEUR.
///
/// Elle portait `"use client"` en première ligne. La documentation Next est
/// explicite sur ce que ça coûte : « Once a file is marked with
/// `"use client"`, **all of its imports and the components it directly
/// renders are included in the client bundle** ». Une vitrine quasi statique
/// partait donc entière au navigateur — framer-motion compris — et
/// s'hydratait intégralement, sur la page qui compte le plus.
///
/// Deux raisons de le corriger maintenant plutôt que plus tard :
///   1. Le dictionnaire se charge côté SERVEUR (`server-only`). Sans cette
///      frontière, la page ne peut pas être traduite du tout.
///   2. C'est l'anti-pattern n°1 relevé par la veille Next 2026, et il
///      coûte de l'INP sur la première impression.
///
/// L'interactivité (framer-motion, `useInView`, `useState`) vit dans
/// `HomeClient`, qui reçoit le dictionnaire déjà résolu.
export default async function HomePage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  return <HomeClient t={t} lang={params.lang} />;
}
