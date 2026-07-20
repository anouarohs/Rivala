# QA.md — Master QA matricielle Rivala (prototype S113)

Prototype de référence : `Rivala App.dc.html` (9 écrans fonctionnels).
Ce document = matrice de recette pour Claude Code avant portage Flutter.

## Props de démo (root du Design Component)
| Prop | Valeurs | Effet |
|---|---|---|
| `startScreen` | home / explore / match / wheel / ranks / profile / store / chat / tipster | Écran d'entrée |
| `showSplash` | true / false | Splash animé 2.4s au lancement |
| `showDevTools` | true / false | Boutons dev (⚽ simuler but, ⬆ simuler level-up) |
| `useRealLogos` | true / false | Vrais logos clubs via CDN API-Football (fallback SVG local) |

## Profils testés
| Profil | Division | Rôle | Écran repère |
|---|---|---|---|
| **Rookie** | Rookie `#78848F` | — | nouveau : 0 badge, mining à découvrir |
| **Ultra** (Yassine_10 🇲🇦) | Ultra `#7C3AED` | Premium | profil démo par défaut, 19 badges |
| **Legend** (Amine_Dz 🇩🇿) | Legend `#BE123C` | Founder | tête de classement, chip FOUNDER |
| **Tipster** (Rachid_Picks 🇲🇦) | Élite `#D4AF37` | ✓ Tipster | stand premium, ROI +38% |

## Matrice écrans × états à vérifier
| Écran | Points de contrôle | Interactions |
|---|---|---|
| **Splash** | Mark anime (scale), wordmark rise, safe-area | auto-dismiss 2.4s |
| **Home** | Lockup, streak flame, coin odometer, trophée→ranks, mining hero, tipsters row, live cards (sweep), wheel teaser, quêtes | tap coin (+5, shock or, particule, énergie −1), clic live→match, clic tipster→stand |
| **Explore** | Search, chips compétitions (drapeaux), live (sweep), à venir | filtre chip actif, clic match→detail |
| **Match** | Score flip, LIVE min, picks 1/X/2 (×mult), montants, confirmer, stats barres | pick→confirm (débit coins + confetti), ⚽ simuler but (score flip + confetti) |
| **Wheel** | Roue 8 seg, pointer, spins restants | SPIN (rotation 4.2s → modal résultat + confetti or + crédit odometer) |
| **Tir au But** | Stade nocturne (ciel étoilé, projecteurs, pattern hex), cage + filet, 6 zones dashed, gardien, ballon, jauge sweet-spot, 5 dots, écran fin (score, coins, bonus parfait) | zone→armer→TIRER (résultats but/arrêt/raté/lucarne), net ripple/shake, réclamer→confetti+crédit, rejouer |
| **Ranks** | Onglets pays/ligue/monde, podium (3 divisions, shimmer), lignes (Yassine surligné) | switch onglet |
| **Profile** | Avatar ring conic, division ULTRA, barre XP, stats **count-up**, filtres badges (9 cat), grille 51 badges earned/locked | filtre cat, clic badge→modal, ⬆ level-up→overlay ÉLITE + confetti |
| **Hub JEUX** (nav centre) | 2 cartes jeux (wheel anim, ballon), carte Classement Rivaux (mini podium), carte or Boutique/BP, gains du jour (mining, tirs, spins) | chaque carte navigue ; retour via nav |
| **Matchs · Classements** | Chips 6 ligues, table # club J +/− PTS forme, top-2 teal, dernier rouge, leader surligné | switch ligue, crest réel ou initiale |
| **Chat (Arena)** | Menu SALONS (sheet 3 groupes : EN DIRECT ●, NATIONS, LIGUES — 10 salons, compteurs en ligne), pill salon actif, mini-badge division + chip rôle par pseudo, pseudo coloré, bulles, carte pick partagé, messages système BUT | écrire+Enter, partager pick, clic tipster→stand |
| **Tipster Stand** | Avatar or vérifié, SUIVRE, forme WLD, stand 49R/mois, showcase badges, derniers picks (W/L) | suivre (toggle), rejoindre stand (confetti), clic badge→modal |
| **Store** | Battle Pass, 4 packs coins (tags POPULAIRE/MEILLEUR), disclaimer 18+ | — |

## Dopamine (vérifié)
- Coin tap : squash 0.93 élastique + shockwave or + particule +5 + énergie + odometer live.
- Score flip sur but (popIn) + « BUUUT ! » + confettis.
- Roue v2 : rim métal + bezel or + 24 LED, spin easing + pointer tick + modal + confettis or + crédit.
- Tir au but : jauge oscillante (skill timing), plongeon gardien, net ripple sur but, LUCARNE ! doré, série parfaite +150.
- Level-up : overlay DIVISION UP + badge popIn + rays + confettis or.
- Count-up des stats (profil/tipster) à l'entrée d'écran (easeOutCubic 760ms).
- Live border sweep teal→cyan→purple 3s, streak flame flicker, live dot pulse.
- Micro-transitions : entrée d'écran (screenIn), nav item scale+dot actif, pulseRing nav si live.

## Cohérence couleurs (aligné DS)
Divisions strictement DS : Rookie `#78848F` · Starter `#3B82F6` · Captain `#10B981` · Ultra `#7C3AED` · Elite `#D4AF37` · Legend `#BE123C` · Icon `#1F1F1F`+or.
Rôles : Premium `#10B981` · Tipster `#D4AF37` · Verified `#4A90E2` · Sponsor `#F59E0B` · Founder `#E5E4E2`.
Raretés badges : common gris · rare teal · epic cyan · legendary or · seasonal cyan-teal.

## Multi-device (iOS + Android)
- Aucune hauteur fixe : tous les écrans en flex/scroll, safe-area 58px sous la status bar.
- Hit targets ≥ 44px, layouts flex/grid + gap (survivent au redimensionnement).
- Assets SVG vectoriels (net à toute densité) ; **zéro `rgba()`** dans les SVG → compatibles `flutter_svg`.
- Nombres en JetBrains Mono, ALLCAPS labels, glass cards blur (backdrop-filter → BackdropFilter Flutter).

## Compatibilité assets (production)
- Tous les SVG : couleur cuite en hex (pas de `currentColor` non résolu), `*-opacity` au lieu de `rgba()`.
- Glyphes (`assets/glyphs/`) restent en `currentColor` → à inliner et teinter côté app.
- Nation badges = vrai drapeau inliné dans une plaque encadrée or.
