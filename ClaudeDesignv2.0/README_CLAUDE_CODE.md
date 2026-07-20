# README — RIVALA V2.0 · Handoff Claude Code

**Source de vérité visuelle : `Rivala App.dc.html`** (prototype 11 écrans, 100% fonctionnel).
Galerie assets : `Rivala Asset Library.dc.html`. Specs : `SPECS.md` · Mapping assets : `MAPPING.md` · Recette : `QA.md` · Plan : `ROADMAP.md` · Checklist : `TODO_INTEGRATION.md`.

## 1. Architecture de navigation (IA)
Bottom nav 5 slots (pilule glass, blur 25) :
| Slot | Écran | Contenu |
|---|---|---|
| HOME | `home` | Mining hero (coin tap), streak, odometer coins, tipsters à suivre, live cards, jeux du jour, quêtes |
| MATCHS | `explore` | 3 onglets : **EN DIRECT** (tipsters + live sweep cards) / **À VENIR** (8 matchs) / **CLASSEMENTS** (6 ligues, tables complètes) |
| ● CENTRE | `hub` | **Hub JEUX** : Rival Wheel, Tir au But, Classement Rivaux, Boutique & Battle Pass, gains du jour |
| ARENA | `chat` | Chat temps réel, **menu SALONS** (10 salons groupés : EN DIRECT / NATIONS / LIGUES), badges de division + rôles |
| PROFIL | `profile` | XP, division, stats count-up, 51 badges (9 catégories, earned/locked) |
Écrans secondaires : `match` (detail + picks), `wheel`, `penalty`, `ranks`, `store`, `tipster` (stand).
Règle UX : toute section majeure accessible en ≤ 2 taps depuis n'importe où.

## 2. Économie du mining (référence gameplay)
| Source | Gain | Limite |
|---|---|---|
| Tap coin | +5 R / tap | Énergie 100, −1/tap, regen 1 / 72 s (plein en 2 h) |
| Cap mining quotidien | — | 500 R / jour |
| Quêtes du jour | 100–200 R | 3 / jour |
| Rival Wheel | +50 à +1000 R, ×2 boost 24 h, pack badge | 1 spin gratuit / jour |
| Tir au But | +30 R / but, +150 R série parfaite | 1 série (5 tirs) / jour |
| Battle Pass | ×2 mining | payant 9,99 € |
Sink : picks (100/250/500 R), stand tipster (49 R/mois), packs boutique.
**Langage anti-gambling obligatoire** : pick / prédiction / multiplicateur / coins virtuels. Jamais : pari, mise, cote, jackpot. Disclaimer « Coins virtuels uniquement · Aucun argent réel · 18+ » sous chaque CTA d'achat ou de pick.

## 3. Systèmes clés (tous démontrés dans le prototype)
- **Odometer coins** : colonnes 0-9, translateY(−d×20px), .55s cubic-bezier(.2,.8,.2,1).
- **Live cards** : border sweep conic teal→cyan→purple 3s (voir SPECS §4).
- **Divisions** (DS strict) : Rookie #78848F · Starter #3B82F6 · Captain #10B981 · Ultra #7C3AED · Elite #D4AF37 · Legend #BE123C · Icon #1F1F1F+or. Ring dark-bg : voir DIV_RING dans le code.
- **Badges** : 51 codes × 2 états, `assets/badges/` + `registry.json` (machine-readable).
- **Chat** : pseudo coloré par division, mini-badge 14px, chips rôle (✓ TIPSTER or, FOUNDER platine, PRO vert, SPONSOR ambre), carte pick partagé, messages système BUT.
- **Classements ligues** : 6 ligues (Botola, Ligue 1, PL, Liga, Égypte, Saudi), colonnes # / club / J / +/− / PTS / forme (5 carrés WLD).
- **Tir au But** : machine à états aim→arm→shot→result, IA gardien 45% lecture, sweet spot 55–86 (SPECS §6).
- **Roue v2** : rim métal, bezel or, 24 LED, 8 segments 45° (SPECS §7).

## 4. Assets (`assets/`, 134 SVG autonomes)
Tout est hex + *-opacity (zéro rgba(), zéro currentColor non résolu) → **compatible flutter_svg strict**.
Vrais logos clubs : CDN API-Football avec fallback SVG local automatique (table d'IDs dans MAPPING §4c).
Flutter : `SvgPicture.asset` + `CachedNetworkImage(errorWidget: fallback local)`.

## 5. Multi-device
Aucune hauteur fixe, flex/grid + gap partout, safe-area 58px haut / 96px bas, hit targets ≥ 44px, textes UI ≥ 10px, nombres JetBrains Mono. Testé profils Rookie→Legend (QA.md).
