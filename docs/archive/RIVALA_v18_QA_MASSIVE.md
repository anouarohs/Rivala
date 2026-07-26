# RIVALA v18 — QA Massif: Imbrication DB ↔ Inventaire ↔ Claude Design

Date 23 mai 2026 · QA cross-ref entre 3 sources:

1. **DB authoritative** (`supabase/migrations/0001-0114`) — single source of truth
2. **Inventaire master** (`docs/RIVALA_v18_ASSET_INVENTORY.md`) — 339 assets prévus
3. **Claude Design livraisons** (`RIVALA_Final_Design_v18/` + `stitch_rivala_v18_ui_refactor/`)

Ce doc identifie chaque drift, mismatch, et duplicate, puis propose un plan d'imbrication propre.

---

## 0. Verdict global

Claude Design a livré **bien plus que demandé sur les visuels hero** (PNG 3D ultra-premium pour Wheel, Penalty, Scratch, Coin, Battle Pass, Onboarding, Splash, App Icon — tous excellents) **mais dérive significativement** de la DB sur 3 axes:

| Axe                      | Drift                                                                                                     | Impact                      | Sévérité                                      |
| ------------------------ | --------------------------------------------------------------------------------------------------------- | --------------------------- | --------------------------------------------- |
| **Naming badges**        | "panther" / "falcon" / "lion" / "early-bird" / "high-roller" / "social-media" — **aucun n'existe en DB**  | 38 badges DB jamais matchés | 🔴 critique                                   |
| **Naming divisions**     | mascots ajoutés (`-falcon`, `-panther`, `-lion`, `-crown`, `-shield`) — DB n'a **pas** de mascot          | mapping cassé               | 🔴 critique                                   |
| **Tokens**               | `obsidian_edge` propose `bg #0b1519` au lieu de `#050E12` v13 + `error #ffb4ab` au lieu de `loss #E0455B` | breaking change DS          | 🔴 critique                                   |
| **Coverage**             | seulement 18 badges sur 38 livrés, manque streak/nation/event/quiz/ROI/hot_streak_5/etc                   | gap sur showcase rail       | 🟡 majeur                                     |
| **Battle Pass tiers**    | bronze/silver/gold/diamond livrés mais DB définit 60 tiers numérotés sans nomenclature métal              | naming métaphor != DB       | 🟡 mineur (acceptable comme labelling design) |
| **Scratch foil + Wheel** | code HTML livré (`code.html`) — **excellent**, on doit traduire en Flutter                                | port ratio HTML→Flutter     | 🟢 OK                                         |
| **Match detail / Home**  | code HTML + screen.png livrés — **excellent layout**                                                      | port en Flutter Phase C     | 🟢 OK                                         |

**Décision CTO**: on garde **tous** les visuels Claude Design (PNG hero + HTML wheel/penalty/scratch/match/home), on **renomme** les fichiers pour les mapper aux codes DB, on **rejette** la palette obsidian_edge, et on fait **regénérer** les 20 badges manquants via la liste DB stricte.

---

## 1. Inventaire livré par Claude Design

### 1.1 Folders `stitch_rivala_v18_ui_refactor/` — 47 dirs

**Badges (18 dirs livrés)**

| Stitch dir                                                                       | Badge DB code attendu                       | Status                                 |
| -------------------------------------------------------------------------------- | ------------------------------------------- | -------------------------------------- |
| `verified_tipster_badge`                                                         | `tipster_verified`                          | ✅ matche (renommer fichier)           |
| `wc2026_pass_badge`                                                              | `battle_pass_holder`                        | ⚠️ mapping correct via WC2026 IAP pass |
| `recruiter_badge`                                                                | `recruiter_5` (ou \_25, \_100 selon visuel) | ⚠️ ambigu — préciser                   |
| `premium_holder_badge`                                                           | `premium_holder`                            | ✅ matche                              |
| `derby_night_badge_two_3d_golden_rams_bulls_heads_locked_in_a_clash_with_orange` | `derby_night`                               | ✅ matche                              |
| `exact_score_master_badge_3d_golden_soccer_ball_with_precision_laser_targeting`  | `exact_score_master`                        | ✅ matche                              |
| `founding_supporter_badge`                                                       | `founding_supporter`                        | ✅ matche                              |
| `hot_streak_10_badge_a_3d_golden_number_10_engulfed_in_blue_and_teal_neon`       | `hot_streak_10`                             | ✅ matche                              |
| `badge_legend_365_streak`                                                        | `streak_365`                                | ✅ matche                              |
| `ultra_premium_3d_early_bird_badge_a_sleek_golden_swallow_or_swift_bird_in_mid`  | ❌ **n'existe pas en DB**                   | 🔴 fantôme                             |
| `ultra_premium_3d_high_roller_badge_a_massive_3d_golden_crown_with_diamond_cut`  | ❌ **n'existe pas en DB**                   | 🔴 fantôme                             |
| `ultra_premium_3d_referral_link_badge_a_golden_3d_link_chain_icon_with_sharp`    | `viral_share_10` (best fit)                 | ⚠️ mapping à confirmer                 |
| `ultra_premium_3d_social_media_badge_a_3d_golden_globe_with_floating_neon_teal`  | `viral_share_10` (concurrent du précédent)  | ⚠️ doublon                             |

**Divisions (6 artifact dirs + 5 mascot dirs = 11 livrés)**

