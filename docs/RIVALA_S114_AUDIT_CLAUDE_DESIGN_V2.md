# S114 — AUDIT ClaudeDesignv2.0 + PLAN D'INTÉGRATION

> 2026-07-14 · Audit CTO du livrable Claude Design V2.0 (199 fichiers,
> 177 SVG, proto 197 Ko, 6 docs) confronté au CODE RÉEL et au SERVEUR.
> Verdict : **excellent travail, ~80 % intégrable tel quel, 3 blocages
> fonctionnels à corriger, 2 régressions à ne PAS importer.**

---

## 1. VERDICT PAR FAMILLE (mesuré, pas déclaratif)

| Famille | Volume | État | Décision |
|---|---|---|---|
| **Badges** | 51×2 = 102 SVG + registry.json | ✅ **PARFAIT** | Intégrer tel quel |
| Glyphes | 22 SVG | ✅ `currentColor` = pattern correct (tinté par ColorFilter) | Intégrer |
| Coin | 2 SVG | ✅ | Intégrer (visuel) |
| Branding | 7 SVG | ✅ | Intégrer + arbitrage logo |
| Roue | 2 SVG | ⚠️ **valeurs gravées** | Découper chrome/labels |
| Jeu (ball/keeper) | 2 SVG | ⚠️ `<text>` | Textes → paths |
| FX / textures | 4 | ✅ | Intégrer |
| **Drapeaux** | 17 | ❌ **RÉGRESSION** (app en a **255**) | **NE PAS importer** |
| **Clubs fallback** | 22 | ❌ **RÉGRESSION** (app en a **366**) | **NE PAS importer** |

### Ce qui est irréprochable
- **Couverture badges 100 %** : les **50 codes** du registre `rivala_badge.dart`
  sont TOUS couverts, + `div_rookie` en bonus. Zéro manquant.
- **Concordance rareté/catégorie 100 %** (les écarts `money`/`monetary`,
  `nation`/`nationClub`, `perf`/`performance` sont de simples alias).
- **`rgba()` = 0** sur 177 SVG → compatible `flutter_svg` strict.
- **Doctrine violet respectée** : `#7C3AED/#A46EF0` apparaît dans **1 seul
  fichier**, `wheel_rival.svg` — l'exception documentée. Zéro fuite badges.
- **Couleurs de marque exactes** : `#14E7B8` `#1FD5FF` `#5BE0FF` `#8B95A1`
  `#18C866` `#FFE269` `#131F2C`.
- **Lexique anti-gambling propre** : les mots interdits n'apparaissent que
  dans les *docs* (comme instructions de grep), **jamais dans l'UI/assets**.
- `registry.json` machine-readable au même schéma que le registre Dart.
- `SPECS.md` : keyframes chiffrées **avec équivalents Flutter** → exploitable.

---

## 2. 🔴 BLOCAGE 1 — Mécanique de mining divergente (le plus grave)

| | Proto Claude Design | **App réelle (serveur)** |
|---|---|---|
| Modèle | tap-to-earn (Notcoin) | **claim de slot** (Pi Network) |
| Gain | +5 R / tap | `power_slot_rewards` = **[25,50,100]** |
| Limite | énergie 100, −1/tap, regen 1/72 s, cap 500 R/j | **3 slots × 8 h**, cycle `power_cycle_seconds` 86400 |
| Monétisation | aucune | **`claim_power_slot(uid, ad_watched)`** — pub = moteur de revenus (`power_skip_ad_factor` 0.5) |
| Bonus | Battle Pass ×2 | streak × premium (`power_premium_bonus` 0.5) × combo (`power_combo_bonus`) |

**Pourquoi on ne peut pas intégrer le tap-to-earn tel quel :**
1. Casse l'économie **server-authoritative** (les gains viennent de RPC, pas du client).
2. Casse la **monétisation pub** (la pub est attachée au claim de slot).
3. **Spamme la hash-chain** : chaque crédit auto-mine un `mining_blocks` →
   100 taps/jour = 100 blocs/jour/user.
4. Exigerait un backend neuf (table énergie, rate-limit, anti-bot).

**✅ Décision : garder la MÉCANIQUE réelle, adopter le VISUEL du proto.**
Le gros coin tappable + juice (squash, shockwave, particules, +N flottant,
odometer) est excellent → on le branche sur `claim_power_slot`. La **barre
d'énergie** ne visualise plus une énergie de tap mais **la progression du
cooldown vers le prochain slot** (sémantique honnête, même dopamine).

---

## 3. 🔴 BLOCAGE 2 — Valeurs de la roue gravées dans le SVG

**SVG design (8 segments, texte en dur)** : `+50 · ×2 · +100 · REJOUE ·
+250 · BADGE · +500 · MEGA`

