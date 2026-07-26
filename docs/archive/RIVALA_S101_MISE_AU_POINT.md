# S101 — MISE AU POINT GÉNÉRALE (tableau maître P0/P1/P2)

> 2026-07-04 · HEAD réel : **`e65b270`** (le master-prompt externe citait `50e92cf`,
> ~15 commits en retard — plusieurs de ses « P0 » étaient déjà livrés ; chaque ligne
> ci-dessous est re-vérifiée dans le code, citée migration/commit).
> États : ✅ FAIT · 🔶 PARTIEL · ⏳ PAS FAIT · 🔍 À VÉRIFIER (device) · 👤 À VALIDER (founder) · ✏️ À CHANGER

## 0. Verdicts sur le master-prompt externe (vérité terrain)

| Sa claim | Verdict | Preuve |
|---|---|---|
| « P0-QUEST-UI : exposer reward_doubled » | ✅ DÉJÀ FAIT | `0149` + garde UI `missions_views.dart:313` |
| « P1-QUIZ-RETRY à faire » | ✅ DÉJÀ FAIT | `0150` + `quiz_play_screen.dart` (half tier-delta, guard `retried`) |
| « P1-LEGACY-SWEEP (store 0028, trading 0042) » | ✅ DÉJÀ FAIT | corps morts seulement — remplacés `0045`/`0049` (→`coins_balance`), derniers v1 révoqués `0148` |
| « P0-B13-BACKFILL » | ✅ SANS OBJET | aucun projet Supabase prod n'existe (vérifié) — no-op, à refaire à la provision prod 👤 |
| « Drapeaux emoji dans le match card web » | ✅ FAUX (périmé) | landing utilise `Flag` SVG (bundle 255) depuis `438736c` |
| « Aurora/grain/Archivo = à vérifier code mort » | ✅ ACTIFS | AuroraBg+grain centralisés dans ArenaScaffold → **32 écrans** ; ArenaCard bordure Floodlight → **63 callsites** ; golden régénéré (preuve visuelle commit `9cbb19c`) |
| « speed()/swagger() peu utilisés » | 🔶 VRAI | 2 usages (bannière tournoi = implémentation de référence) → rollout = #12 |
| « HEAD 50e92cf » | ✏️ PÉRIMÉ | `git log -1` = `e65b270` |
| Copy des maquettes stitch (« PLACE BET », mises €) | ✏️ INTERDIT | référence VISUELLE seulement — LAW-13 (coins virtuels, jamais bet/odds/€) |

## 1. ✅ FAIT — vérifié, ne pas retoucher

| Domaine | Élément | Preuve |
|---|---|---|
| Économie | B1→B15 (15 blockers S94) | board S94 ; migrations 0137→0152 |
| Économie | Boucle revenue ads complète : `claim_ad_reward` + 6 slots ad→bonus sur `try_consume_ad_game_bonus` | 0139/0144→0150 |
| Tokenomics | Chain v2 airdrop-grade (writer sérialisé, payload canonique, failures loggées, checkpoint) — **flag OFF** | 0151 + S98 |
| Streaks | Moteur `touch_login_streak` + shields grace-day + toast | 0152, f6d28b6 |
| Anti-abus | Referral anti-farm, IDOR, digest, double-credit | 0130-0132 |
| Qualité | **Suite 309/309 verte** (goldens baselinés Windows-only, timers flutter_animate purgés) | 1fc141e |
| Assets | Zéro emoji OS en UI produit app (chat exempt) ; crests TeamCrest ; RivalaIcons | c586268 |
| Web | 20 routes FR-pures/emoji-free/token-driven ; podium /leaderboard ; /tipsters identité partagée ; 255 drapeaux auto-hébergés ; OG cards données réelles | 19af806, 438736c, 8e3200b |
| Signature | S100 ph.1-2 : Floodlight (aurora 32 écrans + grain + bordure gradient 63 cartes) + Speed Slant + Archivo variable app+web | 9cbb19c, e65b270 |
| Évergreen | De-WC2026 complet (badges cachés, fixtures 19 ligues, zéro date promise) | e8453c9 + sweep web |
| i18n | Parité fr/en/ar 1099×3, tutoiement, tournament.* ajoutées | verify_i18n |