| Stitch dir                      | Division DB code           | Status                             |
| ------------------------------- | -------------------------- | ---------------------------------- |
| `division_artifact_rookie`      | `rookie`                   | ✅ matche                          |
| `division_artifact_starter`     | `starter`                  | ✅ matche                          |
| `division_artifact_captain`     | `captain`                  | ✅ matche                          |
| `division_artifact_ultra`       | `ultra`                    | ✅ matche                          |
| `division_artifact_legend`      | `legend`                   | ✅ matche                          |
| `division_artifact_icon`        | `icon`                     | ✅ matche                          |
| `captain_division_badge_falcon` | `captain` (variant mascot) | ⚠️ **doublon** mascot vs artifact  |
| `ultra_division_badge_panther`  | `ultra` (variant)          | ⚠️ doublon                         |
| `elite_division_badge_lion`     | `elite` (variant)          | ⚠️ doublon (manque artifact_elite) |
| `legend_division_badge_crown`   | `legend` (variant)         | ⚠️ doublon                         |
| `icon_division_badge_shield`    | `icon` (variant)           | ⚠️ doublon                         |

⚠️ **Manque**: `division_artifact_elite` n'a pas été livré, mais `elite_division_badge_lion` couvre.

**Mini-jeux (3 jeux complets HTML+PNG)**

| Stitch dir          | Code attendu | Asset                  | Status       |
| ------------------- | ------------ | ---------------------- | ------------ |
| `the_rival_wheel`   | `wheel`      | code.html + screen.png | ✅ excellent |
| `penalty_shootout`  | `penalty`    | code.html + screen.png | ✅ excellent |
| `scratch_card_foil` | `scratch`    | code.html + screen.png | ✅ excellent |

**Hero PNG ultra-premium (22 dirs)**

Tous excellents pour les writeups marketing / store / onboarding. Renommer aux paths inventaire:

| Stitch dir                                                                               | Inventaire path                                                         | Status                                |
| ---------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- | ------------------------------------- |
| `app_icon_master_1024x1024/screen.png`                                                   | `app/assets/icon/icon_1024.png`                                         | ✅                                    |
| `rivala_premium_wordmark/screen.png`                                                     | `app/assets/branding/wordmark_premium.png`                              | ✅ nouveau path                       |
| `ultra_premium_ios_launch_image_for_rivala.../screen.png`                                | `app/ios/.../LaunchImage.png`                                           | ✅                                    |
| `ultra_premium_3d_onboarding_hero_illustration_for_rivala.../screen.png`                 | `app/assets/onboarding/onb_hero_4_arena.png`                            | ✅                                    |
| `ultra_premium_3d_r_coin_hero_deep_embossed_geometric_r_on_a_thick_gold_coin/screen.png` | `app/assets/coins/coin_hero_face.png`                                   | ✅                                    |
| `ultra_premium_3d_coin_stacks_for_rivala.../screen.png`                                  | `app/assets/coins/coin_stack_legend.png`                                | ✅                                    |
| `ultra_premium_3d_r_coin_shower_particles.../screen.png`                                 | `app/assets/coins/coin_particles_24.png` (à découper en 5 SVG)          | ⚠️ découpage manuel requis            |
| `ultra_premium_3d_hero_visual_for_the_rival_wheel.../screen.png`                         | `app/assets/wheel/wheel_hero.png`                                       | ✅                                    |
| `ultra_premium_3d_hero_visual_for_penalty_shootout.../screen.png`                        | `app/assets/penalty/penalty_hero.png`                                   | ✅                                    |
| `ultra_premium_3d_hero_visual_for_scratch_card.../screen.png`                            | `app/assets/scratch/scratch_hero.png`                                   | ✅                                    |
| `ultra_premium_3d_scratch_card_hero_visual_for_rivala.../screen.png`                     | doublon scratch                                                         | ⚠️ (garder le meilleur)               |
| `ultra_premium_3d_hero_pack_card_for_legend_coin_pack.../screen.png`                     | `app/assets/packs/pack_legend.png`                                      | ✅                                    |
| `ultra_premium_3d_battle_pass_tier_card_bronze_tier.../screen.png`                       | `app/assets/battle_pass/bp_tier_bronze.png`                             | ⚠️ mapping libre (DB tiers numérotés) |
| `ultra_premium_3d_battle_pass_tier_card_silver_tier.../screen.png`                       | `app/assets/battle_pass/bp_tier_silver.png`                             | ⚠️ idem                               |
| `ultra_premium_3d_battle_pass_tier_card_gold_tier.../screen.png`                         | `app/assets/battle_pass/bp_tier_gold.png`                               | ⚠️ idem                               |
| `ultra_premium_3d_battle_pass_tier_card_diamond_tier.../screen.png`                      | `app/assets/battle_pass/bp_tier_diamond.png`                            | ⚠️ idem                               |
| `ultra_premium_3d_store_booster_card_double_xp_boost.../screen.png`                      | ❌ DB n'a pas `double_xp` mais `booster_125/150/200` (multiplier coins) | 🔴 mismatch                           |
| `ultra_premium_3d_store_booster_card_fee_discount_boost.../screen.png`                   | ❌ DB n'a pas `fee_discount` (Apple 5.3.3 banned)                       | 🔴 mismatch + risque rejet App Store  |

**Layout HTML+PNG (4 écrans)**

| Stitch dir                | Écran                       | Status                        |
| ------------------------- | --------------------------- | ----------------------------- |
| `rivala_home/code.html`   | Home (à porter en Flutter)  | ✅ excellent ref              |
| `match_detail/code.html`  | Match detail                | ✅ excellent ref              |
| `obsidian_edge/DESIGN.md` | DS spec (palette alternate) | 🔴 **rejeté** — contredit v13 |
| `omzky.jpg/screen.png`    | (asset upload, à ignorer)   | 🟢 N/A                        |

### 1.2 Folders `RIVALA_Final_Design_v18/` — code source v18+v19

