import { Metadata } from "next";
import { createClient } from "@supabase/supabase-js";
import Link from "next/link";

// ─── Supabase client (server-side) ───────────────────────────────────────────

const supabaseUrl =
  process.env.NEXT_PUBLIC_SUPABASE_URL || "http://127.0.0.1:54321";
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "";

function getSupabase() {
  return createClient(supabaseUrl, supabaseAnonKey);
}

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
  const supabase = getSupabase();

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
  params: Promise<{ username: string }>;
}

export async function generateMetadata({
  params,
}: PageProps): Promise<Metadata> {
  const { username } = await params;
  const tipster = await getTipsterByUsername(username);

  if (!tipster) {
    return { title: "Tipster not found — Rivala" };
  }

  const winRate = tipster.win_rate_lifetime
    ? `${Math.round(tipster.win_rate_lifetime)}%`
    : "—";

  const title = `@${tipster.username} · ${winRate} win rate · Rivala`;
  const description = tipster.pitch
    ? tipster.pitch
    : `${tipster.display_name} — ${tipster.total_picks} picks, ${tipster.picks_won} wins. Follow on Rivala.`;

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
          alt: `@${tipster.username} stats on Rivala`,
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
  const { username } = await params;
  const tipster = await getTipsterByUsername(username);

  if (!tipster) {
    return (
      <main className="min-h-screen flex items-center justify-center bg-[#050E12]">
        <div className="text-center">
          <h1 className="text-2xl font-bold text-white font-space-grotesk">
            Tipster not found
          </h1>
          <p className="text-gray-400 mt-2">
            This profile may have been deactivated.
          </p>
          <Link
            href="/"
            className="mt-6 inline-block px-6 py-3 bg-[#14E7B8] text-black font-bold rounded-xl"
          >
            Back to Rivala
          </Link>
        </div>
      </main>
    );
  }

  const winRate = tipster.win_rate_lifetime
    ? `${Math.round(tipster.win_rate_lifetime)}%`
    : "—";

  const deepLink = `rivala://tipster/${tipster.user_id}`;
  // Store URLs intentionally not rendered yet: app is pre-launch (kickoff
  // 2026-06-10). Rendering placeholder IDs would fail Apple/Google review
  // and embarrass the brand on every share. The buttons below show the
  // official Rivala-branded SVG badges in a "Coming soon" disabled state.

  return (
    <main className="min-h-screen bg-[#050E12] text-white">
      {/* Hero Section */}
      <div className="max-w-md mx-auto px-6 py-12">
        {/* Header */}
        <div className="text-center mb-8">
          <p className="text-[#14E7B8] font-mono text-sm tracking-wider mb-2">
            RIVALA
          </p>
          <p className="text-gray-500 text-xs">rivala.app</p>
        </div>

        {/* Profile Card */}
        <div className="bg-[#071018] border border-[#14E7B8]/20 rounded-3xl p-8 text-center">
          {/* Avatar */}
          <div className="w-20 h-20 mx-auto rounded-full bg-[#0D1924] border-2 border-[#14E7B8]/40 flex items-center justify-center mb-4">
            {tipster.avatar_url ? (
              <img
                src={tipster.avatar_url}
                alt={tipster.username}
                className="w-full h-full rounded-full object-cover"
              />
            ) : (
              <span className="text-2xl font-bold text-[#14E7B8]">
                {tipster.username[0]?.toUpperCase()}
              </span>
            )}
          </div>

          {/* Username */}
          <h1 className="text-2xl font-bold font-space-grotesk">
            @{tipster.username}
          </h1>
          {tipster.display_name !== tipster.username && (
            <p className="text-gray-400 text-sm mt-1">{tipster.display_name}</p>
          )}

          {/* Division Badge */}
          {tipster.division && (
            <span className="inline-block mt-3 px-3 py-1 text-xs font-mono font-bold rounded-full border border-[#14E7B8]/40 text-[#14E7B8] bg-[#14E7B8]/10">
              {tipster.division.toUpperCase()}
            </span>
          )}

          {/* Verified Badge */}
          {tipster.is_verified && (
            <span className="inline-block ml-2 mt-3 px-3 py-1 text-xs font-mono font-bold rounded-full border border-blue-400/40 text-blue-400 bg-blue-400/10">
              VERIFIED ✓
            </span>
          )}

          {/* Stats */}
          <div className="grid grid-cols-3 gap-4 mt-8 p-4 bg-[#0D1924] rounded-2xl">
            <div>
              <p className="text-xl font-bold font-mono text-white">
                {winRate}
              </p>
              <p className="text-[10px] font-mono text-gray-500 mt-1">
                WIN RATE
              </p>
            </div>
            <div>
              <p className="text-xl font-bold font-mono text-white">
                {tipster.current_streak > 0
                  ? `🔥${tipster.current_streak}`
                  : "—"}
              </p>
              <p className="text-[10px] font-mono text-gray-500 mt-1">STREAK</p>
            </div>
            <div>
              <p className="text-xl font-bold font-mono text-white">
                {tipster.total_picks}
              </p>
              <p className="text-[10px] font-mono text-gray-500 mt-1">PICKS</p>
            </div>
          </div>

          {/* Pitch */}
          {tipster.pitch && (
            <p className="mt-6 text-sm text-gray-300 italic">
              &laquo; {tipster.pitch} &raquo;
            </p>
          )}
        </div>

        {/* CTA */}
        <div className="mt-8 space-y-3">
          <a
            href={deepLink}
            className="block w-full py-4 bg-[#14E7B8] text-black font-bold text-center rounded-2xl font-space-grotesk text-lg hover:bg-[#12d4a8] transition-colors"
          >
            Suivre @{tipster.username} sur Rivala
          </a>

          <div className="flex gap-3 items-center justify-center opacity-70">
            <div
              aria-disabled="true"
              className="flex-1 flex items-center justify-center cursor-not-allowed"
              title="App Store launch · June 10, 2026"
            >
              <img
                src="/store/app-store-badge.svg"
                alt="Download on the App Store (coming soon)"
                className="h-12 w-auto"
              />
            </div>
            <div
              aria-disabled="true"
              className="flex-1 flex items-center justify-center cursor-not-allowed"
              title="Google Play launch · June 10, 2026"
            >
              <img
                src="/store/google-play-badge.svg"
                alt="Get it on Google Play (coming soon)"
                className="h-12 w-auto"
              />
            </div>
          </div>
          <p className="text-center text-[10px] font-mono uppercase tracking-widest text-[#14E7B8]/60 mt-2">
            Stores · June 10 · 2026
          </p>
        </div>

        {/* Footer */}
        <div className="mt-12 text-center">
          <p className="text-gray-600 text-xs">
            Rivala · Coins virtuels uniquement · Pas de paris
          </p>
        </div>
      </div>
    </main>
  );
}
