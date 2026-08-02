import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { GlyphTrophy } from "@/components/Glyph";

import { getSupabaseServer } from "@/lib/supabase";
import { getDictionary, isLocale, localePath } from "@/lib/i18n";

export const revalidate = 300; // ISR — 5 minutes

interface TotwWeekData {
  id: string;
  year_iso: number;
  week_iso: number;
  status: string;
  winner_user_id: string | null;
  voting_starts_at: string;
  voting_ends_at: string;
}

interface TotwNominee {
  user_id: string;
  position: number;
  votes_count: number;
  total_weight: number;
  username: string;
  display_name: string;
  avatar_url: string | null;
  is_verified: boolean;
}

async function getWeek(
  year: number,
  week: number,
): Promise<TotwWeekData | null> {
  const supabase = getSupabaseServer();
  const { data } = await supabase
    .from("totw_weeks")
    .select(
      "id, year_iso, week_iso, status, winner_user_id, voting_starts_at, voting_ends_at",
    )
    .eq("year_iso", year)
    .eq("week_iso", week)
    .maybeSingle();
  return (data as TotwWeekData) ?? null;
}

async function getNominees(weekId: string): Promise<TotwNominee[]> {
  const supabase = getSupabaseServer();
  const { data } = await supabase
    .from("totw_nominations")
    .select(
      `
      user_id, position, votes_count, total_weight,
      profiles!inner ( username, display_name, avatar_url ),
      tipster_profiles!inner ( is_verified )
    `,
    )
    .eq("week_id", weekId)
    .order("position", { ascending: true });

  if (!data) return [];
  return data.map((row: any) => ({
    user_id: row.user_id,
    position: row.position,
    votes_count: row.votes_count ?? 0,
    total_weight: row.total_weight ?? 0,
    username: row.profiles?.username ?? "",
    display_name: row.profiles?.display_name ?? "",
    avatar_url: row.profiles?.avatar_url ?? null,
    is_verified: row.tipster_profiles?.is_verified ?? false,
  }));
}

export async function generateMetadata(
  props: {
    params: Promise<{ lang: string; year: string; week: string }>;
  }
): Promise<Metadata> {
  const params = await props.params;
  const yr = parseInt(params.year, 10);
  const wk = parseInt(params.week, 10);
  return {
    title: `Tipster of the Week — Semaine ${wk}/${yr} | Rivala`,
    description: `Tipster of the Week ${wk}/${yr} sur Rivala. Vote des Captain+ pour élire le meilleur tipster de la semaine.`,
    openGraph: {
      title: `Tipster of the Week S${wk}/${yr} | Rivala`,
      description: `Découvre le gagnant et les nominés du TOTW semaine ${wk} de ${yr}.`,
      type: "website",
      images: [{ url: "/og-image.png", width: 1200, height: 630 }],
    },
  };
}

