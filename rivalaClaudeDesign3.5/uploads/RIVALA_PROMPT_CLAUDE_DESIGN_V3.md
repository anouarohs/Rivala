# RIVALA — BRIEF CLAUDE DESIGN v3.0
## Prototype complet, jouable, prêt à porter

> **À coller tel quel dans Claude Design.** Objectif : un prototype qui
> couvre **toute** l'app, tourne vraiment, et dont on n'a plus qu'à copier
> les assets + brancher le code. Fini les allers-retours.

---

# 0. CE QUE TU DOIS PRODUIRE (lis ceci en entier avant de commencer)

Tu livres **un prototype HTML interactif multi-écrans** + **une bibliothèque
d'assets** + **des specs**. Pas des images plates : un truc qu'on ouvre et
qu'on **utilise**, avec de la fausse donnée riche partout.

**Les 3 critères qui font échouer une livraison :**
1. Un écran manquant → l'app reste incohérente.
2. Un écran **vide** ou avec 2 lignes de données → on ne peut pas juger.
3. Un asset qui **ne rend pas** dans Flutter (voir §9, les 6 pièges) → il
   faut le refaire, et on perd une semaine.

---

# 1. LE PRODUIT

**Rivala** = app de **pronostics football gamifiée et sociale**, MENA +
francophone + international. Mobile-first (Flutter), companion web.

- On prédit des matchs, on gagne des **R-Coins virtuels** (jamais d'argent
  réel, **aucun cash-out**), on monte en **division**, on suit des
  **tipsters**, on discute dans des **salons**, on farme via des
  **mini-jeux**.
- Public **18+**. Pas un site de paris : **aucune cote de bookmaker**, aucun
  lexique de jeu d'argent (voir §3, c'est éliminatoire).
- Ton : **arène, rivalité, fierté** — « Enter the Arena ». Références de
  qualité visuelle : **Apple Sports, SofaScore, FotMob, Sorare, Linear**.

---

# 2. ADN VERROUILLÉ (ne change RIEN de cette section)

## Couleurs
```
Fond ancre        #050E12   ← LA couleur de fond, jamais un gris
Surface 1         #0A141D
Surface 2         #0C1620
Surface 3         #12242B
Bordure hairline  #1B2C3D  (1px, jamais plus)
Texte             #E8EEF2
Texte secondaire  #B8C7CD
Texte muet        #8A9BA5

TEAL DE MARQUE    #14E7B8   ← l'accent, la vie, le live
Cyan              #1FD5FF   /  #5BE0FF
OR (= la valeur)  #FFE269  #F5C518  #E8C65A  #C9971C  #8A6A10
Vert gain         #18C866
Rouge live/perte  #FF3358  /  #E11D48
Ambre urgence     #F5A524
Violet            #A46EF0  ← INTERDIT partout SAUF : division Ultra + roue
```
**Règle d'or de couleur : l'OR = la valeur (coins, récompenses). Le TEAL =
la marque et le vivant. Le ROUGE = le live et la perte. Rien d'autre.**

## Typo (polices déjà embarquées dans l'app — n'en propose pas d'autres)
| Rôle | Police | Usage |
|---|---|---|
| Display / titres | **Anton** (400) | titres courts, CAPS |
| Sport / scores | **Archivo Variable** (wght 100-900, wdth 62-125, + italique) | scores, compteurs, chiffres héros. L'italique condensé = « vitesse » |
| Chiffres mono | **JetBrains Mono** | soldes, minutes, cotes de gain, tout ce qui s'aligne en colonne |
| Texte courant | **Inter** | corps, descriptions |
| Arabe | **IBM Plex Sans Arabic** | tout l'arabe |

**Tous les chiffres qui changent ou s'empilent = tabulaires** (`tnum`).
C'est LE signal n°1 d'une app de données premium : les chiffres ne
gigotent pas quand 9 → 10.

## Échelles
```
Espacement : 4 · 8 · 12 · 16 · 24 · 32 · 48   (rien d'autre)
Rayons     : 8 (chip) · 12 · 16 (carte) · 20 (sheet) · 999 (pill)
Opacités   : 100 · 64 · 40 · 24 · 12 · 6 %
```