**→ LE BACKEND EST FINI.** Rien de bloquant côté serveur ; le front peut avancer.

## 2. 🔴 P0 — sprint courant

| ID | Élément | État | Note |
|---|---|---|---|
| P0-COPY-DOPAMINE | Lexique web3/dopamine sur tous les moments (earn/claim/streak/near-miss/social proof) fr/en/ar — scout en cours | ⏳ | « miné, pas distribué » · « la chaîne ne ment pas » · jamais token/crypto/€ |
| P0-LANDING-HERO | Match card héro niveau maquette (glow équipes, VS Archivo, halos) + CTA signature + social-proof ticker + stade atmosphère | 🔶 | drapeaux SVG ✅, floodlight ✅ ; manque : team-glow, CTA gradient animé, ticker |
| P0-DEVICE-CHECK | Aurora/grain/bordures RÉELLEMENT visibles sur device physique | 🔍👤 | seul le founder a un device ; golden+preview prouvent le rendu logiciel |
| #14 | Matrice QA 288 cas + readiness doc (ce doc = la moitié readiness) | 🔶 | matrice à dérouler |

## 3. 🟡 P1 — haute valeur

| ID | Élément | État |
|---|---|---|
| #12 | Rollout S100 écran-par-écran (S92 tracker) : speed/swagger sur scores/streaks, wash par écran | ⏳ |
| P1-MINTED-STUB | Ticket perforé + préfixe SHA-256 réel du bloc (l'asset le plus ownable) | ⏳ |
| P1-ARENA-WASH | Hero match teinté couleurs des 2 clubs (AuroraBg color1/color2) | ⏳ |
| P1-ODOMETER | Tickers odométriques coins + glow bloom + haptique | ⏳ |
| #17 | ThemeExtension RivalaTokens (motion Kowalski inclus) | ⏳ |

## 4. 🔵 P2 — post-sprint

| ID | Élément | État |
|---|---|---|
| P2-DIVISION-CARDS | Evolving Division Materials (graphite→argent→or→holo) | ⏳ |
| P2-DOT-MATRIX | Stadium-LED minute/momentum | ⏳ |
| P2-CLOTH-SHADER | FragmentShader cloth-warp (hero match + promotion) — flagship | ⏳ |
| #18 | Guest-play, quest engine v2, web win-cards | ⏳ |
| P2-IAP | SKUs hebdo + starter bundle | ⏳👤 (consoles) |
| P2-LEAGUES | Ligues privées, défis 1v1 | ⏳ post-launch |

## 5. 👤 FOUNDER-ONLY (aucune action agent possible)

| Action | Référence |
|---|---|
| Provisionner Supabase **prod** (aucun projet n'existe sur le compte connecté) | RIVALA_HUMAN_ACTIONS_REPORT |
| Activer `mining_chain_v2` staging→drift=0→prod | S98 §4 |
| Remplacer les SKUs IAP wc2026 dans App Store/Play consoles | S97 |
| Créer la vraie saison battle-pass ; garder `wc2026_mode` OFF | S97 |
| Vérif device physique du rendu S100 (P0-DEVICE-CHECK) | S100 |
| Clé API-Football prod + quotas | HUMAN_ACTIONS |

## 6. ✏️ À CHANGER (dette identifiée, non bloquante)

| Élément | Où |
|---|---|
| `rankMedal` (🥇 emoji, 0 usage) + getter flag-emoji morts | `tipster_profile.dart:353` — purger au prochain touch |
| `stitch/`+`claude_design_v11/`+`rivala_v13_extracted/` = maquettes dupliquées ×4 (~mo) | consolider → `design/` unique (P2, git history les garde) |
| RIVALA_CLAUDE.md stale (migration ~70) | déjà signalé « code wins » dans CLAUDE.md |
