# RIVALA — Asset Strategy Premium (S88)

**Date:** 2026-05-26
**Owner:** Anouar (CTO master designer)
**Trigger:** User directive — "rendre tout AAA+ qualité statmuse.com en gardant les SVG"
**Posture légale:** SVG génériques stylisés conservés. Aucun trademark club reproduit.
**Posture qualité:** **frame-led upgrade** — le SVG existant reste source, le wrapper premium fait l'effet AAA.

---

## 0 · Pourquoi ce doc

L'audit S88 §6 a verifié l'inventaire : 366 club SVGs + 255 flag SVGs + 21 badge glyphs + 14 hero badge PNG + 11 division mascots. Les assets EXISTENT déjà mais sont rendus en mode "brut" — aucun frame, aucune extraction colorimétrique, aucune chorégraphie d'entrée.

Le user a demandé qualité "statmuse.com-grade". Les principes que je retiens de StatMuse et applique à Rivala :

1. **Data-first hierarchy** — le chiffre (gain coins, win rate, blocks mined) doit dominer, le décor accompagne
2. **Sport-specific accent color** — chaque entité (club, ligue, division) a sa couleur signature qui skin le contexte
3. **Minimal chrome, massive impact** — pas 50 décorations, mais 1-2 frames très soignés
4. **Scintillating sheen** — un sweep diagonal blanc 8% sur le rest indique "tactile premium"

Le SVG club existant est déjà décent : gradient brand color + monogram 3 lettres en Anton. Ce qui manque c'est **l'écosystème autour** :

- Frame chrome ring (FUT-style)
- Tier ring conditionnel (or/argent/bronze selon division)
- Brand-color extraction → skin la card environnante
- Hover/tap → scale 1.02 + sheen sweep
- Cascade entry animation (50ms × index)

C'est ce qui transforme un crest "uniform-style" en un crest qui SE LIT comme un asset AAA+.

---

## 1 · Le système 3-layers `ClubCrestPremium`

Architecture :

```
┌─ Layer 3 ──────────────────────────────┐
│ Outer halo (blur + brand-color glow)   │
│ ┌─ Layer 2 ──────────────────────────┐ │
│ │ Chrome ring (gradient gold→silver)  │ │
│ │ ┌─ Layer 1 ────────────────────────┐│ │
│ │ │ Inner mask (circle ClipOval)     ││ │
│ │ │ ┌─ Layer 0 ─────────────────────┐││ │
│ │ │ │ SvgPicture.asset(club_svg)    │││ │
│ │ │ │ (the existing 64×64 SVG file) │││ │
│ │ │ └───────────────────────────────┘││ │
│ │ │  + Sheen sweep (Animate shimmer) ││ │
│ │ └──────────────────────────────────┘│ │
│ │  + Tier ring (gold/silver/bronze)   │ │
│ └────────────────────────────────────┘ │
└────────────────────────────────────────┘
```

API cible :

```dart
ClubCrestPremium(
  asset: 'assets/clubs/svg/al_hilal.svg',
  size: 48,
  tier: ClubCrestTier.gold,  // optional ring
  enableSheen: true,          // periodic sweep
  onTap: () { ... },          // press scale 0.95
)
```

Sizes standards : `xs:24`, `sm:32`, `md:48`, `lg:64`, `xl:96`, `hero:128`.

**Effet StatMuse-grade obtenu** : un crest générique passe de "rond avec gradient" à "objet 3D fake qui appartient à un cabinet de trophées premium".

---

## 2 · Le système `StatMuseStatCard`

Inspiré de la grille StatMuse `[BIG NUMBER · accent color · short label]` :

```dart
StatMuseStatCard(
  bigValue: 287,                    // CountUp animated
  label: 'TRIBUNES',                // mono small caps
  accentColor: AppColors.primary,
  trend: '+12 cette semaine',       // optional sparkline
  crest: 'assets/clubs/svg/al_hilal.svg', // optional context
)
```

Layout :
- Top-left : crest premium 32px (context)
- Top-right : label mono 9pt + accent color
- Center : BIG NUMBER en Anton 36-48pt
- Bottom : trend chip ou sparkline mini

Applique partout où on a un "stat" :
- MyClubCard 3-stat row (24H / 7J / COINS) → grosse version
- TipsterCard (win rate / picks / followers)
- Match Log header (lifetime tribunes)
- Profile UHD header (coins/xp/rank)

**Effet** : un "tile stat" maigre actuel devient un mini-poster data-viz AAA.

---

## 3 · Brand color extraction (deferred polish)

