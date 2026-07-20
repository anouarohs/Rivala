# SPECS.md — Rivala UI · Tokens, animations & recettes composants

Référence d'implémentation pour Claude Code (Flutter + web). Tout est déjà démontré fonctionnel dans `Rivala App.dc.html`.

## 1. Couleurs (tokens)
| Token | Hex | Usage |
|---|---|---|
| bg | `#050E12` | Scaffold |
| surface2 | `#071018` | Cartes (à 55–90% opacité) |
| surface3 | `#0D1924` | Inputs, barres de progression (piste) |
| surfaceHover | `#15242F` | Pressed/hover |
| border | `#1A2A37` / `#243A4B` | Bordures |
| primary | `#14E7B8` | CTA, sélection, live, home-stats |
| cyan | `#1FD5FF` | Accents secondaires, away-stats |
| purple | `#A46EF0` | Wheel, sweep live (3e stop) |
| gold coin | `#F5C518` (face) `#FFE269→#9E7A11` (rim) | Coin R, MEGA, legendary |
| win | `#18C866` · loss `#D93636` · warn `#F5A524` | Sémantique |
| text | `#E6EAEE` · muted `#8B95A1` · faint `#5A6470` | Texte |
| live red | `#FF4757` | Dot + minute live |

Divisions (base DS · ring dark-bg) : rookie `#78848F`·`#9BA6B1` · starter `#3B82F6`·`#5B9BF8` · captain `#10B981`·`#20C997` · ultra `#7C3AED`·`#9B6BF0` · elite `#D4AF37`·`#E8C65A` · legend `#BE123C`·`#F0435F` · icon `#1F1F1F` + or `#D4AF37`.

Raretés badges (rim gradient → glyphe) : common `#5A6470→#2A323C` / `#C8C8C8` · rare `#14E7B8→#0B7A63` · epic `#5BE0FF→#0E7FA8` · legendary `#FFE269→#9E7A11` · seasonal `#5BE0FF→#14E7B8`.

## 2. Typo
- **Space Grotesk** 700 : titres, noms d'équipes, CTA (letter-spacing 1.5–2px sur CTA).
- **Inter** 400/600 : body ; labels ALLCAPS 10–11px, ls 1.2–1.5px, muted.
- **JetBrains Mono** 700/800 : TOUS les nombres (scores, coins, minutes, ×mult).

## 3. Keyframes (CSS de référence — équivalents Flutter indiqués)
```css
@keyframes sweepRot   { to { transform: rotate(360deg); } }                    /* live border, 3s linear infinite */
@keyframes glowPulse  { 0%,100%{opacity:.55;transform:scale(1)} 50%{opacity:1;transform:scale(1.06)} } /* 2.6s */
@keyframes flameFlick { 0%{transform:scale(1) rotate(-3deg)} 50%{transform:scale(1.12) rotate(2deg)} 100%{transform:scale(.96) rotate(-2deg)} } /* 1.1s alternate */
@keyframes shock      { from{transform:translate(-50%,-50%) scale(.3);opacity:.8} to{transform:translate(-50%,-50%) scale(2.2);opacity:0} } /* .6s ease-out */
@keyframes floatUp    { to { transform:translateY(-72px) scale(1.25); opacity:0 } }  /* +5 particules, .9s */
@keyframes confFall   { 0%{transform:translateY(-40px) rotate(0)} 100%{transform:translateY(760px) rotate(680deg);opacity:0} } /* 2.1–3.7s */
@keyframes popIn      { 0%{transform:scale(.4)} 55%{transform:scale(1.35)} 100%{transform:scale(1)} } /* score flip / modals, .45–.5s cubic-bezier(.2,1.6,.4,1) */
@keyframes pulseRing  { 0%{transform:scale(.9);opacity:.7} 100%{transform:scale(1.7);opacity:0} }     /* nav live, 1.8s */
@keyframes shimmerSlide { from{transform:translateX(-130%) rotate(24deg)} to{transform:translateX(230%) rotate(24deg)} } /* avatars legend, 2.4s */
@keyframes tickPtr    { 0%,100%{transform:rotate(0)} 50%{transform:rotate(-9deg)} }  /* pointer roue, .22s infinite pendant le spin */
@keyframes breathe    { 50% { transform:scale(1.035) } }                              /* coin idle, 3.4s */
@keyframes liveDot    { 50% { opacity:.25 } }                                          /* dot rouge, 1.2s */
```

## 4. Recettes composants
### Carte live (border sweep)
Conteneur `border-radius:20px; padding:1.5px; overflow:hidden; position:relative` →
enfant absolu `left:-60%; top:-60%; width:220%; height:220%` avec
`background: conic-gradient(from 0deg, #14E7B8, #1FD5FF 30%, #A46EF0 55%, transparent 70%, #14E7B8)` + `sweepRot 3s linear infinite` →
carte interne `border-radius:18.5px; background:#0A1824`.
Flutter : `CustomPainter` + `SweepGradient(transform: GradientRotation(t))`, 3s loop.

