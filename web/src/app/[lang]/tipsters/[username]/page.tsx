import { Metadata } from "next";

import { getDictionary, isLocale, localePath } from "@/lib/i18n";
import Link from "next/link";
import { notFound } from "next/navigation";

import { Flag } from "@/components/Flag";
import { GlyphFlame } from "@/components/Glyph";
import { VerifiedSeal } from "@/components/VerifiedSeal";
import { getSupabaseServer } from "@/lib/supabase";

// ─── Types ───────────────────────────────────────────────────────────────────

interface TipsterData {
  user_id: string;
  username: string;
  display_name: string;
  avatar_url: string | null;
  country_code: string | null;
  division: string | null;
  win_rate_lifetime: number | null;
  current_streak: number;
  total_picks: number;
  picks_won: number;
  pitch: string | null;
  is_verified: boolean;
  tipster_level: number | null;
}

// ─── Data fetching ───────────────────────────────────────────────────────────

async function getTipsterByUsername(
  username: string,
): Promise<TipsterData | null> {
  const supabase = getSupabaseServer();

  const { data, error } = await supabase
    .from("tipster_profiles")
    .select(
      `
      user_id,
      win_rate_lifetime,
      current_streak,
      total_picks,
      picks_won,
      pitch,
      is_verified,
      tipster_level,
      profiles!inner (
        username,
        display_name,
        avatar_url,
        country_code,
        division
      )
    `,
    )
    .eq("profiles.username", username)
    .maybeSingle();

  if (error || !data) return null;

  const profile = (data as any).profiles;
  return {
    user_id: data.user_id,
    username: profile.username,
    display_name: profile.display_name || profile.username,
    avatar_url: profile.avatar_url,
    country_code: profile.country_code,
    division: profile.division,
    win_rate_lifetime: data.win_rate_lifetime,
    current_streak: data.current_streak,
    total_picks: data.total_picks,
    picks_won: data.picks_won,
    pitch: data.pitch,
    is_verified: data.is_verified,
    tipster_level: data.tipster_level,
  };
}

// ─── Metadata (SEO + OG) ────────────────────────────────────────────────────

interface PageProps {
  params: Promise<{ lang: string; username: string }>;
}

export async function generateMetadata({
  params,
}: PageProps): Promise<Metadata> {
  const { lang, username } = await params;
  const tipster = await getTipsterByUsername(username);
  if (!isLocale(lang)) notFound();
  const t = await getDictionary(lang);

  if (!tipster) {
    return { title: t.tipsters.notFoundTitle };
  }

  const winRate = tipster.win_rate_lifetime
    ? `${Math.round(tipster.win_rate_lifetime)}%`
    : "—";

  const title = `@${tipster.username} · ${winRate} win rate · Rivala`;
  const description = tipster.pitch
    ? tipster.pitch
    : `${tipster.display_name} — ${tipster.total_picks} picks, ${tipster.picks_won} gagnés. Suis-le sur Rivala.`;

  return {
    title,
    description,
    openGraph: {
      title,
      description,
      url: `https://rivala.app/tipsters/${tipster.username}`,
      siteName: "Rivala",
      type: "profile",
      images: [
        {
          url: `/api/og/tipster?username=${tipster.username}`,
          width: 1200,
          height: 630,
          alt: `Stats de @${tipster.username} sur Rivala`,
        },
      ],
    },
    twitter: {
      card: "summary_large_image",
      title,
      description,
      images: [`/api/og/tipster?username=${tipster.username}`],
    },
  };
}

// ─── Page Component ──────────────────────────────────────────────────────────

