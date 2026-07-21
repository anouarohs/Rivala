# S116 — Spec écran « Pronos » (Passe 5, recherche sourcée)

> Rendu d'un research-scout, sources primaires (Sofascore, Material 3,
> Super6/Superbru, guides RTL). À exécuter en Passe 5 (hub Pronos). Confiance
> haute sur les patterns, moyenne sur les px exacts FotMob (calés sur Material).

## Structure d'écran
```
Pronos                              [🔍] [⚙]     app bar 56px
‹ Lun  Mar  [MER 20]  Jeu  Ven  ›               rail date 48px, ancré Aujourd'hui
[ Suivis ] [ Tout ] [ Live ]                     toggle segmenté 40px
▸ Ferme aujourd'hui (3)          [replier]       bande optionnelle si >0 dans 60min
⚑ PREMIER LEAGUE                                 sticky header 36px, uppercase 11px muted
▎[c] Arsenal          Toi 2-1   20:45  ▸         rangée 64px pronostiquée (liseré teal)
 [c] Chelsea
 [c] Liverpool        🪙+240  Ferme 20:45 ▸      rangée « ferme bientôt » (ambre)
 [c] City
⚑ LA LIGA
 [c] Betis            67'  1-0   🪙+180  ▸        rangée live (rail teal + point pulsant)
 [c] Getafe
```

## Rangée de match (spec exacte)
- **Stack vertical** (2 équipes empilées), PAS le triptyque crest-score-crest
  (ce dernier est réservé au pad de prono en détail). Le stack double la densité.
- Hauteur **64px** ; fond transparent · pressed `#0C1A20` · **liseré gauche 3px
  `#14E7B8` si pronostiqué** ; séparateur hairline 1px `#12242B`.
- **Rail gauche 48px** : à venir `20:45` (14px tabulaire `#B8C7CD`) · live `67'`
  (teal + point 6px pulsant) · fini `FT` (`#7C8B92`).
- Crests **24×24** CDN runtime (jamais bundlés — trademark).
- Noms 14px/w500 `#E8F0F2`, ellipsis. Compétition **dans le sticky header**,
  pas dans la rangée.
- Trailing : **gain estimé** `🪙 +240` (12px tabulaire or `#F5C451`, JAMAIS une
  cote) + chip d'état.

## Chip d'état — 4 valeurs, 1 dimension (température de couleur)
| État | Label | Fill | Signal |
|---|---|---|---|
| Ouvert | *(pas de chip)* — juste le gain | — | l'affordance = le gain doré |
| Ferme bientôt | `Ferme 20:45` / `Ferme dans 12 min` | ambre `#F5C451` @14% | rail ambre |
| Ton prono | `Toi 2-1` | teal @14% | liseré gauche teal 3px |
| Résultat | `2-1 ✓` (teal si juste) | graphite `#1A2A30` | jamais « perdu/gagné » |

## « Ferme bientôt » — urgence sans anxiété (3 paliers)
- **> 60 min** : heure absolue seule `20:45`, neutre, ne tourne pas.
- **T-60 → T-15** : chip `Ferme 20:45` ambre, ne tourne pas.
- **T-15 → T-0** : `Ferme dans 12 min` relatif, **tourne ici seulement**.
- **Coup d'envoi** : auto-lock → passe en Live (modèle Super6/Superbru :
  édition illimitée jusqu'au CE, verrouillage auto au CE, aucun lock manuel).
- Un countdown permanent = dark pattern anxiogène + odeur de bookmaker.

## Filtres — le moins cher pour un solo
NE PAS reconstruire la matrice Sofascore (Catégorie×Niveau×Genre×Statut +
épinglage + Trending) — maintenance impossible en solo. →
1. Curer **15-25 compétitions** (le premier marché : Big-5 + Botola + géos web3).
2. Toggle **`Suivis | Tout | Live`** (3 états, zéro sheet ; `Suivis` = un boolean
   `is_followed` par compétition/équipe, une étoile).

## RTL (arabe)
- Layout miroité (rail à droite, crests à droite) MAIS **tout bloc chiffré**
  (score, heure, gain, `2-1`) = run **LTR isolé** (bidi isolate) → jamais `1-2`.
- Chiffres **occidentaux** partout, tabulaires (`tnum`).

## 3 erreurs à éviter
1. Reconstruire la matrice de filtres Sofascore (sur-ingénierie solo).
2. Casser le score en RTL (miroité, chiffres de l'Est, proportionnels).
3. Un countdown permanent sur chaque rangée (dark pattern + bookmaker).

## Sources
Sofascore home refonte 16/10/2025 · FotMob (densité 1 match = 1 rangée) ·
Super6/Superbru (auto-lock au coup d'envoi) · Material 3 Lists specs ·
Kitab/NoorUI (chiffres LTR en RTL) · arXiv Dark Patterns (countdown permanent).
