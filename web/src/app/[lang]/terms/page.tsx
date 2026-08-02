import Link from 'next/link';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';

import { getDictionary, isLocale, localePath } from '@/lib/i18n';

/// S120 — les conditions d'utilisation passent aux trois langues.
///
/// Même défaut que la politique de confidentialité : français seul, sans
/// accents. Le paragraphe le plus important du fichier est celui qui cite
/// **Apple App Store Review Guideline 5.3.3** — c'est lui qui établit que
/// les R-Coins ne se convertissent pas en argent. Il n'existait qu'en
/// français : ni un relecteur Apple, ni un lecteur arabophone ne pouvait
/// le lire.

export async function generateMetadata(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  return { title: `${t.terms.title} - Rivala`, description: t.terms.description };
}

export default async function TermsPage(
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
        <Link
          href={localePath(params.lang, '/')}
          className="mb-12 block font-display text-h3 font-bold text-primary"
        >
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          {t.terms.title}
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          {t.common.lastUpdated}
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title={t.terms.acceptanceTitle}>
            {t.terms.acceptanceBody}
          </Section>

          <Section title={t.terms.natureTitle}>
            <>
              {t.terms.natureIntro}{' '}
              <strong className="text-foreground">{t.terms.natureStrong}</strong>{' '}
              {t.terms.natureOutro}
            </>
          </Section>

          <Section title={t.terms.coinsTitle}>
            <>
              <strong className="text-foreground">{t.terms.coinsStrong}</strong>
              {/* `ps-6` et non `pl-6` : une propriété logique suit la
                  direction du document, donc les puces s'indentent à droite
                  en arabe. `pl-` les aurait laissées à gauche. */}
              <ul className="mt-3 flex list-disc flex-col gap-2 ps-6">
                <li>{t.terms.coinsNoValue}</li>
                <li>{t.terms.coinsNoExchange}</li>
                <li>{t.terms.storePurchase}</li>
                <li>{t.terms.coinsAwarded}</li>
                <li>{t.terms.coinsLost}</li>
              </ul>
            </>
          </Section>

          <Section title={t.terms.contentTitle}>{t.terms.contentBody}</Section>

          <Section title={t.terms.standsTitle}>{t.terms.standsBody}</Section>

          <Section title={t.terms.liabilityTitle}>
            {t.terms.liabilityBody}
          </Section>

          <Section title={t.terms.contactTitle}>{t.terms.contactBody}</Section>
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
