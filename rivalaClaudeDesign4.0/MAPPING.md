# MAPPING.md — assets V3 → écrans/composants

Tous les SVG sont autonomes et conformes à SPECS §9 (sauf clubs/, cf. CLUBS.md).

| Dossier | Contenu | Usage |
|---|---|---|
| branding/ | logo_mark (48) · mark_mono · wordmark (237×44, paths purs) · lockup · app_icon (120) | headers, splash, watermark ; app icon → exporter 1024 PNG |
| coin/ | coin_r (96) · coin_r_small (24) | hero POWER, soldes, packs — <28 px = small |
| badges/ | 51 codes ×2 états + registry.json | grille profil 58px, mini 13-18px (chat, podium) |
| divisions/ | blason_×7 + sigil_×7 (40) | écran Divisions, marqueur avatar, level-up |
| wheel/ | wheel_frame + wheel_hub (statiques) + wheel_pointer | empilement : face peinte par le code (tourne) → frame → hub → pointer (SPECS §4) |
| game/ | ball · keeper (120×132, sans <text>) · goal (300×152) · scratch_foil (96) · timer | tir au but (SPECS §7), scratch, quiz |
| avatars/ | avatar_×8 + frame_bronze/silver/gold/legendary (72) | profils, chat, podium, cosmétiques — cadre en overlay −5/−6 px |
| stadiums/ | stadium_night / derby / gold / cyan (780×440) | hero match (night ; derby si tag), stands, vignettes actus — cover + voile #050E12 .25→.9 |
| fx/ | fx_rays (or, statique — rotation côté code) · flame_1/2/3 (teal/ambre/rouge) · frame_premium | célébrations, série (3 intensités), élite |
| flags/ | 20 pays ISO (vrais drapeaux) | rangées 15×11 r2 · salons 34×24 r5 · profil 17×12 |
| textures/ | pattern_field (56×97) · grain_128.png | couches de fond (COLORS.md) |

Confetti / shockwave / glows : **dessinés par le code** (chiffres dans SPECS §2) — volontairement pas des fichiers.

## Flutter pubspec
```yaml
flutter:
  assets:
    - assets/branding/
    - assets/coin/
    - assets/badges/
    - assets/divisions/
    - assets/wheel/
    - assets/game/
    - assets/avatars/
    - assets/stadiums/
    - assets/fx/
    - assets/flags/
    - assets/textures/
```
