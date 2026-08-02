# docs/ — Index (S118, HEAD `9f00725`)

> Réécrit le 2026-07-26 après cleanup S118 : 121 docs → **42 actifs à la racine** + **78 archivés** dans `archive/` + **3 supprimés** (doublons stricts). Rapport de décision : [`RIVALA_S118_ETAT_DE_LARENE.md`](RIVALA_S118_ETAT_DE_LARENE.md) §6.

**Loi première** : le code gagne sur la doc. Quand un doc contredit la migration `NNNN.sql` ou le `.dart`, ce sont ces derniers qui font foi. La doctrine LIVE, chargée en tête de chaque session, vit dans **[`CLAUDE.md`](../CLAUDE.md)** (racine du repo), pas ici.

---

## 🚀 Commence par ici (nouvel arrivant, ou reprise après pause)

| Doc | À quoi ça sert |
|---|---|
| [`../CLAUDE.md`](../CLAUDE.md) | **Contrat de travail** — stack, gates non-négociables, doctrine visuelle/économie, gotchas, chemin des scripts. Chargé auto par Claude Code à chaque session. |
| [`rivala_master_blueprint.md`](rivala_master_blueprint.md) | **Vision produit canonique** — "Enter the Arena", FotMob × Discord × FUT, ego > argent. Écrit une fois, référence perpétuelle. |
| [`RIVALA_ATLAS_APP_ET_PROFILS.md`](RIVALA_ATLAS_APP_ET_PROFILS.md) | **ATLAS — tous les écrans × tous les profils (2026-07-31)** — ce qu'est Rivala, les 4 piliers, les 50 écrans écran par écran avec qui y va et ce qu'il y voit, les 9 profils, ce qui est volontairement fermé, et les 3 réflexes pour lire la matrice sans se tromper. **À ouvrir avant de conclure qu'un écran est vide ou cassé.** |
| [`RIVALA_S120_RAPPORT_ET_MATRICE.md`](RIVALA_S120_RAPPORT_ET_MATRICE.md) | **Rapport S120 + MATRICE PAR TYPE D'UTILISATEUR (2026-07-31)** — ce que chacun des 9 profils voit réellement, hub par hub et geste par geste ; roadmap ordonnée ; ce qui est volontairement fermé et pourquoi ; les 8 pièges les plus coûteux. À lire avant de juger un écran vide. |
| [`RIVALA_S120_TABLEAU_DE_BORD.md`](RIVALA_S120_TABLEAU_DE_BORD.md) | **WORKLIST COURANTE (re-mesurée 2026-08-02)** — état réel S120 lot par lot, ce qui a été réfuté à la mesure, règles de conduite du founder, pièges payés. ⚠️ Trois lignes s'y sont révélées FAUSSES le 02/08 (R9 en grande partie déjà construit ; 41 flags zombies et non 13). Re-mesurer avant de planifier, y compris ses propres notes. Mis à jour à chaque commit. |
| [`RIVALA_S120_CROISEMENT_SCOUTS.md`](RIVALA_S120_CROISEMENT_SCOUTS.md) | **LES DEUX ARBITRAGES FOUNDER (2026-08-02)** — croisement de 4 scouts, avec la distinction explicite ✅ VÉRIFIÉ dans le code (fichier:ligne) vs 📄 SOURCÉ par la veille. Le fait central : les coins sont ACHETABLES et le solde est unique, donc un coin acheté pose un prono — ce qui contredit la doctrine S91 « BUY expression, never power ». Conditionne tout le billing. Porte aussi la roadmap en 4 phases. |
| [`RIVALA_S120_RAPPORT_ECONOMIE.md`](RIVALA_S120_RAPPORT_ECONOMIE.md) | **COMMENT MARCHE L'ÉCONOMIE (2026-08-02)** — robinets, puits, chaîne de minage, tout mesuré fichier:ligne. Le chiffre à retenir : le plus gros pack IAP (10 500 coins, 49,99 $) vaut ~11 jours de jeu gratuit. Et **toute la grille tarifaire des cosmétiques est MORTE** — le puits d'expression prévu par la doctrine S91 n'a aucun lecteur, pendant que ~967 coins/jour entrent. À lire avant l'arbitrage sur la vente de coins. |
| [`RIVALA_S118_ETAT_DE_LARENE.md`](RIVALA_S118_ETAT_DE_LARENE.md) | **Rapport CTO S118 (2026-07-26)** — audit stack complet, timeline S100→S118, roadmap M+2sem/M+6sem/pré-launch, story Claude Design v2→v4. |
| [`RIVALA_S116_MASTER_PLAN.md`](RIVALA_S116_MASTER_PLAN.md) | **Plan de refonte actuel en 13 passes** — le squelette de travail S116→S118. |
| [`RIVALA_S117B_ADDENDUM.md`](RIVALA_S117B_ADDENDUM.md) | **Recentrage septembre + local-first** — décision founder de retarder le launch et de finir tout localement avant de connecter les services. |
| [`RUN_LOCAL.md`](RUN_LOCAL.md) | Comment lancer l'app en local (Flutter web via `scripts/serve_mobile_web.ps1`). |

