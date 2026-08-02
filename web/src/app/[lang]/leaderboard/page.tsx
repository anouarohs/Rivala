import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";

import { Flag as FlagSvg } from "@/components/Flag";
import { VerifiedSeal } from "@/components/VerifiedSeal";
import { getSupabaseServer } from "@/lib/supabase";
import { getDictionary, isLocale, localePath } from "@/lib/i18n";
import type { Dictionary, Locale } from "@/lib/i18n";

export const revalidate = 60;

// S120 — les metadonnees etaient un objet STATIQUE en francais : le titre et
// la description d'une page indexee par langue ne peuvent pas etre constants.
// Les deux cles `leaderboard.*` existaient deja dans les dictionnaires, lues
// par personne.
export async function generateMetadata(
  props: {
    params: Promise<{ lang: string }>;
  }
): Promise<Metadata> {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const title = `${t.leaderboard.title} | Rivala`;
  return {
    title,
    description: t.leaderboard.description,
    openGraph: {
      title,
      description: t.leaderboard.ogDescription,
      type: "website",
      images: [{ url: "/og-image.png", width: 1200, height: 630 }],
    },
  };
}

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

/** Self-hosted SVG flag (mirrored from the app bundle, 255 countries) —
 *  same "real assets, never hand-drawn" doctrine as the app's CountryFlag
 *  (S92). Renders nothing when the code is absent. */
function Flag({ code }: { code: string | null }) {
  if (!code) return null;
  return <FlagSvg code={code} size={18} className="shrink-0" />;
}

function Avatar({
  entry,
  sizeClass,
}: {
  entry: LeaderEntry;
  sizeClass: string;
}) {
  if (entry.avatar_url) {
    return (
      // eslint-disable-next-line @next/next/no-img-element
      <img
        src={entry.avatar_url}
        alt=""
        className={`${sizeClass} rounded-full object-cover`}
      />
    );
  }
  return (
    <div
      className={`${sizeClass} flex items-center justify-center rounded-full bg-surface-3 font-display font-bold text-foreground`}
    >
      {(entry.display_name || entry.username)[0]?.toUpperCase()}
    </div>
  );
}

const PODIUM = [
  {
    // rank 1 — gold
    ring: "ring-warning/70",
    glow: "shadow-[0_0_40px_rgba(255,184,48,0.18)]",
    label: "text-warning",
    border: "border-warning/30",
  },
  {
    // rank 2 — silver
    ring: "ring-white/40",
    glow: "",
    label: "text-foreground/80",
    border: "border-white/15",
  },
  {
    // rank 3 — bronze
    ring: "ring-orange-300/40",
    glow: "",
    label: "text-orange-300/80",
    border: "border-orange-300/20",
  },
] as const;

function PodiumCard({
  entry,
  rank,
  lang,
  t,
}: {
  entry: LeaderEntry;
  rank: number;
  lang: Locale;
  t: Dictionary;
}) {
  const s = PODIUM[rank - 1];
  const first = rank === 1;
  return (
    <Link
      href={localePath(lang, `/u/${entry.username}`)}
      className={`group flex flex-col items-center rounded-2xl border ${s.border} bg-surface-2 px-4 ${
        first ? "py-8 sm:-mt-4" : "py-6"
      } ${s.glow} animate-slide-up transition-colors hover:bg-surface-3`}
      style={{ animationDelay: `${rank * 80}ms`, animationFillMode: "both" }}
    >
      <span className={`font-mono text-caption font-bold ${s.label}`}>
        #{rank}
      </span>
      <div className={`mt-3 rounded-full ring-2 ${s.ring} p-0.5`}>
        <Avatar entry={entry} sizeClass={first ? "h-20 w-20" : "h-14 w-14"} />
      </div>
      <div className="mt-3 flex max-w-full items-center gap-1.5">
        <span className="truncate font-display text-body font-bold text-foreground">
          {entry.display_name || entry.username}
        </span>
        {entry.is_verified && <VerifiedSeal />}
      </div>
      <div className="mt-1 flex items-center gap-1.5">
        <Flag code={entry.country_code} />
        <span className="font-mono text-micro text-muted-foreground">
          @{entry.username}
        </span>
      </div>
      <span
        className={`score-numerals mt-3 font-bold text-profit ${
          first ? "text-h2" : "text-h3"
        }`}
      >
        {entry.win_rate_lifetime != null
          ? `${Math.round(entry.win_rate_lifetime)}%`
          : "—"}
      </span>
      <span className="font-mono text-micro text-muted-foreground/60">
        {t.leaderboard.winRate}
      </span>
    </Link>
  );
}

