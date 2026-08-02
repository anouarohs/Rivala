import Link from 'next/link';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';

import { getDictionary, isLocale, localePath } from '@/lib/i18n';

/// S120 — la page de support passe aux trois langues.
///
/// Elle n'était pas en français, elle était en ANGLAIS en dur — un défaut
/// mineur selon la règle maison (l'anglais est la langue primaire), mais un
/// défaut quand même : un lecteur arabophone qui a un problème de paiement
/// tombait sur une page qu'il ne peut pas lire, sur la seule surface faite
/// pour l'aider. Ses métadonnées, elles, étaient en français.
///
/// Les adresses e-mail sont insérées via un jeton `{email}` plutôt qu'en
/// coupant la phrase autour du lien : l'ordre des mots autour d'un
/// complément ne se conserve pas d'une langue à l'autre.

export async function generateMetadata(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  return { title: `${t.support.title} - Rivala`, description: t.support.description };
}

/// Rend une phrase portant un jeton `{email}` en y insérant un `mailto:`.
function WithEmail({ template, email }: { template: string; email: string }) {
  const [before, after] = template.split('{email}');
  return (
    <p>
      {before}
      <a
        className="text-primary transition-colors hover:text-accent"
        href={`mailto:${email}`}
      >
        {email}
      </a>
      {after}
    </p>
  );
}

export default async function SupportPage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);

  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-4xl px-6 py-16">
        <Link
          href={localePath(params.lang, '/')}
          className="mb-12 block font-display text-h3 font-bold text-primary"
        >
          ← RIVALA
        </Link>

        <div className="mb-12 flex flex-col gap-4">
          <p className="font-mono text-micro uppercase tracking-[0.24em] text-primary">
            {t.support.centre}
          </p>
          <h1 className="font-display text-h1 font-bold text-foreground">
            {t.support.heading}
          </h1>
          <p className="max-w-2xl font-body text-body leading-relaxed text-muted-foreground">
            {t.support.intro}
          </p>
        </div>

        <div className="grid gap-6 md:grid-cols-2">
          <SupportCard
            eyebrow={t.support.accountEyebrow}
            title={t.support.accountTitle}
          >
            <WithEmail
              template={t.support.accountBody}
              email="support@rivala.app"
            />
          </SupportCard>

          <SupportCard
            eyebrow={t.support.purchasesEyebrow}
            title={t.support.purchasesTitle}
          >
            <p>{t.support.purchasesBody}</p>
          </SupportCard>

          <SupportCard
            eyebrow={t.support.safetyEyebrow}
            title={t.support.safetyTitle}
          >
            <WithEmail
              template={t.support.safetyBody}
              email="safety@rivala.app"
            />
          </SupportCard>

          <SupportCard
            eyebrow={t.support.launchEyebrow}
            title={t.support.launchTitle}
          >
            <p>{t.support.launchBody}</p>
          </SupportCard>
        </div>

        <div className="mt-12 rounded-3xl border border-white/5 bg-surface-2 p-8">
          <h2 className="mb-4 font-display text-h3 font-bold text-foreground">
            {t.support.includeTitle}
          </h2>
          <ul className="grid gap-3 font-body text-body text-muted-foreground md:grid-cols-2">
            <li>{t.support.includeUser}</li>
            <li>{t.support.includeDevice}</li>
            <li>{t.support.includeScreen}</li>
            <li>{t.support.includeNetwork}</li>
            <li>{t.support.includeReceipt}</li>
            <li>{t.support.includeShot}</li>
          </ul>
        </div>

        <div className="mt-10 rounded-3xl border border-primary/20 bg-primary/10 p-8">
          <h2 className="mb-3 font-display text-h3 font-bold text-foreground">
            {t.support.complianceTitle}
          </h2>
          <p className="font-body text-body leading-relaxed text-muted-foreground">
            {t.support.complianceBody}
          </p>
        </div>
      </div>
    </main>
  );
}

function SupportCard({
  eyebrow,
  title,
  children,
}: {
  eyebrow: string;
  title: string;
  children: ReactNode;
}) {
  return (
    <section className="rounded-3xl border border-white/5 bg-surface-2 p-7">
      <p className="mb-3 font-mono text-micro uppercase tracking-[0.24em] text-primary">
        {eyebrow}
      </p>
      <h2 className="mb-3 font-display text-h3 font-bold text-foreground">
        {title}
      </h2>
      <div className="font-body text-body leading-relaxed text-muted-foreground">
        {children}
      </div>
    </section>
  );
}
