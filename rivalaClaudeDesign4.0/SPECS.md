# SPECS.md — Rivala V3 · specs chiffrées

Réf. vivante : `Rivala App V3.dc.html` (25 écrans navigables) · galerie : `Rivala V3 — Écrans.dc.html`. Palette : COLORS.md.

## 1. Typo (5 polices embarquées, rôles stricts)
| Rôle | Police | Usage |
|---|---|---|
| Display/titres | **Anton** 400 | titres courts CAPS, CTA |
| Sport/scores | **Archivo** variable (wght 100-900 · wdth 62-125 · italique) | scores, compteurs héros, soldes — italic + wdth 72-74 = « vitesse » |
| Chiffres colonne | **JetBrains Mono** 700/800 | minutes, gains, hash — tnum d'office |
| Corps | **Inter** 400/600 | texte courant |
| Arabe | **IBM Plex Sans Arabic** | inclure dans CHAQUE stack : `Anton,'IBM Plex Sans Arabic',sans-serif` |

## 2. Motion
```
COIN tap    scale .93 · 120ms · cubic-bezier(.3,1.6,.5,1) → shock .3→2.2 600ms → « +N » −72px 900ms #F5C518
COIN idle   breathe 3.4s + halo 2.6s (périodes différentes exprès)
ODOMÈTRE    colonne 0-9 · translateY(−d×20px) · .55s cubic-bezier(.2,.8,.2,1)
ROUE        rotation = 360×5 + (360 − i×40) · 4.2s cubic-bezier(.12,.8,.14,1)  ⚠️ le MOINS est obligatoire
POINTEUR    tick ±9° · .22s en boucle pendant le spin uniquement
PRESSION    scale .97 · 120ms  ·  ENTRÉES fade+8px up · .4s easeOut  ·  COUNT-UP 760ms easeOutCubic
UNDO PICK   fenêtre 5s (barre linéaire), auto-commit + toast
```

## 3. POWER mining (PAS de tap-to-earn)
3 créneaux/jour, 1 toutes les **8h**. Créneau mûr → **CHARGER** : pub récompensée (démo 3s) = **+120 R** ; « Passer la pub » = **+60 R**. Entre créneaux : compte à rebours `hh:mm:ss`. 3/3 = **POWER TRIPLE** +100 R + badge. Gain scellé → chip `⛓ BLOC SCELLÉ #a3f9c2` (jamais « token »/« crypto »). Le tap du coin ne crédite RIEN (juice only).

## 4. Roue — 9 segments serveur
Fichiers séparés : `wheel_frame.svg` (chrome statique) + `wheel_hub.svg` (statique) + `wheel_pointer.svg`. **La face (9 secteurs de 40° + labels) est peinte par le code** depuis la table serveur — rien de gravé dans les SVG.
Table : 25 (42%) · 50 (22%) · XP×2 (15%) · ÉNERGIE (10%) · 100 (5%) · 250 (2%) · 500 (1.5%) · JACKPOT 1000 (0.5%) · 10 (2%). Probabilités affichées à l'utilisateur (transparence).

## 5. Rangée de match (64px — l'élément le plus vu)
Rail 44-48px (heure · minute live teal + dot pulsé · FT) │ équipes **empilées**, crests 22-24 │ droite : gain `🪙 +240` (JBM, or) + chip d'état 4 valeurs : *(rien)* / `Ferme 20:45` ambre / `Toi 2-1` teal / `2-1 ✓` graphite. Liseré gauche teal 3px si pronostiqué. **Jamais de cote décimale visible** — gain estimé en coins.

## 6. Feuille de prono (bottom sheet)
Tabs 1X2 / SCORE EXACT (12 chips) · montant **pré-rempli** `50 R ▾` cycle 50/100/250/500 · GAIN ESTIMÉ live (Archivo italic 24, or) · ENGAGER → check popIn + **Annuler 5 s** → toast. Disclaimer « Coins virtuels uniquement · Aucun argent réel · 18+ » sous chaque CTA.

## 7. Tir au but — 3×3
aim (9 zones) → arm (jauge sinus ~1.1s, sweet spot 55-86) → shot (ballon .38s cubic-bezier(.2,.7,.3,1) scale 1→.56 ; gardien lit la colonne 45%, plonge ±72px rotate ±16°) → result (net ripple si but · shakeX sinon · LUCARNE ! or si rangée haute + puissance ≥70 · 65% AU-DESSUS si >88). +30 R/but, série 5/5 = +150 R.

## 8. RTL arabe
dir=rtl miroite layout/nav/rails ; logos/coin/ballon jamais miroités ; **chiffres LTR** (`direction:ltr; unicode-bidi:isolate` sur chaque nombre) ; `letter-spacing:0` en AR ; CAPS latin → AR +10% taille/graisse ; hauteurs minimales, jamais fixes.

## 9. Contraintes SVG (flutter_svg) — respectées dans tous les assets livrés
Zéro `<text>` (numéro du gardien = paths) · zéro `<filter>` (glows = doubles anneaux d'opacité) · zéro `rgba()` (hex + *-opacity) · couleurs cuites — `glyphs/` est la seule exception `currentColor`, à teinter côté code · ce qui tourne = fichier séparé du décor (roue).
Exception documentée : `assets/clubs/*` = fallbacks proto-only (contiennent du <text>, ne pas embarquer).

## 10. V3.5 — Liquid glass & dopamine
**Matériau glass** (nav, bulles d'accès rapide, cartes jeux, bottom sheets) : `background rgba(13,24,34,.55-.82)` + `backdrop-filter: blur(16-30px) saturate(1.5-1.7)` + bordure `rgba(255,255,255,.12)` + **reflet spéculaire** `inset 0 1px 0 rgba(255,255,255,.10-.16)` + ombre profonde. Nav = pilule flottante détachée (12px des bords, radius 28) avec ligne de lumière supérieure. Flutter : `BackdropFilter(ImageFilter.blur)` + `ColorFiltered`/saturation via matrice.
**Press feedback universel** : scale .92-.97 · 150ms sur tout élément tappable (style-active).
**Fond vivant** : les 2 blobs aurora dérivent (16s / 21s ease-in-out alternés, translate ~40px + scale 1.1).
**Accès rapide (accueil)** : rangée de 5 bulles glass 54px sous le header — Tipster vérifié (ring or) · Classement · Quêtes (pastille) · Roue (mini-roue qui tourne) · Jeux. Tout est à 1 tap.
**Experts à suivre (accueil)** : carrousel de 3 cartes tipster (avatar ✓, ROI vert, bouton SUIVRE togglable) avant MES PRONOS.
**CHARGER** : pulse d'or 2.2s en continu quand un créneau est prêt (l'œil est attiré vers l'action rentable).
