"use client";

import Link from "next/link";
import { motion, useInView } from "framer-motion";
import { useEffect, useRef, useState, type ReactNode } from "react";

import { Flag } from "@/components/Flag";
import { GlyphBolt, GlyphCoin, GlyphLive, GlyphTrophy } from "@/components/Glyph";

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
      className="floodlight-card relative flex h-full flex-col gap-4 overflow-hidden p-7"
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

/* S102 — sticky bottom CTA, mobile only, appears after 400px scroll.
   The #1 mobile conversion pattern; desktop keeps the in-flow CTAs. */
function StickyCta() {
  const [visible, setVisible] = useState(false);
  useEffect(() => {
    const onScroll = () => setVisible(window.scrollY > 400);
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  return (
    <motion.div
      initial={false}
      animate={{ y: visible ? 0 : 96, opacity: visible ? 1 : 0 }}
      transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
      className="fixed inset-x-0 bottom-0 z-50 px-4 pb-4 md:hidden"
    >
      <a
        href="https://apps.apple.com/app/rivala"
        className="rivala-cta-primary block w-full py-3.5 text-center text-body"
        style={{ padding: "14px 24px" }}
      >
        REJOINDRE LA RIVALITÉ →
      </a>
    </motion.div>
  );
}

function StepCard({
  n,
  icon,
  title,
  body,
}: {
  n: string;
  icon: ReactNode;
  title: string;
  body: string;
}) {
  return (
    <div className="floodlight-card relative flex flex-col items-center gap-3 p-8 text-center">
      <span className="score-numerals absolute left-4 top-3 text-h2 font-bold text-primary/25">
        {n}
      </span>
      <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-primary/10 text-primary">
        {icon}
      </div>
      <h3 className="font-display text-h3 font-bold text-foreground">{title}</h3>
      <p className="font-body text-body text-muted-foreground">{body}</p>
    </div>
  );
}

export default function HomePage() {
  return (
    <main className="min-h-screen overflow-x-hidden bg-background text-foreground">
      <StickyCta />
      <section className="relative flex min-h-screen flex-col justify-center overflow-hidden">
        <FieldPattern />
        {/* S102 — stadium floodlight cone: the fold must visibly breathe. */}
        <div className="rivala-floodlight-hero" aria-hidden />

        {/* Layered ambient glows for depth (teal + cyan). */}
        <div
          className="pointer-events-none absolute -left-40 top-4 h-[540px] w-[540px] rounded-full opacity-[0.10]"
          style={{
            background: "radial-gradient(circle, #14E7B8 0%, transparent 70%)",
            filter: "blur(80px)",
          }}
        />
        <div
          className="pointer-events-none absolute -right-40 bottom-0 h-[480px] w-[480px] rounded-full opacity-[0.08]"
          style={{
            background: "radial-gradient(circle, #1FD5FF 0%, transparent 70%)",
            filter: "blur(90px)",
          }}
        />

        <div className="relative z-10 mx-auto grid min-h-screen w-full max-w-6xl grid-cols-1 items-center gap-16 px-6 py-24 lg:grid-cols-[minmax(0,1fr)_420px]">
          <div className="flex flex-col gap-8">
            <motion.div
              initial={{ opacity: 0, y: 12 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5 }}
              className="flex items-center gap-2 self-start rounded-full border border-primary/25 bg-primary/10 px-4 py-2"
            >
              <span className="relative flex h-2 w-2">
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-primary opacity-75" />
                <span className="relative inline-flex h-2 w-2 rounded-full bg-primary" />
              </span>
              <span className="font-mono text-micro font-bold tracking-[0.18em] text-primary">
                L&apos;ARÈNE EST OUVERTE
              </span>
            </motion.div>

            <motion.h1
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{
                duration: 0.6,
                delay: 0.1,
                ease: [0.22, 1, 0.36, 1],
              }}
              className="font-display font-bold leading-[0.95] tracking-tight text-foreground"
              style={{ fontSize: "clamp(3rem, 6.5vw, 5.25rem)" }}
            >
              Le foot,
              <br />
              en live,
              <br />
              <span
                className="bg-clip-text text-transparent"
                style={{
                  backgroundImage: "linear-gradient(100deg, #14E7B8, #1FD5FF)",
                }}
              >
                entre rivaux.
              </span>
            </motion.h1>

            <motion.p
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ duration: 0.5, delay: 0.3 }}
              className="max-w-md font-body text-body-large leading-relaxed text-muted-foreground"
            >
              Scores en direct, prédictions sociales et marketplace tipsters —
              l&apos;arène où tu prouves que tu connais vraiment le jeu.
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
                Déjà installé ? Ouvrir Rivala
              </a>
              <p className="font-body text-caption text-muted-foreground/50">
                Coins virtuels uniquement · Pas d&apos;argent réel · 18+
              </p>
            </motion.div>
          </div>

          {/* Floating product cluster — dopamine glimpse (live score, pick
              win, division, streak). Renders at every width; on mobile it
              stacks below the copy so the hero is never empty. */}
          <motion.div
            variants={scaleIn}
            initial="hidden"
            animate="visible"
            custom={0.25}
            className="relative mx-auto h-[400px] w-full max-w-[440px]"
          >
            <div
              className="absolute inset-0 rounded-[40px] opacity-25"
              style={{
                background:
                  "radial-gradient(ellipse at 60% 40%, #14E7B8, transparent 65%)",
                filter: "blur(55px)",
              }}
            />

            {/* Live match card */}
            <motion.div
              animate={{ y: [0, -10, 0] }}
              transition={{ duration: 6, repeat: Infinity, ease: "easeInOut" }}
              className="glass-card absolute left-1 top-6 w-[290px] overflow-hidden border-primary/60 shadow-[0_0_24px_rgba(20,231,184,0.18)]"
            >
              {/* Arena Wash — each club's primary color washes its side
                  of the card (S100 §6: chromatically unique match cards). */}
              <div
                aria-hidden
                className="pointer-events-none absolute -left-10 -top-10 h-36 w-36 rounded-full opacity-25"
                style={{
                  background:
                    "radial-gradient(circle, #C1272D 0%, transparent 70%)",
                  filter: "blur(28px)",
                }}
              />
              <div
                aria-hidden
                className="pointer-events-none absolute -bottom-10 -right-10 h-36 w-36 rounded-full opacity-25"
                style={{
                  background:
                    "radial-gradient(circle, #009C3B 0%, transparent 70%)",
                  filter: "blur(28px)",
                }}
              />
              <div className="mb-3 flex items-center justify-between">
                <span className="speed-slant inline-flex items-center gap-1.5 font-mono text-micro font-bold uppercase tracking-[0.16em] text-loss">
                  <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-loss" />
                  Live · 78&apos;
                </span>
                <span className="font-mono text-micro text-muted-foreground">
                  Derby du jour
                </span>
              </div>
              <div className="flex items-center justify-between gap-4">
                <div className="flex items-center gap-2.5">
                  <span style={{ filter: "drop-shadow(0 0 10px rgba(193,39,45,0.55))" }}>
                    <Flag code="ma" size={28} alt="Maroc" />
                  </span>
                  <span className="font-display text-body font-bold text-foreground">
                    Maroc
                  </span>
                </div>
                <span className="score-numerals text-[2.6rem] font-bold leading-none text-foreground">
                  2
                </span>
              </div>
              <div className="my-2 flex items-center gap-3">
                <div className="h-px flex-1 bg-white/5" />
                <span
                  className="font-display text-micro font-bold italic text-primary/70"
                  style={{ fontVariationSettings: "'wdth' 78, 'wght' 800" }}
                >
                  VS
                </span>
                <div className="h-px flex-1 bg-white/5" />
              </div>
              <div className="flex items-center justify-between gap-4">
                <div className="flex items-center gap-2.5">
                  <span style={{ filter: "drop-shadow(0 0 10px rgba(0,156,59,0.55))" }}>
                    <Flag code="br" size={28} alt="Brésil" />
                  </span>
                  <span className="font-display text-body font-bold text-muted-foreground">
                    Brésil
                  </span>
                </div>
                <span className="score-numerals text-[2.6rem] font-bold leading-none text-muted-foreground">
                  1
                </span>
              </div>
            </motion.div>

            {/* Pick-win chip */}
            <motion.div
              animate={{ y: [0, 8, 0] }}
              transition={{
                duration: 5,
                repeat: Infinity,
                ease: "easeInOut",
                delay: 0.5,
              }}
              className="absolute right-0 top-0 flex items-center gap-2.5 rounded-2xl border border-primary/30 bg-primary/10 px-4 py-3 backdrop-blur-xl"
              style={{ boxShadow: "0 0 30px rgba(20,231,184,0.15)" }}
            >
              <GlyphBolt width={16} height={16} />
              <div className="leading-tight">
                <p className="font-mono text-body font-bold text-primary">+250</p>
                <p className="font-body text-[10px] uppercase tracking-wider text-muted-foreground">
                  pick gagné
                </p>
              </div>
            </motion.div>

            {/* Division badge */}
            <motion.div
              animate={{ y: [0, -7, 0] }}
              transition={{
                duration: 5.5,
                repeat: Infinity,
                ease: "easeInOut",
                delay: 1,
              }}
              className="absolute bottom-4 left-0 flex items-center gap-2.5 rounded-2xl border border-white/10 bg-surface-3/90 px-4 py-3 backdrop-blur-xl"
            >
              <div
                className="flex h-9 w-9 items-center justify-center rounded-xl"
                style={{ background: "rgba(16,185,129,0.15)", color: "#10B981" }}
              >
                <GlyphTrophy width={18} height={18} />
              </div>
              <div className="leading-tight">
                <p className="font-display text-caption font-bold text-foreground">
                  Captain
                </p>
                <p className="font-mono text-[10px] text-muted-foreground">
                  Division · #128
                </p>
              </div>
            </motion.div>

            {/* Streak chip */}
            <motion.div
              animate={{ y: [0, 9, 0] }}
              transition={{
                duration: 6.5,
                repeat: Infinity,
                ease: "easeInOut",
                delay: 0.8,
              }}
              className="absolute bottom-20 right-3 flex items-center gap-2 rounded-2xl border border-warning/25 bg-warning/10 px-4 py-3 backdrop-blur-xl"
            >
              <span className="font-mono text-body font-bold text-warning">7</span>
              <p className="font-body text-[10px] uppercase leading-tight tracking-wider text-warning/80">
                jours
                <br />
                de streak
              </p>
            </motion.div>
          </motion.div>
        </div>
      </section>

      {/* Fact ticker — product truths in tribal voice. NO fake live
          counters pre-launch (dark pattern); swap items for Realtime
          presence numbers once prod exists. */}
      <section
        className="rivala-ticker border-y border-primary/15 bg-surface-2/60 py-3"
        aria-label="Rivala en bref"
      >
        <div className="rivala-ticker-track">
          {[0, 1].map((dup) => (
            <div
              key={dup}
              aria-hidden={dup === 1}
              className="flex shrink-0 items-center"
            >
              {[
                "Chaque coin est miné, pas distribué",
                "Ton rang ne s'achète pas. Jamais.",
                "La chaîne n'oublie rien",
                "Prédis. Joue. Règne.",
                "Coins virtuels — aucun argent réel",
                "7 divisions · 19 ligues · 3 langues",
              ].map((fact) => (
                <span
                  key={fact}
                  className="flex items-center font-mono text-caption font-bold uppercase tracking-[0.14em] text-primary/80"
                >
                  <span className="px-6">{fact}</span>
                  <span className="h-1 w-1 rounded-full bg-primary/40" />
                </span>
              ))}
            </div>
          ))}
        </div>
      </section>

      {/* S102 — comment ça marche, 3 pas (Prédis → Mine → Grimpe) */}
      <section className="relative mx-auto max-w-5xl px-6 py-16">
        <InViewWrapper>
          <h2 className="mb-2 text-center font-display text-h1 font-bold text-foreground">
            Trois gestes. Une arène.
          </h2>
          <p className="mb-10 text-center font-body text-body text-muted-foreground">
            Chaque prédiction compte. Chaque coin est miné, pas distribué.
          </p>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            <StepCard
              n="01"
              icon={<GlyphBolt width={26} height={26} />}
              title="Prédis"
              body="Lock ton pick avant le coup d'envoi. Skill pur — ton rang ne s'achète pas."
            />
            <StepCard
              n="02"
              icon={<GlyphCoin width={26} height={26} />}
              title="Mine"
              body="Chaque victoire grave des R-Coins dans ta chaîne. Archivés. Pour toujours."
            />
            <StepCard
              n="03"
              icon={<GlyphTrophy width={26} height={26} />}
              title="Grimpe"
              body="7 divisions te séparent du sommet. Les rivaux ne dorment jamais."
            />
          </div>
        </InViewWrapper>
      </section>

      <section className="border-y border-white/5 bg-surface-2">
        <div className="mx-auto max-w-4xl px-6 py-8">
          <InViewWrapper>
            <div className="grid grid-cols-1 divide-y divide-white/5 md:grid-cols-3 md:divide-x md:divide-y-0">
              <StatPill value="7" label="divisions à gravir" />
              <StatPill value="5" label="jeux pour farmer des coins" />
              <StatPill value="3" label="langues · RTL natif" />
            </div>
          </InViewWrapper>
        </div>
      </section>

      <section className="mx-auto max-w-6xl px-6 py-24">
        <InViewWrapper>
          <div className="mb-16 text-center">
            <h2 className="font-display text-h1 font-bold text-foreground">
              Tout le foot. Dans une seule arène.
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
              body="Résultats, événements, statistiques xG et commentaires match après match, sans quitter l'app."
              accent="#E0455B"
            />
          </InViewWrapper>
          <InViewWrapper delay={0.1}>
            <FeatureCard
              icon={<GlyphBolt width={20} height={20} />}
              title="Prédictions sociales"
              body="Pose ton pick avec des coins virtuels, grimpe dans les divisions et montre que tu connais vraiment le jeu."
              accent="#14E7B8"
              badge="Coins virtuels uniquement · Pas d'argent réel · 18+"
            />
          </InViewWrapper>
          <InViewWrapper delay={0.2}>
            <FeatureCard
              icon={<GlyphTrophy width={20} height={20} />}
              title="Marketplace tipsters"
              body="Découvre les meilleurs pronostiqueurs vérifiés, suis leurs résultats et rejoins leurs communautés."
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
                Tu as des abonnés.
                <br />
                <span className="text-primary">Fais-les compter.</span>
              </h2>
              <p className="font-body text-body leading-relaxed text-muted-foreground">
                Tes picks face à des milliers de fans par jour. Ton Telegram,
                ton X ou ton Instagram directement dans l&apos;app, sans polluer
                l&apos;expérience avec des liens externes non curés.
              </p>
              <ul className="flex flex-col gap-3">
                {[
                  "Telegram, X, WhatsApp ou Instagram visibles en un tap",
                  "Badge TIPSTER VÉRIFIÉ sur le profil public",
                  "Impressions et clics tracés pour chaque stand",
                  "Curation opérateur pour garder une vitrine premium",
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
                RÉSERVER UN STAND →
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
                STAND TIPSTER
              </p>
              <p className="mb-6 font-mono text-4xl font-bold text-primary">
                Dès <span className="text-3xl">49&nbsp;$</span>
                <span className="font-body text-caption font-normal text-muted-foreground">
                  /mois
                </span>
              </p>
              {[
                ["Stand Feed Tipsters", "49 $/mois"],
                ["Stand Épingle Chat", "79 $/mois"],
                ["Stand Leaderboard", "99 $/mois"],
                ["Stand Hero Accueil", "149 $/mois"],
                ["Pack Grand Tournoi", "299 $/mois"],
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
                Liens sociaux uniquement · Vitrine curée par l&apos;opérateur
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
                  CHAQUE MATCH COMPTE
                </span>
              </div>
              <div className="flex items-center gap-3">
                <Flag code="ma" size={56} alt="Maroc" />
                <span className="font-display text-h2 font-bold text-muted-foreground">
                  ×
                </span>
                <Flag code="br" size={56} alt="Brésil" />
              </div>
              <h2
                className="font-display font-bold leading-tight text-foreground"
                style={{ fontSize: "clamp(2rem, 5vw, 3.5rem)" }}
              >
                Chaque match est un derby.
                <br />
                <span className="text-primary">Chaque derby a son arène.</span>
              </h2>
              <p className="max-w-lg font-body text-body-large text-muted-foreground">
                Chaque prédiction compte. Chaque coin est miné, pas distribué.
                <br />
                Prouve que tu connais le foot — ta chaîne ne ment pas.
              </p>
              <motion.a
                href="https://apps.apple.com/app/rivala"
                whileHover={{ scale: 1.04 }}
                whileTap={{ scale: 0.96 }}
                className="rivala-cta-primary text-h3"
              >
                REJOINDRE LA RIVALITÉ →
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
                Le réseau social football où les rivaux se mesurent.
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
                ["Réserver un stand", "/boost"],
                ["Politique de confidentialité", "/privacy"],
                ["Conditions d'utilisation", "/terms"],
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
                Communauté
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
              © 2026 Rivala. Coins virtuels uniquement. Pas d&apos;argent réel.
              Réservé aux 18+.
              <span className="mx-2">·</span>
              Plateforme de prédiction sociale · Ni service de paris, ni
              bookmaker
            </p>
          </div>
        </div>
      </footer>
    </main>
  );
}
