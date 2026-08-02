import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { getSupabaseServer } from "@/lib/supabase";
import { getDictionary, isLocale, localePath } from "@/lib/i18n";

export const revalidate = 60; // ISR — refresh every 60s for live data

interface MatchData {
  id: string;
  status: string;
  kickoff_at: string;
  home_team_name: string;
  away_team_name: string;
  home_team_logo: string | null;
  away_team_logo: string | null;
  home_score: number | null;
  away_score: number | null;
  home_score_ht: number | null;
  away_score_ht: number | null;
  league_name_fr: string | null;
  league_name_en: string | null;
  league_logo: string | null;
  venue: string | null;
  is_derby: boolean;
}

async function getMatch(id: string): Promise<MatchData | null> {
  const supabase = getSupabaseServer();
  const { data, error } = await supabase
    .from("matches")
    .select(
      "id, status, kickoff_at, home_team_name, away_team_name, home_team_logo, away_team_logo, home_score, away_score, home_score_ht, away_score_ht, league_name_fr, league_name_en, league_logo, venue, is_derby",
    )
    .eq("id", id)
    .maybeSingle();

  if (error || !data) return null;
  return data as MatchData;
}

export async function generateMetadata(
  props: {
    params: Promise<{ lang: string; id: string }>;
  }
): Promise<Metadata> {
  const params = await props.params;
  const match = await getMatch(params.id);
  if (!match) {
    return { title: "Match | Rivala" };
  }
  const title = `${match.home_team_name} vs ${match.away_team_name} | Rivala`;
  const isLive = match.status === "live";
  const description = isLive
    ? `Live: ${match.home_team_name} ${match.home_score ?? 0}-${
        match.away_score ?? 0
      } ${match.away_team_name}. Predictions, picks split & live chat on Rivala.`
    : `${match.home_team_name} vs ${match.away_team_name} — kickoff ${new Date(
        match.kickoff_at,
      ).toLocaleString(params.lang)}. Lock your pick on Rivala.`;

  return {
    title,
    description,
    openGraph: {
      title,
      description,
      type: "website",
      images: [{ url: "/og-image.png", width: 1200, height: 630 }],
    },
    twitter: { card: "summary_large_image", title, description },
  };
}

function formatKickoff(iso: string): { date: string; time: string } {
  const dt = new Date(iso);
  return {
    date: dt.toLocaleDateString("fr-FR", {
      weekday: "long",
      day: "numeric",
      month: "long",
    }),
    time: dt.toLocaleTimeString("fr-FR", {
      hour: "2-digit",
      minute: "2-digit",
    }),
  };
}

function TeamColumn({ name, logo }: { name: string; logo: string | null }) {
  return (
    <div className="flex flex-col items-center gap-3">
      {logo ? (
        // eslint-disable-next-line @next/next/no-img-element
        (<img
          src={logo}
          alt={name}
          width={72}
          height={72}
          className="h-[72px] w-[72px] object-contain"
        />)
      ) : (
        <div className="flex h-[72px] w-[72px] items-center justify-center rounded-full bg-surface-3 text-2xl font-bold text-foreground">
          {name[0]?.toUpperCase()}
        </div>
      )}
      <span className="max-w-[140px] text-center font-display text-h3 font-bold text-foreground">
        {name}
      </span>
    </div>
  );
}