**`v18/` directory**

| Fichier           | Contenu                                         | Status                                  |
| ----------------- | ----------------------------------------------- | --------------------------------------- |
| `tokens.jsx`      | C18 (extension v11), GRAD18, ASSETS, EXT18 i18n | ✅ extension propre de v11 — à intégrer |
| `primitives.jsx`  | (38KB) primitives v18                           | ✅ source ref pour Flutter Phase B      |
| `home.jsx`        | Home v18                                        | ✅ ref Phase C                          |
| `match.jsx`       | Match detail v18                                | ✅ ref Phase C                          |
| `predict.jsx`     | Predict screen                                  | ✅ ref Phase C                          |
| `leaderboard.jsx` | Leaderboard                                     | ✅ ref Phase C                          |
| `games.jsx`       | (32KB) hub mini-games                           | ✅ ref Phase C                          |
| `app.jsx`         | App shell + nav                                 | ✅ ref Phase C                          |

**`v19/` directory**

| Fichier             | Contenu                         | Status |
| ------------------- | ------------------------------- | ------ |
| `games-shared.jsx`  | primitives partagées des 3 jeux | ✅     |
| `games-wheel.jsx`   | wheel implementation v19        | ✅     |
| `games-penalty.jsx` | penalty                         | ✅     |
| `games-scratch.jsx` | scratch                         | ✅     |
| `games-app.jsx`     | hub app pour les 3              | ✅     |

**`assets/v18/` et `assets/v19/`**

```
v18/  14 .jpg badges + coins + premium hex + splash
v19/  52 .png — full pack (badges, divisions, BP, boosters, heroes, logo, onboarding)
```

---

## 2. QA cross-référence DB ↔ Livré

### 2.1 Divisions: 7 attendues, 7 livrées ✅

DB enum `division_tier`: `rookie, starter, captain, ultra, elite, legend, icon`

Mapping Claude Design → DB:

| DB code   | Stitch dir (artifact)       | Stitch dir (mascot)             | v19 PNG                                                 | Status                          |
| --------- | --------------------------- | ------------------------------- | ------------------------------------------------------- | ------------------------------- |
| `rookie`  | `division_artifact_rookie`  | —                               | `div-rookie.png` + `crop-div-rookie.png`                | ✅                              |
| `starter` | `division_artifact_starter` | —                               | `div-starter.png` + `crop-div-starter.png`              | ✅                              |
| `captain` | `division_artifact_captain` | `captain_division_badge_falcon` | `div-captain.png` + `div-captain-falcon.png` + `crop-*` | ✅ + variant                    |
| `ultra`   | `division_artifact_ultra`   | `ultra_division_badge_panther`  | `div-ultra.png` + `div-ultra-panther.png` + `crop-*`    | ✅ + variant                    |
| `elite`   | ❌ pas d'artifact           | `elite_division_badge_lion`     | `div-elite-lion.png` + `crop-div-elite-lion.png`        | ⚠️ artifact manquant, mascot OK |
| `legend`  | `division_artifact_legend`  | `legend_division_badge_crown`   | `div-legend.png` + `div-legend-crown.png` + `crop-*`    | ✅ + variant                    |
| `icon`    | `division_artifact_icon`    | `icon_division_badge_shield`    | `div-icon.png` + `div-icon-shield.png` + `crop-*`       | ✅ + variant                    |

**Décision**: les 2 styles (artifact géométrique pur + mascot animal/objet) sont complémentaires. Les artifacts servent pour les badges DB `div_starter..div_legend + icon_reached`, les mascots servent pour les **division ribbons** profil + leaderboard top-3 (cf. inventaire §1.1.A et 1.1.B).

**Action**: regénérer `division_artifact_elite` pour parité (tous artifacts présents). Alternativement, accepter l'absence et mapper `elite` directement sur le mascot lion.

### 2.2 Badges: 38 attendus, 14 livrés (37%)

DB seedés 38 badges (`0015_seed_badges.sql` + `0110_badges_v17_expansion.sql`). Mapping:

#### A. Badges LIVRÉS et matchés (14)

| DB code                      | Asset livré                                                            | Path final                                                      |
| ---------------------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------- |
| `tipster_verified`           | `verified_tipster_badge/screen.png` + `v19/badge-verified-tipster.png` | `app/assets/badges/badge_tipster_verified_hero.png`             |
| `premium_holder`             | `premium_holder_badge/screen.png` + `v19/badge-premium-holder.png`     | `app/assets/badges/badge_premium_holder_hero.png`               |
| `founding_supporter`         | `founding_supporter_badge/screen.png` + `v19/badge-founding.png`       | `app/assets/badges/badge_founding_supporter_hero.png`           |
| `derby_night`                | `derby_night_badge.../screen.png` + `v19/badge-derby-night.png`        | `app/assets/badges/badge_derby_night_hero.png`                  |
| `exact_score_master`         | `exact_score_master_badge.../screen.png` + `v19/badge-exact-score.png` | `app/assets/badges/badge_exact_score_master_hero.png`           |
| `hot_streak_10`              | `hot_streak_10_badge.../screen.png` + `v19/badge-hot-streak-10.png`    | `app/assets/badges/badge_hot_streak_10_hero.png`                |
| `streak_365`                 | `badge_legend_365_streak/screen.png` + `v19/badge-legend-365.png`      | `app/assets/badges/badge_streak_365_hero.png`                   |
| `battle_pass_holder`         | `wc2026_pass_badge/screen.png` + `v19/badge-wc2026.png`                | `app/assets/badges/badge_battle_pass_holder_hero.png`           |
| `wc2026_pioneer/participant` | `v19/badge-wc2026.png` (réutilisable)                                  | `app/assets/badges/badge_wc2026_pioneer_hero.png` (à dupliquer) |

