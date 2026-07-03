# S100 — Le Kit Signature Rivala (anti-générique)

> Réponse au verdict founder « le thème est trop générique » (2026-07-03).
> Basé sur une recherche web experte 2025-2026 (research-scout, sources citées
> en fin de doc). Ce doc est LE contrat visuel : chaque écran/route doit
> converger vers ces recettes, rien d'autre.

## Diagnostic racine (vérifié dans le code)

Le « générique » ne venait PAS de la palette (riche : gold scale, rarity,
foil, stadium) mais de la **composition** :

1. **AuroraBg était du code mort** (0 usage) — le système glass (ArenaCard =
   BackdropFilter) suppose de la variance colorée DERRIÈRE le verre ; sur
   fond plat, le blur s'effondre en gris → « any dark dashboard ».
2. Bordures plates `white α0.05-0.10` partout = la recette générique exacte.
3. Zéro texture — le dark plat digital stérile.
4. Space Grotesk = police « AI-startup 2023-25 » par défaut, sans italique
   ni axe de largeur → incapable des 2 gestes typo sport de 2026.

## Le kit (5 signatures, nommées)

### 1. Floodlight Material — LA surface maison ✅ SHIPPED (app+web)
Anchor `#050E12` → aurora teal/cyan/gold en radiaux lents → grain 4-6% →
carte glass → **bordure gradient 1px teal(α.45)→cyan(α.14)→transparent→
blanc(α.09) à 135°**.
- App : `ArenaScaffold` (aurora + grain `assets/textures/grain_128.png`),
  `ArenaCard` (`_FloodlightBorderPainter` par défaut ; `borderColor`
  explicite = sémantique préservée gold/live/division).
- Web : `.rivala-aurora` + `.rivala-grain` (layout.tsx, site-wide),
  `.floodlight-card` (globals.css).

### 2. Speed Slant — -8° pour tout ce qui est LIVE ✅ SHIPPED (primitives)
Un seul angle, partout, sémantique : droit = fait acquis, penché = en
mouvement. App : `LiveBadge` (Matrix4.skewX). Web : `.speed-slant`.
À étendre : momentum bar labels, hot-streak headlines, chips « EN DIRECT ».

### 3. Scoreboard Numerals — chiffres condensés-lourds ⏳ NEXT
LE geste Apple Sports : chaque nombre (score, coins, rang, odds) en
**graisse ≥700 / largeur ≤80 / tabular figures**. Police recommandée :
**Archivo variable** (wght 100-900 × wdth 62-125 + italiques, OFL) — un
fichier, tous les gestes. Saira = alternative plus « sporty ».
Space Grotesk est DÉMIS du rôle display (garde Inter body, JetBrains Mono
data/hash, IBM Plex Sans Arabic — parité AR par la graisse, pas le slant).
Flutter : `FontVariation('wght',750) + FontVariation('wdth',75)` +
`FontFeature.tabularFigures()`. Web : `font-variation-settings`.

### 4. The Minted Stub — le ticket minté ⏳ NEXT (le plus ownable)
Chaque prédiction posée / coin miné rend un **ticket perforé** : bord
cranté (mask radial-gradient / CustomClipper), ligne ledger en mono, et le
**préfixe SHA-256 RÉEL du bloc `mining_blocks`** imprimé en strip
code-barres. FotMob n'a pas d'économie ; les cryptos simulent la
provenance ; la nôtre est cryptographiquement réelle. Personne d'autre ne
peut faire ça.

### 5. Evolving Division Materials — la matière comme rang ⏳ NEXT
Un renderer de carte paramétrique, 7 matières (leçon FUT/G+D « exclusivité
par la retenue ») : graphite mat → argent brossé → or + shimmer sweep
(1 passage au mount, jamais en boucle) → holo + filigrane top tier.
Purple réservé Ultra (doctrine). S'applique : tipster card, streak
artifact (l'alternative premium à la flamme Duolingo), emblèmes de rang.

## Tokens de motion (Kowalski) — à porter dans rivala_curves.dart + tailwind
- Feedback bouton 100-160ms · tooltips 125-200ms · modals 200-500ms ·
  UI < 300ms toujours.
- Entrée : `cubic-bezier(0.23,1,0.32,1)` · déplacement :
  `cubic-bezier(0.77,0,0.175,1)` · drawer iOS : `cubic-bezier(0.32,0.72,0,1)` ·
  **jamais ease-in**.
- Springs : bounce 0.1-0.3 · stagger 30-80ms · press scale 0.97 ·
  jamais scale from 0 (partir de 0.95).
- **Règle de fréquence** : action 100×/jour = zéro animation ; moment rare
  (level-up, badge, promotion de division) = tout le budget délice + haptique.

## Interdits (clichés 2023-24 qui font générique en 2026)
- Glassmorphism plat sans grain ni bordure gradient (= chrome OS anonyme
  post-Liquid Glass).
- Gradients violet-bleu web3 (#667eea→#764ba2), palettes candy fintech.
- `#1E1E1E + border white/10 + Space Grotesk` (la recette flaggée).
- Confetti/pluies de pièces cartoon → shimmer sweeps, glow blooms,
  tickers haptiques.
- Sur-animation : tabs/refresh animés, ease-in, staggers >100ms, boucles
  sans repos, gradients 4+ stops complémentaires.
- Bebas Neue, Montserrat (maximum générique).

## Backlog d'implémentation (ordre d'impact)
1. ✅ Floodlight (aurora+grain+gradient border) — app 32 écrans + web site-wide.
2. ✅ Speed Slant primitives.
3. ⏳ Archivo variable + pass numerals (scores/coins/rangs) app+web.
4. ⏳ Number tickers odométriques sur coins (AnimatedFlipCounter-style) +
   glow bloom + haptique.
5. ⏳ Minted Stub (prédiction + mint quotidien) — web3 réel.
6. ⏳ Arena Wash : hero match teinté couleurs des 2 clubs (2 radiaux animés
   8-12s, jamais complémentaires).
7. ⏳ Evolving Division Materials (renderer paramétrique).
8. ⏳ Dot-matrix stadium-LED pour minute/momentum (JetBrains Mono + dot grid).
9. ⏳ (flagship, plus tard) Cloth-warp FragmentShader sur hero match +
   promotion de division.

## Sources clés
Apple Sports (Lickability) · FUT card anatomy (FutGraphics) · Premier
League rebrand (Monotype/Nomad) · Liquid Glass (Apple WWDC25) · trends
2026 (Midrocket, Fontfabric, Colors Hunter) · G+D payment cards 2026 ·
Phantom rebrand (F37) · battle pass (GameMakers, Valorant) · streaks
(Trophy/Duolingo, Yu-kai Chou) · motion (Emil Kowalski skill). URLs
complètes dans le rapport du scout (transcript session 2026-07-03).
