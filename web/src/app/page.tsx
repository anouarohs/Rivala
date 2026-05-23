"use client";

import Link from "next/link";
import { motion, useInView } from "framer-motion";
import { useRef, type ReactNode } from "react";

import { Flag } from "@/components/Flag";
import { GlyphBolt, GlyphLive, GlyphTrophy } from "@/components/Glyph";

const fadeUp = {
  hidden: { opacity: 0, y: 24 },
  visible: (delay = 0) => ({
    opacity: 1,
    y: 0,
    transition: { duration: 0.55, delay, ease: [0.22, 1, 0.36, 1] },
  }),
};

const scaleIn = {
  hidden: { opacity: 0, scale: 0.93 },
  visible: (delay = 0) => ({
    opacity: 1,
    scale: 1,
    transition: { duration: 0.5, delay, ease: [0.22, 1, 0.36, 1] },
  }),
};

function InViewWrapper({
  children,
  delay = 0,
  variant = "fade",
}: {
  children: ReactNode;
  delay?: number;
  variant?: "fade" | "scale";
}) {
  const ref = useRef<HTMLDivElement | null>(null);
  const inView = useInView(ref, { once: true, margin: "-80px" });

  return (
    <motion.div
      ref={ref}
      custom={delay}
      variants={variant === "scale" ? scaleIn : fadeUp}
      initial="hidden"
      animate={inView ? "visible" : "hidden"}
    >
      {children}
    </motion.div>
  );
}

function FieldPattern() {
  return (
    <svg
      className="absolute inset-0 h-full w-full"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
    >
      <defs>
        <pattern id="hex" width="56" height="48" patternUnits="userSpaceOnUse">
          <polygon
            points="28,4 52,18 52,42 28,56 4,42 4,18"
            fill="none"
            stroke="rgba(20,231,184,0.035)"
            strokeWidth="1"
          />
        </pattern>
      </defs>
      <rect width="100%" height="100%" fill="url(#hex)" />
    </svg>
  );
}

function StatPill({ value, label }: { value: string; label: string }) {
  return (
    <div className="flex flex-col items-center px-4 py-4 md:px-6">
      <span className="font-mono text-2xl font-bold leading-none text-primary md:text-3xl">
        {value}
      </span>
      <span className="mt-1 text-center font-body text-micro text-muted-foreground md:text-sm">
        {label}
      </span>
    </div>
  );
}

function FeatureCard({
  icon,
  title,
  body,
  accent,
  badge,
}: {
  icon: ReactNode;
  title: string;
  body: string;
  accent: string;
  badge?: string;
}) {
  return (
    <motion.div
      whileHover={{ y: -4, borderColor: "rgba(20,231,184,0.3)" }}
      transition={{ duration: 0.2 }}
      className="relative flex h-full flex-col gap-4 overflow-hidden rounded-2xl border border-white/5 bg-surface-2 p-7"
    >
      <div
        className="absolute bottom-6 left-0 top-6 w-[3px] rounded-r-full"
        style={{ background: accent }}
      />
      <div className="flex items-center gap-3">
        <div
          className="flex h-10 w-10 items-center justify-center rounded-xl"
          style={{ background: `${accent}1A`, color: accent }}
        >
          {icon}
        </div>
        <h3 className="font-display text-h3 font-bold text-foreground">
          {title}
        </h3>
      </div>
      <p className="font-body text-body leading-relaxed text-muted-foreground">
        {body}
      </p>
      {badge ? (
        <p className="self-start rounded border border-white/5 px-2 py-1 font-mono text-micro text-muted-foreground/60">
          {badge}
        </p>
      ) : null}
    </motion.div>
  );
}