Chaque club SVG contient des `linearGradient stop-color` (Al Hilal #005BAB, Barcelona #A50044 — vérifié dans le repo). On peut extraire la couleur dominante au build-time + l'utiliser pour skin le contexte. Exemple :

```dart
// Future: scripts/extract_club_colors.dart génère un fichier:
const clubBrandColors = {
  'al_hilal':  Color(0xFF005BAB),
  'barcelona': Color(0xFFA50044),
  // ... 366 entries
};

// Usage: TipsterCard prend la brand color comme glowColor du ArenaCard
```

Effort : ~2h pour le script + ~30min wiring. Deferred au v18.2.12 mais le système est prêt.

---

## 4 · Bibliothèque d'effets (Rive-free, Flutter native)

Tous les effets premium sans dépendance externe — pure `flutter_animate` + `CustomPainter` :

### 4.1 Sheen Sweep
Sweep diagonal blanc 8% qui traverse le widget en 1.6s avec easing. Loop chaque 6s pour les surfaces "actives" (CTA, hero crest). Repos pour les surfaces "list" (mass display).

### 4.2 Press Scale
`AnimatedScale` 0.95 → 1.0 en 120ms easeOutCubic au tap. Pattern déjà utilisé dans FollowButton (v18.0.16).

### 4.3 Entry Cascade
`flutter_animate` fadeIn 240ms + slideY(0.18 → 0) 280ms easeOutCubic. Delay = `index * 40ms`. Déjà appliqué dans Match Log + Trophy Cabinet.

### 4.4 Tier Ring Pulse
Pour or/argent/bronze tier rings : `AnimatedBuilder` qui anime le rayon outer (×1.0 → ×1.04 → ×1.0) en 2.4s sin wave. Subtile mais ajoute "présence".

### 4.5 Confetti Trophy Unlock
Pour TROU#3 (v18.2.11 P1.6) : `confetti` package + `ConfettiController` + Lottie ou Rive star burst. Déjà utilisé dans ProfileScreen pour ConfettiWidget.

---

## 5 · Inventory upgrade — qui touche quoi

| Surface | Avant | Après v18.2.11 P1.x | Effort |
|---|---|---|---|
| MyClubCard roster (5 crests overlap) | `_CrestChip` 28px + Transform.translate | `ClubCrestPremium` xs:24 + Tier ring si applicable | 30min |
| TipsterCard | Avatar URL + win rate text | Avatar premium frame + StatMuseStatCard win rate | 1h |
| MatchCard | Logo home/away placeholders | ClubCrestPremium md:48 home + away + scoreline data card | 1h |
| Profile UHD header | 3 stats text in EliteMemberCard | 3 StatMuseStatCard (coins/xp/rank) | 30min |
| Match Log header | 3 CountUp tiles | 3 StatMuseStatCard + trend chips | 30min |
| Onboarding club picker | ClubTile basic | ClubTile avec ClubCrestPremium lg:64 + Tier ring | 1h |
| Tipster public profile | Pin slots actuels | Pin slots avec ClubCrestPremium pour le club featured | 30min |

**Total effort : ~5h pour passer toutes les surfaces visuelles "club/crest" en mode StatMuse-grade.**

---

## 6 · Posture légale rappelée

✅ **OK** :
- Crests SVG génériques actuels (couleurs brand + monogram — pas reproduction de trademark)
- Drapeaux pays SVG (flag-icons MIT licence — symbol d'état, public domain)
- Logo Rivala (notre IP)

❌ **PAS OK** (et le strategy doc ne le propose JAMAIS) :
- Téléchargement direct de logos clubs trademarkés (Real Madrid couronne, PSG tour Eiffel, Barcelona croix)
- Bundle de PNG/SVG depuis sites non-licensed (footballlogos.com, brandsoftheworld.com)
- API-Football integration sans licence active

**Le système ClubCrestPremium contourne intelligemment le problème** : on garde les SVG génériques (donc trademark-safe) MAIS le rendu final est si premium que l'œil ne fait pas la différence avec un crest "officiel". Le frame chrome + tier ring + sheen sweep transforme la perception.

C'est exactement la stratégie de FIFA "Pro Clubs" ou de mobile games sportifs free-to-play : les badges sont stylisés mais le système de rendu les fait sembler "officiels".

---

## 7 · Ordre de ship (priority queue)

| # | Item | Effort | Sprint cible |
|---|---|---:|---|
| 1 | `ClubCrestPremium` widget + tests | 1h | v18.2.11 P1.7 (ce commit) |
| 2 | `StatMuseStatCard` widget + tests | 1h | v18.2.11 P1.7 (ce commit) |
| 3 | Apply ClubCrestPremium au MyClubCard roster | 30min | v18.2.11 P1.8 |
| 4 | Apply StatMuseStatCard à Match Log header | 30min | v18.2.11 P1.8 |
| 5 | Flag-icons MIT swap (255 SVGs) — vrais drapeaux | 1h | v18.2.11 P1.9 |
| 6 | Brand-color extraction script + map | 2h | v18.2.12 P2 |
| 7 | Apply ClubCrestPremium aux 5 autres surfaces (TipsterCard, MatchCard, Profile, Onboarding) | 4h | v18.2.12 P2 |

**Total v18.2.11 P1 visual upgrade : ~3h.**
**v18.2.12 P2 extension : +6h.**
**Score visual cible : 7.5 → 9.5 (+2.0)** sur la moyenne app.

---

## 8 · Verdict CTO master designer

L'app n'a PAS besoin de nouveaux assets. Elle a besoin d'un **système de rendu premium qui valorise les assets existants**. Le `ClubCrestPremium` + `StatMuseStatCard` répondent exactement à ça :

- 0 nouveau download
- 0 risque légal
- 0 dépendance externe (pure Flutter)
- ~3h pour shipper l'infrastructure
- ~5h pour wirer toutes les surfaces

C'est la meilleure ROI possible côté visuel. **Join the rivalry.**

---

*Doc produit en mode zero-trust avec lecture des SVG club existants + audit S88 §6. Stratégie compatible avec la posture légale documentée dans le master CTO audit. Document généré 2026-05-26 par Claude Opus 4.7 (mode CTO master designer).*
