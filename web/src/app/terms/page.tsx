import Link from "next/link";
import type { ReactNode } from "react";

export const metadata = {
  title: "Conditions d utilisation - Rivala",
  description: "Les regles d utilisation de l application Rivala.",
};

export default function TermsPage() {
  return (
    <main className="min-h-screen bg-background text-foreground">
      <div className="mx-auto max-w-3xl px-6 py-16">
        <Link
          href="/"
          className="mb-12 block font-display text-h3 font-bold text-primary"
        >
          ← RIVALA
        </Link>

        <h1 className="mb-4 font-display text-h1 font-bold text-foreground">
          Conditions d utilisation
        </h1>
        <p className="mb-12 font-mono text-micro text-muted-foreground">
          Derniere mise a jour : 1er mai 2026
        </p>

        <div className="flex flex-col gap-10 font-body text-body leading-relaxed text-muted-foreground">
          <Section title="1. Acceptation">
            En utilisant Rivala, vous acceptez les presentes conditions. L
            application est reservee aux personnes agees de 18 ans et plus. Si
            vous n acceptez pas ces conditions, n utilisez pas le service.
          </Section>

          <Section title="2. Nature du service">
            <>
              Rivala est un reseau social de predictions footballistiques.
              <strong className="text-foreground">
                {" "}
                L application utilise exclusivement des coins virtuels. Aucun
                argent reel ne peut etre gagne.
              </strong>{" "}
              Les predictions sont ludiques, sociales et basees sur la
              competition entre utilisateurs.
            </>
          </Section>

          <Section title="3. Coins virtuels">
            <>
              <strong className="text-foreground">
                Les R-Coins sont des items virtuels gagnes ou achetes a l
                interieur de l application. Ils n ont aucune valeur monetaire
                reelle, ne peuvent pas etre echanges, transferes, vendus,
                retires ni convertis en argent reel ou en biens hors de l
                application, et seront perdus en cas de fermeture ou de cloture
                de compte (conformement a Apple App Store Review Guideline
                5.3.3).
              </strong>
              <ul className="mt-3 flex list-disc flex-col gap-2 pl-6">
                <li>N ont aucune valeur monetaire reelle</li>
                <li>Ne peuvent pas etre echanges contre de l argent</li>
                <li>Peuvent etre achetes via les stores Apple et Google</li>
                <li>
                  Sont attribues via les missions, predictions reussies et
                  mecaniques de jeu
                </li>
                <li>
                  Sont definitivement perdus en cas de suppression ou cloture du
                  compte
                </li>
              </ul>
            </>
          </Section>

          <Section title="4. Contenu utilisateur">
            En publiant du contenu, comme des messages ou des predictions
            partagees, vous accordez a Rivala une licence mondiale, non
            exclusive et gratuite d utilisation a des fins de service. Vous
            restez proprietaire de votre contenu. Tout contenu illegal, haineux,
            trompeur ou abusif peut entrainer la suspension du compte.
          </Section>

          <Section title="5. Stands tipsters">
            Les stands tipsters sont des espaces promotionnels payants
            permettant de mettre en avant des canaux sociaux personnels
            uniquement : Telegram, X, WhatsApp ou Instagram. Aucun lien vers des
            services de paris externes n est autorise. Les stands sont soumis a
            validation operateur.
          </Section>

          <Section title="6. Limitation de responsabilite">
            Rivala n est pas responsable des decisions prises sur la base des
            predictions publiees par les utilisateurs ou les tipsters. Le
            service reste informatif, social et ludique.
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
      <h2 className="mb-3 font-display text-h3 font-bold text-foreground">
        {title}
      </h2>
      <div className="text-muted-foreground">{children}</div>
    </div>
  );
}