---

## 🎨 Brand, langue, doctrine visuelle

| Doc | Contenu |
|---|---|
| [`BRAND.md`](BRAND.md) | Identité, ancres couleur (`#050E12`, `#14E7B8`), logo, restrictions (pas de purple hors Ultra/wheel). |
| [`BRAND_VOICE.md`](BRAND_VOICE.md) | Tone of voice EN-first, FR/AR déclinés, interdits LAW-13 (pas de lexique gambling). |
| [`RIVALA_S100_SIGNATURE_KIT.md`](RIVALA_S100_SIGNATURE_KIT.md) | Les 5 signatures visuelles : Floodlight Material, Speed Slant, Aurora, Scoreboard Numerals, Liquid Glass. |
| [`RIVALA_S101_COPY_LEXICON.md`](RIVALA_S101_COPY_LEXICON.md) | Lexique copy dopamine (`streak`, `comeback`, formules FR-tu par moment). |
| [`RIVALA_S105_PREMIUM_CRAFT.md`](RIVALA_S105_PREMIUM_CRAFT.md) | Contrat "premium craft" — bar de qualité par élément. |
| [`RIVALA_S110_DESIGN_TOKEN_DOCTRINE.md`](RIVALA_S110_DESIGN_TOKEN_DOCTRINE.md) | Tokens & composants (radii, motion, `RivalaButton` canonique). |
| [`RIVALA_S118_CLAUDE_DESIGN_V3_PROMPT.md`](RIVALA_S118_CLAUDE_DESIGN_V3_PROMPT.md) | Master prompt pour le prototype externe "Claude Design" — a produit v3.5 puis v4.0. |
| [`HAPTIC_TAXONOMY.md`](HAPTIC_TAXONOMY.md) | Vocabulaire haptique par surface. |

## 💰 Économie, tokenomics

| Doc | Contenu |
|---|---|
| [`RIVALA_TOKENOMICS_V1.md`](RIVALA_TOKENOMICS_V1.md) | Hash-chain `mining_blocks`, halving, futur airdrop. |
| [`RIVALA_S104_TRUST_SCORE.md`](RIVALA_S104_TRUST_SCORE.md) | Trust-score tipster (migration 0155 shippée) — poids par défaut à calibrer sur données réelles. |
| [`PRICING_MATRIX.md`](PRICING_MATRIX.md) | Tiers IAP (à re-baser sur septembre — voir §5 du rapport S118). |

## 🏗️ Architecture, schéma, contrats

| Doc | Contenu | Statut |
|---|---|---|
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Diagramme repo + services. | ⚠️ pré-refonte S100, à ré-écrire (voir S118 §6) |
| [`REPO_MAP.md`](REPO_MAP.md) | Cartographie fichiers. | ⚠️ 393 fichiers → 700+ aujourd'hui |
| [`RIVALA_ARCHITECTURE_MAP.md`](RIVALA_ARCHITECTURE_MAP.md) | Map fullstack. | ⚠️ 98 migrations → 162 aujourd'hui |
| [`DB_SCHEMA.md`](DB_SCHEMA.md) | Schéma DB. | ⚠️ base à 49 migrations → 162 aujourd'hui |
| [`API_CONTRACTS.md`](API_CONTRACTS.md) | RPC / EF contracts. | ⚠️ 25 EF → 29 aujourd'hui |
| [`RLS_PATTERNS.md`](RLS_PATTERNS.md) | Patterns RLS (canonical AND, pas OR — leçon 0153). | ✅ à jour |
| [`REALTIME_PATTERNS.md`](REALTIME_PATTERNS.md) | Patterns Realtime + streams. | ✅ à jour |

## 🧪 QA, tests, matrices de vérité

