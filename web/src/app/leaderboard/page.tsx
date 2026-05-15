import type { Metadata } from "next";
import Link from "next/link";

import { getSupabaseServer } from "@/lib/supabase";

export const revalidate = 60;

export const metadata: Metadata = {
  title: "Classement | Rivala",
  description:
    "Le classement des meilleurs tipsters football du moment. ROI, win rate, streak — découvre qui domine cette semaine.",
  openGraph: {
    title: "Classement | Rivala",
    description:
      "Découvre les tipsters qui dominent la semaine sur Rivala — football social prediction MENA + Europe.",
    type: "website",
    images: [{ url: "/og-image.png", width: 1200, height: 630 }],
  },
};

interface LeaderEntry {
  user_id: string;
  username: string;
  display_name: string;
  avatar_url: string | null;
  country_code: string | null;
  win_rate_lifetime: number | null;
  followers_count: number;
  is_verified: boolean;
}

async function getTopTipsters(): Promise<LeaderEntry[]> {
  const supabase = getSupabaseServer();

  // Use a join via the public tipster_profiles + profiles relation
  const { data } = await supabase
    .from("tipster_profiles")
    .select(
      `
      user_id,
      win_rate_lifetime,
      followers_count,
      is_verified,
      profiles!inner (
        username,
        display_name,
        avatar_url,
        country_code
      )
    `,
    )
    .eq("is_active", true)
    .order("win_rate_lifetime", { ascending: false, nullsFirst: false })
    .limit(50);

  if (!data) return [];

  return data.map((row: any) => ({
    user_id: row.user_id,
    username: row.profiles?.username ?? "",
    display_name: row.profiles?.display_name ?? "",
    avatar_url: row.profiles?.avatar_url ?? null,
    country_code: row.profiles?.country_code ?? null,
    win_rate_lifetime: row.win_rate_lifetime,
    followers_count: row.followers_count ?? 0,
    is_verified: row.is_verified ?? false,
  }));
}

function rankColor(rank: number): string {
  if (rank === 1) return "text-warning";
  if (rank === 2) return "text-foreground";
  if (rank === 3) return "text-warning/70";
  return "text-muted-foreground";
}

export default async function LeaderboardPage() {
  const tipsters = await getTopTipsters();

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
            INSTALLER L&apos;APP
          </Link>
        </div>
      </header>

      <section className="mx-auto max-w-3xl px-6 py-10">
        <div className="mb-8">
          <h1
            className="font-display font-bold text-foreground"
            style={{ fontSize: "clamp(2rem, 5vw, 3rem)" }}
          >
            CLASSEMENT
          </h1>
          <p className="mt-2 font-body text-body text-muted-foreground">
            Top 50 tipsters par win rate global. Mis à jour en continu.
          </p>
        </div>

        {tipsters.length === 0 ? (
          <div className="rounded-2xl border border-white/5 bg-surface-2 p-12 text-center">
            <p className="font-body text-body text-muted-foreground">
              Aucun tipster classé pour le moment.
            </p>
          </div>
        ) : (
          <div className="space-y-2">
            {tipsters.map((t, i) => (
              <Link
                key={t.user_id}
                href={`/u/${t.username}`}
                className="group flex items-center gap-4 rounded-xl border border-white/5 bg-surface-2 px-4 py-3 transition-colors hover:border-primary/30 hover:bg-surface-3"
              >
                <span
                  className={`w-10 text-center font-mono text-h3 font-bold ${rankColor(
                    i + 1,
                  )}`}
                >
                  {i + 1}
                </span>
                {t.avatar_url ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img
                    src={t.avatar_url}
                    alt=""
                    width={40}
                    height={40}
                    className="h-10 w-10 rounded-full object-cover"
                  />
                ) : (
                  <div className="flex h-10 w-10 items-center justify-center rounded-full bg-surface-3 font-bold text-foreground">
                    {(t.display_name || t.username)[0]?.toUpperCase()}
                  </div>
                )}
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2">
                    <span className="truncate font-display text-body font-bold text-foreground">
                      {t.display_name || t.username}
                    </span>
                    {t.is_verified && (
                      <span className="text-primary" aria-label="Verified">
                        ✓
                      </span>
                    )}
                  </div>
                  <span className="font-mono text-micro text-muted-foreground">
                    @{t.username} · {t.followers_count} followers
                  </span>
                </div>
                <span className="font-mono text-h3 font-bold text-profit">
                  {t.win_rate_lifetime != null
                    ? `${Math.round(t.win_rate_lifetime)}%`
                    : "—"}
                </span>
              </Link>
            ))}
          </div>
        )}

        <div className="mt-12 rounded-2xl border border-primary/20 bg-primary/5 p-8 text-center">
          <p className="mb-4 font-display text-h3 font-bold text-foreground">
            Tu veux entrer dans le classement ?
          </p>
          <p className="mb-6 font-body text-body text-muted-foreground">
            Inscris-toi sur l&apos;app, lock tes prédictions et grimpe les
            divisions.
          </p>
          <Link
            href="/install"
            className="inline-block rounded-xl bg-primary px-8 py-3 font-display text-body font-bold text-background shadow-[0_0_24px_rgba(20,231,184,0.3)] hover:bg-primary/90"
          >
            COMMENCER →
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