export default async function TotwArchivePage(
  props: {
    params: Promise<{ lang: string; year: string; week: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const year = parseInt(params.year, 10);
  const week = parseInt(params.week, 10);

  if (
    isNaN(year) ||
    isNaN(week) ||
    year < 2024 ||
    year > 2030 ||
    week < 1 ||
    week > 53
  ) {
    notFound();
  }

  const weekData = await getWeek(year, week);
  if (!weekData) notFound();

  const nominees = await getNominees(weekData.id);
  const winner = nominees.find((n) => n.user_id === weekData.winner_user_id);
  const others = nominees.filter((n) => n.user_id !== weekData.winner_user_id);

  return (
    <main className="min-h-screen bg-background text-foreground">
      <header className="glass-chrome">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-6 py-4">
          <Link
            href={localePath(params.lang, "/")}
            className="font-display text-h3 font-bold text-primary"
          >
            RIVALA
          </Link>
          <Link
            href={localePath(params.lang, "/install")}
            className="rounded-lg bg-primary px-4 py-2 font-display text-caption font-bold text-background hover:bg-primary/90"
          >
            INSTALLER L&apos;APP
          </Link>
        </div>
      </header>

      <section className="mx-auto max-w-3xl px-6 py-10">
        <div className="mb-2 flex items-center gap-2">
          <span className="font-mono text-caption uppercase tracking-widest text-warning">
            TIPSTER OF THE WEEK
          </span>
          <span className="font-mono text-caption text-muted-foreground">
            · S{week} / {year}
          </span>
        </div>
        <h1
          className="font-display font-bold text-foreground"
          style={{ fontSize: "clamp(2rem, 5vw, 3rem)" }}
        >
          {weekData.status === "announced"
            ? t.totw.winner
            : weekData.status === "voting"
              ? t.totw.voteOpen
              : "Nominations"}
        </h1>

        {/* Winner */}
        {winner ? (
          <div className="mt-8 rounded-3xl border-2 border-warning/40 bg-gradient-to-br from-warning/10 via-surface-2 to-surface-3 p-8 shadow-[0_0_60px_rgba(245,197,24,0.15)]">
            <div className="mb-4 flex justify-center">
              <span className="flex items-center gap-1.5 rounded-full border border-warning/60 bg-warning/15 px-4 py-1 font-mono text-caption font-bold text-warning">
                <GlyphTrophy width={14} height={14} />
                GAGNANT
              </span>
            </div>
            <div className="flex flex-col items-center gap-3">
              {winner.avatar_url ? (
                // eslint-disable-next-line @next/next/no-img-element
                (<img
                  src={winner.avatar_url}
                  alt=""
                  width={96}
                  height={96}
                  className="h-24 w-24 rounded-full border-4 border-warning object-cover"
                />)
              ) : (
                <div className="flex h-24 w-24 items-center justify-center rounded-full border-4 border-warning bg-surface-3 text-3xl font-bold text-foreground">
                  {(winner.display_name || winner.username)[0]?.toUpperCase()}
                </div>
              )}
              <Link
                href={`/u/${winner.username}`}
                className="font-display text-h1 font-bold text-foreground hover:text-primary"
              >
                {winner.display_name || winner.username}
              </Link>
              <span className="font-mono text-caption text-muted-foreground">
                @{winner.username}
              </span>
              <div className="mt-4 flex gap-6">
                <div className="text-center">
                  <p className="font-mono text-h3 font-bold text-warning">
                    {winner.votes_count}
                  </p>
                  <p className="font-body text-micro uppercase text-muted-foreground">
                    Votes
                  </p>
                </div>
                <div className="text-center">
                  <p className="font-mono text-h3 font-bold text-primary">
                    {winner.total_weight}
                  </p>
                  <p className="font-body text-micro uppercase text-muted-foreground">
                    Poids
                  </p>
                </div>
              </div>
            </div>
          </div>
        ) : null}

        {/* Other nominees */}
        {others.length > 0 && (
          <div className="mt-10">
            <h2 className="mb-4 font-display text-h3 font-bold text-foreground">
              Autres nominés
            </h2>
            <div className="space-y-2">
              {others.map((n) => (
                <Link
                  key={n.user_id}
                  href={`/u/${n.username}`}
                  className="flex items-center gap-4 rounded-xl border border-white/5 bg-surface-2 p-4 hover:border-primary/30 hover:bg-surface-3"
                >
                  <span className="score-numerals w-8 text-center text-h3 font-bold text-muted-foreground">
                    {n.position}
                  </span>
                  {n.avatar_url ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    (<img
                      src={n.avatar_url}
                      alt=""
                      width={48}
                      height={48}
                      className="h-12 w-12 rounded-full object-cover"
                    />)
                  ) : (
                    <div className="flex h-12 w-12 items-center justify-center rounded-full bg-surface-3 font-bold text-foreground">
                      {(n.display_name || n.username)[0]?.toUpperCase()}
                    </div>
                  )}
                  <div className="flex-1">
                    <p className="font-display text-body font-bold text-foreground">
                      {n.display_name || n.username}
                    </p>
                    <p className="font-mono text-micro text-muted-foreground">
                      @{n.username} · {n.votes_count} {t.totw.votes} ·{" "}
                      {t.totw.weight} {n.total_weight}
                    </p>
                  </div>
                </Link>
              ))}
            </div>
          </div>
        )}

        <div className="mt-12 rounded-2xl border border-primary/20 bg-primary/5 p-8 text-center">
          <p className="mb-4 font-display text-h3 font-bold text-foreground">
            {t.totw.ctaTitle}
          </p>
          <Link
            href={localePath(params.lang, "/install")}
            className="inline-block rounded-xl bg-primary px-8 py-3 font-display text-body font-bold text-background hover:bg-primary/90"
          >
            {t.common.joinRivala}
          </Link>
        </div>
      </section>

      <footer className="border-t border-white/5 py-8">
        <p className="text-center font-body text-micro text-muted-foreground/40">
          © 2026 Rivala · TOTW décerné par vote communautaire
        </p>
      </footer>
    </main>
  );
}
