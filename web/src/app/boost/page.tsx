"use client";

import { useEffect, useMemo, useState } from "react";
import { createClientComponentClient } from "@supabase/auth-helpers-nextjs";
import { motion } from "framer-motion";
import {
  Check,
  ChevronRight,
  CreditCard,
  Rocket,
  Target,
  Zap,
} from "lucide-react";

const ALLOWED_SOCIAL_HOSTS = [
  "t.me",
  "telegram.me",
  "x.com",
  "twitter.com",
  "wa.me",
  "whatsapp.com",
  "chat.whatsapp.com",
  "instagram.com",
];

function isAllowedSocialUrl(value: string) {
  if (!value.trim()) return true;

  try {
    const url = new URL(value);
    const host = url.hostname.toLowerCase().replace(/^www\./, "");

    return ALLOWED_SOCIAL_HOSTS.some(
      (allowedHost) => host === allowedHost || host.endsWith(`.${allowedHost}`),
    );
  } catch {
    return false;
  }
}

type StandSlot = {
  id: string;
  description_fr: string;
  zone: string;
  price_24h_usd: number | null;
  price_7d_usd: number | null;
  price_30d_usd: number | null;
};

type StandPriceKey = "price_24h_usd" | "price_7d_usd" | "price_30d_usd";

// S73.3 dynamic pricing — joined from v_effective_stand_price.
type EffectivePrice = {
  slot_id: string;
  duration: "24h" | "7d" | "30d";
  base_price_usd: number;
  effective_price_usd: number;
  surge_active: boolean;
  event_code: string | null;
  event_name_en: string | null;
  event_name_fr: string | null;
};

