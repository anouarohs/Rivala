# S110 — DOCTRINE TOKENS & COMPOSANTS (le contrat premium exécutable)

> 2026-07-13 · HEAD 3138184 · Fusion de : audit de dérive (agent) + recherche
> design 2026 citée (agent : Material 3, Linear, Radix, Apple HIG, Kowalski,
> Impeller). But : **arrêter la dérive** et converger tout le design vers un
> jeu de tokens unique. Les fichiers de tokens EXISTENT déjà — le problème
> n'est pas de les inventer, c'est de les **imposer**. À lire avant toute
> passe UI. Ne pas re-scraper : tout est condensé ici.

## Le diagnostic en une ligne
`core/theme/app_spacing.dart` (AppSpacing/AppRadius/AppElevation) est **mort :
0 import**. Résultat : ~510 radius littéraux (26 valeurs), 939 opacités
(~49 valeurs), 38 % des spacings hors grille. La typo (BrandTypography) et le
motion (RivalaTokens) prouvent qu'une tokenisation propre tient dans ce repo —
radius/spacing/opacité sont juste restés en friche.

## LES ÉCHELLES CIBLES (validées par la recherche 2026)

### Spacing — grille Linear 8pt (déjà dans `AppSpacing`)
`4 · 8 · 12 · 16 · 24 · 32 · 48 · 96`. Marge d'écran 16 (hero 20). Padding
bouton horizontal ≥16. **Interdits** : 6, 10, 14, 18, 22 (les "random middle"
qui dominent la dérive : 6×96, 10×82, 14×38). → `AppSpacing.x1..x24`.

### Radius — échelle M3 + règle concentrique (déjà dans `AppRadius`)
`4(xs2) · 8(xs) · 12(sm) · 16(md) · 20(lg) · 24(xl) · 32(xxl) · 999(full)`.
**Règle concentrique (WWDC25 ConcentricRectangle)** : `r_interne = r_externe −
padding`. Une carte r16 avec padding 12 → élément interne r4. Jamais le même
radius imbriqué (les courbes ne sont pas parallèles = ça pince).
**Pill = 999 UNIQUEMENT** (bannir `99` : 5 sites, visuellement identiques mais
c'est du bruit). Pires off-scale à migrer : 10×54, 14×50, 4×26, 18×26, 6×20.

### Opacités — 4 niveaux texte + 6 niveaux surface (Apple + Radix)
- **Texte (dark)** : `1.0 / 0.60 / 0.30 / 0.18` (Apple label ladder). Nos
  foreground/foregroundSecondary/mutedForeground/foregroundDim couvrent ça en
  couleurs solides — les préférer aux `.withValues(alpha:)` sur du texte.
- **Surface/overlay** : converger vers `{0.05, 0.08, 0.12, 0.20, 0.35, 0.60}`.
  Les helpers canoniques d'`app_colors.dart` (borderTeal α0.34, haloTeal α0.22,
  surface2A α0.78…) existent et sont contournés — les réutiliser.
- **Bruit à tuer** : doublons d'orthographe `0.1`/`0.10`, `0.3`/`0.30` (même
  valeur, 2 écritures) ; micro-paliers `0.13/0.16/0.42/0.58/0.94`.

### Élévation = luminance, PAS d'ombre (Linear/Apple dark)
Sur OLED l'ombre noire = tache grise "boueuse". Monter d'un cran de surface
(+4-6 % luminance) + hairline 1px. Ladder : `background #050E12 → surface2
#071018 → surface3 #0D1924 → surfaceHover #131F2C`. Ombres portées réservées
aux overlays flottants (sheet/dialog/FAB) via `AppElevation.lifted/floating`.

