# TODO_INTEGRATION — Checklist Claude Code

## Assets
- [ ] Copier `assets/` → `app/assets/` + déclarer dans pubspec (MAPPING §8)
- [ ] Vérifier rendu flutter_svg d'un badge par famille (division, nation, perf, legendary)
- [ ] Brancher CDN logos clubs + errorWidget fallback (MAPPING §4c)
- [ ] App icon : exporter logo_app_icon.svg → 1024 PNG (iOS) + adaptive (Android)

## Design system
- [ ] Tokens couleurs = SPECS §1 (divisions DS strictes, DIV_RING pour dark-bg)
- [ ] 3 fonts : Space Grotesk / Inter / JetBrains Mono (google_fonts)
- [ ] Glass cards 3 niveaux (55/72/90%) + borders white07

## Écrans (ordre roadmap)
- [ ] Home (mining + odometer + quêtes) — réf. prototype écran Home
- [ ] Matchs 3 onglets + tables classements (6 ligues)
- [ ] Match detail + picks + règlement
- [ ] Hub JEUX (nav centre) → wheel, penalty, ranks, store
- [ ] Arena chat + menu SALONS (10 salons, 3 groupes)
- [ ] Profil + grille 51 badges + modal
- [ ] Stand tipster + follow
- [ ] Store + Battle Pass

## Animations (SPECS §3-7)
- [ ] Odometer, sweep live, coin tap (squash+shock+particule), confettis
- [ ] Wheel spin (360×5 + offset segment, 4.2s) + pointer tick
- [ ] Penalty state machine (aim/arm/shot/result) + jauge rAF
- [ ] Level-up overlay + count-up stats (600–760 ms easeOutCubic)

## QA finale
- [ ] Matrice QA.md complète sur iPhone SE / Pro Max / Pixel / tablette
- [ ] Lexique anti-gambling audité (grep bet|mise|cote|pari)
- [ ] Disclaimers 18+ sur tous les CTA d'achat/pick