## Fond — jamais un aplat
Le fond porte **4 couches** (déjà implémentées côté app, respecte-les) :
`#050E12` → aurora teal/cyan/or très diffuse → **trame hexagonale**
(tuile 56×97, traits 1px à 5 % d'opacité) → grain de film 128px très léger.

## Motion (specs déjà transcrites dans le code — réutilise-les)
```
COIN tap      scale .93 · 120ms · cubic-bezier(.3,1.6,.5,1)
              → onde de choc .3→2.2 · 600ms
              → « +N » monte de 72px · 900ms · #F5C518
COIN idle     respiration 3.4s  +  halo 2.6s (périodes différentes exprès,
                                              sinon elles se synchronisent)
ODOMÈTRE      colonne 0-9 · translateY(-d×20px) · .55s cubic-bezier(.2,.8,.2,1)
ROUE spin     360×5 + (360 − index×arc) · 4.2s cubic-bezier(.12,.8,.14,1)
              ⚠️ le MOINS est capital (voir §6.2)
POINTEUR      tick ±9° · .22s en boucle pendant le spin uniquement
PRESSION      tout bouton : scale .97, 120ms
ENTRÉES       200-260ms, jamais d'ease-in
```

---

# 3. LOIS ÉLIMINATOIRES (une violation = livraison refusée)

### LAW-13 — zéro lexique de jeu d'argent
**Mots interdits, dans les 3 langues, partout (UI, mockups, noms d'assets) :**
`pari, parier, parie, miser, mise, cote, bet, betting, wager, odds,
gamble, gambling, رهان, مراهنة`

**Dis à la place :** « prono », « pronostic », « ton défi », « gain
estimé », « engager des coins », « ta série ».
→ Un match a un **gain estimé en coins** (`🪙 +240`), **jamais une cote**
(`2.45`).

### LAW-27 — trilingue strict
Tout texte visible existe en **EN (primaire) · FR · AR**. L'arabe est un
marché cible, pas une politesse. Prévois le miroir RTL (§8).

### LAW-28 — jamais de faux
Aucun chiffre inventé présenté comme réel (pas de fausse cote, pas de faux
compteur de spectateurs). Les mockups sont des **données de démo
plausibles**, pas des mensonges d'interface.

### Autres
- **Violet interdit** hors division Ultra et roue.
- **18+** : l'app a un age-gate. Pas d'imagerie enfantine.
- Aucune promesse de gain, aucun « token / crypto / airdrop » **visible
  dans l'UI** (le mot est banni in-app pour des raisons de conformité).

---

# 4. ARCHITECTURE — 5 ONGLETS PLATS

```
┌─────────────────────────────────────────────────┐
│  Accueil  │  Pronos  │  Jeux  │  Social  │ Profil│
└─────────────────────────────────────────────────┘
```

**IMPÉRATIF : barre PLATE. Pas de bouton central surélevé, pas de FAB
encoché.** Un onglet surélevé promet une *action* et livre une *liste* —
c'est un mensonge d'affordance, et le composant qui portait cet idiome est
déprécié côté Material. L'accent sur un onglet passe par la **couleur teal
+ une pastille de compteur** (« 3 ouverts »), jamais par la géométrie.

⚠️ **La v2.0 avait supprimé l'onglet social. Le chat est une feature
livrée (salons, modération) — il DOIT avoir son onglet.**

---

# 5. TOUS LES ÉCRANS À PRODUIRE

> Chacun avec **données de démo riches** (jamais 2 lignes), en **3 états**
> quand c'est pertinent : **plein · vide · chargement**.

## 5.1 ACCUEIL (le fil)
Le premier prono doit pouvoir se faire **ici, en moins de 60 s**.
- **Header** dense et calme : lockup Rivala · chip série 🔥12 · chip solde
  `🪙 12 480` avec un `+`.
- **Carte hero « match du jour »** : photo/ambiance de stade, les 2 crests,
  et **les 3 cibles 1 / X / 2 tappables DANS la carte** (zéro navigation),
  gain estimé sous chaque cible.
- **Rangée mining POWER** (voir §6.1 — attention, mécanique précise).
- **Section « EN DIRECT »** : 2-3 rangées de match live (voir §5.2 pour la
  spec de rangée), avec « TOUT VOIR → ».
- **Mes pronos en cours** : 3-4 cartes compactes avec l'état.
- **Section « JEUX DU JOUR »** : 2-3 cartes de mini-jeux.
- **Fil d'actualité football** : 4-5 cartes (titre + source + vignette +
  il y a X min).
- **Bandeau série** (« Ta série de 12 jours — reviens demain »).

## 5.2 PRONOS (le hub de prédiction)
- **Rail de dates horizontal** 7 jours, ancré sur « Aujourd'hui ».
- **Toggle segmenté** : `Suivis | Tout | Live`.
- **Sections par compétition**, en-tête collant (nom + drapeau/logo ligue).
- **LA RANGÉE DE MATCH** (l'élément le plus vu de l'app — soigne-la) :
```
[rail 48px] │ [crest 24] Équipe A        [gain 🪙+240] [chip état] ▸
 20:45      │ [crest 24] Équipe B
 ou 67' •   │
```
  - rail gauche = heure absolue · ou minute live en **teal + point qui
    pulse** · ou `FT`
  - équipes **empilées** (pas le triptyque crest-score-crest : ça double la
    densité), crests 24px
  - hauteur **64px**, séparateur hairline, **liseré gauche teal 3px si déjà
    pronostiqué**
  - **chip d'état, 4 valeurs** : *(rien)* si ouvert · `Ferme 20:45` ambre ·
    `Toi 2-1` teal · `2-1 ✓` graphite
- **Écran de détail match** : score géant, chronologie des événements,
  compos, stats en barres comparées, **feuille de pronostic** (voir 5.3),
  split des pronos de la communauté, salon du match.
- **Sous-onglet « Mes picks »** : en cours / réglés, avec gains.
- **Bandeau classement** en tête → écran plein au tap.
- **Experts** (tipsters + stands) atteint depuis ici.

## 5.3 FEUILLE DE PRONOSTIC (bottom sheet — l'écran le plus critique)
- Les 2 équipes, l'heure, la compétition.
- **3 grosses cibles 1 / X / 2** + un onglet « score exact ».
- **Montant engagé pré-rempli** (chip `50 🪙 ▾` modifiable) — on ne
  demande JAMAIS le montant en premier.
- **Gain estimé** qui se met à jour en direct.
- Bouton « ENGAGER » + état de confirmation avec **animation de
  validation** et bouton **Annuler** pendant 5 s.

## 5.4 JEUX (le hub farming)
Écran hub avec une carte par jeu, puis **un écran par jeu** :
1. **POWER mining** (§6.1) — le cœur.
2. **Roue** (§6.2) — 9 segments.
3. **Scratch** — carte à gratter 3 cellules, révélation au doigt, foil
   teal→cyan→or. **Zéro imagerie de casino** (pas de jetons, pas de $).
4. **Tir au but** — but, gardien, grille de 3×3 zones, trajectoire de
   ballon, célébration.
5. **Quiz** — question, 4 réponses, chrono, barre de progression, résultat.
6. **Derby du jour** — carte spéciale, double-down.
Chaque jeu : état **prêt** · **cooldown** (avec compte à rebours) ·
**résultat** (avec l'odomètre de coins qui roule + confettis or si gros
gain).

## 5.5 SOCIAL (salons + quêtes)
- **Liste des salons** : par match / par ligue / par pays / général.
  Chaque salon : icône ou drapeau, nom, dernier message, nb de personnes
  en ligne, pastille non-lus.
- **Écran de salon** : bulles de messages avec **avatar, pseudo, badge de
  rôle** (vérifié / tipster / fondateur / premium), réactions emoji,
  message épinglé en haut, composeur avec placeholder.
  → **15-20 messages crédibles** en démo, ton supporter, FR + AR mélangés.
- **Écran quêtes/missions** : liste avec barre de progression, récompense,
  bouton « RÉCLAMER », onglet quotidien / hebdo.

## 5.6 PROFIL
- **En-tête identité** : avatar (avec anneau de division), pseudo, drapeau
  pays, division, XP, rang.
- **Grille de stats** : pronos, taux de réussite, série, coins gagnés.
- **Cabinet à trophées** : grille de badges (voir §7.2), gagnés vs
  verrouillés.
- **Portefeuille** : solde en gros avec **odomètre**, historique de
  transactions (15 lignes, motifs variés), et le « bloc miné » associé.
- **Divisions** : les 7 paliers avec leur exigence.
- **Boutique** : cosmétiques (cadres, avatars, mascottes), premium, packs.
- **Parrainage** : code, cercle de sécurité, classement des parrains.
- **Réglages** : langue (3), notifications granulaires, jeu responsable,
  supprimer le compte.

## 5.7 EXPLORER / EXPERTS
- **Liste de tipsters** : carte avec avatar, badge vérifié, **ROI**, taux
  de réussite, followers, mini-sparkline de forme, bouton Suivre.
- **Profil tipster** : en-tête, stats, historique de picks, ses stands.
- **Stands** (vitrine B2B) : carte de stand avec visuel, titre, CTA.
- **Classement** : podium top 3 + liste rangée, filtres (global / pays /
  ligue / semaine), **ma position épinglée en bas**.

## 5.8 ONBOARDING (4 écrans MAX, ~35 s)
1. **Splash** — wordmark animé.
2. **Langue** — 3 gros choix EN / FR / AR.
3. **3 équipes/compétitions favorites** — grille de crests sélectionnables.
   ⚠️ C'est ce choix qui **remplit le fil** : c'est le remède documenté à
   l'écran vide.
4. **Premier prono offert** — directement, avant même la création de compte.
Puis : création de compte **après** le premier prono. Notifications
demandées **au moment de valider le prono** (« on te prévient au coup
d'envoi »), jamais au lancement.

## 5.9 ÉTATS SYSTÈME (à ne pas oublier — c'est ce qui fait « fini »)
- **Vide** : « Aucun match aujourd'hui — demain : 6 matchs » + CTA.
- **Chargement** : skeletons qui **épousent la vraie mise en page**.
- **Hors-ligne** : bandeau calme + « données de 14:32 ».
- **Erreur** : message honnête + bouton Réessayer.
- **Célébrations** : gain, montée de division, badge débloqué, série sauvée.

---

# 6. LES DEUX MÉCANIQUES QUE LA v2.0 A RATÉES

## 6.1 ⚠️ MINING POWER — ce n'est PAS du tap-to-earn
La v2.0 a livré « TAPE POUR MINER » avec une barre d'énergie 86/100 et
`+5R par tap`. **C'est faux et ce n'est pas notre jeu.**

**La vraie mécanique :**
- **3 créneaux par jour**, un toutes les **8 heures**.
- Quand un créneau est mûr : un bouton **« CHARGER »**. On regarde une
  **pub récompensée** → récompense pleine ; on passe la pub → **moitié**.
- Entre deux créneaux : **compte à rebours** (`02:14:33`).
- Les 3 créneaux du jour complétés = **« POWER TRIPLE »** + bonus.
- Chaque récompense est **scellée dans un bloc** (on affiche un
  court-hash `#a3f9…` — c'est la preuve d'engagement, **on ne dit jamais
  « token » ni « crypto »**).

**Ce qu'il faut dessiner :** le gros coin or central (juice au tap :
squash, onde de choc, « +N » qui monte), une **barre = progression du
cooldown de 8h** (pas de l'énergie), 3 pastilles de créneaux (fait / en
cours / à venir), le compte à rebours, le bouton CHARGER, et le petit
« bloc scellé ».

## 6.2 ⚠️ ROUE — 9 segments, et les valeurs viennent du serveur
La v2.0 a gravé **8 segments** avec des prix **inventés**
(`+50 ×2 +100 REJOUE +250 BADGE +500 MEGA`). « REJOUE » et « BADGE »
n'existent nulle part dans notre serveur.

**La vraie table (9 segments) :**
| # | Lot | Proba |
|---|---|---|
| 0 | 25 coins | 42 % |
| 1 | 50 coins | 22 % |
| 2 | boost XP ×2 | 15 % |
| 3 | énergie | 10 % |
| 4 | 100 coins | 5 % |
| 5 | 250 coins | 2 % |
| 6 | 500 coins | 1,5 % |
| 7 | **JACKPOT 1000** | 0,5 % |
| 8 | 10 coins | 2 % |

**Livre la roue en DEUX FICHIERS SÉPARÉS :**
- `wheel_frame.svg` = **chrome uniquement** (jante, boulons, ampoules,
  biseau) — **statique**, il ne tourne pas (sa lumière est fixe).
- `wheel_hub.svg` = moyeu + vignette + gloss — **statique** aussi.
- **AUCUN texte, AUCUN prix, AUCUN séparateur gravé** : les 9 secteurs et
  leurs labels sont peints par le code depuis le serveur.
- `wheel_pointer.svg` = le pointeur seul.

⚠️ **Le sens de rotation** : le pointeur est fixe en haut, la face tourne
dans le sens horaire. Pour amener le segment *i* sous le pointeur, la
rotation est `360 − i×arc` (le **moins** est capital ; avec un plus, le
joueur voit un lot et en reçoit un autre).

---

# 7. LES ASSETS À LIVRER

## 7.1 Marque (garde exactement la direction actuelle, elle est validée)
- `logo_mark.svg` — le mark « clash » (2 triangles opposés = 2 rivaux face
  à face), dégradé teal→cyan.
- `logo_mark_mono.svg` — version une couleur.
- `logo_wordmark.svg` — « RIVALA » en **paths** (jamais `<text>`).
- `logo_lockup.svg` — mark + wordmark.
- `logo_app_icon.svg` — icône d'app.
- `coin_r.svg` + `coin_r_small.svg` — le R-Coin or, **même géométrie que le
  mark** (c'est ce qui fait que coin et logo lisent comme un système).

## 7.2 Badges — 50 codes exacts (n'en invente pas, n'en oublie pas)
2 états chacun (**gagné** + **verrouillé**) = **100 fichiers**.
```
div_starter, div_captain, div_ultra, div_elite, div_legend, icon_reached,
streak_7, streak_30, streak_100, streak_365, power_triple,
first_prediction, first_win, first_quiz, exact_score_master, derby_night,
hot_streak_5, hot_streak_10, quiz_brain, quiz_regular,
top_country_week, top_league_week, top_country_month, top_country_season,
roi_75, marquee_winner, signup_og, founder, founder_plus, season_zero,
wc2026_pioneer, wc2026_participant, wc2026_morocco_win, wc2026_finalist,
premium_holder, adfree_holder, battle_pass_holder, founding_supporter,
nation_morocco, nation_algeria, nation_tunisia, nation_france,
tipster_verified, stand_owner, stand_legend, partner_badge,
recruiter_5, recruiter_25, viral_share_10, referrer_century
```
Raretés : commun (gris) · rare (teal) · épique (cyan) · légendaire (or) ·
saisonnier. Forme par catégorie, matière par rareté.
⚠️ **Le glyphe intérieur doit garder sa peinture** (`fill="none"
stroke="…" stroke-width="1.8"`). En v2.0, les glyphes avaient perdu leurs
attributs → **ils sont sortis en noir plein et ont disparu** sur le fond
sombre. C'est le défaut n°1 de la livraison précédente.

## 7.3 Divisions (7)
`rookie · starter · captain · ultra · elite · legend · icon`
Un artefact/blason par division + une mascotte. Ultra = **la seule** qui a
droit au violet.

## 7.4 Drapeaux et logos de clubs — RÉELS
Le founder veut du **vrai**, pas des placeholders.
- **Drapeaux** : utilise les vrais drapeaux nationaux (SVG). Au minimum :
  🇲🇦 🇩🇿 🇹🇳 🇪🇬 🇫🇷 🇬🇧 🇪🇸 🇮🇹 🇩🇪 🇵🇹 🇧🇷 🇦🇷 🇸🇦 🇦🇪 🇶🇦 🇨🇮 🇸🇳 🇨🇲 🇹🇷 🇳🇬.
- **Logos de clubs** : dans le **prototype**, affiche les **vrais écussons**
  via des URL CDN publiques (ex. `https://media.api-sports.io/football/teams/<id>.png`).
  ⚠️ **Ne les livre PAS comme fichiers à embarquer** : marques déposées, et
  l'app les charge déjà depuis un CDN à l'exécution. Donne juste la liste
  des clubs utilisés avec leur id.
- Clubs à couvrir : Raja CA, Wydad AC, RSB, FAR Rabat (Botola) · PSG, OM,
  Lyon, Monaco (L1) · Real, Barça, Atlético (Liga) · Arsenal, Chelsea,
  Liverpool, City, United (PL) · Juve, Inter, Milan (Serie A) · Bayern,
  Dortmund · Al Ahly, Zamalek, Espérance · Al Hilal, Al Nassr ·
  Galatasaray · Flamengo, Boca.

## 7.5 Le reste
- **Glyphes** (24×24, trait 1.8) : bolt, flame, trophy, crown, target,
  shield, medal, sparkle, users, share, link, store, swords, brain, globe,
  rocket, diamond, handshake, check, flag, calendar, trending-up.
- **Mini-jeux** : ballon, gardien, but, carte à gratter (foil), pion de
  quiz, chrono.
- **FX** : rayons de célébration, confettis (or + teal), onde de choc,
  cadre premium, flamme de série (3 intensités), textures.
- **Ambiances de stade** : 4-6 fonds de carte hero (traitement sombre,
  jamais un cliché saturé).
- **Avatars** : 8-10 avatars stylisés (arbitre, ultra, lion, coq, gardien,
  oracle…) + cadres de cosmétiques (bronze / argent / or / légendaire).

---

# 8. RTL ARABE (l'arabe est un marché cible)

- Layout **miroité** : la barre d'onglets s'inverse, les rails horizontaux
  partent de la droite, les icônes directionnelles (chevrons, flèches) se
  miroitent.
- **Ne se miroitent JAMAIS** : logos, coin, ballon, trophée, horloge,
  contrôles média.
- **Les chiffres restent LTR** : un score `2-1` en arabe reste `2-1`,
  jamais `1-2`. Idem heures, minutes, gains, pourcentages.
- **Chiffres occidentaux** (0-9) partout, y compris en arabe.
- L'arabe n'a **pas de majuscules** : là où le design latin crie en CAPS,
  l'arabe compense par **+10 % de taille et une graisse supérieure**.
- **Interlignage arabe ≥ 1.5** (corps) et **≥ 1.3** (titres) — sous 1.0 les
  hampes et les diacritiques se font couper.
- **`letter-spacing: 0`** dès qu'un texte peut être arabe (l'arabe est un
  script **joint** : un espacement casse les liaisons).
- Prévois que l'arabe est souvent **plus court en caractères mais plus haut
  en pixels** : aucune largeur fixe sur un bouton, hauteur **minimale** et
  non fixe.

---

# 9. CONTRAINTES TECHNIQUES — LES 6 PIÈGES QUI TUENT UN ASSET

L'app rend les SVG avec **flutter_svg**. Ces 6 points ne sont pas des
préférences, ce sont des **causes d'échec constatées sur la v2.0** :

1. **`<text>` → INTERDIT.** Rendu non fiable, et une police mal nommée
   donne un **carré noir**. (Vécu : le gardien v2.0 avait
   `font-family="JetBrains Mono"` avec une espace alors que l'app enregistre
   `JetBrainsMono` → carré tofu noir sur le maillot.)
   → **Tout texte en paths**, ou pas de texte du tout dans l'asset.
2. **`<filter>` (blur, glow, ombre) → IGNORÉ SILENCIEUSEMENT.** Ne compte
   jamais dessus. Fais les lueurs avec des dégradés/opacités, ou dis-nous
   explicitement « ce glow est à refaire côté code ».
3. **`rgba()` → NON SUPPORTÉ.** Utilise `fill="#RRGGBB"` +
   `fill-opacity=".22"`.
4. **`currentColor` → non résolu depuis l'attribut `color` du `<svg>`.**
   Si un élément doit être re-teintable par le code, dis-le dans les specs ;
   sinon mets une couleur **explicite**. (Vécu : le lockup v2.0 sortait son
   « RIVALA » **en noir** sur nos fonds sombres.)
5. **Les attributs de peinture doivent être sur l'élément ou son groupe
   direct.** Un `<path>` sans `fill`/`stroke` hérité tombe en **noir plein**.
   (Vécu : les 102 badges v2.0 — glyphes invisibles.)
6. **Un élément qui doit tourner/s'animer doit être un fichier séparé** du
   décor statique (cas de la roue : jante ≠ face).

**Autres exigences :**
- `viewBox` propre, dimensions cohérentes, pas de transformations inutiles.
- Chaque SVG a un `<title>` (accessibilité).
- Poids raisonnable (un badge ≈ 4-5 Ko).
- Nommage **snake_case** strict, cohérent avec les codes donnés en §7.2.

---

# 10. LE PROTOTYPE — CE QUI FAIT LA DIFFÉRENCE

**Il doit TOURNER**, pas être une planche d'images.

- **HTML autonome** : ouvert en double-clic, il marche. Pas de build, pas de
  serveur, pas de dépendance réseau autre que les crests CDN.
- **Navigation réelle** : on clique un onglet → l'écran change. On clique un
  match → le détail s'ouvre. On clique 1/X/2 → la confirmation s'anime.
- **Un cadre de téléphone** (390×844) et **tous les écrans côte à côte**
  dans une grille, avec leur nom au-dessus — pour qu'on juge l'ensemble
  d'un coup d'œil.
- **Les 3 langues démontrées** : au minimum, l'accueil et l'écran pronos en
  **EN, FR et AR (miroité)**.
- **Données de démo riches et cohérentes** : 12+ matchs sur 3 jours (dont
  3 live avec minutes qui tournent), 20 joueurs au classement, 6 tipsters,
  5 salons avec 15+ messages, 15 transactions, 8 pronos. **Des vrais noms
  de clubs, de vraies compétitions, des pseudos crédibles** (mélange
  maghrébin / français / anglophone).
- **Les animations clés jouent vraiment** : le coin qui rebondit, l'odomètre
  qui roule, la roue qui tourne et s'arrête sur le bon segment, la carte de
  prono qui se valide, les confettis.

---

# 11. STRUCTURE DE LIVRAISON (respecte-la, ça conditionne le portage)

```
RivalaDesign_v3/
├── PROTO/
│   ├── index.html            ← le prototype, ouvrable en double-clic
│   └── (js/css inline ou à côté — mais AUTONOME)
├── assets/
│   ├── branding/     logo_mark, mark_mono, wordmark, lockup, app_icon
│   ├── coin/         coin_r, coin_r_small
│   ├── badges/       100 fichiers (50 codes × 2 états) + registry.json
│   ├── divisions/    7 blasons + 7 mascottes
│   ├── glyphs/       ~22 glyphes 24×24
│   ├── game/         ball, keeper, goal, scratch_foil, quiz, timer
│   ├── wheel/        wheel_frame, wheel_hub, wheel_pointer  (⚠️ séparés)
│   ├── fx/           rays, confetti, shockwave, frame_premium, flame×3
│   ├── textures/     pattern_field, grain
│   ├── avatars/      8-10 avatars + 4 cadres
│   └── stadiums/     4-6 ambiances
├── SPECS.md          ← toutes les animations CHIFFRÉES (durée, courbe,
│                       amplitude), les tailles, les états
├── MAPPING.md        ← quel asset va sur quel écran / quel composant
├── COLORS.md         ← palette finale avec les usages
└── CLUBS.md          ← liste des clubs utilisés + leur id CDN
```

---

# 12. CRITÈRES D'ACCEPTATION (on vérifiera chacun)

- [ ] **Tous** les écrans de §5 existent dans le prototype et sont
      navigables.
- [ ] Chaque écran a des **données riches** — aucun écran vide.
- [ ] Les 3 états (plein / vide / chargement) existent là où c'est pertinent.
- [ ] **50 codes de badges × 2 états = 100 fichiers**, glyphes **visibles**
      (pas noirs), aux noms exacts de §7.2.
- [ ] **Zéro `<text>`**, **zéro `<filter>`**, **zéro `rgba()`** dans les SVG.
- [ ] La roue est livrée en **fichiers séparés** sans prix gravés.
- [ ] Le mining montre **3 créneaux × 8h + pub**, pas du tap-to-earn.
- [ ] **Zéro mot de la liste LAW-13**, dans les 3 langues.
- [ ] **Violet absent** sauf Ultra et roue.
- [ ] Accueil + Pronos démontrés en **AR miroité**, chiffres restés LTR.
- [ ] La barre d'onglets est **plate** et contient bien **Social**.
- [ ] Vrais drapeaux + vrais crests (CDN) dans le prototype.
- [ ] `SPECS.md` donne des **chiffres**, pas des adjectifs.

---

# 13. CE QUI A ÉTÉ BIEN FAIT EN v2.0 (garde-le)

Pour être juste — ces choses-là étaient excellentes, ne les casse pas :
- La **palette** et la discipline de couleur.
- Les **rangées de match live** : tag de rivalité (« LE CLASSIQUE »,
  « DERBY DE CASA »), minute rouge, score teal, fine ligne de progression.
- L'ancrage **MENA assumé** (Botola, Raja/Wydad aux côtés du Clásico).
- La **respiration** : peu de blocs, beaucoup d'air. C'était la vraie leçon.
- Les **specs d'animation chiffrées** dans la bibliothèque d'assets.
- La cohérence **coin ↔ mark** (même géométrie).

---

**En résumé : on veut pouvoir ouvrir ton prototype, le parcourir comme une
vraie app, dire « oui, c'est ça », puis copier les assets et brancher.
Chaque écran manquant ou vide, chaque asset qui ne rend pas, c'est un
aller-retour de plus. Donne le maximum.**
