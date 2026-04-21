import Link from 'next/link';
import type { ReactNode } from 'react';

export const metadata = {
  title: "Conditions d'utilisation - Rivala",
  description: "Les règles d'utilisation de l'application Rivala.",
};

export default function TermsPage() {
  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-3xl px-6 py-16">
        <Link href="/" className="mb-12 block font-display text-h3 font-bold text-primary">
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          Conditions d&apos;utilisation
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          Dernière mise à jour : 1er mai 2026
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title="1. Acceptation">
            En utilisant Rivala, vous acceptez les présentes conditions.
            L&apos;application est réservée aux personnes âgées de 18 ans et plus.
            Si vous n&apos;acceptez pas ces conditions, n&apos;utilisez pas le service.
          </Section>

          <Section title="2. Nature du service">
            <>
              Rivala est un réseau social de prédictions footballistiques.
              <strong className="text-foreground">
                {' '}L&apos;application utilise exclusivement des coins virtuels.
                Aucun argent réel ne peut être gagné.
              </strong>
              {' '}Les prédictions sont ludiques, sociales et basées sur la compétition entre utilisateurs.
            </>
          </Section>

          <Section title="3. Coins virtuels">
            <>
              Les coins Rivala :
              <ul className="mt-2 flex list-disc flex-col gap-2 pl-6">
                <li>N&apos;ont aucune valeur monétaire réelle</li>
                <li>Ne peuvent pas être échangés contre de l&apos;argent</li>
                <li>Peuvent être achetés via les stores Apple et Google</li>
                <li>Sont attribués via les missions, prédictions réussies et mécaniques de jeu</li>
              </ul>
            </>
          </Section>

          <Section title="4. Contenu utilisateur">
            En publiant du contenu, comme des messages ou des prédictions partagées,
            vous accordez à Rivala une licence mondiale, non exclusive et gratuite
            d&apos;utilisation à des fins de service. Vous restez propriétaire de votre contenu.
            Tout contenu illégal, haineux, trompeur ou abusif peut entraîner la suspension du compte.
          </Section>

          <Section title="5. Stands tipsters">
            Les stands tipsters sont des espaces promotionnels payants permettant de mettre en avant
            des canaux sociaux personnels uniquement: Telegram, X, WhatsApp ou Instagram.
            Aucun lien vers des services de paris externes n&apos;est autorisé.
            Les stands sont soumis à validation opérateur.
          </Section>

          <Section title="6. Limitation de responsabilité">
            Rivala n&apos;est pas responsable des décisions prises sur la base des prédictions publiées
            par les utilisateurs ou les tipsters. Le service reste informatif, social et ludique.
          </Section>

          <Section title="7. Contact">
            Pour toute question juridique : legal@rivala.app
          </Section>
        </div>
      </div>
    </main>
  );
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div>
      <h2 className="mb-3 font-display text-h3 font-bold text-foreground">{title}</h2>
      <div className="text-muted-foreground">{children}</div>
    </div>
  );
}
