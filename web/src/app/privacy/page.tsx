import Link from 'next/link';
import type { ReactNode } from 'react';

export const metadata = {
  title: 'Politique de Confidentialite - Rivala',
  description: 'Comment Rivala collecte, utilise et protege vos donnees personnelles.',
};

export default function PrivacyPage() {
  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-3xl px-6 py-16">
        <Link href="/" className="mb-12 block font-display text-h3 font-bold text-primary">
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          Politique de Confidentialite
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          Derniere mise a jour : 1er mai 2026
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title="1. Qui sommes-nous">
            Rivala est une application sociale de predictions footballistiques operee par Rivala SAS.
            Elle utilise exclusivement des coins virtuels. Aucun argent reel ne peut etre gagne ou perdu.
            L application est reservee aux personnes agees de 18 ans et plus.
          </Section>

          <Section title="2. Donnees collectees">
            <ul className="mt-2 flex list-disc flex-col gap-2 pl-6">
              <li>Adresse e-mail pour l authentification par lien magique</li>
              <li>Nom d utilisateur, profil public et preferences</li>
              <li>Historique de predictions et statistiques de jeu</li>
              <li>Donnees d utilisation et performances de l application</li>
              <li>Preferences linguistiques, pays et club favori</li>
            </ul>
          </Section>

          <Section title="3. Utilisation des donnees">
            <>
              Vos donnees sont utilisees exclusivement pour :
              <ul className="mt-2 flex list-disc flex-col gap-2 pl-6">
                <li>Fournir et ameliorer les services de l application</li>
                <li>Calculer les classements, divisions et statistiques</li>
                <li>Envoyer des notifications si vous y avez consenti</li>
                <li>Prevenir la fraude, le spam et les abus</li>
              </ul>
              Vos donnees ne sont jamais vendues a des tiers.
            </>
          </Section>

          <Section title="4. Coins virtuels">
            Les coins Rivala sont des monnaies virtuelles sans valeur monetaire reelle.
            Ils ne peuvent pas etre echanges contre de l argent, des biens ou des services reels.
            Les achats in-app de coins sont definitifs conformement aux conditions d Apple et Google.
          </Section>

          <Section title="5. Conservation des donnees">
            Vos donnees de compte sont conservees tant que votre compte est actif.
            Vous pouvez demander la suppression de votre compte via les parametres de l application
            ou en nous contactant a privacy@rivala.app.
          </Section>

          <Section title="6. Vos droits (RGPD)">
            Si vous residez dans l Union europeenne, vous beneficiez notamment des droits
            d acces, de rectification, d effacement, de portabilite et d opposition au traitement.
            Contactez-nous a privacy@rivala.app pour exercer ces droits.
          </Section>

          <Section title="7. Contact">
            Pour toute question relative a la confidentialite : privacy@rivala.app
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