| Doc | Contenu |
|---|---|
| [`RIVALA_S109_DATA_TRUTH_MATRIX.md`](RIVALA_S109_DATA_TRUTH_MATRIX.md) | Matrice données réel-vs-mock, par repository. |
| [`PRE_LAUNCH_QA.md`](PRE_LAUNCH_QA.md) | 50 items QA manuelle pré-launch (à re-baser sur septembre). |

## 🚚 Runbooks, ops, launch

| Doc | Contenu |
|---|---|
| [`DEPLOYMENT_RUNBOOK.md`](DEPLOYMENT_RUNBOOK.md) | Supabase / Vercel / stores. |
| [`SENTRY_RUNBOOK.md`](SENTRY_RUNBOOK.md) | Sentry, backup contact TBD. |
| [`INCIDENT_RUNBOOK.md`](INCIDENT_RUNBOOK.md) | Sev matrix, on-call. |
| [`PERF_MONITORING.md`](PERF_MONITORING.md) | Budgets perf v15 — pas encore mesurés en prod. |
| [`IMPELLER_VALIDATION.md`](IMPELLER_VALIDATION.md) | Runbook Impeller. |
| [`ASO_STRATEGY.md`](ASO_STRATEGY.md) · [`ASO_METADATA.md`](ASO_METADATA.md) | Stores App Store / Play Store. |

## 🧭 Décisions récentes (S115 → S118)

| Doc | Contenu |
|---|---|
| [`RIVALA_S115_REMISE_EN_QUESTION_CTO.md`](RIVALA_S115_REMISE_EN_QUESTION_CTO.md) | Auto-remise en question CTO du projet à mi-S115. |
| [`RIVALA_S115_REALITY_BOOTSTRAP_RUNBOOK.md`](RIVALA_S115_REALITY_BOOTSTRAP_RUNBOOK.md) | Runbook "contact réalité" — reconnexion Supabase, calibrage. |
| [`RIVALA_S116_DECISIONS.md`](RIVALA_S116_DECISIONS.md) | Arbitrages founder du plan S116. |
| [`RIVALA_S116_DEMO_WIRING_MAP.md`](RIVALA_S116_DEMO_WIRING_MAP.md) | Mapping providers → fixtures démo (pattern `demoData()`). |
| [`RIVALA_S116_PRONOS_SCREEN_SPEC.md`](RIVALA_S116_PRONOS_SCREEN_SPEC.md) | Spec de l'écran Pronos v4. |
| [`RIVALA_S117_AGE_RATING.md`](RIVALA_S117_AGE_RATING.md) | Age gate 18+ partout (fix S117 P0/DA-1). |

## 👤 Founder-gated

| Doc | Contenu |
|---|---|
| [`RIVALA_HUMAN_ACTIONS_REPORT.md`](RIVALA_HUMAN_ACTIONS_REPORT.md) | Blockers founder (Apple/Google/Supabase-prod accounts, etc.). |

## 📝 Historique-tenu-à-jour

| Doc | Contenu |
|---|---|
| [`CHANGELOG.md`](CHANGELOG.md) | Journal des changements. ⚠️ dernière entrée S88 — un catch-up S89→S118 est dans le rapport S118 §3. |

---

## 📜 Historique gelé — `archive/`

Les 77 documents dans **[`archive/`](archive/)** sont des snapshots sprint clos (v15 → v18.3, S88 → S98 pré-refonte visuelle S100). Consultables pour archéologie ; ne pas re-consulter comme source de vérité. Le rapport [`RIVALA_S118_ETAT_DE_LARENE.md`](RIVALA_S118_ETAT_DE_LARENE.md) §6 justifie chaque archivage.

**Structure** : `archive/*.md` (77 fichiers), plus `archive/runtime/S0_COMPLETION_REPORT.md`.

## 🗑️ Supprimés (3)

- `QUICK_START_PROMPT.md` — snippet opérationnel obsolète (mentionnait HEAD `9f55950`, sprint v18.0.6).
- `RIVALA_v18_MASTER_CTO_TABLE.md` + `_V2.md` — V1 et V2 d'une trilogie remplacée intégralement par `V3` (elle-même archivée).

---

## Legacy hors index

- **[`../RIVALA_CLAUDE.md`](../RIVALA_CLAUDE.md)** (racine) — guide "LAW-01 → LAW-33" originel, **stale from migration ~70** ; conserve les LAWs mais le reste est dépassé. Le vivant est `CLAUDE.md`.
- **[`../BOOTSTRAP.md`](../BOOTSTRAP.md)** (racine) — bootstrap machine, encore utile côté clone/setup.
