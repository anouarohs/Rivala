# HANDOFF HISTORIQUE — Rivala V2.0 → Claude Code

Historique complet du travail de design fait dans Claude Design, à coller dans Claude Code en accompagnement du ZIP.

## Contexte
Rivala = app sociale de prédictions foot (coins virtuels, pas d'argent réel), cible MENA + diaspora. Design system : dark-first, teal neon `#14E7B8`, glassmorphism, 3 fonts (Space Grotesk / Inter / JetBrains Mono), 7 divisions (Rookie→Icon), anti-gambling lexicon strict (pick/coins virtuels, jamais pari/mise/cote).

## Fichiers livrés (racine du projet)
- **`Rivala App.dc.html`** — prototype interactif complet, 11 écrans, source de vérité visuelle et comportementale
- **`Rivala Asset Library.dc.html`** — galerie de tous les assets avec specs à côté
- **`assets/`** — 134+ SVG autonomes (badges, coin, roue, jeu, branding, clubs, drapeaux, fx, textures, glyphes)
- **`SPECS.md`** — tokens couleurs/typo, keyframes CSS, recettes composants
- **`MAPPING.md`** — mapping fichier→usage, table IDs API-Football, pubspec Flutter
- **`QA.md`** — matrice de recette (écrans × profils × interactions)
- **`README_CLAUDE_CODE.md`** — architecture nav, économie mining chiffrée, systèmes clés
- **`ROADMAP.md`** — plan V1.0→V2.0, risques
- **`TODO_INTEGRATION.md`** — checklist d'intégration

---

## Chronologie détaillée

### Phase 1 — Cadrage
Demande initiale : créer tous les assets/badges/visuels/animations pour que Claude Code copie directement depuis un prototype fonctionnel — logos de clubs réels, drapeaux réels, système complet. Questions posées et répondues : scope = système de badges complet (38→51 codes), coin animé, roue animée, crests+drapeaux premium, écrans complets assemblés, splash/branding, mix de tout. Format = prototype + specs. Un système SVG vectoriel unifié pour tous les badges.

### Phase 2 — Master prompt S113 (reprise à zéro)
L'utilisateur a fourni un master prompt "CTO/visionnaire" plus détaillé. Reconstruction complète :
- **Assets générés** : logo system (mark "Clash" = 2 triangles rivaux, wordmark vectoriel tracé, app icon, lockup), Coin R (rim or, face gravée, mark en négatif), Rival Wheel (8 segments), **51 badges × 2 états** (earned/locked) couvrant rang/streak/perf/event/premium/nation/tipster/social, patterns hex de fond, fx rays de célébration, cadre premium or.
- **Prototype construit** : `Rivala App.dc.html` avec écrans Home (mining hero, tap coin, odometer), Explore, Match Detail (picks, score live), Wheel, Ranks (podium), Profile (grille badges), Store.
- **Galerie construite** : `Rivala Asset Library.dc.html`.
- Bugs corrigés : safe-area manquante sous la status bar iOS (58px ajoutés partout), textes de cartes live tronqués (nowrap + colonnes minmax), placeholders d'images qui se chargeaient pendant le streaming (hint-placeholder-count mis à 0).

### Phase 3 — Feedback 6/10 : re-brainstorm
L'utilisateur a jugé insuffisant, demandé de relire toute la conversation et les anciens designs (v11-v18, Stitch) pour retrouver ce qui manquait : **groupe chat**, **stand tipster**, **petits badges à côté des noms dans le chat**, **vrais logos de clubs** (pas des mockups). Ajouts :
- **Arena Chat** : 3 salons (Le Classique / Maroc / Botola), mini-badge de division 14px + chips de rôle (✓ TIPSTER or, FOUNDER platine, PRO vert) à côté de chaque pseudo, pseudo coloré par division, carte "pick partagé", messages système BUT, composer fonctionnel.
- **Stand Tipster** : profil @rachid_picks vérifié, bouton SUIVRE fonctionnel, forme WLD, stand premium payant (rejoindre → confettis), showcase badges, derniers picks.
- **Vrais logos de clubs** : CDN API-Football (`media.api-sports.io`) avec fallback automatique vers SVG local via listener `error` sur les `<img>`, table d'IDs dans MAPPING.md. Toggle `useRealLogos` dans les Tweaks.
- Bugs corrigés : re-application de la safe-area (58px) sur les nouveaux écrans, nowrap sur tous les textes qui pouvaient déborder (score du pill chat, message système, montants pick, labels mining).

### Phase 4 — Bug critique + Feedback 8/10 : QA matricielle
Un bug bloquant est apparu : variable `a` (anim, pour le count-up) jamais déclarée dans `renderVals()` → crash total de l'app (splash, coin, badges, tous les écrans cassés). **Corrigé** : `const a = s.anim ?? 1;` ajouté en tête de `renderVals()`.

L'utilisateur a ensuite demandé : re-brainstorm complet, scraping des meilleures apps web3/foot/prediction market et apps premium iOS/Android, forums dev mobile, cohérence des couleurs vs Design System, dopamine, QA matricielle multi-profils, re-vérification asset par asset. Travail effectué :
- **Alignement couleurs DS strict** : les 7 divisions repassées aux hex exacts du Design System (Rookie `#78848F`, Starter `#3B82F6`, Captain `#10B981`, Ultra `#7C3AED`, Elite `#D4AF37`, Legend `#BE123C`, Icon `#1F1F1F`+or) — régénération des 7 badges de division + alignement de l'app entière (podium, classement, chat, profil) sur ces couleurs via un objet `DIV_RING` central.
- **Dopamine** : count-up animé des stats à l'entrée d'écran (easeOutCubic, 760ms, rAF), overlay **level-up** (DIVISION UP + rays + confettis), micro-transitions nav (scale 1.16 + dot actif sur l'item sélectionné), shockwave du coin passée de teal à or.
- **Re-vérification asset par asset (bugs réels trouvés et corrigés)** :
  1. **Glyphes invisibles** — `currentColor` ne se résolvait pas au chargement `<img>` → toutes les couleurs de glyphes cuites en hex directement dans le SVG.
  2. **`rgba()` incompatible `flutter_svg`** — remplacé partout par `hex + attribut *-opacity` (ex. `stroke-opacity=".14"`) dans les 51 badges et les assets non-badges (coin, roue, fx, branding).
  3. **Badges nation peu lisibles** — refaits en inlinant les **vrais drapeaux** (`assets/flags/ma|dz|tn|fr.svg`) dans une plaque encadrée or premium (au lieu de bandes de couleur approximatives).
  4. **Badges division ternes** — ajout d'un médaillon lumineux derrière le glyphe.
- **`QA.md`** créé : matrice profils (Rookie/Ultra/Legend/Tipster) × écrans × interactions à vérifier.
- Livraison ZIP + fix d'un bug de vérification (`a` undefined, cf. ci-dessus, détecté après coup et corrigé).

### Phase 5 — Feedback : jeu de tir au but + roue plus belle
Demande : centaines de QA matricielles, meilleur scraping (web3, foot, prediction market, apps premium iOS/Android, forums dev mobile), **jeu de tir au but plus réaliste**, **roue plus belle**, tout doit être meilleure qualité.
- **Rival Wheel v2** : rim métal 3 tons, bezel or, 8 studs métalliques, 24 LED chaudes avec point spéculaire, gems par segment, profondeur radiale (vignettage) + gloss spéculaire, hub avec 12 ticks or — niveau "jackpot wheel" premium.
- **Nouveau mini-jeu Tir au But** (assets `assets/game/ball.svg` + `assets/game/keeper.svg`) : stade nocturne (ciel étoilé, halos projecteurs, cage+filet SVG), machine à états `aim→arm→shot→result`, 6 zones de tir, jauge de puissance oscillante (sinus, sweet spot 55-86%), IA gardien qui lit la colonne du tireur 45% du temps, 4 issues (BUUUT / LUCARNE dorée / ARRÊT / AU-DESSUS), net-ripple sur but, shake sur échec, 5 tirs par série, +30R/but, bonus série parfaite +150R.
- Docs mises à jour (SPECS §6-7, MAPPING, QA).
- Bug corrigé : littéral corrompu `#4E6preload578` dans wheel_rival.svg (résidu d'édition) → supprimé.

### Phase 6 — Feedback : salons, nav, classements, docs CTO → V2.0
Demande : menu des salons manquant, nav bar à repenser pour l'accessibilité, plus de matchs, classements par ligue/coupe, réorganisation cohérente, meilleurs packs d'assets, revoir docs Claude Code (README/TODO/ROADMAP), livrer V2.0.
- **Menu SALONS** dans Arena Chat : bouton dédié → sheet groupée (EN DIRECT ● / NATIONS / LIGUES), **10 salons** (Le Classique, Derby de Casa, Maroc, Algérie, Tunisie, France, Botola, Ligue 1, Premier League, La Liga) avec drapeau + compteur en ligne, pill du salon actif dans le header.
- **Hub JEUX** (nouvel écran, remplace la roue comme cible du bouton central de la nav) : cartes Rival Wheel + Tir au But, carte Classement Rivaux (mini-podium), carte Boutique/Battle Pass, récapitulatif des gains du jour.
- **Nav repensée** : EXPLORE renommé **MATCHS**, bouton central → Hub Jeux (au lieu d'aller direct à la roue).
- **Classements par ligue** : nouvel onglet CLASSEMENTS dans Matchs — **6 tables complètes** (Botola, Ligue 1, Premier League, La Liga, Égypte, Saudi Pro) avec position, joués, différence de buts, points, forme (5 pastilles W/D/L), leader surligné, zone rouge marquée.
- **Plus de matchs à venir** : passé de 4 à 8 (Real-Barça, Liverpool-City, Arsenal-Chelsea, Bayern-Dortmund, Milan-Inter, Espérance-Al Hilal, Al Nassr-Al Hilal, Galatasaray-Juventus).
- **Docs CTO réécrites** :
  - `README_CLAUDE_CODE.md` — architecture de navigation complète (table des 5 slots nav), **économie du mining chiffrée** (tap = +5R, énergie 100 −1/tap regen 72s, cap 500R/jour, quêtes 100-200R, wheel jusqu'à 1000R 1/jour, penalty 30R/but +150R série parfaite, Battle Pass ×2), systèmes clés référencés vers SPECS.
  - `ROADMAP.md` — V1.0 (MVP) → V1.1 (social) → V1.2 (dopamine) → V2.0 (monétisation), risques (logos = marques déposées à valider, IDs API-Football CAF à re-vérifier, review anti-gambling App Store/Play).
  - `TODO_INTEGRATION.md` — checklist assets/design system/écrans/animations/QA finale pour l'intégration.
- Bug corrigé pendant cette phase : référence à un objet `CHAT` statique par ancien nom de salon → chat crashait sur les nouveaux salons (fix : fallback `|| []` sur `this.CHAT[s.chatRoom]` et `s.chatExtra[s.chatRoom]`).
- **Livraison : ZIP complet nommé V2.0.**

---

## État final (ce que contient le prototype aujourd'hui)
**11 écrans** : Splash, Home, Matchs (3 onglets : Live/À venir/Classements), Match Detail, Hub Jeux, Rival Wheel, Tir au But, Ranks, Profile, Arena Chat (+ menu Salons), Tipster Stand, Store.
**134+ assets SVG** rgba-free, couleurs cuites, compatibles flutter_svg strict.
**51 badges × 2 états**, couleurs de division strictement alignées DS.
**Vrais logos de clubs** via CDN avec fallback automatique.
**Économie du mining** entièrement chiffrée et documentée.
**Anti-gambling lexicon** respecté partout (pick, coins virtuels, disclaimer 18+).

## Points d'attention pour Claude Code
- IDs API-Football des clubs CAF (Raja/Wydad/Espérance) à re-vérifier via l'API — le fallback SVG local couvre toute erreur en attendant.
- Logos de clubs = marques déposées : usage actuel type "livescore" informationnel — à valider légalement avant toute exploitation commerciale (boutique de collectibles notamment).
- Lexique anti-gambling à auditer une dernière fois avant soumission App Store/Play (grep bet|mise|cote|pari sur tout le code final).
- Voir `TODO_INTEGRATION.md` pour la checklist complète d'intégration Flutter.
