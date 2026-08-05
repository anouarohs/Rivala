# CLAUDE.md — Rivala working context (read this first, every session)

> Loaded up-front into every agent session. Keep it **dense + current**. This is
> the contract for how to work here so output stays premium, coherent, and
> non-hallucinated. Deep detail lives in `docs/` (indexed at the end).

## What Rivala is
A **gamified, social, football-prediction super-app** for the **MENA + Francophone
mainstream** — the virtual-coin, halal-friendly, ad-monetized layer on the
2026 prediction-market boom. **Launch slipped post-WC2026 → positioning is
EVERGREEN: no WC2026 copy/hooks on any user-facing surface (S97 remap).** **Flutter**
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

## VOIR L'APP MOBILE (le founder n'a pas de device)
L'app Flutter **se compile en web et boote** (prouvé S104). C'est la fenêtre
sur le mobile réel : `powershell -File scripts/serve_mobile_web.ps1` → build
profile + serveur sur `http://127.0.0.1:8899`. Profile saute l'assert release
(dart-defines Supabase absents) et pointe sur le fallback local : les écrans
de DONNÉES sont vides mais toute la langue visuelle se rend (splash,
onboarding, home, nav, signatures Floodlight/cloth/division/LED/odometer).
⚠️ Le screenshot du preview throttlé **time out sur le canvas Flutter** (comme
framer-motion) — vérifier par `javascript_tool` (flutter-view/flt-glass-pane
présents = rendu OK), jamais par capture. Dans un vrai Chrome/Edge c'est net.

## NON-NEGOTIABLE GATES (before any commit)
1. **`cd app && flutter analyze --no-fatal-infos`** must be **0 errors / 0 warnings**
   (infos are baseline noise, ~1000+).
2. **`flutter test` DOES run** — via the junction **`C:\RivalaNoSpace`** (a no-space
   symlink to this repo; it exists) which sidesteps the `objective_c` native-asset
   bug on spaced paths. **PowerShell ONLY** (Git Bash canonicalizes the junction
   back to the spaced path and the bug returns):
   `Set-Location C:\RivalaNoSpace\app; & C:\RivalaNoSpace\flutter\bin\flutter.bat test`
   — suite is GREEN 309/309 since v18.3.40. (Also CI Ubuntu; golden tests are
   Windows-only by design.)
   **Use the repo's automated gate scripts** instead of doing it by hand:
   `scripts/verify_i18n.py` / `i18n_audit.py` (fr/en/ar parity),
   `scripts/audit_migrations.py` (migration-number-collision + DDL check — this
   would have caught the `0134` dup), `scripts/copy_audit.py` (LAW-13 no-gambling
   copy audit), `scripts/audit_feature_flags.py` (**recensement des flags sans
   lecteur — ne PAS le recompter à la main**, ce chiffre a dérivé 4 fois entre
   sessions ; `--key <nom>` détaille une clé). The full **LAW-01→33** set + reusable patterns live in the legacy
   guide `RIVALA_CLAUDE.md` (append-only ledger = **LAW-23**; the 4 quality gates =
   **LAW-32**). That file is stale from migration ~70 (e.g. it says `profiles.coins`
   — the code moved to **`coins_balance`** in 0032/0033; **code wins**).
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
- **`app/assets/flags/` est un SOUS-MODULE git** (`hampusborgos/country-flags`,
  255 SVG). Il est bien déclaré dans `.gitmodules`, donc `git clone --recursive`
  le remplit. MAIS : un **zip téléchargé depuis GitHub ne matérialise jamais les
  sous-modules** → le dossier y paraît VIDE. Un audit S120 mené sur un zip en a
  conclu à tort que « tous les drapeaux sont cassés au runtime » (P0-2). Vérifié :
  `ls app/assets/flags/svg/*.svg | wc -l` = 255, `MA.svg` présent. Avant de
  déclarer un asset manquant, vérifier dans le dépôt de TRAVAIL, jamais dans une
  archive.
- **Le SDK Flutter vit DANS le dépôt** (`flutter/`, gitignoré, son propre repo
  git). Un `flutter upgrade` interrompu laisse un merge en cours et écrit des
  marqueurs `<<<<<<< HEAD` dans `bin/internal/engine.version` ; comme les scripts
  Flutter sont des batch Windows, CMD lit `<<` comme une redirection et **toute**
  commande `flutter` meurt — y compris `--version`, avec le message énigmatique
  « `<<` était inattendu ». Remède non destructif : `cd flutter && git merge --abort`.

## WHAT CLAUDE GETS WRONG (leçons payées — ne pas repayer)
- **RLS : 2 politiques PERMISSIVES = OR.** Une seule politique canonique
  ANDée par action, sinon chacune annule l'autre (le trou chat, 0153).
- **`pumpAndSettle` sur une animation infinie (aurora/shimmer/repeat) ne
  converge jamais** → pumps bornés. `flutter_animate` : `dispose()` fait
  `_delayed?.ignore()` qui n'annule PAS le Timer → pomper au-delà des delays.
