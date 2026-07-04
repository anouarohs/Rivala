import { Flag } from "@/components/Flag";
import {
  GlyphBolt,
  GlyphCoin,
  GlyphLive,
  GlyphTrophy,
} from "@/components/Glyph";

/* S102 rebuild — the hero shows the REAL product, built in code (never
   AI-raster mockups, S92). A phone frame running the Rivala home: live
   derby, momentum, 1X2 picks, minted-block line, coin pill. */
export function PhoneMockup() {
  return (
    <div className="relative mx-auto w-[290px]">
      <div
        aria-hidden
        className="absolute -inset-10 rounded-[64px] opacity-30"
        style={{
          background:
            "radial-gradient(ellipse at 50% 30%, #14E7B8, transparent 70%)",
          filter: "blur(60px)",
        }}
      />
      <div className="relative rounded-[44px] border border-white/10 bg-[#0A1219] p-2 shadow-[0_24px_80px_rgba(0,0,0,0.6)]">
        <div className="relative overflow-hidden rounded-[36px] border border-white/5 bg-background">
          <div
            aria-hidden
            className="pointer-events-none absolute inset-0"
            style={{
              background:
                "radial-gradient(ellipse 90% 45% at 50% 0%, rgba(20,231,184,0.12), transparent 60%)",
            }}
          />
          <div className="flex items-center justify-between px-5 pt-3 font-mono text-[9px] text-muted-foreground/70">
            <span>21:04</span>
            <span>●●●</span>
          </div>
          <div className="flex items-center justify-between px-4 pb-3 pt-2">
            <span
              className="font-display text-body font-bold italic text-foreground"
              style={{ fontVariationSettings: "'wdth' 82, 'wght' 800" }}
            >
              RIVALA
            </span>
            <span className="score-numerals rounded-full border border-warning/30 bg-warning/10 px-2.5 py-1 text-[11px] font-bold text-warning">
              12 480 R
            </span>
          </div>

          <div className="relative mx-3 rounded-2xl border border-primary/40 bg-surface-2/90 p-3 shadow-[0_0_20px_rgba(20,231,184,0.12)]">
            <div className="mb-2 flex items-center justify-between">
              <span className="speed-slant inline-flex items-center gap-1 font-mono text-[9px] font-bold uppercase tracking-[0.14em] text-loss">
                <span className="h-1 w-1 animate-pulse rounded-full bg-loss" />
                Live · 78&apos;
              </span>
              <span className="font-mono text-[9px] text-muted-foreground">
                Derby
              </span>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Flag code="ma" size={22} alt="Maroc" />
                <span className="font-display text-caption font-bold text-foreground">
                  Maroc
                </span>
              </div>
              <span className="score-numerals text-[1.9rem] font-bold leading-none text-foreground">
                2
              </span>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Flag code="br" size={22} alt="Brésil" />
                <span className="font-display text-caption font-bold text-muted-foreground">
                  Brésil
                </span>
              </div>
              <span className="score-numerals text-[1.9rem] font-bold leading-none text-muted-foreground">
                1
              </span>
            </div>
            <div className="mt-2 h-[4px] overflow-hidden rounded-full bg-surface-3">
              <div
                className="h-full rounded-full"
                style={{
                  width: "64%",
                  background: "linear-gradient(90deg, #C1272D, #14E7B8)",
                }}
              />
            </div>
          </div>

          <div className="mx-3 mt-2 grid grid-cols-3 gap-1.5">
            {["1", "X", "2"].map((k) => (
              <div
                key={k}
                className={`score-numerals rounded-xl py-2 text-center text-caption font-bold ${
                  k === "1"
                    ? "bg-primary text-background shadow-[0_0_14px_rgba(20,231,184,0.4)]"
                    : "border border-white/10 bg-surface-2 text-muted-foreground"
                }`}
              >
                {k}
              </div>
            ))}
          </div>

          <div className="mx-3 mb-3 mt-2 flex items-center justify-between rounded-xl border border-white/5 bg-surface-3/80 px-3 py-2">
            <span className="font-mono text-[8px] uppercase tracking-[0.14em] text-muted-foreground">
              Bloc miné · a3f9c2e1
            </span>
            <span className="score-numerals text-[12px] font-bold text-profit">
              +120 R
            </span>
          </div>

          <div className="flex items-center justify-around border-t border-white/5 px-6 py-2.5 text-muted-foreground/50">
            <GlyphLive width={15} height={15} className="text-primary" />
            <GlyphBolt width={15} height={15} />
            <GlyphCoin width={17} height={17} className="text-warning/70" />
            <GlyphTrophy width={15} height={15} />
            <span className="h-[15px] w-[15px] rounded-full border border-current" />
          </div>
        </div>
      </div>
    </div>
  );
}
