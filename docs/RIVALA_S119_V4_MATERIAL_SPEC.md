# S119 — Spec matériau v4, extraite du prototype qui tourne

> **Source** : `rivalaClaudeDesign4.0/Rivala App V3.dc.html` servi sur `127.0.0.1:8901`,
> valeurs lues via `getComputedStyle` sur le DOM rendu — pas depuis un doc, pas depuis
> une capture. C'est la **référence d'intégration** : le nom "V3" à l'intérieur du dossier
> `4.0` est un mislabel de Claude Design, le dossier `rivalaClaudeDesign4.0/` fait foi.
>
> Écrit après le constat founder : *« le thème que Claude Design v4.0 a créé n'a rien à
> voir avec ce que je vois, c'est un désastre »*. Il avait raison — les **assets** v4 ont
> été intégrés (coin, badges, hologrid, blasons), le **matériau** ne l'a jamais été.

---

## 1. Le diagnostic

L'intégration v4 (commits `c27fc1f`, `2eda091`, `9a11a68`, `0c927b7`) a porté les
**assets**. Le CHANGELOG_V4 du prototype le confirme : la livraison v4 est un uplift
d'assets (coin, 102 badges, wheel frame, app icon, hologrid, coin doré au centre de la
nav). Le **système matériau** — verre liquide, nav pilule, aurora, press-scale — était
livré à l'itération précédente et n'a jamais été porté dans Flutter.

Résultat à l'écran : les bons assets posés sur l'ancien matériau. D'où l'impression de
« pas fini » malgré des assets premium.

---

## 2. Les 5 recettes canoniques

Toutes lues sur le DOM rendu. `saturate()` est présent sur 4 des 5 — **Flutter
`ImageFilter.blur` ne sature pas**, il faut composer (cf. §4).

### 2.1 — NAV : pilule flottante
La nav de l'app est aujourd'hui **plate et collée au bord bas**. Le proto la fait
**flotter**.

```
background      rgba(13, 24, 34, 0.56)
backdrop-filter blur(28px) saturate(1.7)
border          1px solid rgba(255, 255, 255, 0.12)
border-radius   28px                    ← PILULE, pas une barre
box-shadow      inset  0  1px 0 rgba(255,255,255,0.16)   (ligne de lumière haute)
                inset  0 -1px 0 rgba(0,0,0,0.30)         (ombre interne basse)
                       0 14px 34px rgba(0,0,0,0.55)      (lévitation)
box             378 × 60
onglets         HOME · PICKS(3) · GAMES(3) · SOCIAL · PROFILE
```

### 2.2 — Carte liste / conteneur (le cas le plus fréquent)
```
background      rgba(13, 24, 34, 0.55)
backdrop-filter blur(14px) saturate(1.4)
border          1px solid rgba(255, 255, 255, 0.10)
border-radius   16px
box-shadow      inset 0 1px 0 rgba(255, 255, 255, 0.08)
box             370 × 245   (bloc LIVE NOW)
```

### 2.3 — Carte identité (expert / tipster / stand)
```
background      rgba(13, 24, 34, 0.55)
backdrop-filter blur(16px) saturate(1.5)
border          1px solid <couleur de rôle> à 0.22    (or #D4AF37 pour tipster)
border-radius   15px
box-shadow      inset 0 1px 0 rgba(255, 255, 255, 0.10)
box             180 × 105
```

### 2.4 — Bulle 1-tap (56 × 56, ronde)
```
background      rgba(13, 24, 34, 0.55)
backdrop-filter blur(18px) saturate(1.6)
border          1px solid <accent>
border-radius   50%
box-shadow      inset 0 1px 0 rgba(255,255,255,0.16)
                      0 6px 16px rgba(0,0,0,0.35)
```
Accents relevés, un par bulle :

| Bulle | Bordure |
|---|---|
| défaut | `rgba(255,255,255,0.12)` |
| Rachid (tipster) | `rgba(212,175,55,0.55)` — or |
| Quests | `rgba(164,110,240,0.40)` — violet |
| Spin | `rgba(20,231,184,0.35)` — teal |

> Le violet ici est **conforme** à la doctrine : il reste cantonné à la roue/quêtes,
> jamais sur une carte de match.

### 2.5 — Bouton de pick 1 / X / 2
```
IDLE        background rgba(5, 14, 18, 0.55)
            backdrop   blur(10px)                    (pas de saturate)
            border     1px solid rgba(255,255,255,0.16)
            radius     13px
            shadow     inset 0 1px 0 rgba(255,255,255,0.12)

SÉLECTIONNÉ background rgba(20, 231, 184, 0.16)
            border     1px solid #14E7B8             (plein, pas alpha)
            (reste identique)

box         109 × 60
libellé     "1" + gain estimé en coins  →  `1 +220`
```