**Serveur réel** (`feature_flags.wheel_probability_table`, **9 segments**) :
```
seg_0 42%  coins 25      seg_5 2%    coins 250
seg_1 22%  coins 50      seg_6 1.5%  coins 500
seg_2 15%  xp_boost 1    seg_7 0.5%  jackpot 1000
seg_3 10%  energy 1      seg_8 2%    coins 10
seg_4 5%   coins 100
```
Écarts : **« BADGE » et « REJOUE » n'existent pas** côté serveur ·
**`energy` + segments 25/10 manquants** · **8 vs 9 segments** ·
et surtout les valeurs sont **retunables par feature_flag sans release** →
les graver ferait **mentir l'app** dès le premier rééquilibrage.

**✅ Décision : découper `wheel_rival.svg` en deux.**
- `wheel_chrome.svg` = rim métal, bezel or, studs, 24 LED, hub, gems,
  vignettage, gloss (le travail premium, statique) → **garder tel quel**.
- Les **labels de segments** = rendus en Flutter (CustomPainter/Text) depuis
  `wheel_probability_table`, avec `n` segments dynamique.

---

## 4. 🟠 BLOCAGE 3 — `<text>` dans 24 SVG

Fichiers : 22 crests fallback + `wheel_rival.svg` + `game/keeper.svg`.
`flutter_svg` rend le texte de façon **peu fiable** (dépend de la police
disponible ; `style="paint-order:stroke"` **non supporté**).

**✅ Décision :** crests fallback → **non importés** (l'app a déjà 366) ;
roue → labels en Flutter (cf. §3) ; `keeper.svg` → convertir le « 1 » en path.

---

## 5. 🟡 POINTS MINEURS

- **Dérive des gris** : `#0A141D` (103 fichiers), `#1A222C` (48), `#3A4450`
  (47) hors palette app. **Acceptable** : c'est la rampe interne des
  médaillons (objets, pas surfaces). À documenter, pas à corriger.
- **`feGaussianBlur` dans 12 SVG** : supporté par `flutter_svg` mais coûteux
  → **profiler la grille de 51 badges** (envisager un rasterisé pour la grille
  et le SVG pour le détail).
- **`google_fonts` recommandé par le TODO** = **régression** : l'app bundle
  déjà Anton + Archivo + Space Grotesk + Inter + JetBrains + IBM Plex Arabic
  en local. Le proto n'utilise que 3 polices et **perd Anton/Archivo**, qui
  sont la signature sportive. → **garder le système typo de l'app**.
- Le TODO propose de reconstruire les écrans : l'app en a **52 déjà câblés au
  backend**. On adopte le **langage visuel**, pas la reconstruction.

---

## 6. PLAN D'INTÉGRATION (ordre, gated, vérifié en ligne)

| # | Lot | Contenu | Risque |
|---|---|---|---|
| **1** | **Badges** | 102 SVG → `app/assets/badges/v2/` + pubspec ; `RivalaBadge` sert le SVG v2 (earned/locked) ; garder le raster hero en fallback | Faible |
| **2** | **Coin + branding** | coin SVG dans MiningHero/FAB ; arbitrage logo (mark design vs wordmark_v18) | Faible |
| **3** | **MiningHero** | juice du proto branché sur `claim_power_slot` ; barre = cooldown | **Moyen** |
| **4** | **Roue** | chrome SVG + labels dynamiques depuis `wheel_probability_table` | **Moyen** |
| **5** | **Primitives/FX** | glass edge-light, confetti, odometer, sweep live, flame | Faible |
| **6** | **Écrans** | appliquer le langage visuel écran par écran (hero match, chat badges, stand tipster) | Moyen |
| **7** | **Web companion** | même palette/langage sur les 13 pages Next | Moyen |

**Règle à chaque lot** : `analyze 0/0` + suite verte + i18n/copy + **vérif
EN LIGNE via LOCAL_VIEW** (règle founder) **avant** commit.

---

## 7. CE QU'ON PEUT AMÉLIORER SUR LE TRAVAIL DE CLAUDE DESIGN

1. **Roue** : la rendre pilotée par le serveur (§3) — gain de justesse ET de
   flexibilité économique.
2. **Mining** : garder son juice, corriger la sémantique (§2).
3. **Badges** : ajouter le niveau `seasonal` animé (hue-shift) que SPECS
   mentionne mais qui n'est pas exploité, et brancher les 14 rendus 3D
   existants (`badge_*_hero.png`) en **détail plein écran**, le SVG servant
   la grille → le meilleur des deux (léger en grille, spectaculaire en détail).
4. **Accessibilité** : aucun SVG n'a `<title>`/`role="img"` → ajouter pour
   les lecteurs d'écran (l'app vise WCAG-friendly).
5. **RTL** : vérifier les badges à glyphe directionnel (`trending-up`,
   `share`, `link`) en miroir arabe.
