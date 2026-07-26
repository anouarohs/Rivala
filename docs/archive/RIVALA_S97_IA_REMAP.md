# RIVALA S97 — IA Remap · De-WC2026 · Cohérence app↔web (CTO)

> Déclencheur : le lancement glisse **après** la WC2026 → le hook WC2026 est mort.
> Tout le user-facing doit devenir **evergreen**, cohérent app↔web, et chaque
> locale (fr/en/ar) doit être **pure** (zéro mix de langues).
> Statuts : ✅ fait (ce sprint) · 🔧 follow-up scopé · 👤 décision humaine/config.

## 1. IA réelle (vérifiée au code)
**Nav app (5 onglets, `app_router.dart:250-365`)** :
`/` Home · `/explore` Tipsters · `/missions` Arcade+Quêtes · `/chat` Rooms · `/profile`.
Verdict : la structure des 5 onglets est SAINE (skill core à gauche, farming au
centre, social/identité à droite). Pas de changement d'onglets.

**Home — ordre actuel (`home_screen.dart:75-198`)** :
AppBar → HomeHero → **Derby** → **TOTW** → **Streak** → FeaturedMatchHero →
ActivePredictionsRail → **CountryWar** → live → upcoming → **Underdog** →
TopTipsterBar → FeaturedPicksRail → ActiveRoomsRow → **MiniGame** →
ActivityFeed → **StandHero**.
**Diagnostic : soupe de bannières.** 6+ promos empilées avant le contenu ; le
match (la raison d'ouvrir l'app) arrive après 4 bannières ; double héro
(HomeHero + FeaturedMatchHeroCard).

**Web (13 routes)** : landing (redesignée) · install · boost · leaderboard ·
match/[id] · u/[username] · tipsters/[username] · totw · derby · r/[code] ·
privacy/terms/support (+ 3 OG images).

## 2. Politique premier écran + bannières (décision CTO)
**Premier viewport (ordre cible)** :
1. AppBar identité (avatar, coins, streak-chip compacte — pas une bannière)
2. **LE match** (live sinon prochain) + CTA prédire — un seul héro
3. Mes picks actifs (rail)
4. **1 seul slot promo rotatif** — priorité : événement live > TOTW (jour de
   vote/résultat) > Derby du jour > MiniGame > Stand sponsor
5. Puis : matchs du jour → tipsters → rooms → activité → stands
**Règle : au-dessus de la ligne de flottaison, jamais plus d'UNE promo.**
🔧 Réordonnancement Flutter = tâche scopée (touche 1 fichier, risque faible,
mais mérite ses propres captures avant/après).

## 3. Inventaire de-WC2026 (user-facing) — statuts
| Surface | Détail | Statut |
|---|---|---|
| Web landing | badge héro, stats band (48/104/3 → 7 divisions/5 jeux/3 langues), section finale, pack B2B "WC2026" | ✅ evergreen |
| Web landing — langue | page 100 % FR (Already have it / Virtual coins / prix $…month / footer EN → FR) | ✅ |
| App `battle_pass.season_label` ×3 | "SAISON WC2026" → "SAISON EN COURS" / "CURRENT SEASON" / "الموسم الحالي" | ✅ |
| Badges `wc2026_*` (specs + i18n) | Collectibles saisonniers : garder les clés/artwork (historique), NE PAS les montrer verrouillés pré-launch (vitrine des badges à filtrer) | 🔧 |
| `wc2026_mode` (streak Maroc ×) | Déjà feature-flaggé — s'assurer OFF côté serveur | 👤 config |
| IAP `coins.10000.wc2026` + `pass.wc2026` | SKUs stores : renommer/remplacer dans App Store/Play console + copy client ensuite | 👤 produit |
| Battle pass fenêtre | Data-driven (`battle_passes` row) : créer la saison réelle quand la date de launch est connue | 👤 config |
| `api_football_client` (league=1 saison 2026) | Source de données fixtures → basculer sur compétitions evergreen (Botola, CAN, Ligue 1, EPL, UCL) | 🔧 backend |
| `CLAUDE.md` contexte "WC2026 is LIVE" | Mise à jour du contrat de travail | ✅ |

## 4. Règles de cohérence linguistique (loi)
1. **Une page/écran = une langue.** Jamais d'îlots EN dans une page FR (le web
   landing en était plein — corrigé).
2. Le web est mono-locale FR pour l'instant → tout string user-facing en FR
   (sauf artwork officiel des stores + noms propres). i18n web multi-locale =
   chantier séparé si le SEO MENA le demande.
3. L'app suit LAW-27 : `.tr()` partout, parité fr/en/ar vérifiée par script.
4. Disclaimers légaux traduits dans la langue de la page (négation LAW-13
   conservée : « Ni service de paris, ni bookmaker »).

## 5. QA (exécutée ce sprint)
| Check | Résultat |
|---|---|
| Web : grep WC2026/Coupe du Monde sur `web/src` | 0 occurrence user-facing |
| Web : strings EN sur la landing | 0 (hors badges stores officiels + alt a11y) |
| App : `verify_i18n.py` parité ×3 | à exécuter au gate (obligatoire) |
| App : `copy_audit.py` LAW-13 | à exécuter au gate |
| Préview : hero, stats, B2B, footer rendus sans erreur console/serveur | vérifié |

## 6. Suivis créés
- 🔧 Home reorder (politique §2) — tâche dédiée.
- 🔧 Vitrine badges : filtrer les `wc2026_*` verrouillés.
- 🔧 Fixtures : bascule compétitions evergreen.
- 👤 SKUs IAP + fenêtre battle pass + flag `wc2026_mode` OFF → `RIVALA_HUMAN_ACTIONS_REPORT.md`.
