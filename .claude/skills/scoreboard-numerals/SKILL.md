---
name: scoreboard-numerals
description: Applique la typo sport S100 (Archivo variable) à un écran Flutter Rivala — quels éléments passent en speed()/swagger(), tailles, fallback AR, exemples avant/après. Utiliser pendant le rollout #12 sur tout écran avec des nombres héro (score, solde, rang, countdown, win-rate).
---

# Scoreboard Numerals — la recette exacte

## Les deux rôles (définis dans `app/lib/shared/brand/brand_typography.dart`)
- `BrandTypography.speed({fontSize, color, letterSpacing})` — Archivo
  **condensé-gras-ITALIQUE** (FontVariation wght 800 / wdth 75 + tabularFigures).
  = intensité/mouvement. Pour : scores live, soldes coins, countdowns, win-rate,
  rangs, momentum, tout nombre qui « bouge ».
- `BrandTypography.swagger({fontSize, color, letterSpacing})` — Archivo
  **étendu-black** (wght 880 / wdth 118). = moments de marque. Pour : noms de
  division, titres de tournoi, écrans de promotion. **Avec parcimonie** — étendu
  partout = plus d'impact nulle part.

## Quoi convertir (par écran)
| Élément | Avant (typique) | Après |
|---|---|---|
| Score de match | `TextStyle(fontFamily:'Anton')` | GARDER Anton (signature v13) |
| Solde coins héro | `BrandTypography.monoLarge` | `speed(fontSize: 28)` |
| Rang / position | mono | `speed(fontSize: 20)` |
| Win-rate / stats KPI | mono | `speed(fontSize: 18)` |
| Countdown (mining, wheel) | mono | `speed(fontSize: 22)` |
| Titre division/tournoi | `display(w900)` | `swagger(fontSize: 22)` |
| Timestamps, hash, ledger | mono | GARDER JetBrainsMono (rôle data) |
| Corps de texte | Inter | GARDER Inter |

## Règles dures
1. **AR (arabe) : la graisse porte l'intensité, jamais le slant** — speed() embarque
   déjà le fallback IBM Plex ; ne JAMAIS ajouter de skew sur du texte arabe.
2. Chiffres toujours tabulaires (speed() l'inclut) — les colonnes tiennent.
3. Le Speed Slant -8° (`Transform … Matrix4.skewX(-8 * 3.14159 / 180)`) s'applique
   au CONTENEUR des indicateurs LIVE uniquement (voir LiveBadge) — pas au texte AR.
4. Jamais de `fontFamily: 'Archivo'` inline à un callsite — toujours via les
   factories BrandTypography (dérive = mort de la cohérence).
5. Golden touché → regen (`flutter test --update-goldens …` PowerShell junction)
   + vérification visuelle du PNG avant commit.

## Exemple avant/après (wallet hero)
```dart
// AVANT
Text('$balance', style: BrandTypography.monoLarge)
// APRÈS
Text('$balance', style: BrandTypography.speed(fontSize: 32))
```
