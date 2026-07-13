# S109 — LA MATRICE DE VÉRITÉ DES DONNÉES (réel vs mock)

> 2026-07-13 · HEAD e17d86c · Audit CTO matriciel : **quelle surface affiche
> une donnée RÉELLE (Supabase / API-Football) vs une donnée FABRIQUÉE
> (hardcodée / hash-dérivée / placeholder)**. Chaque ligne est citée `fichier:ligne`.
> But : savoir exactement ce qui doit être branché avant le launch, et quels
> placeholders sont des **risques LAW-13** (faux compteurs présentés comme réels).

## TL;DR — le verdict en 4 phrases
1. **Le skill-core est RÉEL** : fixtures, scores, leaderboard, tipsters, économie
   (coins/feature_flags), mini-jeux (coûts/récompenses serveur), trust_score,
   mining-chain — tout est Supabase/RPC server-authoritative.
2. **Le "match detail" est un théâtre de mock** : H2H, commentaire live, une
   moitié des stats comparatives, l'Oracle IA — tous fabriqués côté client.
3. **Risque LAW-13 actif** : le H2H et le badge "buts moyens 2.1" **affichent des
   chiffres inventés comme s'ils étaient réels** (les cotes 1X2 du hero, elles,
   ont été purgées en S109).
4. **Blocker pipeline** : `sync-live-scores` n'a **aucun cron** — les scores live
   ne se rafraîchissent pas tout seuls (seul `sync-fixtures-6h` tourne).

---

## MATRICE PRINCIPALE — par surface

Légende statut : 🟢 RÉEL (Supabase/API) · 🟡 RÉEL+fallback mock (dégrade proprement) ·
🔴 MOCK PUR (fabriqué, aucune source) · ⚫ VIDE-honnête (LAW-28 : rend rien plutôt que faux).

| # | Surface | Donnée affichée | Source réelle attendue | Statut | Preuve `fichier:ligne` | Risque |
|---|---------|-----------------|------------------------|--------|------------------------|--------|
| 1 | Home feed | Fixtures J→J+3 | `matches` (sync-fixtures EF) | 🟢 | `home/data/matches_repository.dart:53` getUpcomingFixtures | — |
| 2 | Hero match card | Score live | `matches.home_score/away_score` | 🟢 | `hero_match_card_v18.dart` _LiveScore | — |
| 3 | Hero match card | Cotes 1/X/2 | odds provider (non branché) | ⚫ | `hero_match_card_v18.dart:816` — chips SANS chiffres (purge S109) | résolu |
| 4 | Hero match card | Momentum bar (live) | heuristique score+minute (honnête, pas une proba) | 🟢 | `hero_match_card_v18.dart:210` _MomentumBar | — |
| 5 | Hero match card | Bol de stade | vecteur peint (pas de photo) | 🟢 | `hero_match_card_v18.dart` _StadiumBowlPainter (S109) | — |
| 6 | Match detail | **H2H (V/N/D, buts moy.)** | table h2h / API-Football | 🔴 | `home/data/matches_repository.dart:14` getMatchH2H = `hash % 5` + delay 600ms | **LAW-13** |
| 7 | Match H2H widget | "Buts moyens" adverse = **2.1** | vrai H2H | 🔴 | `live/.../match_h2h_widget.dart:28` `rightValue: 2.1 // Mock` | **LAW-13** |
| 8 | Match detail | **Commentaire live** | table commentary / feed | 🔴 | `matches_repository.dart:157` matchCommentaryProvider = 4 strings FR hardcodées + delay 500ms | trompeur |
| 9 | Match detail | Stats (possession, xG, tirs) | `match_stats` (sync-live-scores EF) | 🟡 | `live/data/match_stats_repository.dart:107` → `MatchStats.mock()` si row absente | honnête* |
| 10 | Match detail | Arena stats viz | `match_stats` | 🟡 | `live/.../arena_stats_viz.dart:18` "mocked until live row lands" | honnête* |
| 11 | Match detail | **Oracle IA (insight, win%)** | EF `ia-analyst` | 🔴→🟡 | `core/services/ia_service.dart:64` MockIAService sauf flag `ia_analyst_real='true'` | gated |
| 12 | Leaderboard | Classement tipsters | RPC `getLeaderboard` | 🟢 | `tipsters/data/tipster_repository.dart:573` leaderboardProvider | — |
| 13 | Hall of Fame | Tournois passés | RPC `getPastTournaments` | 🟡 | `leaderboard/.../hall_of_fame_screen.dart:82` "for mock, winner of scope" | partiel |
| 14 | Tipster profile | Win-rate, ROI, picks | `tipster_profiles` + RPC | 🟢 | `tipster_repository.dart` (fpdart typed) | — |
| 15 | Prediction sheet | **Multiplicateur de gain** | odds réelles (non branchées) | 🔴 | `predict/.../prediction_sheet.dart:106` `_kBaseMultipliers` 2.0/8.0/1.8/1.75 approx | preview only** |
| 16 | Wallet | Solde coins | `coins_balance` | 🟢 | CoinOdometer câblé (S102) | — |
| 17 | Wallet | MintedStub (hash bloc) | `mining_blocks` réel | 🟢 | `shared/primitives/minted_stub.dart:37` — jamais de faux hash | — |
| 18 | Mini-jeux | Coûts (spin 100, etc.) | `feature_flags` serveur | 🟢 | `0037_wheel_system.sql:29` INSERT feature_flags | — |
| 19 | Mini-jeux | Récompenses/tiers | RPC serveur (wheel/scratch/shootout) | 🟢 | `0037` / `0072` / `0036` | — |
| 20 | Country war / map | Pings de chaleur | agrégat géo réel | 🔴 | `shared/widgets/arena_map_widget.dart:159` "Default mock pings" si pas de data | déco |
| 21 | My club card | Fond de stade | Rive asset (à venir) | 🔴 | `home/.../my_club_card.dart:41` _StadePlaceholder | déco |
| 22 | Featured picks | Picks du jour | `picks` réels | ⚫ | `home/.../featured_picks_rail.dart:20` LAW-28 rend rien si vide | bon |

