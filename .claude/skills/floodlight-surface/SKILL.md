---
name: floodlight-surface
description: La recette Floodlight Material S100 pour toute surface Rivala (app Flutter ou web Next.js) — couches exactes, budgets alpha, interdits. Utiliser quand on wrappe un écran dans ArenaScaffold, crée une carte, ou ajuste la profondeur d'une route web.
---

# Floodlight Material — LA surface maison (S100)

## Le principe
Le verre (BackdropFilter/backdrop-filter) a BESOIN de variance colorée derrière
lui — sur fond plat il s'effondre en gris générique. Toujours les couches :

```
0. base #050E12 (jamais plus clair)
1. aurora — radiaux teal/cyan/gold animés lents (24s, reduce-motion → statique)
2. grain — 4-6% effectif (app: grain_128.png ×0.5 opacity ; web: .rivala-grain)
3. verre — ArenaCard / .floodlight-card
4. bordure gradient 1px : teal α.45 → cyan α.14 → blanc α.09 à 135°
```

## App Flutter
- **Écran** : wrap dans `ArenaScaffold(body: …)` — aurora + grain + field pattern
  gratuits. `auroraIntensity:` 0.85 défaut, 1.0 héro, 0.5 muted, 0 pour les
  écrans à fond bespoke (splash, age gate, jeux avec décor propre).
- **Carte** : `ArenaCard(…)` sans `borderColor` = bordure Floodlight automatique
  (`_FloodlightBorderPainter`). `borderColor:` explicite = sémantique préservée
  (gold premium, live rouge, division) — ne pas le retirer.
- Écrans avec leur propre fond radial opaque (ex. leaderboard) : garder le fond
  bespoke, l'aurora dessous est inoffensive.

## Web Next.js
- Site-wide : `.rivala-aurora` + `.rivala-grain` déjà dans layout.tsx — ne pas dupliquer.
- Carte mise en avant : classe `.floodlight-card` (remplace `border-white/5 bg-surface-2`).
- Zone héro : cône de lumière plus intense possible (`.rivala-floodlight-hero`).

## Interdits (font « generic dark dashboard »)
- Bordure plate `white/5`-`white/10` sur une carte mise en avant.
- Fond plat uniforme sous du verre.
- Hex bruts aux callsites — tokens AppColors / tailwind uniquement.
- Purple hors division Ultra + wheel (doctrine).
- Sur-blur « 2022 » : le verre porte la marque (grain+bordure), pas le flou.
