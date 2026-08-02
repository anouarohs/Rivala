"use client";

import Link from "next/link";

// `@/lib/locale` et non `@/lib/i18n` : ce dernier est `server-only`, donc
// inimportable ici. C'est ce qui avait laissé le pied de page pointer sur
// `/privacy` sans langue — un anglophone perdait sa langue au premier clic.
import { locales, localePath, type Locale } from "@/lib/locale";
import type { Dictionary } from "@/lib/i18n";
import { motion, useInView } from "framer-motion";
import { useEffect, useRef, useState, type ReactNode } from "react";

import { Flag } from "@/components/Flag";
import {
  GlyphBolt,
  GlyphCheck,
  GlyphCoin,
  GlyphLive,
  GlyphTrophy,
} from "@/components/Glyph";
import { PhoneMockup } from "@/components/PhoneMockup";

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
  t,
}: {
  store: "apple" | "google";
  href: string;
  t: Dictionary;
}) {
  const isApple = store === "apple";
  const badge = isApple
    ? "/store/app-store-badge.svg"
    : "/store/google-play-badge.svg";
  // L'`alt` d'un badge de store est lu par les lecteurs d'écran ET indexé.
  // Il était en anglais en dur — mineur pour un anglophone, muet pour un
  // lecteur arabe.
  const alt = isApple ? t.install.appStoreAria : t.install.playAria;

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
function StickyCta({ label }: { label: string }) {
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
        {label}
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

export default function HomeClient({
  t,
  lang,
}: {
  t: Dictionary;
  lang: Locale;
}) {
  return (
    <main className="min-h-screen overflow-x-hidden bg-background text-foreground">
      <StickyCta label={t.home.finale.cta} />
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
                {t.home.badge}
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
              {t.home.heroPredict}
              <br />
              {t.home.heroMine}
              <br />
              <span
                className="bg-clip-text italic text-transparent"
                style={{
                  backgroundImage: "linear-gradient(100deg, #14E7B8, #1FD5FF)",
                  fontVariationSettings: "'wdth' 82, 'wght' 800",
                }}
              >
                {t.home.heroReign}
              </span>
            </motion.h1>

            <motion.p
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              transition={{ duration: 0.5, delay: 0.3 }}
              className="max-w-md font-body text-body-large leading-relaxed text-muted-foreground"
            >
              {t.home.heroBody}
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
                t={t}
              />
              <StoreButton
                store="google"
                href="https://play.google.com/store/apps/details?id=com.rivala.app"
                t={t}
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
                {t.home.alreadyInstalled}
              </a>
              <p className="font-body text-caption text-muted-foreground/50">
                {t.common.disclaimer}
              </p>
            </motion.div>
          </div>

          {/* S102 rebuild — the real product, in code. One floating
              pick-win chip keeps the dopamine glimpse. */}
          <motion.div
            variants={scaleIn}
            initial="hidden"
            animate="visible"
            custom={0.25}
            className="relative mx-auto w-full max-w-[440px]"
          >
            <PhoneMockup />
            <motion.div
              animate={{ y: [0, 8, 0] }}
              transition={{
                duration: 5,
                repeat: Infinity,
                ease: "easeInOut",
                delay: 0.5,
              }}
              className="glass absolute -right-2 top-16 flex items-center gap-2.5 rounded-2xl border-primary/30 px-4 py-3 sm:right-2"
            >
              <GlyphBolt width={16} height={16} className="text-primary" />
              <div>
                <p className="score-numerals text-body font-bold leading-none text-primary">
                  +250
                </p>
                <p className="font-mono text-[9px] uppercase tracking-wider text-primary/70">
                  {t.home.pickWon}
                </p>
              </div>
            </motion.div>
            <motion.div
              animate={{ y: [0, -8, 0] }}
              transition={{
                duration: 6,
                repeat: Infinity,
                ease: "easeInOut",
                delay: 1,
              }}
              className="glass absolute -left-2 bottom-20 flex items-center gap-2 rounded-2xl border-warning/25 px-4 py-3 sm:left-2"
            >
              <span className="score-numerals text-body font-bold text-warning">
                7
              </span>
              {/* Une seule clé, pas deux moitiés autour d'un <br/> : « jours »
                  et « de série » ne se recomposent pas dans le même ordre en
                  anglais ni en arabe. La puce a la largeur pour laisser le
                  texte se replier tout seul. */}
              <p className="max-w-[72px] font-body text-[10px] uppercase leading-tight tracking-wider text-warning/80">
                {t.home.streakChip}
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
        aria-label={t.home.inBrief}
      >
        <div className="rivala-ticker-track">
          {[0, 1].map((dup) => (
            <div
              key={dup}
              aria-hidden={dup === 1}
              className="flex shrink-0 items-center"
            >
              {[
                t.ticker.mined,
                t.ticker.rank,
                t.ticker.chain,
                t.ticker.play,
                t.ticker.virtual,
                t.ticker.scale,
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
            {t.home.steps.title}
          </h2>
          <p className="mb-10 text-center font-body text-body text-muted-foreground">
            {t.home.steps.subtitle}
          </p>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
            <StepCard
              n="01"
              icon={<GlyphBolt width={26} height={26} />}
              title={t.home.steps.predictTitle}
              body={t.home.steps.predictBody}
            />
            <StepCard
              n="02"
              icon={<GlyphCoin width={26} height={26} />}
              title={t.home.steps.mineTitle}
              body={t.home.steps.mineBody}
            />
            <StepCard
              n="03"
              icon={<GlyphTrophy width={26} height={26} />}
              title={t.home.steps.climbTitle}
              body={t.home.steps.climbBody}
            />
          </div>
        </InViewWrapper>
      </section>

      <section className="border-y border-white/5 bg-surface-2">
        <div className="mx-auto max-w-4xl px-6 py-8">
          <InViewWrapper>
            <div className="grid grid-cols-1 divide-y divide-white/5 md:grid-cols-3 md:divide-x md:divide-y-0">
              <StatPill value="7" label={t.home.stats.divisions} />
              <StatPill value="5" label={t.home.stats.games} />
              <StatPill value="3" label={t.home.stats.languages} />
            </div>
          </InViewWrapper>
        </div>
      </section>

      <section className="mx-auto max-w-6xl px-6 py-24">
        <InViewWrapper>
          <div className="mb-16 text-center">
            <h2 className="font-display text-h1 font-bold text-foreground">
              {t.home.features.title}
            </h2>
            <p className="mx-auto mt-4 max-w-xl font-body text-body text-muted-foreground">
              {t.home.features.subtitle}
            </p>
          </div>
        </InViewWrapper>

        <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
          <InViewWrapper delay={0}>
            <FeatureCard
              icon={<GlyphLive width={20} height={20} />}
              title={t.home.features.liveTitle}
              body={t.home.features.liveBody}
              accent="#E0455B"
            />
          </InViewWrapper>
          <InViewWrapper delay={0.1}>
            <FeatureCard
              icon={<GlyphBolt width={20} height={20} />}
              title={t.home.features.socialTitle}
              body={t.home.features.socialBody}
              accent="#14E7B8"
              badge={t.common.disclaimer}
            />
          </InViewWrapper>
          <InViewWrapper delay={0.2}>
            <FeatureCard
              icon={<GlyphTrophy width={20} height={20} />}
              title={t.home.features.tipstersTitle}
              body={t.home.features.tipstersBody}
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
                {t.home.stand.title}
                <br />
                <span className="text-primary">{t.home.stand.titleAccent}</span>
              </h2>
              <p className="font-body text-body leading-relaxed text-muted-foreground">
                {t.home.stand.body}
              </p>
              <ul className="flex flex-col gap-3">
                {[
                  t.home.stand.socials,
                  t.home.stand.badge,
                  t.home.stand.tracking,
                  t.home.stand.curation,
                ].map((item) => (
                  <li key={item} className="flex items-center gap-3">
                    <span className="flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-primary/15 text-primary">
                      <GlyphCheck width={12} height={12} />
                    </span>
                    <span className="font-body text-caption text-muted-foreground">
                      {item}
                    </span>
                  </li>
                ))}
              </ul>
              <motion.a
                href={localePath(lang, "/boost")}
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                className="self-start rounded-xl bg-primary px-6 py-3 font-display text-caption font-bold text-background transition-colors hover:bg-primary/90"
              >
                {t.home.stand.ctaButton}
              </motion.a>
            </div>
          </InViewWrapper>

          <InViewWrapper delay={0.15} variant="scale">
            <div className="floodlight-card relative overflow-hidden p-8">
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
                {t.home.stand.cardTitle}
              </p>
              <p className="mb-6 font-body text-body text-muted-foreground">
                {t.home.stand.from}{" "}
                <span className="score-numerals text-4xl font-bold text-primary">
                  49&nbsp;$
                </span>
                <span className="font-body text-caption font-normal text-muted-foreground">
                  {t.home.stand.perMonth}
                </span>
              </p>
              {[
                [t.home.stand.feed, `49 $${t.home.stand.perMonth}`],
                [t.home.stand.pin, `79 $${t.home.stand.perMonth}`],
                [t.home.stand.leaderboard, `99 $${t.home.stand.perMonth}`],
                [t.home.stand.hero, `149 $${t.home.stand.perMonth}`],
                [t.home.stand.tournament, `299 $${t.home.stand.perMonth}`],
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
                {t.home.stand.note}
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
        <div className="rivala-floodlight-hero" aria-hidden />
        <div className="relative z-10 mx-auto max-w-3xl px-6 text-center">
          <InViewWrapper>
            <div className="floodlight-card flex flex-col items-center gap-8 px-8 py-14 sm:px-16">
              <div className="rounded-full border border-primary/30 bg-primary/10 px-4 py-2">
                <span className="font-body text-caption font-semibold text-primary">
                  {t.home.finale.badge}
                </span>
              </div>
              <div className="flex items-center gap-3">
                <Flag code="ma" size={56} alt={t.common.morocco} />
                <span className="font-display text-h2 font-bold text-muted-foreground">
                  ×
                </span>
                <Flag code="br" size={56} alt={t.common.brazil} />
              </div>
              <h2
                className="font-display font-bold leading-tight text-foreground"
                style={{ fontSize: "clamp(2rem, 5vw, 3.5rem)" }}
              >
                {t.home.finale.title}
                <br />
                <span className="text-primary">{t.home.derby}</span>
              </h2>
              <p className="max-w-lg font-body text-body-large text-muted-foreground">
                {t.home.finale.body}
                <br />
                {t.home.finale.proof}
              </p>
              <motion.a
                href="https://apps.apple.com/app/rivala"
                whileHover={{ scale: 1.04 }}
                whileTap={{ scale: 0.96 }}
                className="rivala-cta-primary text-h3"
              >
                {t.home.finale.cta}
              </motion.a>
              <div className="flex flex-wrap items-center justify-center gap-3">
                <StoreButton
                  store="apple"
                  href="https://apps.apple.com/app/rivala"
                  t={t}
                />
                <StoreButton
                  store="google"
                  href="https://play.google.com/store/apps/details?id=com.rivala.app"
                  t={t}
                />
              </div>
              <p className="font-body text-micro text-muted-foreground/40">
                {t.home.finale.free}
              </p>
            </div>
          </InViewWrapper>
        </div>
      </section>

      <footer className="border-t border-white/5 bg-background">
        <div className="mx-auto max-w-6xl px-6 py-12">
          <div className="mb-12 grid grid-cols-1 gap-10 md:grid-cols-3">
            <div className="flex flex-col gap-4">
              <div>
                <p
                  className="font-display text-h1 font-bold italic text-foreground"
                  style={{ fontVariationSettings: "'wdth' 82, 'wght' 850" }}
                >
                  RIVALA
                </p>
                <div
                  className="mt-1 h-[3px] w-14 rounded-full"
                  style={{
                    background: "linear-gradient(90deg, #14E7B8, transparent)",
                  }}
                />
              </div>
              <p className="font-body text-caption text-muted-foreground">
                {t.home.footer.tagline}
              </p>
              <p className="font-mono text-micro uppercase tracking-[0.14em] text-primary/60">
                {t.home.footer.mined}
              </p>
              {/* Ces trois puces existaient déjà — mais en `<span>`, donc
                  décoratives : le site annonçait trois langues sans offrir
                  aucun moyen d'en changer. Le middleware devine depuis
                  `Accept-Language`, ce qui ne couvre pas le cas très réel
                  d'un navigateur en français chez quelqu'un qui lit l'arabe.
                  Ce sont maintenant des liens, et l'ordre suit la doctrine :
                  l'anglais d'abord. */}
              <nav aria-label={t.home.footer.languages} className="flex gap-2">
                {locales.map((l) => {
                  const active = l === lang;
                  return (
                    <Link
                      key={l}
                      href={localePath(l, "/")}
                      hrefLang={l}
                      aria-current={active ? "true" : undefined}
                      className={`rounded-md border px-2.5 py-1 font-mono text-micro font-bold uppercase tracking-wider transition-colors ${
                        active
                          ? "border-primary/40 bg-primary/10 text-primary"
                          : "border-white/10 bg-surface-2 text-muted-foreground hover:border-white/30 hover:text-foreground"
                      }`}
                    >
                      {l}
                    </Link>
                  );
                })}
              </nav>
            </div>
            <div className="flex flex-col gap-3">
              <p className="font-display text-caption font-bold uppercase tracking-wider text-foreground">
                {t.home.footer.product}
              </p>
              {/* `localePath` et non le chemin nu : `/privacy` renvoyait au
                  middleware, qui redevine la langue depuis `Accept-Language`.
                  Le choix de l'utilisateur était perdu au premier clic. */}
              {[
                [t.home.stand.cta, localePath(lang, "/boost")],
                [t.common.privacyPolicy, localePath(lang, "/privacy")],
                [t.common.termsOfUse, localePath(lang, "/terms")],
                [t.common.support, localePath(lang, "/support")],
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
                {t.home.footer.community}
              </p>
              {[
                ["X / Twitter", "https://x.com/rivalapp"],
                [t.home.footer.telegram, "https://t.me/rivalapp"],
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
              {t.common.footerRights}
              <span className="mx-2">·</span>
              {t.common.footerPlatform}
            </p>
          </div>
        </div>
      </footer>
    </main>
  );
}
