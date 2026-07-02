import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { Flag } from "@/components/Flag";
import { getSupabaseServer } from "@/lib/supabase";

export const revalidate = 300;

// Derby slug → match metadata mapping (curated list).
// Add new derbies here as they're scheduled.
const DERBY_SLUGS: Record<
  string,
  {
    title: string;
    subtitle: string;
    home: string;
    away: string;
    flagHome?: string;
    flagAway?: string;
  }
> = {
  "maroc-bresil": {
    title: "MAROC × BRÉSIL",
    subtitle: "L'affiche internationale",
    home: "Morocco",
    away: "Brazil",
    // ISO codes rendered via <Flag> (real SVG — S92: never emoji flags).
    flagHome: "ma",
    flagAway: "br",
  },
  "wydad-raja": {
    title: "WYDAD × RAJA",
    subtitle: "Le derby de Casablanca",
    home: "Wydad",
    away: "Raja",
  },
  "psg-real": {
    title: "PSG × REAL MADRID",
    subtitle: "Champions League · Choc des géants",
    home: "Paris SG",
    away: "Real Madrid",
  },
  "el-clasico": {
    title: "EL CLÁSICO",
    subtitle: "Real Madrid × FC Barcelona",
    home: "Real Madrid",
    away: "FC Barcelona",
  },
};

interface DerbyMatch {
  id: string;
  status: string;
  kickoff_at: string;
  home_team_name: string;
  away_team_name: string;
  home_score: number | null;
  away_score: number | null;
  league_name_fr: string | null;
  league_name_en: string | null;
}

async function findUpcomingDerby(
  homeName: string,
  awayName: string,
): Promise<DerbyMatch | null> {
  const supabase = getSupabaseServer();
  const { data } = await supabase
    .from("matches")
    .select(
      "id, status, kickoff_at, home_team_name, away_team_name, home_score, away_score, league_name_fr, league_name_en",
    )
    .ilike("home_team_name", `%${homeName}%`)
    .ilike("away_team_name", `%${awayName}%`)
    .gte("kickoff_at", new Date(Date.now() - 6 * 60 * 60 * 1000).toISOString())
    .order("kickoff_at", { ascending: true })
    .limit(1)
    .maybeSingle();
  return (data as DerbyMatch) ?? null;
}

export async function generateMetadata({
  params,
}: {
  params: { slug: string };
}): Promise<Metadata> {
  const meta = DERBY_SLUGS[params.slug];
  if (!meta) return { title: "Derby | Rivala" };
  return {
    title: `${meta.title} | Rivala`,
    description: `${meta.title} — ${meta.subtitle}. Lock ton pick, suis le live et le chat sur Rivala.`,
    openGraph: {
      title: `${meta.title} | Rivala`,
      description: meta.subtitle,
      type: "website",
      images: [{ url: "/og-image.png", width: 1200, height: 630 }],
    },
  };
}

function CountdownBlock({ kickoffISO }: { kickoffISO: string }) {
  // Server-side: render placeholder; client hydration could enhance later
  const dt = new Date(kickoffISO);
  const days = Math.max(
    0,
    Math.floor((dt.getTime() - Date.now()) / (1000 * 60 * 60 * 24)),
  );
  return (
    <div className="grid grid-cols-3 gap-3 max-w-md mx-auto">
      <div className="rounded-2xl border border-primary/30 bg-surface-2 px-4 py-6 text-center">
        <p className="font-mono text-4xl font-bold text-primary">{days}</p>
        <p className="mt-1 font-mono text-micro uppercase text-muted-foreground">
          Jours
        </p>
      </div>
      <div className="rounded-2xl border border-primary/30 bg-surface-2 px-4 py-6 text-center">
        <p className="font-mono text-4xl font-bold text-primary">--</p>
        <p className="mt-1 font-mono text-micro uppercase text-muted-foreground">
          Heures
        </p>
      </div>
      <div className="rounded-2xl border border-primary/30 bg-surface-2 px-4 py-6 text-center">
        <p className="font-mono text-4xl font-bold text-primary">--</p>
        <p className="mt-1 font-mono text-micro uppercase text-muted-foreground">
          Min
        </p>
      </div>
    </div>
  );
}