### Coin tap (mining)
- Press : scale **0.93**, 120ms, `cubic-bezier(.3,1.6,.5,1)` (retour élastique).
- Shockwave : anneau `2px solid rgba(20,231,184,.8)`, scale .3→2.2, fade .8→0, 600ms.
- Particule `+5` : JetBrains Mono 17px `#F5C518`, translateY −72px, fade, 900ms, spawn au point de tap.
- Idle : `breathe` 3.4s + halo `radial-gradient rgba(245,197,24,.22)` en `glowPulse`.
- Énergie : −1/tap, barre `#14E7B8→#1FD5FF`, piste `#0D1924`.

### Odometer coins
Chaque digit = colonne de 0–9 (hauteur fixe 20px), `transform: translateY(-d×20px)`,
`transition: transform .55s cubic-bezier(.2,.8,.2,1)`. Séparateur milliers = espace fine statique.

### Roue (spin)
`rotation_cible = 360×5 + (360 − segment×45)` ; `transition: transform 4.2s cubic-bezier(.12,.8,.14,1)` ;
pointer `tickPtr` pendant le spin ; à l'arrêt → modal résultat (`popIn`) + pluie confettis or + crédit odometer.

### Confettis
42 pièces, `left` aléatoire 0–100%, taille 5–11×8–15px, couleurs `[#14E7B8,#1FD5FF,#A46EF0,#FFE269,#E6EAEE]`
(or uniquement pour récompenses coins), durée 2.1–3.7s, délai 0–.5s, rotation 680°, `cubic-bezier(.2,.6,.6,1)`.

### Score flip (but)
Re-anime le digit : `popIn .5s cubic-bezier(.2,1.6,.4,1)` + flash « ⚽ BUUUT ! » teal 1.4s + confettis.

### Badge locked → earned
Locked : asset `_locked` (gris + cadenas) + `grayscale(.2) brightness(.85)`.
Unlock : modal `popIn` + `fx_rays.svg` en rotation 16s derrière le badge + label `✓ OBTENU · <date>`.

### Glass card
`background: rgba(7,16,24,.55–.9)` · `border: 1px solid rgba(255,255,255,.07)` ·
radius 16/20/24 · `box-shadow: 0 4px 16px rgba(0,0,0,.25)` · highlight `linear-gradient(135deg, rgba(255,255,255,.04), transparent 55%)`.

### Bottom nav
Pilule `rgba(7,16,24,.82)` + blur 25px, radius 22. Bouton central 54px, gradient `#14E7B8→#0E9CC7`,
glow `0 0 24px rgba(20,231,184,.4)`, `pulseRing` si matchs live. Items : icône 22px + label 8.5px ls 1.2, actif `#14E7B8`.

## 5. Tailles minimales
Hit targets ≥ 44px · badges grid 64px · crests 26–58px · drapeaux 13–17px de large · scores mono 16–44px.

## 6. Tir au But (mini-jeu quotidien)
Assets : `assets/game/ball.svg` (48, ballon shading + pentagones) · `assets/game/keeper.svg` (120×132, gardien maillot orange #FFB640→#E08900).
Machine à états : `aim` (choisir 1 des 6 zones, grille 3×2 sur la cage) → `arm` (jauge de puissance oscillante, sinus 0–100, cycle ~1.1s, rAF) → `shot` (ballon .38s cubic-bezier(.2,.7,.3,1) vers la zone, scale 1→.58 ; gardien plonge .3s ease-out ±72px + rotate ±16°) → `result` (1.65s) → tir suivant / écran fin.
Règles (IA gardien) : le gardien lit la colonne du tireur 45% du temps. Puissance <38 = TROP MOU (arrêt) ; >88 = 65% AU-DESSUS ; colonne différente du gardien = BUT ; même colonne + lucarne (rangée haute) + puissance ≥70 = 50% LUCARNE ! (or).
Sweet spot jauge : 55–86 (zone teal sur la barre). Feedback : but = net ripple (scaleY 1.07) + msg popIn ; arrêt/raté = shakeX du cadre.
Gains : +30 R/but, bonus série parfaite 5/5 = +150 R, réclamation → confettis + crédit odometer.
Dots de série : ✓ vert #18C866 · ✕ rouge #D93636 · ○ raté #F5A524 · en cours teal.

## 7. Rival Wheel v2
Rim métal 3 stops (#3A5266→#16242F→#0D1720) + bezel or (#F0CE6B→#8A6A10) + 8 studs métal.
24 LED chaudes (halo #FFE269 16% + cœur #FFE99A + point spéculaire blanc) sur r=132.5.
Wedges #0A1522/#0D1B27 alternés, arcs couleur segment (2.8, opacité .6), gem 2.1px par segment sur r=112.
Profondeur : radial noir 42% en périphérie + gloss blanc 7% en arc supérieur. Hub : radial #12222F→#060D13, bezel or, 12 ticks or, mark Rivala.
