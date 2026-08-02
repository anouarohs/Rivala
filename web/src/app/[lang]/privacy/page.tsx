import Link from 'next/link';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';

import { getDictionary, isLocale, localePath } from '@/lib/i18n';

/// S120 — la politique de confidentialité passe aux trois langues.
///
/// Elle était intégralement en français **et sans accents** (« Politique de
/// Confidentialite », « Derniere mise a jour ») — un texte que les deux
/// stores exigent, écrit dans une seule langue et mal orthographié dans
/// celle-là. Un lecteur anglophone ou arabophone n'avait aucun moyen de
/// savoir ce qui est fait de ses données.
///
/// Neuf clés `privacy.*` étaient déjà semées dans les dictionnaires et
/// n'étaient lues par personne : le piège maison « un asset livré n'est pas
/// un asset monté », pour la quatrième fois. Le reste du texte a été
/// traduit et les accents restaurés côté français.

export async function generateMetadata(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  return { title: `${t.privacy.title} - Rivala`, description: t.privacy.description };
}

export default async function PrivacyPage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);

  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-3xl px-6 py-16">
        {/* `localePath` et non `/` : le lien de retour renvoyait à la racine,
            donc au middleware, qui redevine la langue depuis l'en-tête du
            navigateur. Un lecteur arabe repartait en anglais. */}
        <Link
          href={localePath(params.lang, '/')}
          className="mb-12 block font-display text-h3 font-bold text-primary"
        >
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          {t.privacy.title}
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          {t.common.lastUpdated}
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title={t.privacy.whoTitle}>{t.privacy.whoBody}</Section>

          <Section title={t.privacy.collectedTitle}>
            <ul className="mt-2 flex list-disc flex-col gap-2 ps-6">
              <li>{t.privacy.emailAuth}</li>
              <li>{t.privacy.collectedProfile}</li>
              <li>{t.privacy.collectedHistory}</li>
              <li>{t.privacy.collectedUsage}</li>
              <li>{t.privacy.collectedPrefs}</li>
            </ul>
          </Section>

          <Section title={t.privacy.useTitle}>
            <>
              {t.privacy.useIntro}
              <ul className="mt-2 flex list-disc flex-col gap-2 ps-6">
                <li>{t.privacy.useProvide}</li>
                <li>{t.privacy.useRankings}</li>
                <li>{t.privacy.useNotify}</li>
                <li>{t.privacy.usePrevent}</li>
              </ul>
              {t.privacy.useNeverSold}
            </>
          </Section>

          <Section title={t.privacy.coinsTitle}>{t.privacy.coinsBody}</Section>

          <Section title={t.privacy.retentionTitle}>
            {t.privacy.retentionBody}
          </Section>

          <Section title={t.privacy.rightsTitle}>{t.privacy.rightsBody}</Section>

          <Section title={t.privacy.contactTitle}>
            {t.privacy.contactBody}
          </Section>
        </div>
      </div>
    </main>
  );
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div>
      <h2 className="mb-3 font-display text-h3 font-bold text-foreground">
        {title}
      </h2>
      <div className="text-muted-foreground">{children}</div>
    </div>
  );
}