### Motion — déjà tokenisé (`RivalaTokens`), NE PAS hardcoder de Duration
`feedback 140ms · enter 240ms · sheet 320ms · celebrate 600ms`. Ease-out à
l'entrée. **Règle de fréquence (Kowalski)** : action 100×/jour = ZÉRO anim
(submit pronostic, tick de solde, switch d'onglet ≤100ms). Budget rare-délice
(wheel/scratch/shootout/level-up/rareté). Budget frame Impeller **8,33 ms**.

### Typographie — déjà riche (`BrandTypography`)
Tabular figures OBLIGATOIRES sur tout nombre qui change (score/cote/coins/
timer/rang) : déjà dans mono/speed/display1/countdown. Tracking négatif qui
scale avec la taille (Linear) : gros titres serrés, labels/eyebrow tracking
POSITIF (+0.4). speed()=Archivo condensed pour les moments sportifs.

## LES COMPOSANTS CANONIQUES (source de vérité, pas de re-style ad hoc)

| Composant | Fichier | Règle |
|-----------|---------|-------|
| **RivalaButton** | `shared/widgets/rivala_button.dart` | **LE** bouton. 5 variants (primary/secondary/outline/ghost/danger) × 3 tailles (52/44/36). **UN seul `primary` par écran** (le hero action). Glow teal réservé au primary. Tokens intégrés. |
| ArenaCard / Floodlight | `shared/widgets/arena_card.dart` | Toute carte élevée (skill floodlight-surface). |
| RivalaButton tone | prop `tone:` | Re-teinte gold (claim) / division / outcome. Jamais re-styler un bouton à la main. |

### Anatomie bouton (recherche 2026)
Hauteurs 44 (Apple min touch) / 48 (Android) / 52 (hero). Pill = ½ hauteur.
Texte dark-on-teal (contraste 4.5:1). 5 états visuellement distincts :
default/hover/pressed/disabled/**loading** (jamais désactiver en silence).

### Glassmorphism (réserver, ne pas généraliser)
Recette : blur sigma ~6-8, overlay dark ~55 % (ou blanc 5-12 %), bordure 1px
blanc α0.12, `saturate(160%)`, radius 16-20. **Verre INVISIBLE sur fond plat**
→ uniquement au-dessus de textures (stade/pelouse), jamais sur le canvas
#050E12. **1-2 éléments verre / écran** max (nav/sheet/overlay). Ne JAMAIS
animer le blur.

## STRATÉGIE D'ADOPTION (par étapes, gatée golden — pas de sweep aveugle)
Un remplacement massif des ~2500 littéraux casserait 40+ goldens d'un coup =
interdit. On avance **par surface**, un golden avant/après quand pertinent :

1. ✅ **RivalaButton créé + golden** (S110, 4594543).
2. ✅ **Adoption mini-jeux** (wheel/scratch/shootout, S110, 3138184) — preuve.
3. ⏳ Adoption RivalaButton sur les ~37 fichiers restants (par feature, gatée).
4. ⏳ Passe radius par écran : off-scale → token le plus proche (10→12, 14→16,
   26→24, 99→999). Golden si la carte/le composant en a un.
5. ⏳ Passe opacité : tuer les doublons d'orthographe + micro-paliers → 6 niveaux.
6. ⏳ Passe spacing : `SizedBox`/`EdgeInsets` hors grille → `AppSpacing`.
7. ⏳ Lint custom (optionnel) : interdire `BorderRadius.circular(<littéral>)` et
   `Duration(milliseconds:)` hors tokens (garde-fou anti-régression).

## RÈGLE D'OR POUR TOUT NOUVEAU CODE (à partir de S110)
- Bouton → `RivalaButton`. Jamais `ElevatedButton/OutlinedButton/TextButton`.
- Radius → `AppRadius.*`. Spacing → `AppSpacing.*`. Durée → `RivalaTokens.of()`.
- Couleur → `AppColors.*` (jamais un `Color(0x…)` qui redéclare un token).
- Opacité → un des 6 niveaux surface / 4 niveaux texte.
- Nombre qui change → tabular figures (`BrandTypography.mono/speed`).

## Sources (recherche agent, 2026-07-13)
Material 3 (shape/spacing/elevation/motion tokens) · Linear DESIGN.md (VoltAgent)
· Radix Colors 12-step · Apple HIG Dark Mode + Typography + WWDC25 Concentric ·
Emil Kowalski (durées/easing/règle de fréquence) · Impeller 120fps · glass
recipe (Superdesign/NNGroup) · repos Flutter (moon-design, tdesign-flutter,
flutter_shader_kit, Foil, pokemon-cards-css pour le foil rareté). URLs
complètes : transcript agent research-scout S110.