export default async function LeaderboardPage(
  props: {
    params: Promise<{ lang: string }>;
  }
) {
  const params = await props.params;
  if (!isLocale(params.lang)) notFound();
  const t = await getDictionary(params.lang);
  const lang = params.lang;
  const tipsters = await getTopTipsters();
  const podium = tipsters.slice(0, 3);
  const rest = tipsters.slice(3);

  return (
    <main className="min-h-screen bg-background text-foreground">
      <header className="glass-chrome">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-6 py-4">
          <Link
            href={localePath(lang, "/")}
            className="font-display text-h3 font-bold text-primary"
          >
            RIVALA
          </Link>
          <Link
            href={localePath(lang, "/install")}
            className="rounded-lg bg-primary px-4 py-2 font-display text-caption font-bold text-background hover:bg-primary/90"
          >
            {t.common.installApp}
          </Link>
        </div>
      </header>

      <section className="relative mx-auto max-w-3xl px-6 py-10">
        {/* Ambient podium glow */}
        <div
          aria-hidden
          className="pointer-events-none absolute inset-x-0 top-0 h-72"
          style={{
            background:
              "radial-gradient(ellipse 60% 100% at 50% 0%, rgba(20,231,184,0.07), transparent)",
          }}
        />

        <div className="mb-8">
          <h1
            className="font-display font-bold text-foreground"
            style={{ fontSize: "clamp(2rem, 5vw, 3rem)" }}
          >
            {t.leaderboard.title}
          </h1>
          <p className="mt-2 font-body text-body text-muted-foreground">
            {t.leaderboard.subtitle}
          </p>
        </div>

        {tipsters.length === 0 ? (
          <div className="rounded-2xl border border-white/5 bg-surface-2 p-12 text-center">
            <p className="font-body text-body text-muted-foreground">
              {t.leaderboard.empty}
            </p>
          </div>
        ) : (
          <>
            {/* Podium — #2 · #1 · #3 on desktop, stacked 1-2-3 on mobile */}
            {podium.length === 3 && (
              <div className="mb-6 grid grid-cols-1 gap-3 sm:grid-cols-3 sm:items-start">
                <div className="sm:order-2">
                  <PodiumCard entry={podium[0]} rank={1} lang={lang} t={t} />
                </div>
                <div className="sm:order-1 sm:mt-6">
                  <PodiumCard entry={podium[1]} rank={2} lang={lang} t={t} />
                </div>
                <div className="sm:order-3 sm:mt-6">
                  <PodiumCard entry={podium[2]} rank={3} lang={lang} t={t} />
                </div>
              </div>
            )}

            <div className="space-y-2">
              {/* La variable de boucle s'appelait `t`, comme le dictionnaire :
                  elle l'aurait masque dans tout le corps du map. Renommee
                  `entry`, ce que fait deja `PodiumCard` juste au-dessus. */}
              {(podium.length === 3 ? rest : tipsters).map((entry, i) => {
                const rank = podium.length === 3 ? i + 4 : i + 1;
                return (
                  <Link
                    key={entry.user_id}
                    href={localePath(lang, `/u/${entry.username}`)}
                    className="group flex animate-slide-up items-center gap-4 rounded-xl border border-white/5 bg-surface-2 px-4 py-3 transition-colors hover:border-primary/30 hover:bg-surface-3"
                    style={{
                      animationDelay: `${Math.min(i, 12) * 40 + 300}ms`,
                      animationFillMode: "both",
                    }}
                  >
                    <span className="w-10 text-center font-mono text-h3 font-bold text-muted-foreground">
                      {rank}
                    </span>
                    <Avatar entry={entry} sizeClass="h-10 w-10" />
                    <div className="min-w-0 flex-1">
                      <div className="flex items-center gap-2">
                        <span className="truncate font-display text-body font-bold text-foreground">
                          {entry.display_name || entry.username}
                        </span>
                        {entry.is_verified && <VerifiedSeal size={13} />}
                        <Flag code={entry.country_code} />
                      </div>
                      <span className="font-mono text-micro text-muted-foreground">
                        @{entry.username} · {entry.followers_count}{" "}
                        {t.leaderboard.followers}
                      </span>
                    </div>
                    <span className="score-numerals text-h3 font-bold text-profit">
                      {entry.win_rate_lifetime != null
                        ? `${Math.round(entry.win_rate_lifetime)}%`
                        : "—"}
                    </span>
                  </Link>
                );
              })}
            </div>
          </>
        )}

        <div className="mt-12 rounded-2xl border border-primary/20 bg-primary/5 p-8 text-center">
          <p className="mb-4 font-display text-h3 font-bold text-foreground">
            {t.leaderboard.ctaTitle}
          </p>
          <p className="mb-6 font-body text-body text-muted-foreground">
            {t.leaderboard.ctaBody}
          </p>
          <Link
            href={localePath(lang, "/install")}
            className="inline-block rounded-xl bg-primary px-8 py-3 font-display text-body font-bold text-background shadow-[0_0_24px_rgba(20,231,184,0.3)] hover:bg-primary/90"
          >
            {t.common.getStarted}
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