#### B. Badges LIVRÉS mais codes DB ambigus (3)

| Stitch                                                                             | DB candidats                                        | Décision                                                                                          |
| ---------------------------------------------------------------------------------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `recruiter_badge/screen.png` + `v19/badge-recruiter.png`                           | `recruiter_5` / `recruiter_25` / `referrer_century` | **Mapper sur `recruiter_5` (common)**, dupliquer en variante coloration pour `_25` et `_100`      |
| `ultra_premium_3d_referral_link_badge.../screen.png` + `v19/badge-referral.png`    | `viral_share_10`                                    | mapper sur `viral_share_10`                                                                       |
| `ultra_premium_3d_social_media_badge.../screen.png` + `v19/badge-social-media.png` | `viral_share_10` (doublon)                          | **Drop** (déjà couvert par `referral_link_badge`) ou **garder pour `recruiter_25`** comme variant |

#### C. Badges LIVRÉS qui n'existent PAS en DB (2 fantômes)

| Asset livré                                                                      | Action                                                                                                                                                                                         |
| -------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ultra_premium_3d_early_bird_badge.../screen.png` + `v19/badge-early-bird.png`   | 🔴 **Aucun match DB**. Soit on le **mappe sur `signup_og`** (premiers inscrits → metaphor "early bird"), soit on **drop**. Recommandation: mapper sur `signup_og`                              |
| `ultra_premium_3d_high_roller_badge.../screen.png` + `v19/badge-high-roller.png` | 🔴 **Pas de "high roller" en DB**. Pas de gros parieur dans Rivala (R-Coins virtuels uniquement). **À ajouter en DB** comme nouveau badge `high_volume_predictor` (50+ picks/mois) ou **drop** |

#### D. Badges DB MANQUANTS (24 sur 38 = 63% à regénérer)

| Catégorie                      | Codes manquants                                                                                                                                                                                           |
| ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **rank** (5/5 manquent)        | `div_starter`, `div_captain`, `div_ultra`, `div_elite`, `div_legend`, `icon_reached`                                                                                                                      |
| **streak** (3/4 manquent)      | `streak_7`, `streak_30`, `streak_100` (livré: `streak_365`)                                                                                                                                               |
| **performance** (10 manquent)  | `first_prediction`, `first_win`, `first_quiz`, `hot_streak_5`, `quiz_brain`, `quiz_regular`, `top_country_week`, `top_league_week`, `top_country_month`, `top_country_season`, `roi_75`, `marquee_winner` |
| **event** (5 manquent)         | `signup_og` (à voir si early_bird = ça), `founder`, `founder_plus`, `season_zero`, `wc2026_morocco_win`, `wc2026_finalist`                                                                                |
| **monetary** (2 manquent)      | `adfree_holder`                                                                                                                                                                                           |
| **nation_club** (4 manquent)   | `nation_morocco`, `nation_algeria`, `nation_tunisia`, `nation_france`                                                                                                                                     |
| **tipster_stand** (3 manquent) | `stand_owner`, `stand_legend`, `partner_badge`                                                                                                                                                            |
| **social** (2 manquent)        | `recruiter_25`, `referrer_century`                                                                                                                                                                        |

**À regénérer**: 24 badges. Les `nation_*` (4) peuvent réutiliser les SVG flags existants `app/assets/flags/svg/{ma,dz,tn,fr}.svg` enchâssés dans une glass tile circulaire. Les autres 20 nécessitent generation 3D.

### 2.3 Coin packs: 7 attendus, 1 livré

DB seedés 7 SKUs (`rivala.coins.starter/popular/fan/pro/legend` + `rivala_wc2026` + `rivala_season_pass`).

| SKU                    | Asset livré                                                                                       | Status    |
| ---------------------- | ------------------------------------------------------------------------------------------------- | --------- |
| `rivala.coins.starter` | —                                                                                                 | 🔴 manque |
| `rivala.coins.popular` | —                                                                                                 | 🔴 manque |
| `rivala.coins.fan`     | —                                                                                                 | 🔴 manque |
| `rivala.coins.pro`     | —                                                                                                 | 🔴 manque |
| `rivala.coins.legend`  | `ultra_premium_3d_hero_pack_card_for_legend_coin_pack.../screen.png` + `v19/hero-pack-legend.png` | ✅        |
| `rivala_wc2026`        | —                                                                                                 | 🔴 manque |
| `rivala_season_pass`   | —                                                                                                 | 🔴 manque |

**Action**: regénérer 6 packs (starter/popular/fan/pro + 2 saisonniers). Le legend livré est superbe — l'utiliser comme template visuel à décliner en bronze→legend.

### 2.4 Battle Pass: tier system DB

DB: 60 tiers numérotés via `battle_pass_tiers.tier_number` 1-60. Pas de nomenclature "bronze/silver/gold/diamond".

Claude Design a livré 4 cards "bronze/silver/gold/diamond" — c'est un design **visual labelling** indépendant du tier number. **OK** si on l'utilise comme suit:

- tier 1-15 → visual bronze
- tier 16-30 → visual silver
- tier 31-50 → visual gold
- tier 51-60 → visual diamond

**Action**: ajouter ce mapping dans `app/lib/features/store/data/battle_pass_visual_tiers.dart` comme const lookup.

### 2.5 Store boosters: 3 DB attendus, 2 livrés non-conformes

DB (`store_items` table, codes `booster_125/150/200`): 3 multiplicateurs sur prediction win.

Claude Design livré:

- `boost-double-xp.png` → ❌ DB n'a pas de "double XP", c'est un multiplicateur de **win coins**. Mapper sur `booster_200` (x2.0)
- `boost-fee-discount.png` → 🔴 **rejet App Store probable**. Apple 5.3.3 interdit toute notion de "fee" sur in-game currency. **Drop ou regénérer** comme `booster_150` (x1.50)

**Action**:

- Renommer `boost-double-xp.png` → `app/assets/store/booster_200.png`
- **Drop** `boost-fee-discount.png`
- **Regénérer** assets pour `booster_125` et `booster_150` (multiplier visuels distincts)
- **Garder** `ring_gold` séparé (customization avatar, à designer aussi)

### 2.6 Tokens: drift `obsidian_edge` ↔ v18 ↔ v13

3 systèmes de tokens en circulation, à réconcilier.

| Token              | v13 (DB ref)                           | v18 Claude Design            | obsidian_edge MD                           | Décision finale                                       |
| ------------------ | -------------------------------------- | ---------------------------- | ------------------------------------------ | ----------------------------------------------------- |
| `bg`               | #050E12                                | #050E12 (héritage v11)       | #0b1519                                    | **#050E12** (v13 strict)                              |
| `surface2`         | #071018                                | #071018 + alpha layers A/B/C | #0D0D0D                                    | **#071018** + alpha v18                               |
| `border (default)` | rgba(255,255,255,.08)                  | borderT idem                 | #242424 opaque                             | **rgba(255,255,255,.08)** v13                         |
| `primary`          | #14E7B8                                | #14E7B8 + primaryHi #22F5C7  | primary #83ffd7 + container #14e7b8        | **#14E7B8 + #22F5C7 hi**                              |
| `gold/amber`       | #D4AF37 / #D7972F                      | #D4AF37 / amber separate     | #e9c349 secondary                          | **#D4AF37 + amber #D7972F**                           |
| `loss/live`        | loss #E0455B + live #FF4757 (separate) | loss + live ok               | error #ffb4ab + container                  | **loss #E0455B + live #FF4757**                       |
| `accent`           | #1FD5FF                                | #1FD5FF                      | tertiary #ffe2e1 (rouge clair)             | **#1FD5FF cyan**                                      |
| `derby`            | gold #D4AF37 (v13)                     | n/a                          | derby crimson #E63946 (DESIGN.md narratif) | **rester sur gold** ou ajouter derbyCrimson optionnel |

**Décision CTO**:

1. **Rejet** de la palette `obsidian_edge` Material 3 — elle introduit un système concurrent (primary-container/on-primary etc) incompatible avec notre `AppColors` flat.
2. **Adopt** v18 tokens étendus (`C18` avec `borderT/borderTHi/borderTeal/surface2A/B/C/haloX/GRAD18`) → **port en Flutter** dans `app_colors.dart` extension.
3. Le narratif "derby crimson" du `DESIGN.md` peut être ajouté comme **nouveau token `derbyCrimson #E63946`** pour les badges/écrans rivalité spécifiquement, sans remplacer `live`.