\* **honnête** = le mock est un fallback assumé qui déclenche un empty-state
"Stats arrive at kickoff" (le hint dit la vérité, on ne prétend pas que c'est réel).
\*\* **preview only** = c'est un *aperçu* de gain potentiel, mais l'écran ne dit
pas "cote estimée" → à requalifier visuellement (voir Actions).

---

## PIPELINE API-FOOTBALL — état réel

| Élément | État | Preuve |
|---------|------|--------|
| Client typé API-Football | ✅ existe | `functions/_shared/api-football.ts` (quota 7500/j Pro) |
| EF `sync-fixtures` | ✅ + **cron 6h** | `0092_sync_fixtures_cron_6h.sql` (`sync-fixtures-6h`, 72/100 req free) |
| EF `sync-live-scores` | ⚠️ **existe, AUCUN cron** | EF présent ; absent de la liste des 8 jobs cron (voir ci-dessous) |
| Table `match_stats` | ✅ | `0069_match_stats.sql` (alimentée par sync-live-scores) |
| Table `match_lineups` | ✅ | `0066_match_lineups.sql` |

**Les 8 seuls crons planifiés** (grep exhaustif `cron.schedule`) :
`sync-fixtures-6h` · `assign-leaderboard-stands-weekly` · `idempotency-cleanup-daily` ·
`idempotency-keys-sweep` · `keep-warm-{coin-drop,match-goal,submit-prediction}` ·
`reactivation-push-30min`.
→ **Rien ne rafraîchit les scores live automatiquement.** Soit un cron manque,
soit le déclenchement est prévu manuel/Pro-plan. **À trancher avant launch.**

---

## LES 3 NIVEAUX DE "FABRIQUÉ" (pour prioriser)

1. **🔴 Mensonge (LAW-13) — affiche un chiffre inventé comme réel** → à corriger EN PRIORITÉ :
   - H2H match detail (#6) + badge "2.1" (#7) : statistiques hash-dérivées.
   - Commentaire live (#8) : 4 phrases FR en dur, mêmes pour tous les matchs.
2. **🟡 Fallback honnête — mock assumé + empty-state qui dit la vérité** → OK pour launch :
   - Stats/xG (#9,#10), Oracle IA gated (#11), Hall of Fame (#13).
3. **🔴 Décoratif — fabriqué mais non trompeur (pas un chiffre "de match")** → cosmétique :
   - Pings map (#20), fond stade club (#21).

---

## SWITCHS FOUNDER-GATED (👤 — aucun agent ne peut le faire)
- Provisionner Supabase **prod** + clé **API-Football prod** (sans elle, sync-fixtures
  tourne à vide).
- Ajouter/activer le **cron `sync-live-scores`** (ou le décider manuel).
- Flag `ia_analyst_real='true'` pour basculer l'Oracle du mock vers l'EF.
- Flag `mining_chain_v2` (staging → drift=0 → prod).

---

## ACTIONS "GO-REAL" — checklist priorisée

**P0 (bloque la crédibilité / LAW-13) :**
1. `getMatchH2H` (#6) : remplacer le hash par un vrai `match_h2h` (table + sync EF)
   OU masquer la section tant qu'il n'y a pas de data (LAW-28). Supprimer le
   `rightValue: 2.1` (#7).
2. `matchCommentaryProvider` (#8) : brancher sur une vraie table `match_commentary`
   (alimentée par sync-live-scores events) OU retirer la section jusqu'à la data.
3. Décider le **cron sync-live-scores** (pipeline scores).

**P1 (qualité perçue) :**
4. Prediction sheet (#15) : requalifier le multiplicateur en **"gain estimé"**
   visuellement (label + `~`) tant que les vraies cotes ne sont pas branchées,
   OU brancher `odds_market` (post-launch v18.1 déjà prévu).
5. Hall of Fame (#13) : finir le câblage RPC "winner of scope".

**P2 (cosmétique) :**
6. Arena map pings (#20) : agrégat géo réel ou retirer le fallback déco.
7. My club stade (#21) : asset Rive quand le design ship.

---

## Ce que l'audit CONFIRME de sain (ne pas y retoucher)
- Économie 100 % server-authoritative (feature_flags + credit_coins + RPC).
- Mining-chain : le MintedStub n'affiche JAMAIS de faux hash (proof language vrai).
- Fixtures + leaderboard + tipsters = vraies données Supabase.
- Le pattern LAW-28 (rend rien plutôt que du faux) est déjà appliqué aux
  featured picks — **c'est le modèle à généraliser** au H2H et au commentaire.
