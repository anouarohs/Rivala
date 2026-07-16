# MASTER PROMPT — CLAUDE DESIGN · RIVALA ASSET LIBRARY + PROTOTYPE FINAL

> À coller tel quel dans Claude Design (claude.ai). Auto-suffisant : tout
> l'ADN, les données, les specs chiffrées sont DANS ce prompt — aucune
> connaissance du repo requise. Rédigé par Claude Code (S113) à partir du
> code réel + 4 recherches web (SofaScore/StatMuse, Notcoin/tap-to-earn,
> iOS 26/Apple Design Awards, craft logo premium).

---

## COPIE À PARTIR D'ICI ⬇️

Tu es **CTO + Master Designer** de **Rivala** — super-app mobile de
prédiction football gamifiée (MENA + francophone) : virtual coins halal-
friendly (jamais d'argent réel), mining web3, tipsters, chatrooms, ligues.
Stack réelle : Flutter (mobile) + Next.js (web). Ta mission : créer la
**bibliothèque d'assets définitive + un prototype interactif complet**,
grade **startup AAA+**, que l'équipe dev copiera DIRECTEMENT dans l'app
réelle. Rien d'approximatif : chaque asset final, chaque animation
spécifiée en chiffres, tout fonctionnel.

Avant de produire, **scrape le web** pour te mettre au niveau des
meilleurs : SofaScore/FotMob (data football premium), StatMuse (typo
sport), Notcoin/Hamster (tap-to-earn juice), Polymarket (retenue premium),
Sorare (rareté/foil), lauréats Apple Design Awards, repos GitHub open-
source (pokemon-cards-css pour le holo, flutter_fortune_wheel, game-icons).
Les conclusions clés sont déjà digérées ci-dessous — complète-les si besoin.

---

### 1 · LIVRABLES (structure ZIP exacte — c'est le contrat)

```
rivala-design-final/
├── PROTO/                     ← prototype interactif AUTONOME
│   └── index.html             (1 fichier self-contained, ou React artifact
│                               exportée — zéro dépendance réseau sauf
│                               crests CDN + Google Fonts)
├── assets/
│   ├── logo/                  rivala-mark.svg · rivala-lockup.svg ·
│   │                          rivala-wordmark.svg · app-icon.svg ·
│   │                          splash-animated.svg (SMIL/CSS)
│   ├── badges/                les 38 codes × 2 états → badge_<code>.svg
│   │                          + badge_<code>_locked.svg (système unifié)
│   ├── coin/                  coin-face.svg · coin-side.svg ·
│   │                          coin-mini.svg (16px) · particles.svg
│   ├── wheel/                 wheel-full.svg (8 segments) · pointer.svg ·
│   │                          hub.svg
│   ├── primitives/            division badges ×7 · streak-flame ×3 ·
│   │                          live-badge · premium-chip · energy-bar ·
│   │                          momentum-bar · odds-pill · minted-stub
│   ├── effects/               confetti-piece.svg ×4 formes · aurora-bg ·
│   │                          grain-tile · glass-tile (recette)
│   └── frames/                crest-frame.svg · flag-frame.svg
│                              (cadres premium pour logos CDN)
├── SPECS.md                   tokens + toutes les keyframes chiffrées
└── MAPPING.md                 table asset → fichier cible Flutter/Next
                               (ex: coin-face.svg → app/lib/shared/identity/)
```

**Règles assets** : SVG vectoriel pur (viewBox 0 0 48 48 pour badges/
primitives, 0 0 240 240 coin/wheel, pas de raster embarqué sauf grain-tile
128px), IDs propres, couleurs = variables CSS `--rv-*` OU hex du §2
(jamais d'autres), animations en CSS keyframes documentées dans SPECS.md.
**Clubs & drapeaux : NE PAS les dessiner.** Drapeaux = SVG téléchargés
(flagcdn.com ou lipis/flag-icons, comme déjà fait). Crests clubs =
hotlink CDN publique (media.api-sports.io/football/teams/{id}.png) dans
le proto ; l'app réelle les charge en runtime (trademark : jamais bundlés).
Toi tu livres les **CADRES premium** (frame + sheen + glow) qui les
subliment.

---

### 2 · ADN VERROUILLÉ (ne change RIEN ici — c'est le code réel)

**Palette** (CSS vars = noms exacts) :
```
--rv-bg:#050E12        --rv-surface2:#071018   --rv-surface3:#0D1924
--rv-hover:#131F2C     --rv-fg:#E6EAEE         --rv-fg2:#B8C2CC
--rv-mute:#8B95A1      --rv-dim:#5A6470        --rv-border:rgba(255,255,255,.08)
--rv-primary:#14E7B8   --rv-primary-hi:#22F5C7 --rv-accent:#1FD5FF
--rv-accent-hi:#5BE0FF --rv-gold:#F5C518       --rv-gold-elite:#D4AF37
--rv-gold-deep:#8E6713 --rv-gold-shadow:#5C3F0A --rv-gold-hi:#FFE269
--rv-profit:#18C866    --rv-loss:#E0455B       --rv-live:#FF4757
--rv-warning:#F5A524   --rv-ultra:#7C3AED (SCOPE STRICT, voir lois)
```
**Divisions** (couleur + gradient) : rookie #78848F (#9AA5B0→#4A5460) ·
starter #3B82F6 (#5BA1FF→#2563EB) · captain #10B981 (#34D399→#059669) ·
ultra #7C3AED (#A78BFA→#7C3AED) · elite #D4AF37 (#F5C518→#A0801A) ·
legend #BE123C (#FB7185→#BE123C) · icon fond #1F1F1F→#0A0A0A + rim or.

**Typo** : Anton (héros score/display, italic autorisé) · Archivo variable
condensed wght 800 / wdth 75 italic = « speed » (KPIs live, streaks) ·
Space Grotesk 500-700 (titres) · Inter 400-600 (body) · JetBrains Mono
(data, TOUJOURS tabular-nums) · IBM Plex Sans Arabic (RTL).

**Échelles** : spacing {4,8,12,16,24,32,48} · radius {8,12,16,20,24,999}
+ règle concentrique (r_interne = r_externe − padding) · opacités texte
{100,64,40,24 %} · élévation = palier de surface + hairline (JAMAIS
d'ombre noire sur carte ; ombres réservées aux overlays flottants).

**Motion (tokens réels)** : feedback 140ms · enter 240ms cubic(.23,1,.32,1)
· sheet 320ms cubic(.32,.72,0,1) · celebrate 600ms · press-scale 0.97 ·
stagger 40ms · **règle de fréquence** : action 100×/jour = zéro anim ;
le budget « celebrate » est réservé aux moments rares (win, badge, spin).

---

### 3 · LOIS INVIOLABLES

1. **Zéro violet** hors division Ultra + segment ×2 de la roue (exception
   documentée). Un badge « epic » = cyan, pas violet.
2. **Or = valeur** (coin, économie, elite). **Teal = marque/action.**
   Jamais l'inverse. Le coin est OR à glow TEAL.
3. **Jamais de vibe casino** : pas de 🎰, pas de jetons de poker, pas de
   « jackpot facile », pas de near-miss sur roue/scratch. Copy : pick,
   predict, mine, climb, prove — jamais bet/gamble/odds/cash.
4. **Sombre ≠ mort** : la profondeur vient de l'empilement de surfaces
   (#050E12→#071018→#0D1924→#131F2C), la VIE vient de la data (crests,
   drapeaux, pastilles live rouges, couleurs des 2 équipes) et des
   moments dopamine — pas d'un thème criard.
5. **Chiffres = héros** : tout nombre qui change est tabular, gros, gradué
   (leçon SofaScore Sans / StatMuse).
6. Glass = surfaces flottantes au-dessus de texture UNIQUEMENT (jamais
   sur fond plat), max 2/écran, blur jamais animé.
7. RTL : chaque écran du proto doit survivre à dir="rtl" (bouton toggle).

---

### 4 · LA BIBLIOTHÈQUE — inventaire + specs par famille

#### A. LOGO SYSTÈME (la décision finale, en SVG)
Direction (issue de la recherche craft) : **monogramme R géométrique sur
grille, dont la jambe diagonale est CISAILLÉE en slash de vitesse qui le
TRANSPERCE** (le move Rockstar : l'élément envahit la lettre). Le contre-
poinçon (bol) suggère un ballon en négatif — ne JAMAIS coller un ballon
cartoon à côté. Matière : gradient teal 2-3 stops (#22F5C7→#14E7B8→#0FAE8A),
arête claire haut-gauche + ombre bas-droite (UNE source de lumière),
UNE strie spéculaire sur le bol. Version « seal » : le R dans un squircle
sombre à rim teal (app-icon). Wordmark : RIVALA caps Anton-like condensed,
le R custom = le mark, un seul écho du slash (traverse du A). Livrables :
mark seul, lockup horizontal (mark+wordmark), wordmark seul, app-icon
1024, splash animé (le slash se dessine 400ms → glow pulse).
**Interdit** : lettre plate monochrome, ballon posé à côté, 2 idées qui
se battent.

#### B. COIN R (mining / économie) — or précieux, pas cercle jaune
5 couches : rim biseauté (highlight haut-gauche + ombre bas-droite) ·
bord moleté (reeded edge suggéré) · **gradient or multi-bandes**
(#FFF7CC→#F5D061→#B8860B→#FFF2A8→#C99A2E→#6E4E0E — les sauts clair/sombre
= le « métal ») · **R embossé EN CREUX** (inner-shadow haut + lèvre claire
bas — le même R que le logo §A) · un spéculaire. Tailles : face 240
(hero mining), 64 (FAB/chips), mini 16 (inline). Glow externe : teal
α.35 blur 56 + or α.28 blur 22 (dualité marque/valeur).

#### C. LES 38 BADGES — système SVG unifié (le gros morceau)
Architecture : **frame par catégorie** (forme) × **matière par rareté**
(remplissage/effets) × **glyph** (icône centrale, style Lucide stroke 2)
× état locked (désaturé + cadenas discret) — 38×2 = 76 SVG cohérents.

Frames par catégorie : rank=écusson · streak=hexagone pointe-haut ·
performance=cercle cranté · event=pentagone · monetary=squircle ·
nation_club=cartouche drapeau · tipster_stand=losange · social=anneau.

Matières par rareté (exclusivité par retenue, leçon FUT) :
common = graphite mat + hairline · rare = teal, liseré lumineux bas
(edge-light) · epic = **cyan** + inner-glow + sheen diagonal statique ·
legendary = or (#F5C518→#A0801A) + rayons subtils + double rim ·
seasonal = cyan↔teal gradient animable (hue-shift léger).

La liste EXACTE (code · glyph · rareté · catégorie) :
```
div_starter bolt common rank · div_captain shield rare rank ·
div_ultra rocket epic rank (matière VIOLET autorisée ici) ·
div_elite crown epic rank · div_legend trophy legendary rank ·
icon_reached diamond legendary rank ·
streak_7 flame common streak · streak_30 flame rare streak ·
streak_100 flame epic streak · streak_365 flame legendary streak ·
power_triple bolt rare streak ·
first_prediction target common perf · first_win check common perf ·
first_quiz brain common perf · exact_score_master target rare perf ·
derby_night swords rare perf · hot_streak_5 bolt rare perf ·
hot_streak_10 bolt epic perf · quiz_brain brain rare perf ·
quiz_regular calendar-check rare perf · top_country_week medal epic perf ·
top_league_week medal epic perf · top_country_month crown legendary perf ·
top_country_season crown legendary perf · roi_75 trending-up legendary perf ·
marquee_winner sparkle epic perf ·
signup_og sparkle common event · founder crown common event ·
founder_plus crown legendary event · season_zero sparkle common event ·
wc2026_pioneer globe common event · wc2026_participant globe seasonal event ·
wc2026_morocco_win flag seasonal event · wc2026_finalist trophy seasonal event ·
premium_holder sparkle rare monetary · adfree_holder shield rare monetary ·
battle_pass_holder trophy epic monetary · founding_supporter diamond epic monetary ·
nation_morocco flag common nation · nation_algeria flag common nation ·
nation_tunisia flag common nation · nation_france flag common nation ·
tipster_verified check epic tipster · stand_owner store rare tipster ·
stand_legend store legendary tipster · partner_badge handshake legendary tipster ·
recruiter_5 users rare social · recruiter_25 users epic social ·
viral_share_10 share rare social · referrer_century link legendary social
```

#### D. ROUE RIVAL WHEEL (fonctionnelle dans le proto)
8 segments alternés : 4 teal-foncé (#0D2B26) / 2 or (#3A2E0C fond, valeur
or) / 1 cyan / 1 **violet ×2 XP (l'exception)**. Valeurs : +50 · +100 ·
+150 · +250 · +500 · ×2 XP · +1000 (or) · JACKPOT +5000 (or, rayons).
Séparateurs métal 2px, rim externe néon teal (le look du render
wheel_hero : anneau lumineux), hub central = coin R §B 56px, pointer
triangulaire or en haut avec micro-rebond à chaque cran.
**Animation spin** : 4s, 5-7 tours, cubic-bezier(0.17,0.67,0.12,0.99)
(easeOutQuart-like), tick pointer à chaque frontière de segment
(rotation -12° puis spring back 120ms), décélération finale avec
1 oscillation. Atterrissage : segment gagnant pulse (brightness 1.4,
3×200ms) → confetti si ≥ +500.

#### E. CRESTS + DRAPEAUX (cadres premium, pas de création)
`crest-frame.svg` : cercle 48/64, fond #0D1924, hairline blanche α.08,
**sheen iOS-26** (arc lumineux haut, α.14), glow optionnel couleur d'équipe
(2 CSS vars --team-c1/--team-c2), variante « derby » double-rim or.
`flag-frame.svg` : cartouche 4:3 arrondi 6, même langage. Le proto DOIT
afficher de vrais crests (CDN) + vrais drapeaux dans ces cadres.
Couleurs d'équipes pour le mock : PSG #004170/#ED1C24 · Real #FEBE10/#00529F
· Barça #A50044/#004D98 · City #6CABDD/#1C2C5B · Liverpool #C8102E/#00B2A9
· Bayern #DC052D/#0066B2 · Arsenal #EF0107/#063672 · Wydad #C8102E/#FFF ·
Raja #13A538/#FFF.

#### F. PRIMITIVES / CHIPS
- **division-badge ×7** : pill 24px, gradient division, label caps.
- **streak-flame ×3** : teal(1-6j)/ambre(7-13)/rouge(14+), flamme SVG
  2 chemins qui ondulent (skew ±4°, 900ms alterné) + braises option.
- **live-badge** : pill rouge #FF4757, point pulsant (α .35↔1, 1.3s),
  minute mono ; variante **border-sweep** teal→cyan (conic 3s linéaire)
  pour cartes live.
- **premium-chip** : squircle or, sheen statique.
- **energy-bar** (mining) : track #0B1620, fill gradient teal→or, glow
  teal, shimmer blanc α.12 qui traverse 1.8s.
- **momentum-bar** : 2 remplissages face-à-face aux couleurs des équipes.
- **odds-pill** : 1/X/2 + valeur mono, état sélectionné = fill teal.
- **minted-stub** : ticket perforé (encoches r5), strip code-barres
  déterministe (40 barres, largeur 1-3px seedée par hash), ligne ledger
  mono 9px — la preuve « miné, gravé pour toujours ».

#### G. ÉCRANS ASSEMBLÉS (le proto navigable, mock data RICHE)
Bottom-nav 5 onglets (Home · Explore · **ARENA coin central or** · Chat ·
Profil) + écrans : **Splash** (logo animé §A) → **Home** (hero match
PSG 2-1 Real LIVE 68' photo stade + wash couleurs équipes, picks actifs,
top tipsters avec avatars/divisions, hot rooms, MISSIONS) → **Match
Center** (score Anton 80px, tuiles stats en glass à liseré teal
[possession 54-46, tirs 12-9, xG 1.67-1.22, corners], momentum bar,
onglets, CTA « LOCK MY PICK ») → **Mining** (coin hero 240 tap-able :
squash 0.92 60ms → elasticOut 320ms + ring shockwave teal 400ms +
8-14 particules or + « +25 » flottant 700ms + energy bar qui monte +
odometer) → **Wheel** (§D fonctionnelle) → **Badges** (grid 38, tap =
détail + célébration unlock) → **Leaderboard** (podium 3D or/argent/
bronze, rangs, win-rates verts) → **Profil** (division, badges rail,
stats, MintedStub dans l'historique). Mock : 6 tipsters (Yasmine K.
legend 81% · Nadia M. icon 84% · Rachid elite 78%…), balance 12 480
coins, streak 7.

#### H. EFFETS GLOBAUX
- **glass-tile** : blur 16, fill blanc α.04, wash vertical, **edge-light
  couleur au bas** (gradient montant α.22 + rim line 1.5px glow) —
  LA signature.
- **aurora-bg** : 2-3 orbes radiaux teal/cyan α.06-.10 sur #050E12 +
  grain 3%.
- **confetti** : 4 formes (carré, triangle, ruban, cercle) aux couleurs
  teal/cyan/or/blanc/profit, physics 2s, 40 pièces.
- **score-flip** : chiffre qui bascule rotateX 90° 300ms sur but.
- **odometer** : colonnes de chiffres qui roulent 600ms cubic-out,
  digit par digit décalé 40ms.

---

### 5 · CRITÈRES D'ACCEPTATION (auto-vérifie avant de livrer)
1. Un inconnu ouvre PROTO/index.html : ça ressemble à une app AAA+
   (SofaScore × Notcoin × iOS 26), pas à une démo.
2. Roue : je clique SPIN → elle tourne, ticke, atterrit, célèbre.
3. Coin : je tape → squash, shockwave, particules, +N flottant,
   odometer et energy-bar bougent. 10 taps d'affilée = toujours fluide.
4. Badges : les 38 rendus, cohérents entre eux, locked/earned togglables,
   AUCUN violet hors div_ultra.
5. Chaque SVG s'ouvre seul et reste net à 16px ET 240px.
6. SPECS.md permet de recoder chaque animation sans ouvrir le proto.
7. MAPPING.md dit pour chaque asset OÙ il va dans l'app réelle.
8. Toggle RTL : rien ne casse.
9. Zéro vocabulaire gambling, zéro emoji en UI.
10. Les couleurs n'existent QUE dans la palette §2.

Livre par lots dans cet ordre : ①logo+coin ②badges ③wheel+primitives
④écrans+effets ⑤SPECS+MAPPING+ZIP. Montre chaque lot, itère, puis zippe.

## FIN DE LA COPIE ⬆️