export default async function DerbyPage({
  params,
}: {
  params: { slug: string };
}) {
  const meta = DERBY_SLUGS[params.slug];
  if (!meta) notFound();

  const match = await findUpcomingDerby(meta.home, meta.away);
  const kickoffDate = match
    ? new Date(match.kickoff_at).toLocaleDateString("fr-FR", {
        day: "numeric",
        month: "long",
        year: "numeric",
      })
    : null;

  return (
    <main className="min-h-screen bg-background text-foreground">
      <header className="border-b border-white/5 bg-surface-2/50 backdrop-blur">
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
            INSTALLER
          </Link>
        </div>
      </header>

      <section className="relative overflow-hidden">
        <div
          className="absolute inset-0 -z-10"
          style={{
            background:
              "radial-gradient(ellipse at top, rgba(20,231,184,0.15), transparent 60%), radial-gradient(ellipse at bottom, rgba(212,175,55,0.08), transparent 60%)",
          }}
        />
        <div className="mx-auto max-w-4xl px-6 py-20 text-center">
          <div className="mb-3 flex items-center justify-center gap-2">
            <span className="rounded-full border border-warning/40 bg-warning/10 px-3 py-1 font-mono text-caption font-bold text-warning">
              DERBY
            </span>
            {match?.status === "live" && (
              <span className="rounded-full border border-loss/50 bg-loss/15 px-3 py-1 font-mono text-caption font-bold text-loss">
                EN DIRECT
              </span>
            )}
          </div>

          {/* Flags + Title — real SVG flags (S92), never emoji */}
          {meta.flagHome && meta.flagAway && (
            <div className="mb-6 flex items-center justify-center gap-4">
              <Flag code={meta.flagHome} size={64} alt={meta.home} />
              <span className="font-display text-h2 text-muted-foreground">
                ×
              </span>
              <Flag code={meta.flagAway} size={64} alt={meta.away} />
            </div>
          )}

          <h1
            className="font-display font-bold text-foreground"
            style={{ fontSize: "clamp(2.5rem, 7vw, 4.5rem)" }}
          >
            {meta.title}
          </h1>
          <p className="mt-3 font-body text-body-large text-muted-foreground">
            {meta.subtitle}
          </p>
          {kickoffDate && (
            <p className="mt-2 font-mono text-caption text-primary">
              {kickoffDate}
            </p>
          )}
        </div>
      </section>

      {/* Live score block if match is live/finished */}
      {match && (match.status === "live" || match.status === "finished") && (
        <section className="mx-auto max-w-3xl px-6 pb-10">
          <Link
            href={`/match/${match.id}`}
            className="block rounded-3xl border border-primary/20 bg-surface-2 p-8 hover:border-primary/40"
          >
            <div className="flex items-center justify-around">
              <span className="font-display text-h2 font-bold text-foreground">
                {match.home_team_name}
              </span>
              <span className="font-mono text-5xl font-bold text-foreground">
                {match.home_score ?? 0} - {match.away_score ?? 0}
              </span>
              <span className="font-display text-h2 font-bold text-foreground">
                {match.away_team_name}
              </span>
            </div>
            <p className="mt-4 text-center font-body text-caption text-primary">
              Voir le match détaillé →
            </p>
          </Link>
        </section>
      )}

      {/* Countdown block if match is scheduled */}
      {match && match.status === "scheduled" && (
        <section className="mx-auto max-w-3xl px-6 pb-10">
          <p className="mb-6 text-center font-mono text-caption uppercase tracking-widest text-muted-foreground">
            Coup d&apos;envoi dans
          </p>
          <CountdownBlock kickoffISO={match.kickoff_at} />
        </section>
      )}

      {/* CTA */}
      <section className="mx-auto max-w-3xl px-6 py-12">
        <div className="rounded-3xl border border-primary/20 bg-gradient-to-br from-primary/10 via-surface-2 to-surface-3 p-10 text-center">
          <h2 className="font-display text-h1 font-bold text-foreground">
            Tu connais le résultat ?
          </h2>
          <p className="mt-3 font-body text-body text-muted-foreground">
            Lock ton pick avec des coins virtuels, suis les compositions et
            chatte avec les fans en direct.
          </p>
          <Link
            href="/install"
            className="mt-6 inline-block rounded-xl bg-primary px-10 py-4 font-display text-body font-bold text-background shadow-[0_0_40px_rgba(20,231,184,0.3)] hover:bg-primary/90"
          >
            REJOINDRE LA RIVALITÉ →
          </Link>
        </div>
      </section>

      <footer className="border-t border-white/5 py-8">
        <p className="text-center font-body text-micro text-muted-foreground/40">
          © 2026 Rivala · Coins virtuels uniquement · Pas de bookmaker
        </p>
      </footer>
    </main>
  );
}