---

## 3. Imbrication propre — plan d'intégration

Trois axes parallèles. Estimation totale: **5 jours solo**.

### 3.1 Tokens v18 → Flutter (1 jour)

#### Action 1.1: Étendre `app/lib/core/theme/app_colors.dart`

Ajouter (sans toucher à l'existant):

```dart
// v18 D1.005 — extended tokens from RIVALA_Final_Design_v18/v18/tokens.jsx
static Color get borderTeal => primary.withValues(alpha: 0.34);
static Color get borderTealHi => primary.withValues(alpha: 0.60);
static Color get borderGold => goldBrand.withValues(alpha: 0.34);
static Color get borderLive => live.withValues(alpha: 0.50);

static Color get surface2A => surface2.withValues(alpha: 0.78);
static Color get surface2B => surface2.withValues(alpha: 0.62);
static Color get surface2C => surface2.withValues(alpha: 0.48);

static Color get haloTeal => primary.withValues(alpha: 0.22);
static Color get haloGold => goldBrand.withValues(alpha: 0.20);
static Color get haloRed => live.withValues(alpha: 0.26);
static Color get haloPurple => Color(0xFF7C3AED).withValues(alpha: 0.22);

static const Color primaryLo = Color(0xFF0FAE8A);
static const Color derbyCrimson = Color(0xFFE63946); // v18 derby-only accent
```

#### Action 1.2: Étendre `app/lib/shared/brand/brand_typography.dart`

Ajouter `display1` desktop (Anton 120px lh 0.95 letter -0.04em) en plus du mobile 80px déjà existant:

```dart
static TextStyle display1Desktop({Color? color}) =>
  TextStyle(fontFamily: 'Anton', fontSize: 120, fontWeight: FontWeight.w400,
    height: 0.95, letterSpacing: -4.8, color: color ?? AppColors.foreground);
```

Et `labelCaps` (Space Grotesk 10px tracking 0.2em) qui apparaît dans v18 spec:

```dart
static TextStyle labelCaps({Color? color}) =>
  TextStyle(fontFamily: 'SpaceGrotesk', fontSize: 10, fontWeight: FontWeight.w700,
    height: 1.2, letterSpacing: 2, color: color ?? AppColors.mutedForeground);
```

#### Action 1.3: Tagline v18

Le v18 propose `'Le foot, entre rivaux.'` au lieu du locked `'Join the rivalry.'` / `'Entre dans la rivalité.'` / `'ادخل المنافسة.'`. **Décision**: garder tagline v17 lockée (BH-02 closed dans le repo state). Le `tagline18` du v18 reste un asset visual splash potentiel, pas la tagline principale.

### 3.2 Sync assets Claude Design → Flutter assets/ (2 jours)

Script de sync à créer:

#### Action 2.1: Créer `scripts/sync_design_assets.ps1`

```powershell
# v18 D2.001 — Sync Claude Design assets into Flutter app/assets/
# Source: RIVALA_Final_Design_v18/assets/v19/  +  stitch_rivala_v18_ui_refactor/*/screen.png
# Dest  : app/assets/{badges,divisions,coins,packs,battle_pass,wheel,penalty,scratch,onboarding,branding,icon}/

$src1 = 'RIVALA_Final_Design_v18/assets/v19'
$src2 = 'stitch_rivala_v18_ui_refactor'
$dst  = 'app/assets'

# Mapping table — DB code → source file → destination path
$mapping = @(
  # Divisions (7)
  @{src="$src1/div-rookie.png";       dst="$dst/divisions/division_artifact_rookie_hero.png"},
  @{src="$src1/div-starter.png";      dst="$dst/divisions/division_artifact_starter_hero.png"},
  @{src="$src1/div-captain-falcon.png"; dst="$dst/divisions/division_mascot_captain_hero.png"},
  @{src="$src1/div-ultra-panther.png";  dst="$dst/divisions/division_mascot_ultra_hero.png"},
  @{src="$src1/div-elite-lion.png";   dst="$dst/divisions/division_mascot_elite_hero.png"},
  @{src="$src1/div-legend-crown.png"; dst="$dst/divisions/division_mascot_legend_hero.png"},
  @{src="$src1/div-icon-shield.png";  dst="$dst/divisions/division_mascot_icon_hero.png"},

  # Badges (14 livrés)
  @{src="$src1/badge-verified-tipster.png"; dst="$dst/badges/badge_tipster_verified_hero.png"},
  @{src="$src1/badge-premium-holder.png";   dst="$dst/badges/badge_premium_holder_hero.png"},
  @{src="$src1/badge-founding.png";         dst="$dst/badges/badge_founding_supporter_hero.png"},
  @{src="$src1/badge-derby-night.png";      dst="$dst/badges/badge_derby_night_hero.png"},
  @{src="$src1/badge-exact-score.png";      dst="$dst/badges/badge_exact_score_master_hero.png"},
  @{src="$src1/badge-hot-streak-10.png";    dst="$dst/badges/badge_hot_streak_10_hero.png"},
  @{src="$src1/badge-legend-365.png";       dst="$dst/badges/badge_streak_365_hero.png"},
  @{src="$src1/badge-wc2026.png";           dst="$dst/badges/badge_battle_pass_holder_hero.png"},
  @{src="$src1/badge-wc2026.png";           dst="$dst/badges/badge_wc2026_pioneer_hero.png"}, # dup ok
  @{src="$src1/badge-recruiter.png";        dst="$dst/badges/badge_recruiter_5_hero.png"},
  @{src="$src1/badge-referral.png";         dst="$dst/badges/badge_viral_share_10_hero.png"},
  @{src="$src1/badge-social-media.png";     dst="$dst/badges/badge_recruiter_25_hero.png"}, # repurposed
  @{src="$src1/badge-early-bird.png";       dst="$dst/badges/badge_signup_og_hero.png"}, # mapped early_bird→signup_og
  @{src="$src1/badge-high-roller.png";      dst="$dst/badges/badge_high_volume_predictor_hero.png"}, # NEW DB needed

  # Coins
  @{src="$src1/hero-r-coin.png";        dst="$dst/coins/coin_hero_face.png"},
  @{src="$src1/hero-coin-stacks.png";   dst="$dst/coins/coin_stack_legend.png"},
  @{src="$src1/hero-coin-shower.png";   dst="$dst/coins/coin_shower_24particles.png"},

  # Packs
  @{src="$src1/hero-pack-legend.png";   dst="$dst/packs/pack_legend.png"},

  # Battle Pass
  @{src="$src1/bp-bronze.png";   dst="$dst/battle_pass/bp_tier_visual_bronze.png"},
  @{src="$src1/bp-silver.png";   dst="$dst/battle_pass/bp_tier_visual_silver.png"},
  @{src="$src1/bp-gold.png";     dst="$dst/battle_pass/bp_tier_visual_gold.png"},
  @{src="$src1/bp-diamond.png";  dst="$dst/battle_pass/bp_tier_visual_diamond.png"},

  # Wheel / Penalty / Scratch hero
  @{src="$src1/hero-wheel.png";   dst="$dst/wheel/wheel_hero.png"},
  @{src="$src1/hero-penalty.png"; dst="$dst/penalty/penalty_hero.png"},
  @{src="$src1/hero-scratch.png"; dst="$dst/scratch/scratch_hero.png"},
  @{src="$src1/hero-scratch-card.png"; dst="$dst/scratch/scratch_card_3d.png"},

  # Onboarding + Splash + Icon
  @{src="$src1/hero-onboarding.png"; dst="$dst/onboarding/onb_hero_4_arena.png"},
  @{src="$src1/hero-launch.png";     dst="$dst/onboarding/splash_hero.png"},
  @{src="$src1/logo-app-icon.png";   dst="$dst/icon/icon_1024_v18.png"},
  @{src="$src1/logo-wordmark.png";   dst="$dst/branding/wordmark_v18.png"},

  # Boosters (renamed/repurposed)
  @{src="$src1/boost-double-xp.png"; dst="$dst/store/booster_200.png"}
  # boost-fee-discount: DROPPED (App Store Apple 5.3.3 risk)
)

foreach ($m in $mapping) {
  $srcAbs = Join-Path 'C:\Users\Anouar Ohsain\Rivala' $m.src
  $dstAbs = Join-Path 'C:\Users\Anouar Ohsain\Rivala' $m.dst
  $dstDir = Split-Path $dstAbs -Parent
  if (-not (Test-Path $dstDir)) { New-Item -ItemType Directory -Force -Path $dstDir | Out-Null }
  if (Test-Path $srcAbs) {
    Copy-Item -Path $srcAbs -Destination $dstAbs -Force
    Write-Host "✓ $($m.dst)"
  } else {
    Write-Host "✗ MISSING $($m.src)"
  }
}
```

#### Action 2.2: Mettre à jour `pubspec.yaml`

Ajouter les nouveaux dirs:

```yaml
assets:
  - assets/badges/
  - assets/divisions/
  - assets/coins/
  - assets/packs/
  - assets/battle_pass/
  - assets/wheel/
  - assets/penalty/
  - assets/scratch/
  - assets/onboarding/
  - assets/branding/
  - assets/store/
```

### 3.3 Code v18/v19 jsx → Flutter Phase B + C (2 jours)

Les `.jsx` sont des **références** pour le port Flutter, **pas** à exécuter. Workflow:

#### Action 3.1: Étudier `v18/primitives.jsx` (38KB) avant tout

Avant Phase B (création des 11 primitives v18 manquantes), Claude Design doit lire intégralement ce fichier qui contient les implémentations de référence. Probablement: `WheelOfRivalry`, `PenaltyShootout`, `ScratchCard`, `MatchDetailHero`, `LeaderboardPodium`, etc. Tout en React mais avec logique animations + tokens C18.

#### Action 3.2: Port mini-jeux v19/\* en Flutter

Les fichiers `games-{wheel,penalty,scratch,shared,app}.jsx` (88KB total) sont la **source la plus fidèle** à porter. Path Flutter cible:

| Source jsx              | Cible Flutter                                                                         |
| ----------------------- | ------------------------------------------------------------------------------------- |
| `v19/games-shared.jsx`  | `app/lib/features/missions/presentation/widgets/games_shared/` (animation primitives) |
| `v19/games-wheel.jsx`   | `app/lib/features/missions/presentation/screens/wheel_screen.dart` (réécriture)       |
| `v19/games-penalty.jsx` | `app/lib/features/missions/presentation/screens/penalty_screen.dart` (réécriture)     |
| `v19/games-scratch.jsx` | `app/lib/features/missions/presentation/screens/scratch_screen.dart` (réécriture)     |

Les `code.html` dans `stitch_rivala_v18_ui_refactor/{wheel,penalty,scratch,home,match}_*/code.html` sont des **previews HTML autonomes** — utiles pour comparer le rendu visuel mais redondants avec les `.jsx`.

#### Action 3.3: Map nouveaux i18n keys du v18

Le `v18/tokens.jsx` ajoute 60+ clés via `EXT18` (heroLockBig, aiAnalyst, podiumTitle, spinFree, penaltyFire, goalBig, etc). À porter dans `app/assets/translations/{fr,en,ar}.json` avec parité strict (LAW-05).

---

## 4. Badges DB manquants — plan de génération

24 badges à regénérer. Stratégie: **batch par catégorie** pour cohérence visuelle.

### 4.1 Batch RANK (6 badges, 1 jour)

- `div_starter`, `div_captain`, `div_ultra`, `div_elite`, `div_legend`, `icon_reached`
- **Réutiliser** les `division_artifact_*` PNG existants comme base — adapter en mode "badge unlock celebration" (carré 512×512 avec ribbon "ATTEINT" + halo division gradient)

### 4.2 Batch STREAK (3 badges, 0.5 jour)

- `streak_7`, `streak_30`, `streak_100`
- **Réutiliser** le `badge_legend_365_streak` style — décliner en couleurs progressives (bronze→silver→gold pour 7/30/100, le 365 reste legendary)

### 4.3 Batch NATION_CLUB (4 badges, 0.5 jour)

- `nation_morocco/algeria/tunisia/france`
- **Réutiliser** SVG flags existants (`app/assets/flags/svg/{ma,dz,tn,fr}.svg`) enchâssés dans une badge frame circulaire 3D or — generation simple

### 4.4 Batch PERFORMANCE (12 badges, 2 jours)

Le batch le plus critique côté generation 3D nouvelle:

- `first_prediction` — flèche cible touchant un ballon
- `first_win` — ribbon "1ÈRE VICTOIRE" + checkmark
- `first_quiz` — ampoule + question mark
- `hot_streak_5` — flamme rouge avec "5"
- `quiz_brain` — cerveau néon teal
- `quiz_regular` — calendrier avec checkmarks
- `top_country_week/month/season` — médaille drapeau
- `top_league_week` — médaille trophée
- `roi_75` — flèche montante avec %
- `marquee_winner` — étoile holographique

### 4.5 Batch EVENT (5 badges, 1 jour)

- `signup_og` (mapped from early_bird ✅), `founder` (logo R + couronne), `founder_plus` (founder + halo gold), `season_zero` (chiffre 0 holographique), `wc2026_morocco_win`, `wc2026_finalist`

### 4.6 Batch TIPSTER_STAND (3 badges, 0.5 jour)

- `stand_owner` — kiosque sportif iso
- `stand_legend` — kiosque + couronne or
- `partner_badge` — handshake or 3D

### 4.7 Batch SOCIAL (2 badges, 0.5 jour)

- `recruiter_25` (variant of recruiter_5 with rim gold)
- `referrer_century` (legendary tier with halo + 100 number)

**Total batch generation: 5.5 jours** ou **2 jours en parallèle** si Claude Design fait les 7 batches simultanément.

---

## 5. Coin packs manquants — plan rapide

6 packs à regénérer en utilisant le `pack_legend` livré comme template:

| SKU                    | Tier visual          | Modification                                                |
| ---------------------- | -------------------- | ----------------------------------------------------------- |
| `rivala.coins.starter` | bronze               | 1 stack petite (5 coins), bronze tone, ribbon "100 R-COINS" |
| `rivala.coins.popular` | silver               | 2 stacks moyennes, silver tone, ribbon "+10% BONUS"         |
| `rivala.coins.fan`     | silver-gold          | 3 stacks, silver→gold gradient, ribbon "+16%"               |
| `rivala.coins.pro`     | gold                 | 5 stacks, gold pure, ribbon "+23%", glow                    |
| `rivala.coins.legend`  | ✅ (livré)           | —                                                           |
| `rivala_wc2026`        | gold + drapeau Maroc | trophée WC + coins shower, ribbon "ÉDITION LIMITÉE"         |
| `rivala_season_pass`   | teal + saison        | ticket holographique, ribbon "PASS SAISON"                  |

**Effort**: 1 jour génération.

---

## 6. App Store risk audit (Apple 5.3.3 compliance)

L'asset `boost-fee-discount.png` introduit un risque sérieux. Apple 5.3.3 stipule: pas de "fee" / "discount on real money" via in-app currency.

**Action**:

1. **Drop** `boost-fee-discount.png` immédiatement
2. **Ne pas** ajouter de feature "fee discount" en DB
3. Confirmer que tous les visuels ne contiennent **aucune** mention textuelle de:
   - "fee" / "frais"
   - "withdraw" / "retirer"
   - "cash" / "argent"
   - "real money" / "vrai argent"
   - "wager" / "bet" / "pari" (LAW pre-existing → check `feature_flags.banned_keywords` ligne 21 de `0017_seed_feature_flags.sql`)

Le contenu DB confirme déjà ce filtre via la liste `banned_keywords`. Vérifier que les visuels Claude Design respectent.

---

## 7. Plan d'exécution (5-7 jours)

| Jour     | Tâche                                                             | Owner                     |
| -------- | ----------------------------------------------------------------- | ------------------------- |
| **J1**   | Sync assets via script PowerShell + update pubspec                | dev (moi)                 |
| **J1**   | Tokens C18 → AppColors extension                                  | dev (moi)                 |
| **J1**   | Ajouter `display1Desktop`, `labelCaps`, `derbyCrimson`            | dev (moi)                 |
| **J2**   | Lire `v18/primitives.jsx` + planifier 11 primitives Flutter       | dev (moi)                 |
| **J2**   | Drop `boost-fee-discount` + audit App Store visuels               | dev (moi)                 |
| **J3-4** | Port `games-{wheel,penalty,scratch}.jsx` → 3 écrans Flutter       | dev (moi)                 |
| **J3-7** | Génération 24 badges DB manquants + 6 packs                       | Claude Design (parallèle) |
| **J5-6** | Port `v18/{home,match,predict,leaderboard}.jsx` → Flutter Phase C | dev (moi)                 |
| **J7**   | Audit final + commit + push                                       | dev (moi)                 |

---

## 8. Checklist QA finale (avant clôture v18)

- [ ] Aucune référence `obsidian_edge` palette dans le code
- [ ] Aucune référence `early-bird`, `high-roller`, `fee-discount` dans le code (tous renommés vers DB codes)
- [ ] Tous les 38 badges DB ont un `app/assets/badges/badge_<code>_hero.png`
- [ ] Tous les 7 divisions ont au moins un asset (artifact ou mascot)
- [ ] Tous les 7 coin packs ont leur `pack_<sku-suffix>.png`
- [ ] `flutter analyze app/lib --no-pub` retourne 0 errors / 0 warnings
- [ ] `pubspec.yaml` liste tous les nouveaux assets dirs
- [ ] Tous les nouveaux i18n keys du v18 ont parité fr=en=ar (LAW-05)
- [ ] Aucun visuel ne contient de keyword bannis (`bet`, `wager`, `fee`, etc.)
- [ ] Tagline v17 lockée préservée (BH-02 closed)
- [ ] Apple 5.3.3 compliance confirmée
- [ ] Hot reload Flutter web teste les 3 mini-jeux + Home + Match avec succès
- [ ] Commit conventional commits par batch (LAW-01)

---

## 9. Bilan ROI

**Apport Claude Design** (ce qui était impossible à faire en 2j sinon):

- 14 badges 3D ultra-premium ✅
- 12 divisions 3D (2 styles) ✅
- 5 mini-game heroes ✅
- 4 BP tier cards ✅
- 1 coin hero + 1 stack + 1 shower ✅
- 1 onboarding hero + 1 launch + 1 app icon + 1 wordmark ✅
- HTML refs Home + Match + Wheel + Penalty + Scratch (5 layouts complets) ✅
- v18 jsx primitives + tokens + ext i18n (60+ keys) ✅
- v19 mini-games full impl jsx ✅

**Drift à corriger**: 24 badges manquants + 6 packs + sync naming + drop fee-discount + reject obsidian_edge palette.

**Net**: livraison +60% du chemin avec quality 3D que Kiro/dev seul ne pouvait pas produire. Worth it.

---

**Date doc**: 23 mai 2026
**HEAD repo**: à committer après ce QA
**Référence master prompt**: `docs/CLAUDE_DESIGN_MASTER_PROMPT.md`
**Référence inventaire**: `docs/RIVALA_v18_ASSET_INVENTORY.md`
