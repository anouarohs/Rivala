'use client'

import { useState, useEffect } from 'react'
import { createClientComponentClient } from '@supabase/auth-helpers-nextjs'
import { motion, AnimatePresence } from 'framer-motion'
import { Zap, Rocket, Target, CreditCard, ChevronRight, Check } from 'lucide-react'

export default function BoostPage() {
  const supabase = createClientComponentClient()
  const [slots, setSlots] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedSlot, setSelectedSlot] = useState<any>(null)
  const [duration, setDuration] = useState<'24h' | '7d' | '30d'>('24h')
  const [creative, setCreative] = useState({
    title: 'Mon Super Prono',
    headline: 'Rejoint ma communauté VIP maintenant !',
    cta_text: 'VOIR PROFIL',
    cta_url: '',
    bg_color: '#0D1924',
  })
  const [isCheckingOut, setIsCheckingOut] = useState(false)

  useEffect(() => {
    async function fetchSlots() {
      const { data } = await supabase
        .from('stand_slots')
        .select('*')
        .eq('is_active', true)
        .order('sort_order', { ascending: true })
      setSlots(data || [])
      setLoading(false)
    }
    fetchSlots()
  }, [supabase])

  const handleCheckout = async () => {
    if (!selectedSlot) return
    setIsCheckingOut(true)
    try {
      const res = await fetch('/api/checkout', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          slotId: selectedSlot.id,
          duration,
          creative,
        }),
      })
      const { url } = await res.json()
      if (url) window.location.href = url
    } catch (err) {
      console.error(err)
      setIsCheckingOut(false)
    }
  }

  if (loading) {
    return (
      <div className="min-h-screen bg-background flex items-center justify-center">
        <div className="w-12 h-12 border-4 border-primary border-t-transparent rounded-full animate-spin" />
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-[#050E12] text-foreground p-4 md:p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        {/* Header */}
        <header className="space-y-2">
          <div className="flex items-center gap-2 text-primary">
            <Rocket className="w-5 h-5" />
            <span className="text-xs font-black tracking-widest uppercase">Boost Visibility</span>
          </div>
          <h1 className="text-4xl md:text-5xl font-black italic tracking-tight">RIVALA STANDS</h1>
          <p className="text-muted-foreground text-lg max-w-2xl">
            Achetez de la visibilité pour votre profil et attirez plus de followers sur vos prochains pronos.
          </p>
        </header>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-12">
          {/* Configuration Area */}
          <div className="space-y-10">
            {/* Step 1: Select Slot */}
            <section className="space-y-4">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Target className="w-4 h-4" /> 1. Choisissez un emplacement
              </h2>
              <div className="grid grid-cols-1 gap-3">
                {slots.map((slot) => (
                  <button
                    key={slot.id}
                    onClick={() => setSelectedSlot(slot)}
                    className={`p-4 rounded-2xl border-2 transition-all text-left ${
                      selectedSlot?.id === slot.id
                        ? 'border-primary bg-primary/5 shadow-[0_0_20px_rgba(20,231,184,0.15)]'
                        : 'border-white/5 bg-white/[0.02] hover:bg-white/[0.05]'
                    }`}
                  >
                    <div className="flex justify-between items-center">
                      <div>
                        <h3 className="font-bold text-lg">{slot.description_fr}</h3>
                        <p className="text-xs text-muted-foreground uppercase tracking-tighter">ZONE: {slot.zone}</p>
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

            {/* Step 2: Select Duration */}
            <section className="space-y-4">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Zap className="w-4 h-4" /> 2. Durée du Boost
              </h2>
              <div className="flex gap-4">
                {[
                  { id: '24h', label: '24 Heures', priceKey: 'price_24h_usd' },
                  { id: '7d', label: '7 Jours', priceKey: 'price_7d_usd' },
                  { id: '30d', label: '1 Mois', priceKey: 'price_30d_usd' },
                ].map((d) => (
                  <button
                    key={d.id}
                    onClick={() => setDuration(d.id as any)}
                    disabled={!selectedSlot?.[d.priceKey]}
                    className={`flex-1 p-4 rounded-xl border transition-all ${
                      duration === d.id
                        ? 'bg-white text-black font-bold border-white'
                        : 'bg-transparent border-white/10 text-muted-foreground hover:border-white/30 disabled:opacity-30'
                    }`}
                  >
                    <div className="text-xs uppercase opacity-70">{d.label}</div>
                    <div className="text-xl">
                      {selectedSlot?.[d.priceKey] ? `$${selectedSlot[d.priceKey]}` : '--'}
                    </div>
                  </button>
                ))}
              </div>
            </section>

            {/* Step 3: Creative Editor */}
            <section className="space-y-6">
              <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest flex items-center gap-2">
                <Rocket className="w-4 h-4" /> 3. Personnalisez votre Stand
              </h2>
              <div className="space-y-4">
                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">Titre principal (40 chars)</label>
                  <input
                    type="text"
                    maxLength={40}
                    value={creative.title}
                    onChange={(e) => setCreative({ ...creative, title: e.target.value })}
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                </div>
                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">Accroche (60 chars)</label>
                  <input
                    type="text"
                    maxLength={60}
                    value={creative.headline}
                    onChange={(e) => setCreative({ ...creative, headline: e.target.value })}
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                </div>
                <div className="space-y-2">
                  <label className="text-xs text-muted-foreground uppercase font-bold">Lien personnalisé (Telegram/URL)</label>
                  <input
                    type="text"
                    placeholder="https://t.me/mohammed_picks"
                    value={creative.cta_url}
                    onChange={(e) => setCreative({ ...creative, cta_url: e.target.value })}
                    className="w-full bg-white/[0.05] border border-white/10 rounded-xl px-4 py-3 outline-none focus:border-primary transition-colors"
                  />
                </div>
              </div>
            </section>

            {/* Checkout Action */}
            <button
              onClick={handleCheckout}
              disabled={!selectedSlot || isCheckingOut}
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

          {/* Preview Area */}
          <div className="lg:sticky lg:top-8 h-fit space-y-6">
            <h2 className="text-sm font-bold text-muted-foreground uppercase tracking-widest text-center">
              Aperçu en direct (Mobile App)
            </h2>
            
            <div className="relative mx-auto w-[320px] h-[640px] bg-black rounded-[3rem] border-8 border-[#1a1a1a] shadow-2xl overflow-hidden">
              {/* Fake StatusBar */}
              <div className="h-10 w-full flex justify-between items-center px-6 text-[10px] font-bold">
                <span>9:41</span>
                <div className="flex gap-1 items-center">
                  <Zap className="w-3 h-3 fill-current" />
                  <div className="w-4 h-2 rounded-sm border border-white" />
                </div>
              </div>

              {/* App Search Bar Wrapper */}
              <div className="px-4 py-2 opacity-30">
                <div className="h-10 bg-white/5 rounded-full flex items-center px-4 gap-2">
                   <Target className="w-4 h-4" />
                   <span className="text-xs">Rechercher...</span>
                </div>
              </div>

              {/* THE STAND PREVIEW */}
              <motion.div 
                layout
                className="p-4"
              >
                <div className="rounded-2xl p-[1px] bg-gradient-to-r from-primary to-accent">
                   <div style={{ backgroundColor: creative.bg_color }} className="rounded-[15px] p-5 space-y-4">
                      <div className="flex gap-4">
                        <div className="flex-1 space-y-1">
                          <span className="text-[8px] font-black text-primary tracking-widest bg-primary/10 px-2 py-0.5 rounded">SPONSORISÉ</span>
                          <div className="text-sm font-black text-white leading-tight mt-2 break-words">{creative.title}</div>
                          <div className="text-[10px] text-white/70 line-clamp-2">{creative.headline}</div>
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

              {/* Fake Match List */}
              <div className="px-4 space-y-3 opacity-20">
                {[1, 2, 3].map((i) => (
                  <div key={i} className="h-24 bg-surface-2 rounded-xl border border-white/5" />
                ))}
              </div>

              {/* Fake Bottom Nav */}
              <div className="absolute bottom-0 w-full h-16 bg-surface-2 border-t border-white/5 flex items-center justify-around px-8 opacity-40">
                {[1, 2, 3, 4, 5].map((i) => (
                   <div key={i} className={`w-6 h-6 rounded-full bg-white/${i === 1 ? '100' : '20'}`} />
                ))}
              </div>
            </div>

            <p className="text-center text-xs text-muted-foreground max-w-[280px] mx-auto">
              Ceci est une simulation de l'affichage dans l'accueil de l'application Rivala.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
