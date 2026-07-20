# MAPPING.md — Rivala Assets → Intégration

> Tous les assets sont des **SVG autonomes** (aucune dépendance externe, aucune police embarquée sauf mention).
> Flutter : `flutter_svg` → `SvgPicture.asset('assets/…')`. Web : `<img src>` ou inline.

## 1. Branding
| Fichier | Usage | Taille native |
|---|---|---|
| `assets/branding/logo_mark.svg` | Icône seule (nav, avatars, watermark) | 48×48 |
| `assets/branding/logo_mark_mono.svg` | Version monochrome (`currentColor`) | 48×48 |
| `assets/branding/logo_app_icon.svg` | Icône d'app iOS/Android (exporter 1024px PNG) | 120×120 |
| `assets/branding/logo_wordmark.svg` | Wordmark RIVALA (tracé vectoriel, aucune police requise) | 237×44 |
| `assets/branding/logo_lockup.svg` | Mark + wordmark horizontal (headers) | 305×52 |

## 2. Coin R
| Fichier | Usage | Taille |
|---|---|---|
| `assets/coin/coin_r.svg` | Hero mining, modals de récompense, packs store | 96×96 (rendre 84–170px) |
| `assets/coin/coin_r_small.svg` | Compteurs inline, chips, listes | 24×24 (rendre 14–24px) |

## 3. Rival Wheel
| Fichier | Usage |
|---|---|
| `assets/wheel/wheel_rival.svg` | Roue 8 segments, 280×280. Rotation = `transform: rotate()` sur l'image entière |
| `assets/wheel/wheel_pointer.svg` | Curseur doré, ancre de rotation à 50%/22% pour le tick |

**Segments (index 0 = haut, sens horaire, 45°/segment) :**
| # | Récompense | Couleur |
|---|---|---|
| 0 | +50 coins | #14E7B8 |
| 1 | ×2 boost 24h | #1FD5FF |
| 2 | +100 coins | #14E7B8 |
| 3 | Rejoue | #8B95A1 |
| 4 | +250 coins | #14E7B8 |
| 5 | Pack badge | #A46EF0 |
| 6 | +500 coins | #14E7B8 |
| 7 | MEGA +1000 | #FFE269 |

Angle cible pour s'arrêter sur le segment *i* : `rotation = 360×N + (360 − i×45)`.

## 4. Badges — 51 codes × 2 états (102 fichiers)
États : `badge_<code>.svg` (obtenu) · `badge_<code>_locked.svg` (verrouillé, gris + cadenas).
Registre machine-readable : `assets/badges/registry.json` (`{code, glyph, rarity, cat}`).

Catégories : `rank` = Rang / Division · `streak` = Streak · `perf` = Performance · `event` = Événement · `money` = Premium / Monétisation · `nation` = Nation · `tipster` = Tipster / Marketplace · `social` = Social / Parrainage

