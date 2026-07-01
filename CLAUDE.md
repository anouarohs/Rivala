# CLAUDE.md — Rivala working context (read this first, every session)

> Loaded up-front into every agent session. Keep it **dense + current**. This is
> the contract for how to work here so output stays premium, coherent, and
> non-hallucinated. Deep detail lives in `docs/` (indexed at the end).

## What Rivala is
A **gamified, social, football-prediction super-app** for the **MENA + Francophone
mainstream** — the virtual-coin, halal-friendly, ad-monetized layer on the
2026 prediction-market boom (WC2026 is LIVE, hard-launch window). **Flutter**
(mobile) + **Supabase** (Postgres + Edge Functions) + a **Next.js web companion**
(`web/`). Not real-money gambling: virtual coins, no cashout, no chance-for-cash
(Apple 5.3.4 clean).

The pillars: **prediction + tipster (sells stands) + leaderboard** (skill core) ·
**coin farming** (POWER mining, wheel, shootout, scratch, quiz, daily, derby) ·
**social** (chatrooms per match/league/country/continent, quests) ·
**monetization** (rewarded ADS = the scalable revenue engine · IAP: premium ×1.5,
cosmetics, WC pass · stands = B2B). Tokenomics: every earned coin is SHA-256
hash-chained in `mining_blocks` for a future tokenization/airdrop.

## Stack
- Flutter 3.41 · Riverpod 2 · go_router (StatefulShellRoute, 5 tabs) ·
  easy_localization (fr/en/**ar**=RTL) · fpdart `Either<Failure,T>` ·
  cached_network_image · flutter_svg · flutter_animate.
- Supabase: 137+ migrations (`supabase/migrations/NNNN_*.sql`), 27 Edge Functions
  (`supabase/functions/*/index.ts`, Deno/TypeScript), RLS everywhere, Realtime.

## NON-NEGOTIABLE GATES (before any commit)
1. **`cd app && flutter analyze --no-fatal-infos`** must be **0 errors / 0 warnings**
   (infos are baseline noise, ~1000+). `flutter test` is **BLOCKED locally on
   Windows** (path-with-spaces native-assets bug) → rely on analyze; tests run in
   CI (Ubuntu, `.github/workflows/flutter-ci.yml`).
3. **i18n parity is law (LAW-27):** any user-facing string uses `.tr()`; every new
   key exists in **all three** `app/assets/translations/{fr,en,ar}.json` with
   identical nesting. Verify with a JSON parse + key-count check per locale.
4. **Migrations are append-only (LAW-06):** never edit a shipped migration; add a
   new `NNNN_*.sql` (next free number — check the highest). `CREATE OR REPLACE`
   for functions is fine. Enum changes = `ALTER TYPE ... ADD VALUE IF NOT EXISTS`.
5. **Commit atomically to `origin/main`** with a descriptive body; end messages
   with the `Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>` trailer.

## DOCTRINE (don't violate)
- **Economy fairness (S91):** WIN by skill (free, **rank is unbuyable + never
  ad-gated**), BUY expression (cosmetics/premium — never power/rank), WATCH ads to
  accelerate the *farming* loops only. Ads = revenue engine (opt-in, ~8/day cap);
  keep coin emission ~flat while maximizing monetized views.
- **The skill core is sacred:** prediction + tipster + leaderboard stay
  skill-pure and **ad-free**. Ads/quests only touch mining/wheel/scratch/quiz/
  derby/daily.
- **Economy is server-authoritative:** prices/rewards live in `feature_flags` or
  server catalogs, NEVER trusted from the client. `credit_coins` is the single
  faucet; sinks debit `coins_balance` + insert a negative `coin_transactions`.
- **Tokenomics:** every non-purchased positive credit auto-mines a hash-chained
  `mining_blocks` row (excludes IAP/refund/sinks) — for a future airdrop. It is
  NOT yet airdrop-grade (see `RIVALA_S94_QA_AUDIT_MASTER.md` B9).
- **Visual doctrine (S92):** never hand-draw / never ship AI-raster junk. Use
  premium open-source sets: real flags (SVG, `CountryFlag`), club logos (API CDN
  via `TeamCrest`), avatars (**DiceBear**, `RivalaAvatar` seed), emoji (**Twemoji**),
  badges (**PremiumChip** + Material glyphs), Arabic font (IBM Plex, bundled).
  **No real club logos bundled** (trademark) — API runtime only. **No purple**
  except the Ultra division + wheel. Anchor `#050E12`, teal `#14E7B8`.
- **Anti-abuse is shipped:** referral anti-farm (`0132`), IDOR + double-credit +
  digest fixes (`0130`), referral-boost revival (`0131`). Don't regress these.

## HOW TO WORK (agentic method, per Anthropic best-practice)
- **Verify before claiming.** Cite `file:line`. Never fabricate commits, files, or
  results (the "Grok hallucination" incident: refuse invented facts). If tests
  were skipped or something failed, say so plainly.
- **Just-in-time context:** glob/grep to find code; read only what you need.
- **Subagents for fan-out** (audits, sweeps, parallel research) with clean
  focused prompts; agents don't commit — the main session commits sequentially to
  avoid git races. Favor the **critique-subagent** pattern (spawn a reviewer,
  iterate to nitpicks). Note: agents can hit session rate-limits — fall back to
  inline work + say so.
- **Plan big work, then execute; ship continuously** (small verified commits).

## GOTCHAS
- `credit_coins` writes `coins_balance` only + casts `reason::coin_tx_reason` — a
  reason not in the enum THROWS at runtime (see `0137`). Add enum values first.
- Auto-mine trigger needs `extensions.digest` (pgcrypto is in `extensions`, not
  `public`) — bare `digest()` silently fails (`0130`).
- Windows shell: paths have spaces; use the Bash tool with quoted absolute paths;
  `cd` only inside a compound command.

## DOC INDEX (`docs/`)
- **S90** `RIVALA_S90_ECONOMY_SIMULATION_QA.md` — economy sim + archetypes + anti-abuse.
- **S91** `RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md` — 3-winner fair-economy model.
- **S92** `RIVALA_S92_ASSET_STRATEGY_V2.md` + `RIVALA_S92_UI_MASTER_TRACKER.md` — visual doctrine + UI state.
- **S93** `RIVALA_S93_MASTER_CTO_BRAINSTORM.md` — ad-monetized model + scenarios.
- **S94** `RIVALA_S94_QA_AUDIT_MASTER.md` — 12 ranked launch-blockers + fix roadmap. **← current worklist.**
- `RIVALA_HUMAN_ACTIONS_REPORT.md` — every human-only launch blocker (accounts/secrets/store).