---

## 3. Architecture de l'accueil — 8 sections

L'accueil du proto, dans l'ordre. L'app n'en implémente que **2**.

| # | Section | Contenu | État app |
|---|---|---|---|
| 1 | Rangée bulles | `RACHID · LEADERBOARD · 2 QUESTS · SPIN · GAMES` (56px, 1 tap) | ❌ absente |
| 2 | Hero | `EL CLÁSICO · LA LIGA` / `TODAY 21:30` / Real Madrid **VS** Barcelona / `1 +220` `X +350` `2 +290` | ⚠️ live only, sans gains |
| 3 | POWER | `Slot ready — watch an ad for the full reward` + CTA `CHARGE ⚡` | ❌ absente de l'accueil |
| 4 | LIVE NOW | en-tête + `SEE ALL →`, 3 lignes, **le pick du user sur la ligne** (`You 1`) | ⚠️ pas de SEE ALL, pas de pick |
| 5 | EXPERTS | en-tête + `SEE ALL →`, carrousel 180×105, `ROI +38%` + bouton `FOLLOW` | ❌ absente |
| 6 | MY PICKS | en-tête + `SEE ALL →`, 3 lignes `PSG – Marseille  1  LIVE` | ⚠️ triangle d'erreur brut |
| 7 | TODAY'S GAMES | en-tête + `SEE ALL →`, `ROUE 1 SPIN` · `TIR AU BUT READY` | ❌ absente |
| 8 | FOOTBALL NEWS | titre + source + horodatage relatif | ❌ absente |

**Motif transverse** : chaque section a un en-tête `TITRE` + un `SEE ALL →` à droite.
L'app n'a ce motif nulle part.

---

## 4. Le portage Flutter — le point dur

CSS `saturate()` n'existe pas dans `ImageFilter.blur`. Il faut **composer** :

```dart
/// Matrice de saturation ITU-R BT.709 (celle qu'utilise le moteur CSS).
List<double> _saturation(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  return <double>[
    lr + (1 - lr) * s, lg * (1 - s),      lb * (1 - s),      0, 0,
    lr * (1 - s),      lg + (1 - lg) * s, lb * (1 - s),      0, 0,
    lr * (1 - s),      lg * (1 - s),      lb + (1 - lb) * s, 0, 0,
    0,                 0,                 0,                 1, 0,
  ];
}

ImageFilter glass(double blurPx, double saturate) => ImageFilter.compose(
      outer: ColorFilter.matrix(_saturation(saturate)),
      inner: ImageFilter.blur(sigmaX: blurPx / 2, sigmaY: blurPx / 2),
    );
```

**Conversion blur** : CSS `blur(Npx)` ≈ Flutter `sigma = N / 2`. À calibrer à l'œil sur
le premier écran porté, puis figer.

**La ligne spéculaire** (`inset 0 1px 0 white`) n'a pas d'équivalent direct : la rendre
avec un `Container` de 1px en haut, dans un `Stack`, sous le `ClipRRect`.

---

## 5. Ordre d'attaque (impact visuel décroissant)

1. **Nav pilule** — visible sur *tous* les écrans, aujourd'hui plate et collée.
2. **Matériau des cartes** (`ArenaCard`) — un seul widget, toutes les surfaces en profitent.
3. **Sections d'accueil manquantes** — bulles, POWER, EXPERTS, TODAY'S GAMES, NEWS.
4. **Hero** — bordeaux boueux, traits blancs parasites, gains par issue absents.
5. **Défauts ponctuels relevés à l'écran** :
   - `Intl.defaultLocale` jamais assigné → `8,77 k` (format FR sur UI EN), 8 sites.
   - `MES PRONOS` en dur en français sur une UI anglaise.
   - Triangle d'erreur ⚠️ brut au lieu d'un état vide brandé.
   - Bordure **violette** sur la carte LIVE NOW — violation doctrine (violet ⊂ Ultra + roue).
   - Ticker bas 100% français.

---

## 6. Divergence de tokens à trancher

Le `_ds/colors_and_type.css` du proto est **auto-généré depuis l'app** (son en-tête le
dit) — ce n'est donc pas une cible, c'est un miroir. Mais l'échelle de surfaces a divergé :

| Token | `_ds` (= app à l'époque) | App aujourd'hui | Verre observé au DOM |
|---|---|---|---|
| surface-2 | `#071018` | `#0C1620` | — |
| surface-3 | `#0D1924` | `#12242B` | `rgba(13,24,34,.55)` ≈ `#0D1822` |

La couleur de verre réellement peinte par le proto est **`rgba(13,24,34,0.55)`**. C'est
elle la cible, pas les tokens `_ds`. Le fond de page du proto est `#02070A`, plus sombre
que le `#050E12` de l'app.
