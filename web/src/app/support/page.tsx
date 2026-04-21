import Link from 'next/link';
import type { ReactNode } from 'react';

export const metadata = {
  title: 'Support - Rivala',
  description:
    'Centre de support Rivala pour l onboarding, les achats de coins virtuels, les tipsters et les signalements.',
};

export default function SupportPage() {
  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-4xl px-6 py-16">
        <Link href="/" className="mb-12 block font-display text-h3 font-bold text-primary">
          ← RIVALA
        </Link>

        <div className="mb-12 flex flex-col gap-4">
          <p className="font-mono text-micro uppercase tracking-[0.24em] text-primary">
            Support Center
          </p>
          <h1 className="font-display text-h1 font-bold text-foreground">
            Support, account help and launch contacts.
          </h1>
          <p className="max-w-2xl font-body text-body leading-relaxed text-muted-foreground">
            Rivala support covers onboarding, virtual coin purchases, account recovery, tipster stands,
            moderation reports and launch feedback. Virtual coins only. No real money. 18+ only.
          </p>
        </div>

        <div className="grid gap-6 md:grid-cols-2">
          <SupportCard eyebrow="Account" title="Login, onboarding and profile recovery">
            <p>
              For sign-in issues, onboarding blockers, username changes or profile data corrections,
              contact{' '}
              <a className="text-primary transition-colors hover:text-accent" href="mailto:support@rivala.app">
                support@rivala.app
              </a>
              .
            </p>
          </SupportCard>

          <SupportCard eyebrow="Purchases" title="Virtual coin and badge purchase help">
            <p>
              Rivala uses virtual coins only. If an Apple or Google purchase does not appear in the app,
              include your store receipt, platform, device and Rivala username in your message.
            </p>
          </SupportCard>

          <SupportCard eyebrow="Safety" title="Reports, moderation and stands">
            <p>
              To report abusive messages, misleading tipster content or stand policy violations, contact{' '}
              <a className="text-primary transition-colors hover:text-accent" href="mailto:safety@rivala.app">
                safety@rivala.app
              </a>
              . Stand promotions are limited to Telegram, X, WhatsApp and Instagram only.
            </p>
          </SupportCard>

          <SupportCard eyebrow="Launch" title="RC1 beta feedback">
            <p>
              For launch feedback, include the screen visited, device model, locale, network condition,
              number of taps required and, when possible, a screenshot or short recording.
            </p>
          </SupportCard>
        </div>

        <div className="mt-12 rounded-3xl border border-white/5 bg-surface-2 p-8">
          <h2 className="mb-4 font-display text-h3 font-bold text-foreground">
            What to include in a support request
          </h2>
          <ul className="grid gap-3 font-body text-body text-muted-foreground md:grid-cols-2">
            <li>Rivala username and account email</li>
            <li>Device model and OS version</li>
            <li>Exact screen or route where the issue happened</li>
            <li>Whether you were on Wi-Fi, 5G, 4G or poor network</li>
            <li>Store receipt for virtual coin purchase issues</li>
            <li>Screenshot or video when the issue is visual</li>
          </ul>
        </div>

        <div className="mt-10 rounded-3xl border border-primary/20 bg-primary/10 p-8">
          <h2 className="mb-3 font-display text-h3 font-bold text-foreground">
            Compliance reminder
          </h2>
          <p className="font-body text-body leading-relaxed text-muted-foreground">
            Rivala is a social football prediction experience based on virtual coins. It is not a betting
            product, does not allow cash-out, and does not link users to bookmaker destinations inside
            stand surfaces.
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
      <p className="mb-3 font-mono text-micro uppercase tracking-[0.24em] text-primary">{eyebrow}</p>
      <h2 className="mb-3 font-display text-h3 font-bold text-foreground">{title}</h2>
      <div className="font-body text-body leading-relaxed text-muted-foreground">{children}</div>
    </section>
  );
}