| Code | Nom FR | Rareté | Cat | Fichier (état obtenu) | Règle d'obtention |
|---|---|---|---|---|---|
| `div_rookie` | Rookie | common | rank | `assets/badges/badge_div_rookie.svg` | Bienvenue dans l’arène. Division de départ. |
| `div_starter` | Starter | common | rank | `assets/badges/badge_div_starter.svg` | Atteindre la division Starter. |
| `div_captain` | Captain | rare | rank | `assets/badges/badge_div_captain.svg` | Atteindre la division Captain. |
| `div_ultra` | Ultra | epic | rank | `assets/badges/badge_div_ultra.svg` | Atteindre la division Ultra. |
| `div_elite` | Élite | epic | rank | `assets/badges/badge_div_elite.svg` | Atteindre la division Élite. |
| `div_legend` | Legend | legendary | rank | `assets/badges/badge_div_legend.svg` | Atteindre la division Legend. |
| `icon_reached` | Icon | legendary | rank | `assets/badges/badge_icon_reached.svg` | Le sommet absolu du classement. |
| `streak_7` | Semaine de Feu | common | streak | `assets/badges/badge_streak_7.svg` | 7 jours de série active. |
| `streak_30` | Mois Incandescent | rare | streak | `assets/badges/badge_streak_30.svg` | 30 jours de série active. |
| `streak_100` | Centurion | epic | streak | `assets/badges/badge_streak_100.svg` | 100 jours de série active. |
| `streak_365` | Année Éternelle | legendary | streak | `assets/badges/badge_streak_365.svg` | 365 jours de série. |
| `power_triple` | Triplé Parfait | rare | streak | `assets/badges/badge_power_triple.svg` | 3 picks gagnants le même jour. |
| `first_prediction` | Premier Pick | common | perf | `assets/badges/badge_first_prediction.svg` | Première prédiction placée. |
| `first_win` | Première Victoire | common | perf | `assets/badges/badge_first_win.svg` | Premier pick gagnant. |
| `first_quiz` | Premier Quiz | common | perf | `assets/badges/badge_first_quiz.svg` | Premier quiz terminé. |
| `exact_score_master` | Score Exact | rare | perf | `assets/badges/badge_exact_score_master.svg` | 10 scores exacts prédits. |
| `derby_night` | Soir de Derby | rare | perf | `assets/badges/badge_derby_night.svg` | Pick gagnant sur un derby. |
| `hot_streak_5` | Série Chaude | rare | perf | `assets/badges/badge_hot_streak_5.svg` | 5 picks gagnants d’affilée. |
| `hot_streak_10` | En Fusion | epic | perf | `assets/badges/badge_hot_streak_10.svg` | 10 picks gagnants d’affilée. |
| `quiz_brain` | Cerveau Foot | rare | perf | `assets/badges/badge_quiz_brain.svg` | 50 quiz parfaits. |
| `quiz_regular` | Quizzeur Assidu | rare | perf | `assets/badges/badge_quiz_regular.svg` | Quiz complété 7 jours de suite. |
| `top_country_week` | Top Pays · Semaine | epic | perf | `assets/badges/badge_top_country_week.svg` | Top 10 pays sur une semaine. |
| `top_league_week` | Top Ligue · Semaine | epic | perf | `assets/badges/badge_top_league_week.svg` | Top 10 ligue sur une semaine. |
| `top_country_month` | Top Pays · Mois | legendary | perf | `assets/badges/badge_top_country_month.svg` | N°1 du pays sur un mois. |
| `top_country_season` | Top Pays · Saison | legendary | perf | `assets/badges/badge_top_country_season.svg` | N°1 du pays sur une saison. |
| `roi_75` | ROI Master | legendary | perf | `assets/badges/badge_roi_75.svg` | ROI ≥ 75% sur 100 picks. |
| `marquee_winner` | Affiche Gagnante | epic | perf | `assets/badges/badge_marquee_winner.svg` | Pick gagnant sur un match marquee. |
| `signup_og` | OG | common | event | `assets/badges/badge_signup_og.svg` | Inscrit avant le lancement. |
| `founder` | Fondateur | common | event | `assets/badges/badge_founder.svg` | Membre de la première heure. |
| `founder_plus` | Fondateur+ | legendary | event | `assets/badges/badge_founder_plus.svg` | Soutien fondateur premium. |
| `season_zero` | Saison Zéro | common | event | `assets/badges/badge_season_zero.svg` | A joué la Saison Zéro. |
| `wc2026_pioneer` | Pionnier WC26 | common | event | `assets/badges/badge_wc2026_pioneer.svg` | Premier pick WC2026. |
| `wc2026_participant` | Mondial 2026 | seasonal | event | `assets/badges/badge_wc2026_participant.svg` | Participation à l’event WC2026. |
| `wc2026_morocco_win` | Dima Maghrib | seasonal | event | `assets/badges/badge_wc2026_morocco_win.svg` | Victoire du Maroc prédite (WC2026). |
| `wc2026_finalist` | Finaliste WC26 | seasonal | event | `assets/badges/badge_wc2026_finalist.svg` | Finaliste du tournoi WC2026. |
| `premium_holder` | Premium | rare | money | `assets/badges/badge_premium_holder.svg` | Abonné Rivala Premium. |
| `adfree_holder` | Sans Pub | rare | money | `assets/badges/badge_adfree_holder.svg` | Expérience sans publicité. |
| `battle_pass_holder` | Battle Pass | epic | money | `assets/badges/badge_battle_pass_holder.svg` | Détenteur du Battle Pass. |
| `founding_supporter` | Soutien Fondateur | epic | money | `assets/badges/badge_founding_supporter.svg` | Financement initial soutenu. |
| `nation_morocco` | Maroc | common | nation | `assets/badges/badge_nation_morocco.svg` | Représente le Maroc. |
| `nation_algeria` | Algérie | common | nation | `assets/badges/badge_nation_algeria.svg` | Représente l’Algérie. |
| `nation_tunisia` | Tunisie | common | nation | `assets/badges/badge_nation_tunisia.svg` | Représente la Tunisie. |
| `nation_france` | France | common | nation | `assets/badges/badge_nation_france.svg` | Représente la France. |
| `tipster_verified` | Tipster Vérifié | epic | tipster | `assets/badges/badge_tipster_verified.svg` | Identité et stats vérifiées. |
| `stand_owner` | Proprio de Stand | rare | tipster | `assets/badges/badge_stand_owner.svg` | Stand tipster ouvert. |
| `stand_legend` | Stand Légendaire | legendary | tipster | `assets/badges/badge_stand_legend.svg` | 1000 abonnés sur le stand. |
| `partner_badge` | Partenaire | legendary | tipster | `assets/badges/badge_partner_badge.svg` | Partenaire officiel Rivala. |
| `recruiter_5` | Recruteur | rare | social | `assets/badges/badge_recruiter_5.svg` | 5 rivaux parrainés. |
| `recruiter_25` | Chasseur de Têtes | epic | social | `assets/badges/badge_recruiter_25.svg` | 25 rivaux parrainés. |
| `viral_share_10` | Viral | rare | social | `assets/badges/badge_viral_share_10.svg` | 10 partages → inscriptions. |
| `referrer_century` | Centurion du Réseau | legendary | social | `assets/badges/badge_referrer_century.svg` | 100 rivaux parrainés. |