function StoreButton({
  store,
  href,
}: {
  store: "apple" | "google";
  href: string;
}) {
  const isApple = store === "apple";
  const badge = isApple
    ? "/store/app-store-badge.svg"
    : "/store/google-play-badge.svg";
  const alt = isApple
    ? "Download Rivala on the App Store"
    : "Get Rivala on Google Play";

  return (
    <motion.a
      href={href}
      whileHover={{ scale: 1.03 }}
      whileTap={{ scale: 0.97 }}
      className="inline-flex transition-opacity hover:opacity-90"
      aria-label={alt}
    >
      {/* Branded SVG store badges (replaces 🍎 ▶ emojis from sprint v18.0.1).
          File assets shipped under web/public/store/, served as /store/...svg. */}
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        src={badge}
        alt={alt}
        width={180}
        height={60}
        className="h-[60px] w-auto"
      />
    </motion.a>
  );
}

export default function HomePage() {
  return (
    <main className="min-h-screen overflow-x-hidden bg-background text-foreground">
      <section className="relative flex min-h-screen flex-col justify-center overflow-hidden">
        <FieldPattern />

        <div
          className="absolute left-1/2 top-0 h-[400px] w-[700px] -translate-x-1/2 rounded-full opacity-[0.06]"
          style={{
            background: "radial-gradient(ellipse, #14E7B8 0%, transparent 70%)",
            filter: "blur(60px)",
          }}
        />

        <div className="relative z-10 mx-auto grid min-h-screen w-full max-w-6xl grid-cols-1 items-center gap-16 px-6 py-24 lg:grid-cols-[minmax(0,1fr)_420px]">
          <div className="flex flex-col gap-8">
            <motion.div
              initial={{ opacity: 0, y: 12 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5 }}
              className="self-start rounded-full border border-primary/20 bg-primary/10 px-4 py-2"
            >
              <div className="flex items-center gap-2">
                <span className="h-2 w-2 animate-pulse rounded-full bg-primary" />
                <span className="font-mono text-micro font-bold tracking-wider text-primary">
                  WC2026 READY
                </span>
              </div>
            </motion.div>

            <motion.h1
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{
                duration: 0.6,
                delay: 0.1,
                ease: [0.22, 1, 0.36, 1],
              }}
              className="font-display font-bold leading-[0.98] text-foreground"
              style={{ fontSize: "clamp(2.8rem, 6vw, 4.75rem)" }}
            >
              RIVALA
              <br />
              <span className="text-primary">Join</span>
              <br />
              the rivalry.
            </motion.h1>

            <motion.p
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ duration: 0.5, delay: 0.3 }}
              className="max-w-md font-body text-body-large leading-relaxed text-muted-foreground"
            >
              Scores en direct. Predictions sociales. Marketplace tipsters.
              Construit pour la Coupe du Monde 2026.
            </motion.p>

            <motion.div
              initial={{ opacity: 0, y: 12 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5, delay: 0.45 }}
              className="flex flex-wrap gap-3"
            >
              <StoreButton
                store="apple"
                href="https://apps.apple.com/app/rivala"
              />
              <StoreButton
                store="google"
                href="https://play.google.com/store/apps/details?id=com.rivala.app"
              />
            </motion.div>

            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ delay: 0.6 }}
              className="flex flex-col gap-2"
            >
              <a
                href="rivala://home"
                className="font-body text-caption text-muted-foreground transition-colors hover:text-primary"
              >
                Already have it? Open Rivala
              </a>
              <p className="font-body text-caption text-muted-foreground/50">
                Virtual coins only · No real money · 18+
              </p>
            </motion.div>
          </div>

          <InViewWrapper delay={0.2} variant="scale">
            <div className="relative hidden justify-center lg:flex">
              <div
                className="absolute inset-0 rounded-[40px] opacity-20"
                style={{
                  background:
                    "radial-gradient(ellipse, #14E7B8, transparent 70%)",
                  filter: "blur(40px)",
                  transform: "scale(1.3)",
                }}
              />
              <div className="relative h-[620px] w-[300px] overflow-hidden rounded-[40px] border border-white/10 bg-surface-2 shadow-2xl">
                <div className="absolute left-1/2 top-4 h-6 w-24 -translate-x-1/2 rounded-full bg-background" />
                <div className="flex h-full flex-col justify-between p-8">
                  <div className="pt-8">
                    <p className="font-display text-h3 font-bold text-primary">
                      RIVALA
                    </p>
                    <p className="mt-2 max-w-[180px] font-body text-caption leading-relaxed text-muted-foreground">
                      Home cockpit, live match hero, tipster rails and rivalry
                      chat.
                    </p>
                  </div>

                  <div className="space-y-4">
                    <div className="rounded-2xl border border-primary/20 bg-primary/10 p-4">
                      <div className="mb-2 flex items-center justify-between">
                        <span className="font-body text-micro uppercase tracking-[0.2em] text-primary">
                          Live now
                        </span>
                        <span className="font-mono text-caption font-bold text-warning">
                          78&apos;
                        </span>
                      </div>
                      <div className="flex items-end justify-between gap-3">
                        <div>
                          <p className="font-body text-micro text-muted-foreground">
                            Morocco
                          </p>
                          <p className="font-body text-micro text-muted-foreground">
                            Brazil
                          </p>
                        </div>
                        <p className="font-mono text-[2rem] font-bold leading-none text-foreground">
                          2-1
                        </p>
                      </div>
                    </div>

                    <div className="rounded-2xl border border-white/5 bg-surface-3 p-4">
                      <div className="mb-2 flex items-center justify-between">
                        <span className="font-body text-micro uppercase tracking-[0.2em] text-muted-foreground">
                          Tipster stand
                        </span>
                        <span className="rounded-full border border-warning/40 bg-warning/10 px-2 py-1 font-mono text-[10px] font-bold text-warning">
                          SPONSORED
                        </span>
                      </div>
                      <p className="font-display text-caption font-bold text-foreground">
                        Follow the best picks before kick-off
                      </p>
                      <p className="mt-2 font-body text-micro leading-relaxed text-muted-foreground">
                        Telegram, X and WhatsApp links exposed in one tap with
                        clear premium identity.
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </InViewWrapper>
        </div>
      </section>

      <section className="border-y border-white/5 bg-surface-2">
        <div className="mx-auto max-w-4xl px-6 py-8">
          <InViewWrapper>
            <div className="grid grid-cols-1 divide-y divide-white/5 md:grid-cols-3 md:divide-x md:divide-y-0">
              <StatPill value="48" label="equipes WC2026" />
              <StatPill value="104" label="matchs au programme" />
              <StatPill value="3" label="continents joues" />
            </div>
          </InViewWrapper>
        </div>
      </section>

      <section className="mx-auto max-w-6xl px-6 py-24">
        <InViewWrapper>
          <div className="mb-16 text-center">
            <h2 className="font-display text-h1 font-bold text-foreground">
              Tout le foot. Dans une seule arene.
            </h2>
            <p className="mx-auto mt-4 max-w-xl font-body text-body text-muted-foreground">
              La couche sociale que le football attendait.
            </p>
          </div>
        </InViewWrapper>

        <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
          <InViewWrapper delay={0}>
            <FeatureCard
              icon={<GlyphLive width={20} height={20} />}
              title="Scores en direct"
              body="Resultats, evenements, statistiques xG et commentaires match apres match, sans quitter l app."
              accent="#D93636"
            />
          </InViewWrapper>
          <InViewWrapper delay={0.1}>
            <FeatureCard
              icon={<GlyphBolt width={20} height={20} />}
              title="Predictions sociales"
              body="Pose ton pick avec des coins virtuels, grimpe dans les divisions et montre que tu connais vraiment le jeu."
              accent="#14E7B8"
              badge="Virtual coins only · No real money · 18+"
            />
          </InViewWrapper>
          <InViewWrapper delay={0.2}>
            <FeatureCard
              icon={<GlyphTrophy width={20} height={20} />}
              title="Marketplace tipsters"
              body="Decouvre les meilleurs pronostiqueurs verifies, suis leurs resultats et rejoins leurs communautes."
              accent="#F5A524"
            />
          </InViewWrapper>
        </div>
      </section>

      <section className="border-y border-white/5 bg-surface-3">
        <div className="mx-auto grid max-w-6xl grid-cols-1 gap-16 px-6 py-24 lg:grid-cols-2 lg:items-center">
          <InViewWrapper>
            <div className="flex flex-col gap-6">
              <h2 className="font-display text-h1 font-bold text-foreground">
                Tu as des abonnes.
                <br />
                <span className="text-primary">Fais-les compter.</span>
              </h2>
              <p className="font-body text-body leading-relaxed text-muted-foreground">
                Tes picks face a des milliers de fans par jour. Ton Telegram,
                ton X ou ton Instagram directement dans l app, sans polluer l
                experience avec des liens externes non cures.
              </p>
              <ul className="flex flex-col gap-3">
                {[
                  "Telegram, X, WhatsApp ou Instagram visibles en un tap",
                  "Badge VERIFIED TIPSTER sur le profil public",
                  "Impressions et clics traces pour chaque stand",
                  "Curatelle operateur pour garder une vitrine premium",
                ].map((item) => (
                  <li key={item} className="flex items-center gap-3">
                    <span className="text-lg text-primary">✓</span>
                    <span className="font-body text-caption text-muted-foreground">
                      {item}
                    </span>
                  </li>
                ))}
              </ul>
              <motion.a
                href="/boost"
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                className="self-start rounded-xl bg-primary px-6 py-3 font-display text-caption font-bold text-background transition-colors hover:bg-primary/90"
              >
                RESERVER UN STAND →
              </motion.a>
            </div>
          </InViewWrapper>

          <InViewWrapper delay={0.15} variant="scale">
            <div
              className="relative overflow-hidden rounded-2xl border bg-background p-8"
              style={{ borderColor: "rgba(212,175,55,0.3)" }}
            >
              <div
                className="absolute right-4 top-4 rounded-full px-3 py-1 font-mono text-xs font-bold"
                style={{
                  background: "rgba(212,175,55,0.15)",
                  color: "#D4AF37",
                  border: "1px solid rgba(212,175,55,0.3)",
                }}
              >
                B2B
              </div>
              <p className="mb-1 font-display text-h3 font-bold text-foreground">
                TIPSTER STAND
              </p>
              <p className="mb-6 font-mono text-4xl font-bold text-primary">
                From <span className="text-3xl">$49</span>
                <span className="font-body text-caption font-normal text-muted-foreground">
                  /month
                </span>
              </p>
              {[
                ["Stand Tipsters Feed", "$49/month"],
                ["Stand Chat Room Pin", "$79/month"],
                ["Stand Leaderboard", "$99/month"],
                ["Stand Homepage Hero", "$149/month"],
                ["WC2026 Package", "$299/month"],
              ].map(([label, price]) => (
                <div
                  key={label}
                  className="flex justify-between border-b border-white/5 py-2 last:border-0"
                >
                  <span className="font-body text-caption text-muted-foreground">
                    {label}
                  </span>
                  <span className="font-mono text-caption font-bold text-foreground">
                    {price}
                  </span>
                </div>
              ))}
              <p className="mt-4 font-body text-micro text-muted-foreground/50">
                Social links only · Curated by the operator
              </p>
            </div>
          </InViewWrapper>
        </div>
      </section>

      <section className="relative overflow-hidden py-24">
        <FieldPattern />
        <div
          className="absolute inset-0"
          style={{
            background:
              "radial-gradient(ellipse at center, rgba(20,231,184,0.05) 0%, transparent 70%)",
          }}
        />
        <div className="relative z-10 mx-auto max-w-4xl px-6 text-center">
          <InViewWrapper>
            <div className="flex flex-col items-center gap-8">
              <div className="rounded-full border border-primary/30 bg-primary/10 px-4 py-2">
                <span className="font-body text-caption font-semibold text-primary">
                  WC2026 READY
                </span>
              </div>
              <div className="flex items-center gap-3">
                <Flag code="ma" size={56} alt="Maroc" />
                <span className="font-display text-h2 font-bold text-muted-foreground">
                  ×
                </span>
                <Flag code="br" size={56} alt="Bresil" />
              </div>
              <h2
                className="font-display font-bold leading-tight text-foreground"
                style={{ fontSize: "clamp(2rem, 5vw, 3.5rem)" }}
              >
                Le plus grand evenement football
                <br />
                <span className="text-primary">de la decennie.</span>
              </h2>
              <p className="max-w-lg font-body text-body-large text-muted-foreground">
                104 matchs. 48 equipes. 14 juin 2026. Maroc vs Bresil.
                <br />
                Ton arene est prete.
              </p>
              <motion.a
                href="https://apps.apple.com/app/rivala"
                whileHover={{ scale: 1.04 }}
                whileTap={{ scale: 0.96 }}
                className="rounded-2xl bg-primary px-10 py-4 font-display text-h3 font-bold text-background shadow-[0_0_40px_rgba(20,231,184,0.2)] transition-colors hover:bg-primary/90"
              >
                REJOINDRE LA RIVALITE →
              </motion.a>
              <p className="font-body text-micro text-muted-foreground/40">
                Disponible sur iOS · Android · Gratuit
              </p>
            </div>
          </InViewWrapper>
        </div>
      </section>

      <footer className="border-t border-white/5 bg-background">
        <div className="mx-auto max-w-6xl px-6 py-12">
          <div className="mb-12 grid grid-cols-1 gap-10 md:grid-cols-3">
            <div className="flex flex-col gap-4">
              <p className="font-display text-h3 font-bold text-primary">
                RIVALA
              </p>
              <p className="font-body text-caption text-muted-foreground">
                Le reseau social football ou les rivaux se mesurent.
              </p>
              <div className="flex gap-2">
                <Flag code="fr" size={28} alt="France" />
                <Flag code="sa" size={28} alt="Saudi" />
                <Flag code="gb" size={28} alt="UK" />
              </div>
            </div>
            <div className="flex flex-col gap-3">
              <p className="font-display text-caption font-bold uppercase tracking-wider text-foreground">
                Produit
              </p>
              {[
                ["Reserver un stand", "/boost"],
                ["Politique de confidentialite", "/privacy"],
                ["Conditions d utilisation", "/terms"],
                ["Support", "/support"],
              ].map(([label, href]) => (
                <Link
                  key={href}
                  href={href}
                  className="font-body text-caption text-muted-foreground transition-colors hover:text-primary"
                >
                  {label}
                </Link>
              ))}
            </div>
            <div className="flex flex-col gap-3">
              <p className="font-display text-caption font-bold uppercase tracking-wider text-foreground">
                Communaute
              </p>
              {[
                ["X / Twitter", "https://x.com/rivalapp"],
                ["Canal Telegram", "https://t.me/rivalapp"],
              ].map(([label, href]) => (
                <a
                  key={href}
                  href={href}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="font-body text-caption text-muted-foreground transition-colors hover:text-primary"
                >
                  {label}
                </a>
              ))}
            </div>
          </div>
          <div className="border-t border-white/5 pt-8">
            <p className="text-center font-body text-micro text-muted-foreground/40">
              © 2026 Rivala. Virtual coins only. No real money. 18+ only.
              <span className="mx-2">·</span>
              Social prediction platform · Not a betting service · Not a
              bookmaker
            </p>
          </div>
        </div>
      </footer>
    </main>
  );
}