export default async function MatchPage(
  props: {
    params: Promise<{ lang: string; id: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const match = await getMatch(params.id);
  if (!match) notFound();

  const isLive = match.status === "live";
  const isFinished = match.status === "finished";
  // S120 — le nom de ligue FRANCAIS etait prefere quelle que soit la langue
  // de la page : un anglophone lisait « Ligue des Champions ». La base porte
  // les deux colonnes, le choix suit maintenant la langue et le francais
  // n'est plus qu'un repli parmi d'autres.
  const leagueName =
    (params.lang === "fr"
      ? match.league_name_fr ?? match.league_name_en
      : match.league_name_en ?? match.league_name_fr) ?? "";
  const kickoff = formatKickoff(match.kickoff_at);

  return (
    <main className="min-h-screen bg-background text-foreground">
      <header className="glass-chrome">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-6 py-4">
          <Link
            href="/"
            className="font-display text-h3 font-bold text-primary"
          >
            RIVALA
          </Link>
          <Link
            href="/install"
            className="rounded-lg bg-primary px-4 py-2 font-display text-caption font-bold text-background hover:bg-primary/90"
          >
            INSTALLER L&apos;APP
          </Link>
        </div>
      </header>

      <section className="mx-auto max-w-4xl px-6 py-10">
        {/* League badge */}
        <div className="mb-6 flex items-center justify-center gap-2">
          {match.league_logo && (
            // eslint-disable-next-line @next/next/no-img-element
            (<img
              src={match.league_logo}
              alt=""
              width={20}
              height={20}
              className="h-5 w-5 object-contain"
            />)
          )}
          <span className="font-mono text-caption uppercase tracking-widest text-muted-foreground">
            {leagueName}
          </span>
        </div>

        {/* Hero score */}
        <div className="glass rounded-3xl border-primary/20 p-8 shadow-2xl">
          {/* Status pill */}
          <div className="mb-6 flex justify-center">
            {isLive ? (
              <div className="flex items-center gap-2 rounded-full border border-loss/50 bg-loss/10 px-3 py-1">
                <span className="h-2 w-2 animate-pulse rounded-full bg-loss" />
                <span className="font-mono text-caption font-bold text-loss">
                  EN DIRECT
                </span>
              </div>
            ) : isFinished ? (
              <span className="rounded-full bg-surface-3 px-3 py-1 font-mono text-caption font-bold text-muted-foreground">
                TERMINÉ
              </span>
            ) : (
              <div className="rounded-full border border-primary/30 bg-primary/10 px-3 py-1">
                <span className="font-mono text-caption font-bold text-primary">
                  {kickoff.date.toUpperCase()} · {kickoff.time}
                </span>
              </div>
            )}
            {match.is_derby && (
              <span className="ml-2 rounded-full border border-warning/50 bg-warning/15 px-3 py-1 font-mono text-caption font-bold text-warning">
                DERBY
              </span>
            )}
          </div>

          {/* Score row */}
          <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-6">
            <TeamColumn
              name={match.home_team_name}
              logo={match.home_team_logo}
            />
            <div className="flex flex-col items-center">
              {isLive || isFinished ? (
                <span
                  className="score-numerals font-bold text-foreground"
                  style={{ fontSize: "clamp(3rem, 8vw, 5rem)", lineHeight: 1 }}
                >
                  {match.home_score ?? 0} - {match.away_score ?? 0}
                </span>
              ) : (
                <span
                  className="font-display text-3xl font-bold italic text-muted-foreground"
                  style={{ fontVariationSettings: "'wdth' 78, 'wght' 800" }}
                >
                  VS
                </span>
              )}
              {match.home_score_ht !== null && match.away_score_ht !== null && (
                <span className="mt-2 font-mono text-caption text-muted-foreground">
                  MT: {match.home_score_ht}-{match.away_score_ht}
                </span>
              )}
            </div>
            <TeamColumn
              name={match.away_team_name}
              logo={match.away_team_logo}
            />
          </div>

          {/* Venue */}
          {match.venue && (
            <p className="mt-6 flex items-center justify-center gap-1.5 text-center font-body text-caption text-muted-foreground">
              <svg
                width="12"
                height="12"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="1.8"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden
              >
                <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0z" />
                <circle cx="12" cy="10" r="3" />
              </svg>
              {match.venue}
            </p>
          )}
        </div>

        {/* CTA: Open in app */}
        <div className="mt-8 rounded-2xl border border-white/5 bg-surface-3 p-6 text-center">
          <p className="mb-4 font-body text-body text-muted-foreground">
            {t.match.ctaBody}
          </p>
          <Link
            href={localePath(params.lang, "/install")}
            className="inline-block rounded-xl bg-primary px-8 py-3 font-display text-body font-bold text-background shadow-[0_0_24px_rgba(20,231,184,0.3)] hover:bg-primary/90"
          >
            {t.common.openInApp}
          </Link>
        </div>
      </section>

      <footer className="border-t border-white/5 py-8">
        <p className="text-center font-body text-micro text-muted-foreground/40">
          {t.common.footerShort}
        </p>
      </footer>
    </main>
  );
}