## 4b. Chat & rôles (Arena)
Mini-badges à côté des noms d'user dans le chat :
- Division : `assets/badges/badge_div_<division>.svg` rendu à **14px** inline après le pseudo.
- Rôles (chips texte, pas d'asset) : TIPSTER `#D4AF37` · FOUNDER `#E5E4E2` · PRO/Premium `#10B981` · SPONSOR `#F59E0B` — fond `<couleur>14`, bordure `<couleur>66`, JetBrains Mono 8px 800.
- Couleur du pseudo = couleur de division. Bulle : `rgba(7,16,24,.78)` bordure white08, radius `4px 14px 14px 14px` (l'angle vif côté avatar) ; messages "moi" en teal `rgba(20,231,184,.10)`, inversé.
- Pick partagé : carte bordure `rgba(20,231,184,.5)`, fond teal 8%, montant → potentiel en or `#F5C518`.

## 4b-2. Salons chat (Arena)
10 salons, 3 groupes : EN DIRECT (Le Classique, Derby de Casa — dot rouge pulsé) · NATIONS (ma, dz, tn, fr) · LIGUES (Botola, Ligue 1, PL, Liga). Chaque salon : drapeau 17×12, compteur en ligne (mono 9.5px), sheet `rgba(7,16,24,.97)` radius 20.

## 4c. Vrais logos de clubs (production)
Les SVG locaux sont des **fallbacks**. En prod, charger les vrais logos depuis le CDN API-Football (déjà branché dans le prototype avec fallback automatique `onerror`) :
`https://media.api-sports.io/football/teams/<ID>.png`

| Club | slug local | ID API-Football |
|---|---|---|
| PSG | psg | 85 |
| Marseille | marseille | 81 |
| Real Madrid | real_madrid | 541 |
| Barcelona | barcelona | 529 |
| Atlético | atletico_madrid | 530 |
| Man City | manchester_city | 50 |
| Liverpool | liverpool | 40 |
| Arsenal | arsenal | 42 |
| Chelsea | chelsea | 49 |
| Bayern | bayern_munich | 157 |
| Dortmund | borussia_dortmund | 165 |
| Juventus | juventus | 496 |
| AC Milan | ac_milan | 489 |
| Inter | inter_milan | 505 |
| Galatasaray | galatasaray | 645 |
| Raja CA | raja | 976* |
| Wydad AC | wydad | 968* |
| Al Ahly | al_ahly | 1029 |
| Zamalek | zamalek | 1040 |
| Espérance | esperance | 980* |
| Al Hilal | al_hilal | 2932 |
| Al Nassr | al_nassr | 2939 |

\* IDs CAF à re-vérifier via `GET /teams?search=` (le fallback local couvre toute erreur). En Flutter : `CachedNetworkImage(imageUrl: logo, errorWidget: SvgPicture.asset(local))`. Note légale : logos = marques des clubs ; usage informationnel type livescore, à valider.

## 5. Clubs (22)
Fichiers : `ac_milan.svg`, `al_ahly.svg`, `al_hilal.svg`, `al_nassr.svg`, `arsenal.svg`, `atletico_madrid.svg`, `barcelona.svg`, `bayern_munich.svg`, `borussia_dortmund.svg`, `chelsea.svg`, `esperance.svg`, `galatasaray.svg`, `inter_milan.svg`, `juventus.svg`, `liverpool.svg`, `manchester_city.svg`, `marseille.svg`, `psg.svg`, `raja.svg`, `real_madrid.svg`, `wydad.svg`, `zamalek.svg` — dossier `assets/clubs/`.
Rendu recommandé : cercle, fond `rgba(0,0,0,.26)`, bordure `rgba(255,255,255,.10)` 1px, padding 6–8%.

## 6. Drapeaux (17)
Codes ISO : `ae` Émirats · `br` Brésil · `ci` Côte d’Ivoire · `cm` Cameroun · `de` Allemagne · `dz` Algérie · `eg` Égypte · `es` Espagne · `fr` France · `gb` Royaume-Uni · `it` Italie · `ma` Maroc · `pt` Portugal · `qa` Qatar · `sa` Arabie Saoudite · `sn` Sénégal · `tn` Tunisie — dossier `assets/flags/`.
Rendu : ratio 4:3, `border-radius: 2px`, `object-fit: cover`.

## 6b. Jeu — Tir au But
| Fichier | Usage | Taille |
|---|---|---|
| `assets/game/ball.svg` | Ballon (jeu + teaser Home) | 48×48 (rendre 34–46px) |
| `assets/game/keeper.svg` | Gardien (plongeon par transform) | 120×132 (rendre ~84px large) |

## 7. FX & Textures
| Fichier | Usage |
|---|---|
| `assets/fx/fx_rays.svg` | Rayons de célébration (teinter via `color`, rotation lente 14–16s) |
| `assets/fx/frame_premium.svg` | Cadre premium or 64×64 en overlay (crests, avatars élite) |
| `assets/textures/pattern_field.svg` | Tuile hexagonale de fond, `background-size: 56px 97px` |
| `assets/glyphs/*.svg` | 22 glyphes stroke (`currentColor`) — à inliner pour hériter la couleur |

## 8. Flutter — pubspec
```yaml
flutter:
  assets:
    - assets/branding/
    - assets/coin/
    - assets/wheel/
    - assets/badges/
    - assets/clubs/
    - assets/flags/
    - assets/fx/
    - assets/textures/
```