- **`.tr()` dans une expression `const`** = erreur de compile → dé-const
  localement (jamais tout le sous-arbre).
- **PS 5.1 sans BOM lit l'UTF-8 en ANSI** → scripts .ps1 en ASCII pur.
- **`npm run build` pendant que le dev server tourne corrompt `.next`**
  (ChunkLoadError) → stop, rm -rf .next, restart.
- **L'onglet preview est throttlé** (pas d'IntersectionObserver ni rAF) →
  vérifier par computed styles/DOM, jamais par screenshot du contenu animé.
- **Un subagent peut être coupé par la limite APRÈS ses edits** → toujours
  inspecter `git status`, gater l'arbre inline, ne rien perdre.
- **copy_audit ne voit que ce qu'on lui apprend** — les littéraux Dart de
  labels sont scannés depuis v18.3.45 ; tout nouveau pattern de fuite i18n
  doit être ajouté au script, pas juste corrigé.

## DISCIPLINE TOKEN (agents + sessions)
- Subagents : rapports DENSES (tableaux, fichier:ligne), zéro prose ; lire
  par tranches (offset/limit) ; périmètre STRICT et disjoint ; gates avant
  rendu ; jamais de commit.
- Un audit rendu = un doc condensé committé (la session suivante lit le doc,
  ne refait pas l'audit).
- Compaction : conserver HEAD courant, fichiers modifiés non commités,
  décisions founder en attente, et le prochain lot — le reste est dans docs/.

## DOC INDEX
**Legacy operating guides (read for the LAWs + conventions):** `RIVALA_CLAUDE.md`
(LAW-01→33, quality gates, reusable patterns, human-blockers — **stale from migration
~70; code wins**) · `BOOTSTRAP.md` · `docs/rivala_master_blueprint.md` (canonical product
vision: *"Enter the Arena"*, FotMob×Discord×FUT, ego>argent).
**Full doc map (~85 docs — sprints, audits, runbooks, brand, ASO, CTO matrices):**
`docs/DOC_INDEX.md`.
**ATLAS ÉCRANS × PROFILS → `docs/RIVALA_ATLAS_APP_ET_PROFILS.md`.** Les 50
écrans, qui y va, ce qu'il y voit. Trois réflexes qu'il encode : un écran vide
n'est pas cassé (⬜ = pas de donnée, c'est LAW-28 qui travaille) · un bug peut
ne toucher QU'UN profil (les 4 champs fantômes ne frappaient que les tipsters,
donc tester avec un compte neuf ne prouvait rien) · le build local est un
SOUS-ENSEMBLE de l'app réelle, jamais l'inverse.
**COMPORTEMENT PAR PROFIL → `docs/RIVALA_S120_RAPPORT_ET_MATRICE.md`.** Avant
de conclure qu'un écran est vide ou cassé, y vérifier ce que CE profil est
censé voir : beaucoup de « vides » sont des états honnêtes (pas de donnée,
donc rien d'affiché), et certains ne touchaient qu'un profil (les quatre
champs fantômes ne frappaient QUE les tipsters).
**WORKLIST COURANTE → `docs/RIVALA_S120_TABLEAU_DE_BORD.md`.** Lire CE fichier
avant de rouvrir le sujet : il porte l'état réel (ce qui est fait, ce qui a été
RÉFUTÉ, ce qui reste), les règles de conduite du founder, et les pièges déjà
payés. Il remplace la relecture du plan S120 d'origine, dont plusieurs points
se sont révélés faux à la mesure (les « drapeaux cassés », les « 566 EdgeInsets »).
⚠️ **Le tableau lui-même se re-mesure.** Le 02/08, trois de ses lignes étaient
fausses : R9 annonçait « ni cron, ni push, ni Sentry » alors que les trois sont
montés (il manque de la CONFIG, pas du code), et les « 13 flags zombies » étaient
**41**. Une note vieillit comme un plan ; recompter avant de planifier.
**ARBITRAGES FOUNDER → `docs/RIVALA_S120_CROISEMENT_SCOUTS.md`.** Deux décisions
non techniques bloquent tout le billing : vend-on des coins (5 packs actifs
créditent un solde UNIQUE et fongible — un coin acheté pose un prono, ce qui
contredit la doctrine S91 « BUY expression, never power ») et quelle entité
facture. Le doc distingue explicitement ✅ VÉRIFIÉ dans le code de 📄 SOURCÉ
par la veille — ne pas confondre décider et parier.
**Référence design : `rivalaClaudeDesign4.0/`** — mesurer dans
`Rivala App V3.dc.html` (le proto qui tourne), pas dans sa doc : elle arrondit.
**Antérieur (`docs/`) :** S118 `RIVALA_S118_ETAT_DE_LARENE.md` (rapport CTO,
timeline S100→S118) · S119 `RIVALA_S119_V4_MATERIAL_SPEC.md` (matériau verre) ·
S90-S95 economy sim / fair-economy / asset strategy / QA audit ·
`RIVALA_HUMAN_ACTIONS_REPORT.md` (blocages founder).