export default async function TipsterPage({ params }: PageProps) {
  const { lang, username } = await params;
  if (!isLocale(lang)) notFound();
  const t = await getDictionary(lang);
  const tipster = await getTipsterByUsername(username);

  if (!tipster) {
    return (
      <main className="flex min-h-screen items-center justify-center bg-background">
        <div className="text-center">
          <h1 className="font-display text-h2 font-bold text-foreground">
            {t.tipsters.notFound}
          </h1>
          <p className="mt-2 font-body text-body text-muted-foreground">
            {t.tipsters.disabled}
          </p>
          <Link
            href={localePath(lang, "/")}
            className="mt-6 inline-block rounded-xl bg-primary px-6 py-3 font-display font-bold text-background hover:bg-primary/90"
          >
            {t.tipsters.backToRivala}
          </Link>
        </div>
      </main>
    );
  }

  const winRate = tipster.win_rate_lifetime
    ? `${Math.round(tipster.win_rate_lifetime)}%`
    : "—";

  const deepLink = `rivala://tipster/${tipster.user_id}`;
  // Store URLs intentionally not rendered yet: the app is pre-launch
  // (evergreen positioning, S97 — no dated promises on any surface).
  // Rendering placeholder store IDs would fail Apple/Google review and
  // embarrass the brand on every share, so the official badges sit in a
  // disabled "bientôt" state until the founder ships real SKUs.

  return (
    <main className="min-h-screen bg-background text-foreground">
      {/* Hero Section */}
      <div className="mx-auto max-w-md px-6 py-12">
        {/* Header */}
        <div className="mb-8 text-center">
          <Link
            href={localePath(lang, "/")}
            className="font-display text-sm font-bold tracking-wider text-primary"
          >
            RIVALA
          </Link>
          <p className="mt-1 font-mono text-micro text-muted-foreground/60">
            rivala.app
          </p>
        </div>

        {/* Profile Card */}
        <div className="animate-slide-up rounded-3xl border border-primary/20 bg-surface-2 p-8 text-center">
          {/* Avatar */}
          <div className="mx-auto mb-4 flex h-20 w-20 items-center justify-center rounded-full border-2 border-primary/40 bg-surface-3">
            {tipster.avatar_url ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                src={tipster.avatar_url}
                alt={tipster.username}
                className="h-full w-full rounded-full object-cover"
              />
            ) : (
              <span className="font-display text-2xl font-bold text-primary">
                {tipster.username[0]?.toUpperCase()}
              </span>
            )}
          </div>

          {/* Username */}
          <h1 className="flex items-center justify-center gap-2 font-display text-2xl font-bold">
            @{tipster.username}
            {tipster.is_verified && <VerifiedSeal size={20} />}
          </h1>
          {tipster.display_name !== tipster.username && (
            <p className="mt-1 text-sm text-muted-foreground">
              {tipster.display_name}
            </p>
          )}

          {/* Division + country */}
          <div className="mt-3 flex items-center justify-center gap-2">
            {tipster.division && (
              <span className="inline-block rounded-full border border-primary/40 bg-primary/10 px-3 py-1 font-mono text-xs font-bold text-primary">
                {tipster.division.toUpperCase()}
              </span>
            )}
            {tipster.country_code && (
              <Flag code={tipster.country_code} size={20} />
            )}
          </div>

          {/* Stats */}
          <div className="mt-8 grid grid-cols-3 gap-4 rounded-2xl bg-surface-3 p-4">
            <div>
              <p className="font-mono text-xl font-bold text-profit">
                {winRate}
              </p>
              <p className="mt-1 font-mono text-[10px] text-muted-foreground">
                WIN RATE
              </p>
            </div>
            <div>
              <p className="flex items-center justify-center gap-1 font-mono text-xl font-bold text-foreground">
                {tipster.current_streak > 0 ? (
                  <>
                    <GlyphFlame
                      width={16}
                      height={16}
                      className="text-warning"
                    />
                    {tipster.current_streak}
                  </>
                ) : (
                  "—"
                )}
              </p>
              <p className="mt-1 font-mono text-[10px] text-muted-foreground">
                STREAK
              </p>
            </div>
            <div>
              <p className="font-mono text-xl font-bold text-foreground">
                {tipster.total_picks}
              </p>
              <p className="mt-1 font-mono text-[10px] text-muted-foreground">
                PICKS
              </p>
            </div>
          </div>

          {/* Pitch */}
          {tipster.pitch && (
            <p className="mt-6 text-sm italic text-secondary-foreground">
              &laquo; {tipster.pitch} &raquo;
            </p>
          )}
        </div>

        {/* CTA */}
        <div className="mt-8 space-y-3">
          <a
            href={deepLink}
            className="block w-full rounded-2xl bg-primary py-4 text-center font-display text-lg font-bold text-background transition-colors hover:bg-primary/90"
          >
            {t.tipsters.follow.replace("{username}", tipster.username)}
          </a>

          <div className="flex items-center justify-center gap-3 opacity-70">
            <div
              aria-disabled="true"
              className="flex flex-1 cursor-not-allowed items-center justify-center"
              title={t.install.appStoreSoon}
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/store/app-store-badge.svg"
                alt={t.install.appStoreSoon}
                className="h-12 w-auto"
              />
            </div>
            <div
              aria-disabled="true"
              className="flex flex-1 cursor-not-allowed items-center justify-center"
              title={t.install.playSoon}
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src="/store/google-play-badge.svg"
                alt={t.install.playSoon}
                className="h-12 w-auto"
              />
            </div>
          </div>
          <p className="mt-2 text-center font-mono text-[10px] uppercase tracking-widest text-primary/60">
            {t.common.soonStores}
          </p>
        </div>

        {/* Footer */}
        <div className="mt-12 text-center">
          <p className="text-xs text-muted-foreground/60">
            {t.common.noBets}
          </p>
        </div>
      </div>
    </main>
  );
}
