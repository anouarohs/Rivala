import Link from 'next/link';
import type { ReactNode } from 'react';

export const metadata = {
  title: 'Politique de Confidentialité - Rivala',
  description: 'Comment Rivala collecte, utilise et protège vos données personnelles.',
};

export default function PrivacyPage() {
  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-3xl px-6 py-16">
        <Link href="/" className="mb-12 block font-display text-h3 font-bold text-primary">
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          Politique de Confidentialité
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          Dernière mise à jour : 1er mai 2026
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title="1. Qui sommes-nous">
            Rivala est une application sociale de prédictions footballistiques opérée par Rivala SAS.
            Elle utilise exclusivement des coins virtuels. Aucun argent réel ne peut être gagné ou perdu.
            L&apos;application est réservée aux personnes âgées de 18 ans et plus.
          </Section>

          <Section title="2. Données collectées">
            <ul className="mt-2 flex list-disc flex-col gap-2 pl-6">
              <li>Adresse e-mail pour l&apos;authentification par lien magique</li>
              <li>Nom d&apos;utilisateur, profil public et préférences</li>
              <li>Historique de prédictions et statistiques de jeu</li>
              <li>Données d&apos;utilisation et performances de l&apos;application</li>
              <li>Préférences linguistiques, pays et club favori</li>
            </ul>
          </Section>

          <Section title="3. Utilisation des données">
            <>
              Vos données sont utilisées exclusivement pour :
              <ul className="mt-2 flex list-disc flex-col gap-2 pl-6">
                <li>Fournir et améliorer les services de l&apos;application</li>
                <li>Calculer les classements, divisions et statistiques</li>
                <li>Envoyer des notifications si vous y avez consenti</li>
                <li>Prévenir la fraude, le spam et les abus</li>
              </ul>
              Vos données ne sont jamais vendues à des tiers.
            </>
          </Section>

          <Section title="4. Coins virtuels">
            Les coins Rivala sont des monnaies virtuelles sans valeur monétaire réelle.
            Ils ne peuvent pas être échangés contre de l&apos;argent, des biens ou des services réels.
            Les achats in-app de coins sont définitifs conformément aux conditions d&apos;Apple et Google.
          </Section>

          <Section title="5. Conservation des données">
            Vos données de compte sont conservées tant que votre compte est actif.
            Vous pouvez demander la suppression de votre compte via les paramètres de l&apos;application
            ou en nous contactant à privacy@rivala.app.
          </Section>

          <Section title="6. Vos droits (RGPD)">
            Si vous résidez dans l&apos;Union européenne, vous bénéficiez notamment des droits
            d&apos;accès, de rectification, d&apos;effacement, de portabilité et d&apos;opposition au traitement.
            Contactez-nous à privacy@rivala.app pour exercer ces droits.
          </Section>

          <Section title="7. Contact">
            Pour toute question relative à la confidentialité : privacy@rivala.app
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