export default function BoostPage() {
  const hasSupabaseConfig = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
  );
  const supabase = useMemo(
    () => (hasSupabaseConfig ? createClientComponentClient() : null),
    [hasSupabaseConfig],
  );
  const [slots, setSlots] = useState<StandSlot[]>([]);
  const [effective, setEffective] = useState<EffectivePrice[]>([]);
  const [loading, setLoading] = useState(true);
  const [selectedSlot, setSelectedSlot] = useState<StandSlot | null>(null);
  const [duration, setDuration] = useState<"24h" | "7d" | "30d">("24h");
  const [creative, setCreative] = useState({
    title: "Mes picks du jour",
    headline: "Rejoins mon canal social pour suivre mes picks vérifiés.",
    cta_text: "VOIR PROFIL",
    cta_url: "",
    bg_color: "#0D1924",
  });
  const [isCheckingOut, setIsCheckingOut] = useState(false);
  const [formError, setFormError] = useState("");

  useEffect(() => {
    async function fetchSlots() {
      if (!supabase) {
        setLoading(false);
        return;
      }

      // Catalog (base prices, sort, description) + the effective pricing
      // view (S73.3 — applies season + event multipliers). The view is a
      // public SELECT so anon + authenticated both read it.
      // try/finally: an unreachable Supabase must degrade to an empty
      // catalog, never an infinite spinner.
      try {
        const [{ data: catalog }, { data: dynamicPricing }] =
          await Promise.all([
            supabase
              .from("stand_slots")
              .select("*")
              .eq("is_active", true)
              .order("sort_order", { ascending: true }),
            supabase.from("v_effective_stand_price").select("*"),
          ]);

        setSlots(catalog || []);
        setEffective((dynamicPricing as EffectivePrice[] | null) || []);
      } catch (err) {
        console.error("[boost] catalog fetch failed:", err);
      } finally {
        setLoading(false);
      }
    }

    fetchSlots();
  }, [supabase]);

  // Lookup the effective row for the currently selected (slot, duration).
  const selectedEffective = useMemo(() => {
    if (!selectedSlot) return null;
    return (
      effective.find(
        (row) => row.slot_id === selectedSlot.id && row.duration === duration,
      ) || null
    );
  }, [effective, selectedSlot, duration]);

  // Active surge? Used both for the global banner (any slot) and the
  // per-CTA price label (selected slot+duration).
  const globalSurge = useMemo(() => {
    return effective.find(
      (row) => row.surge_active && row.event_code !== null,
    );
  }, [effective]);

  const handleCheckout = async () => {
    if (!selectedSlot) return;

    if (!isAllowedSocialUrl(creative.cta_url)) {
      setFormError(
        "Utilise uniquement un lien Telegram, X, WhatsApp ou Instagram.",
      );
      return;
    }

    setFormError("");
    setIsCheckingOut(true);

    try {
      const res = await fetch("/api/checkout", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          slotId: selectedSlot.id,
          duration,
          creative,
        }),
      });

      const { url } = await res.json();
      if (url) window.location.href = url;
    } catch (err) {
      console.error(err);
      setIsCheckingOut(false);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-background flex items-center justify-center">
        <div className="w-12 h-12 border-4 border-primary border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-background text-foreground p-4 md:p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="space-y-3">
          <div className="flex items-center gap-2 text-primary">
            <Rocket className="w-5 h-5" />
            <span className="text-xs font-black tracking-widest uppercase">
              Booste ta visibilité
            </span>
          </div>
          <h1 className="text-4xl md:text-5xl font-black italic tracking-tight">
            RIVALA STANDS
          </h1>
          <p className="text-muted-foreground text-lg max-w-2xl">
            Achète de la visibilité pour ton profil et attire plus de
            followers sur tes prochains picks.
          </p>
          <p className="text-sm text-muted-foreground max-w-3xl">
            Les stands tipsters ne peuvent renvoyer que vers tes canaux sociaux
            personnels. Les futurs stands partenaires seront gérés
            manuellement par Rivala en mode B2B et clairement étiquetés.
          </p>
          {!hasSupabaseConfig && (
            <div className="max-w-3xl rounded-2xl border border-warning/20 bg-warning/10 px-4 py-3 text-sm text-warning">
              Aperçu de configuration : les variables Supabase publiques sont absentes dans cet environnement,
              donc la réservation de stand est désactivée localement jusqu&apos;à configuration.
            </div>
          )}
          {globalSurge && (
            <div className="max-w-3xl rounded-2xl border border-amber-500/40 bg-amber-500/10 px-4 py-3 text-sm">
              <div className="flex items-center gap-2 font-bold text-amber-300">
                <Zap className="w-4 h-4 fill-current" />
                <span>SURGE ACTIF · {globalSurge.event_name_fr || globalSurge.event_name_en || globalSurge.event_code}</span>
              </div>
              <p className="text-amber-200/80 text-xs mt-1">
                Les prix des stands sont temporairement majorés tant que cet événement est en cours.
              </p>
            </div>
          )}
        </header>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-12">
          <div className="space-y-10">
            <section className="space-y-4">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Target className="w-4 h-4" /> 1. Choisis ton emplacement
              </h2>
              <div className="grid grid-cols-1 gap-3">
                {slots.map((slot) => (
                  <button
                    key={slot.id}
                    onClick={() => setSelectedSlot(slot)}
                    className={`p-4 rounded-2xl border-2 transition-all text-left ${
                      selectedSlot?.id === slot.id
                        ? "border-primary bg-primary/5 shadow-[0_0_20px_rgba(20,231,184,0.15)]"
                        : "border-white/5 bg-white/[0.02] hover:bg-white/[0.05]"
                    }`}
                  >
                    <div className="flex justify-between items-center">
                      <div>
                        <h3 className="font-bold text-lg">
                          {slot.description_fr}
                        </h3>
                        <p className="text-xs text-muted-foreground uppercase tracking-tighter">
                          ZONE: {slot.zone}
                        </p>
                      </div>
                      {selectedSlot?.id === slot.id && (
                        <div className="bg-primary text-black p-1 rounded-full">
                          <Check className="w-4 h-4" />
                        </div>
                      )}
                    </div>
                  </button>
                ))}
              </div>
            </section>

            <section className="space-y-4">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Zap className="w-4 h-4" /> 2. Durée du boost
              </h2>
              <div className="flex gap-4">
                {[
                  {
                    id: "24h",
                    label: "24 Heures",
                    priceKey: "price_24h_usd" as StandPriceKey,
                  },
                  {
                    id: "7d",
                    label: "7 Jours",
                    priceKey: "price_7d_usd" as StandPriceKey,
                  },
                  {
                    id: "30d",
                    label: "1 Mois",
                    priceKey: "price_30d_usd" as StandPriceKey,
                  },
                ].map((option) => {
                  const eff = effective.find(
                    (row) =>
                      selectedSlot &&
                      row.slot_id === selectedSlot.id &&
                      row.duration === option.id,
                  );
                  const basePrice = selectedSlot?.[option.priceKey];
                  const showSurge =
                    eff && eff.surge_active && basePrice && eff.effective_price_usd > basePrice;
                  return (
                    <button
                      key={option.id}
                      onClick={() =>
                        setDuration(option.id as "24h" | "7d" | "30d")
                      }
                      disabled={!basePrice}
                      className={`flex-1 p-4 rounded-xl border transition-all ${
                        duration === option.id
                          ? "bg-white text-black font-bold border-white"
                          : "bg-transparent border-white/10 text-muted-foreground hover:border-white/30 disabled:opacity-30"
                      }`}
                    >
                      <div className="text-xs uppercase opacity-70">
                        {option.label}
                      </div>
                      {showSurge ? (
                        <div className="space-y-1">
                          <div className="text-xs line-through opacity-50">
                            ${basePrice}
                          </div>
                          <div className="text-xl text-amber-400">
                            ${eff!.effective_price_usd}
                          </div>
                        </div>
                      ) : (
                        <div className="text-xl">
                          {basePrice ? `$${basePrice}` : "--"}
                        </div>
                      )}
                    </button>
                  );
                })}
              </div>
            </section>

            <section className="space-y-6">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Rocket className="w-4 h-4" /> 3. Personnalise ton stand
              </h2>
              <div className="space-y-4">
                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">
                    Titre principal (40 caractères)
                  </label>
                  <input
                    type="text"
                    maxLength={40}
                    value={creative.title}
                    onChange={(event) =>
                      setCreative({ ...creative, title: event.target.value })
                    }
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                </div>

                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">
                    Accroche (60 caractères)
                  </label>
                  <input
                    type="text"
                    maxLength={60}
                    value={creative.headline}
                    onChange={(event) =>
                      setCreative({ ...creative, headline: event.target.value })
                    }
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                </div>

                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">
                    Lien social (Telegram / X / WhatsApp / Instagram)
                  </label>
                  <input
                    type="text"
                    placeholder="https://t.me/mohammed_picks"
                    value={creative.cta_url}
                    onChange={(event) => {
                      setCreative({ ...creative, cta_url: event.target.value });
                      if (formError) setFormError("");
                    }}
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                  <p className="text-xs text-muted-foreground">
                    Aucun site libre. Aucun lien bookmaker. Social uniquement
                    pour les stands tipsters.
                  </p>
                </div>

                {formError && (
                  <p className="text-sm text-red-400">{formError}</p>
                )}
              </div>
            </section>

            {selectedEffective && selectedEffective.surge_active && (
              <div className="rounded-xl border border-amber-500/30 bg-amber-500/5 px-4 py-3 text-xs text-amber-200/90">
                Tu paieras le prix surge : {selectedEffective.effective_price_usd}&nbsp;$
                {selectedEffective.event_name_fr && (
                  <> · raison : {selectedEffective.event_name_fr}</>
                )}
              </div>
            )}
            <button
              onClick={handleCheckout}
              disabled={!selectedSlot || isCheckingOut || !hasSupabaseConfig}
              className="w-full bg-primary hover:bg-primary-hover disabled:bg-muted-foreground text-black font-black italic tracking-tight py-5 rounded-2xl flex items-center justify-center gap-4 transition-all transform hover:scale-[1.02] active:scale-[0.98]"
            >
              {isCheckingOut ? (
                <div className="w-6 h-6 border-2 border-black border-t-transparent rounded-full animate-spin" />
              ) : (
                <>
                  <CreditCard className="w-6 h-6" />
                  PAYER MAINTENANT SUR STRIPE
                  <ChevronRight className="w-6 h-6" />
                </>
              )}
            </button>
          </div>

          <div className="lg:sticky lg:top-8 h-fit space-y-6">
            <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest text-center">
              Aperçu en direct (app mobile)
            </h2>

            <div className="relative mx-auto w-[320px] h-[640px] bg-black rounded-[3rem] border-8 border-[#1a1a1a] shadow-2xl overflow-hidden">
              <div className="h-10 w-full flex justify-between items-center px-6 text-[10px] font-bold">
                <span>9:41</span>
                <div className="flex gap-1 items-center">
                  <Zap className="w-3 h-3 fill-current" />
                  <div className="w-4 h-2 rounded-sm border border-white" />
                </div>
              </div>

              <div className="px-4 py-2 opacity-30">
                <div className="h-10 bg-white/5 rounded-full flex items-center px-4 gap-2">
                  <Target className="w-4 h-4" />
                  <span className="text-xs">Rechercher...</span>
                </div>
              </div>

              <motion.div layout className="p-4">
                <div className="rounded-2xl p-[1px] bg-gradient-to-r from-primary to-accent">
                  <div
                    style={{ backgroundColor: creative.bg_color }}
                    className="rounded-[15px] p-5 space-y-4"
                  >
                    <div className="flex gap-4">
                      <div className="flex-1 space-y-1">
                        <span className="text-[8px] font-black text-primary tracking-widest bg-primary/10 px-2 py-0.5 rounded">
                          SPONSORISÉ
                        </span>
                        <div className="text-sm font-black text-white leading-tight mt-2 break-words">
                          {creative.title}
                        </div>
                        <div className="text-[10px] text-white/70 line-clamp-2">
                          {creative.headline}
                        </div>
                      </div>
                      <div className="w-12 h-12 rounded-full border-2 border-primary bg-white/10 flex-shrink-0 flex items-center justify-center font-bold text-xl">
                        ?
                      </div>
                    </div>
                    <div className="inline-block px-4 py-1.5 bg-primary text-black font-black text-[9px] rounded-md tracking-wider">
                      {creative.cta_text}
                    </div>
                  </div>
                </div>
              </motion.div>

              <div className="px-4 space-y-3 opacity-20">
                {[1, 2, 3].map((item) => (
                  <div
                    key={item}
                    className="h-24 bg-surface-2 rounded-xl border border-white/5"
                  />
                ))}
              </div>

              <div className="absolute bottom-0 w-full h-16 bg-surface-2 border-t border-white/5 flex items-center justify-around px-8 opacity-40">
                {[1, 2, 3, 4, 5].map((item) => (
                  <div
                    key={item}
                    className={`w-6 h-6 rounded-full bg-white/${item === 1 ? "100" : "20"}`}
                  />
                ))}
              </div>
            </div>

            <p className="text-center text-xs text-muted-foreground max-w-[280px] mx-auto">
              Ceci est une simulation de l affichage dans l accueil de l
              application Rivala.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
