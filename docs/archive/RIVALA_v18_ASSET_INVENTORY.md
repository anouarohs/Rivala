# RIVALA v18 — Asset Inventory AAA+

Date 22 mai 2026. Source de vérité: scrape direct des migrations Supabase 0001-0114, des tokens v13 (`rivala_v13_extracted/`), et des assets bundlés (`app/assets/`). Aucun nom inventé — chaque entrée mappe à une `code` ou `key` réelle dans le code.

Ce doc est destiné à Claude Design pour produire chaque asset au grade App Store / Play Store premium.

---

## 0. Conventions

- **Format primaire**: SVG vectoriel (Flutter `flutter_svg`) sauf mention `PNG@3x` pour textures complexes.
- **Density Flutter**: `@1x = baseline mdpi`, `@2x = xhdpi`, `@3x = xxhdpi`. Toujours fournir 1x/2x/3x pour PNG.
- **Couleurs**: tokens v13 stricts (voir `app/lib/core/theme/app_colors.dart` + section §2.2 du `CLAUDE_DESIGN_MASTER_PROMPT.md`).
- **Fonts**: Anton (display), SpaceGrotesk (titles), Inter (body), JetBrainsMono (numerics), tous bundlés `app/assets/fonts/`.
- **Naming**: snake*case, préfixe par catégorie (`badge*_`, `division\__`, `coin*\*`, `flag*_`, `pack\__`).
- **Path destination**: `app/assets/<category>/<filename>`.
- **A11y**: chaque asset livré avec un alt-text inline metadata (description courte FR + EN + AR).

---

## 1. DIVISIONS (7 rangs — `division_tier` enum)

Source: `supabase/migrations/0001_initial_schema.sql` ligne 11 + `0022_gamification_logic.sql` + `0032_critical_fixes.sql`.

7 rangs ordonnés par rank ascendant, déclenchés par seuils `(win_count, win_rate)`:

| #   | code      | label FR | label EN | label AR | seuil wins | seuil WR | couleur primaire   | gradient                                       | Vibe visuelle                            |
| --- | --------- | -------- | -------- | -------- | ---------- | -------- | ------------------ | ---------------------------------------------- | ---------------------------------------- |
| 1   | `rookie`  | Rookie   | Rookie   | المبتدئ  | 0          | —        | `#78848F`          | `linear(135°, #9AA5B0, #4A5460)`               | métal brossé, débutant respectable       |
| 2   | `starter` | Starter  | Starter  | المنطلق  | 5+         | 30%+     | `#3B82F6`          | `linear(135°, #5BA1FF, #2563EB)`               | bleu électrique, première montée         |
| 3   | `captain` | Captain  | Captain  | القائد   | 15+        | 40%+     | `#10B981`          | `linear(135°, #34D399, #059669)`               | émeraude équipe, brassard cuir           |
| 4   | `ultra`   | Ultra    | Ultra    | الفائق   | 35+        | 45%+     | `#7C3AED`          | `linear(135°, #A78BFA, #7C3AED)`               | violet ultra, néon stadium               |
| 5   | `elite`   | Elite    | Elite    | النخبة   | 75+        | 50%+     | `#D4AF37`          | `linear(135°, #F5C518, #A0801A)`               | or massif gravé                          |
| 6   | `legend`  | Legend   | Legend   | الأسطورة | 150+       | 55%+     | `#BE123C`          | `linear(135°, #FB7185, #BE123C)`               | rouge cardinal velours, héroïque         |
| 7   | `icon`    | Icon     | Icon     | الأيقونة | 300+       | 60%+     | `#E5E4E2` rim gold | `linear(135°, #1F1F1F, #0A0A0A)` rim `#D4AF37` | jet noir + liseré or, quasi-mythologique |

### 1.1 Assets à générer par division (7 rangs × 5 variants = 35 assets)

Pour chaque division, livrer:

#### A. Badge ribbon vertical (60×120px SVG)

Le ribbon vertical de v13 (`v13-tokens-ext.jsx :: ribbonRookie..ribbonIcon`). Forme: rectangle avec base en V inversé, gradient vertical du token, liseré 1px translucide blanc.

- Filename: `division_ribbon_<code>.svg`
- Path: `app/assets/divisions/`
- Use case: profile UHD header, leaderboard top-3, division-up celebration

#### B. Crown / artifact (icon corner 28×28 + 80×80 hero)

Voir `v13-division-artifacts.jsx` pour la spec. Chaque rang a un artefact iconique unique:

- **Rookie** → casque débutant 3D `#78848F` métal mat
- **Starter** → étoile filante bleu électrique avec traînée
- **Captain** → brassard de capitaine vert avec liseré or
- **Ultra** → couronne ultra-violet avec halo néon
- **Elite** → trophée or massif gravé "RIVALA"
- **Legend** → flamme cardinal sur socle or
- **Icon** → diamant noir taillé 12 facettes, rim or, scintillement

Filenames: `division_artifact_<code>_28.svg` et `division_artifact_<code>_80.svg`. Path: `app/assets/divisions/`.

#### C. Pill badge (caption-only, voir v11 `DivBadge`)

Pas un fichier — composé en Flutter via `DivisionBadgeWidget` existant. Mais il faut **réviser le widget** pour qu'il consomme les nouveaux tokens (border `divUltra` 0.40, halo glow `0 0 10px divX 0.22`).

#### D. Division-up celebration banner (PNG@3x 1080×360)

Bannière full-width avec ribbon centré + texte "NOUVELLE DIVISION" Anton 32px + nom division Anton 64px gradient. Animée via Lottie (cf. existant `assets/lottie/`) ou flutter_animate scale+fade.

- Filename: `division_up_<code>.png` + `division_up_<code>.lottie` (animation pop+confetti)
- Path: `app/assets/divisions/`

#### E. Avatar ring (SVG 200×200)

Anneau circulaire avec gradient division 3px width pour entourer les avatars. Le `RivalaAvatar` widget existant en consomme dynamiquement via `AppColors.divisionColor()`, donc pas de fichier — juste vérifier que le widget rend correctement chaque rang.

---

## 2. BADGES (38 badges — 8 catégories)

Source: `supabase/migrations/0015_seed_badges.sql` (30 badges originaux) + `0110_badges_v17_expansion.sql` (17 badges v17 expansion). Système X-style stackable, max 6 showcased par user (RPC `set_showcased_badges`).

### 2.1 Catégories (8 buckets)

Source: `0110_badges_v17_expansion.sql` ligne 35.

```
rank            badges montée division (div_starter..div_icon)
streak          flammes consécutives (streak_7, streak_30, streak_100, streak_365)
performance     skills picks (first_*, hot_streak_*, exact_score_master, top_*, quiz_*, roi_75, derby_night)
event           saisonniers (signup_og, founder, founder_plus, season_zero, wc2026_*, marquee_winner)
monetary        achats actifs (premium_holder, adfree_holder, battle_pass_holder, founding_supporter)
nation_club     drapeaux profil (nation_morocco, nation_algeria, nation_tunisia, nation_france)
tipster_stand   tipster vérifié + stand (tipster_verified, stand_owner, stand_legend, partner_badge)
social          recruteurs / viralité (recruiter_5, recruiter_25, viral_share_10, referrer_century)
```

### 2.2 Liste exhaustive 38 badges

Pour chaque ligne: code (DB), label FR / EN / AR (réels), rarity, category, display_priority (lower=first), emoji fallback.

**RANK (5 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `div_starter` | Starter Atteint | Starter Reached | وصل إلى Starter | common | 70 | ⚡ |
| `div_captain` | Captain Atteint | Captain Reached | وصل إلى Captain | rare | 50 | 🛡️ |
| `div_ultra` | Ultra Atteint | Ultra Reached | وصل إلى Ultra | epic | 30 | 🚀 |
| `div_elite` | Elite Atteint | Elite Reached | وصل إلى Elite | epic | 30 | 👑 |
| `div_legend` | Légende | Legend | الأسطورة | legendary | 10 | 🏆 |
| `icon_reached` | Division Icon | Icon Division | رتبة الأيقونة | legendary | 10 | 💎 |

**STREAK (4 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `streak_7` | Flamme 7J | 7 Day Streak | شعلة 7 أيام | common | 70 | 🔥 |
| `streak_30` | Flamme 30J | 30 Day Streak | شعلة 30 يوماً | rare | 50 | 🔥 |
| `streak_100` | Flamme 100J | 100 Day Streak | شعلة 100 يوم | epic | 30 | 🔥 |
| `streak_365` | Légende 365 | 365 Day Legend | أسطورة 365 | legendary | 10 | 🔥 |

**PERFORMANCE (10 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `first_prediction` | Premier Pick | First Pick | أول توقع | common | 70 | 🎯 |
| `first_win` | Premier Win | First Win | أول فوز | common | 70 | ✅ |
| `first_quiz` | Quiz Débutant | Quiz Starter | أول اختبار | common | 70 | 🧠 |
| `exact_score_master` | Maître du Score | Score Master | سيد النتيجة | rare | 50 | 🎯 |
| `derby_night` | Nuit de Derby | Derby Night | ليلة الديربي | rare | 50 | ⚔️ |
| `hot_streak_5` | Série de 5 | 5 in a Row | سلسلة 5 | rare | 45 | 🔥 |
| `hot_streak_10` | Série de 10 | 10 in a Row | سلسلة 10 | epic | 28 | 🔥 |
| `quiz_brain` | Cerveau Quiz | Quiz Brain | عقل الاختبار | rare | 50 | 🧠 |
| `quiz_regular` | Quiz Régulier | Quiz Regular | منتظم في الاختبارات | rare | 50 | 📚 |
| `top_country_week` | Top Pays Semaine | Country Top Week | الأول في البلد أسبوعياً | epic | 30 | 🥇 |
| `top_league_week` | Top Ligue Semaine | League Top Week | الأول في الدوري أسبوعياً | epic | 30 | 🥇 |
| `top_country_month` | Roi du Mois | Country King | ملك الشهر | legendary | 10 | 👑 |
| `top_country_season` | Légende du Pays | Country Legend | أسطورة البلد | legendary | 10 | 👑 |
| `roi_75` | ROI 75%+ | ROI 75%+ | عائد 75%+ | legendary | 14 | 📈 |
| `marquee_winner` | Grand Soir | Marquee Winner | الليلة الكبرى | epic | 32 | 🌟 |

**EVENT (8 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `signup_og` | OG100 | OG100 | OG100 | common | 70 | 🌟 |
| `founder` | Fondateur | Founder | مؤسس | common | 70 | 🏛️ |
| `founder_plus` | Fondateur Elite | Elite Founder | المؤسس النخبة | legendary | 10 | 🏛️ |
| `season_zero` | Saison Zéro | Season Zero | الموسم صفر | common | 70 | 0️⃣ |
| `wc2026_pioneer` | Pionnier WC2026 | WC2026 Pioneer | رائد كأس العالم 2026 | common | 70 | 🌍 |
| `wc2026_participant` | Participant WC2026 | WC2026 Participant | مشارك في كأس العالم 2026 | seasonal | 20 | 🌍 |
| `wc2026_morocco_win` | Victoire Maroc WC | Morocco WC Win | انتصار المغرب كأس العالم | seasonal | 20 | 🇲🇦 |
| `wc2026_finalist` | Finaliste Prédit | Finalist Caller | توقّع الفينال | seasonal | 20 | 🏆 |

**MONETARY (4 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `premium_holder` | Premium | Premium | بريميوم | rare | 25 | ⭐ |
| `adfree_holder` | Sans Ads | Ad-Free | بدون إعلانات | rare | 35 | 🛡️ |
| `battle_pass_holder` | Pass WC2026 | WC2026 Pass | باس مونديال 2026 | epic | 22 | 🏆 |
| `founding_supporter` | Premier Supporter | Founding Supporter | الداعم الأول | epic | 18 | 💎 |

**NATION_CLUB (4 badges seedés, extensible à 250 pays via SVG flags existants)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `nation_morocco` | Maroc | Morocco | المغرب | common | 60 | 🇲🇦 |
| `nation_algeria` | Algérie | Algeria | الجزائر | common | 60 | 🇩🇿 |
| `nation_tunisia` | Tunisie | Tunisia | تونس | common | 60 | 🇹🇳 |
| `nation_france` | France | France | فرنسا | common | 60 | 🇫🇷 |

**TIPSTER_STAND (4 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `tipster_verified` | Tipster Vérifié | Verified Tipster | مستشار موثق | epic | 30 | ✅ |
| `stand_owner` | Propriétaire de Stand | Stand Owner | صاحب كشك | rare | 40 | 🏟️ |
| `stand_legend` | Légende du Stand | Stand Legend | أسطورة الكشك | legendary | 12 | 👑 |
| `partner_badge` | Partenaire Officiel | Official Partner | شريك رسمي | legendary | 11 | 🤝 |

**SOCIAL (4 badges)**
| code | FR | EN | AR | rarity | prio | emoji |
|---|---|---|---|---|---|---|
| `recruiter_5` | Recruteur x5 | Recruiter x5 | مجنّد x5 | rare | 50 | 🎯 |
| `recruiter_25` | Recruteur x25 | Recruiter x25 | مجنّد x25 | epic | 30 | 🎯 |
| `viral_share_10` | Influenceur | Influencer | مؤثر | rare | 48 | 📣 |
| `referrer_century` | Recruteur x100 | Recruiter x100 | مجنّد x100 | legendary | 13 | 🎯 |

### 2.3 Asset format par badge (38 × 4 = 152 fichiers)

**Pour chaque badge, livrer 4 variants**:

1. **Icon SVG 24×24** — version mini pour rail/chip. Filename: `badge_<code>_24.svg`
2. **Icon SVG 64×64** — version profile/showcase. Filename: `badge_<code>_64.svg`
3. **Hero PNG@3x 512×512** — version unlock celebration. Filename: `badge_<code>_hero.png` (+ @1x @2x)
4. **Lottie unlock anim** — burst+confetti+scale (1.5s). Filename: `badge_<code>_unlock.lottie`

Path: `app/assets/badges/`

### 2.4 Style guide visuel par rarity

| rarity      | bordure                | glow                          | matériau         | accent              |
| ----------- | ---------------------- | ----------------------------- | ---------------- | ------------------- |
| `common`    | translucent white 0.14 | aucun                         | métal mat brossé | gris/code-color     |
| `rare`      | 1px primary 0.34       | `0 0 14px primary 0.35`       | acier poli       | teal                |
| `epic`      | 1px violet `#A78BFA`   | `0 0 18px purple 0.40`        | améthyste        | purple              |
| `legendary` | 1px gold `#F5C518`     | `0 0 24px gold 0.55` (pulse)  | or massif        | gold                |
| `seasonal`  | 1px gold dashed        | `0 0 18px gold 0.30` (subtle) | or saisonnier    | gold + WC2026 motif |

---

## 3. R-COIN (3 variants déjà partiellement codés)

Source: `app/lib/shared/primitives/rivala_coin_icon.dart` (V18 commit `5a82031`). C'est un `CustomPainter` Flutter, donc la majorité du visuel est codé. Mais on a besoin d'**assets supports** pour les écrans store / pack hero.

Variants à générer:

### 3.1 Coin face PNG@3x 1024×1024

Vue 3D iso de la R-coin avec emboss profond, lighting studio, ombre douce. Pour: store hero pack cards, splash, marketing.

- Filename: `coin_hero_face.png`
- Path: `app/assets/coins/`

### 3.2 Coin stack PNG@3x 1024×1024

Pile de 5 R-coins en perspective, varying gold tones, pour les packs starter/popular.

- Filename: `coin_stack_<size>.png` où `<size>` ∈ {`small`, `medium`, `large`, `legend`}
- Path: `app/assets/coins/`

### 3.3 Coin shower particles SVG

24 R-coins miniatures en cascade pour les win celebrations (scale 12-24px).

- Filename: `coin_particle_<1-5>.svg` (5 variants pour rotation aléatoire)
- Path: `app/assets/coins/`

### 3.4 Coin spinning Lottie

R-coin qui tourne sur son axe Y, 1.2s loop, pour le balance chip "live" et les pages wallet.

- Filename: `coin_spin.lottie`
- Path: `app/assets/lottie/`

---

## 4. WHEEL OF RIVALRY (Roue des rivaux)

Source: `supabase/migrations/0037_wheel_system.sql` + `0112_wheel_rebalance_v17.sql` (V17 rebalance). 9 segments.

### 4.1 Segments (probabilités exactes V17)

```
seg_0   42%    25 R-coins
seg_1   22%    50 R-coins
seg_2   15%    XP boost x1
seg_3   10%    Énergie x1
seg_4    5%   100 R-coins
seg_5    2%   250 R-coins
seg_6  1.5%   500 R-coins
seg_7  0.5%  JACKPOT 1000 R-coins
seg_8    2%    10 R-coins (fallback common)
```

### 4.2 Assets wheel (1 SVG modulaire + 4 PNG hero)

#### A. Wheel base SVG 800×800

Disque avec 9 segments alternés (40°+40°+40°+40°+40°+40°+40°+40° = 320° + jackpot 40° = 360° normalisé). Bordure or `#F5C518` 4px, rim noir intérieur. Chaque segment a:

- Couleur unique selon prize_type (coins=gold, xp=teal, energy=cyan, jackpot=red glow)
- Texte Anton 32px centered avec valeur + emoji
- Specular highlight 135° par segment
- Filename: `wheel_base.svg`
- Path: `app/assets/wheel/`

#### B. Wheel needle SVG 80×120

Pointeur en bronze avec ombre portée et liseré or.

- Filename: `wheel_needle.svg`
- Path: `app/assets/wheel/`

#### C. Wheel jackpot reveal Lottie

Animation 3s avec confetti gold + ring expansion + scale text "JACKPOT" Anton 80px + R-coin shower.

- Filename: `wheel_jackpot.lottie`
- Path: `app/assets/lottie/`

#### D. Wheel idle glow Lottie

Aura teal qui pulse sur la roue au repos pour inviter au tap (1.6s loop).

- Filename: `wheel_idle_glow.lottie`
- Path: `app/assets/lottie/`

#### E. Wheel hero PNG@3x 1080×1080

Vue 3D iso de la roue pour banner store / mission card / marketing.

- Filename: `wheel_hero.png`
- Path: `app/assets/wheel/`

---

## 5. PENALTY SHOOTOUT (Tir au but)

Source: `supabase/migrations/0036_shootout_system.sql`. 3 outcomes: `goal`, `save`, `miss`. Reward 75 R-coins par but, 5 free shots/24h, 50 coins par tir paid.

### 5.1 Assets penalty (8 SVG + 3 Lottie + 2 PNG hero)

#### A. Goal post SVG 800×500

Cage de but avec:

- Filet maillé (lignes 0.5px alpha 0.20)
- Poteaux gradient teal `#14E7B8` → blanc highlight
- Ground line bronze
- Soccer ball positionné à 11m, blanc + pentagones noirs
- Filename: `penalty_goalpost.svg`
- Path: `app/assets/penalty/`

#### B. 5 zones SVG (touch targets 160×160 chacune)

5 zones cibles dans la cage: top-left, top-right, center, bottom-left, bottom-right. Chaque zone a un highlight teal au tap.

- Filename: `penalty_zone_<tl|tr|c|bl|br>.svg`
- Path: `app/assets/penalty/`

#### C. Ball trajectory Lottie

Animation balle qui suit une bezier curve depuis le sol jusqu'à la zone tappée, 0.8s.

- Filename: `penalty_ball_trajectory.lottie` (5 variants par zone) → en réalité 1 Lottie paramétrable via `valueDelegate`
- Path: `app/assets/lottie/`

#### D. Goal celebration Lottie

Anim 2s: filet qui se gonfle + onde de choc rouge + texte "BUT" Anton 80px gradient profit `#18C866` + confetti. Reuse la pattern v13 `Confetti`.

- Filename: `penalty_goal.lottie`
- Path: `app/assets/lottie/`

#### E. Save Lottie

Anim 1.5s: gardien dive + main capture + texte "ARRÊT" Anton 80px gradient `#FF4757`. À designer en dessins simples Lucide-style ou full SVG.

- Filename: `penalty_save.lottie`
- Path: `app/assets/lottie/`

#### F. Miss Lottie

Anim 1.5s: balle qui sort du cadre + texte "RATÉ" Anton 80px gris foregroundDim. Particle puff de ratage.

- Filename: `penalty_miss.lottie`
- Path: `app/assets/lottie/`

#### G. Goalkeeper SVG 240×320

Gardien stylisé en jersey teal jerseyTealHi/Mid/Lo (déjà dans tokens v18), peau `skinTone`, cheveux `hairBlack`. Position idle, anim plonge via Lottie.

- Filename: `penalty_keeper_idle.svg`
- Filename: `penalty_keeper_dive_<l|r|c>.svg`
- Path: `app/assets/penalty/`

#### H. Hero PNG@3x 1080×720

Vue stade nocturne + cage + balle position 11m, pour banner store / home mini-game card.

- Filename: `penalty_hero.png`
- Path: `app/assets/penalty/`

---

## 6. SCRATCH CARD (Carte à gratter)

Source: `supabase/migrations/0072_scratch_cards.sql`. 5 tiers: `zero`, `small`, `medium`, `large`, `jackpot`. Free toutes les 4h.

### 6.1 Assets scratch (5 SVG + 2 Shader + 2 PNG hero + 1 Lottie)

#### A. Card frame SVG 320×480

Carte avec:

- Bordure or `#F5C518` 3px avec coins arrondis 24px
- Background dark `#050E12` avec specular 135°
- Header "CARTE À GRATTER" Anton 24px centered top
- 9 cases révélables 3×3 grid (chaque case 80×80)
- Footer "Gratte 3 symboles identiques" Inter 11px
- Filename: `scratch_card_frame.svg`
- Path: `app/assets/scratch/`

#### B. Foil holographic shader SkSL

Couche superposée gradient holographique iridescent `foilTeal` `foilCyan` `foilViolet` (déjà tokens v18) qui se gratte au touch. Implémentation:

- SkSL fragment shader qui génère un noise + interference colorée
- Filename: `scratch_foil.frag` (Flutter shader)
- Path: `app/assets/shaders/`

#### C. Symbols SVG (5 reveals possibles per card position)

- `scratch_symbol_coin.svg` — R-coin gold
- `scratch_symbol_lemon.svg` — citron jaune (faux gain, common)
- `scratch_symbol_diamond.svg` — diamant blanc (rare)
- `scratch_symbol_seven.svg` — chiffre 7 Anton red glow (epic)
- `scratch_symbol_jackpot.svg` — étoile gold avec halo (legendary)
- Path: `app/assets/scratch/`

#### D. Hero PNG@3x 1080×1080

Carte étalée à 15° avec foil partial scratch + symbols révélés. Pour: store banner, mission card.

- Filename: `scratch_hero.png`
- Path: `app/assets/scratch/`

#### E. Win celebration Lottie

3 symbols match: ring around symbols + scale + confetti gold + texte "+{coins}" Anton 64px.

- Filename: `scratch_win.lottie`
- Path: `app/assets/lottie/`

---

## 7. COIN PACKS (5 SKUs IAP de base + 2 spéciaux)

Source: `supabase/migrations/0017_seed_feature_flags.sql` ligne 33-37 + `0071_wc2026_special_packs.sql` + `0114_premium_weekly_tier.sql`.

### 7.1 Catalogue 7 packs

| sku                    | label EN    | label FR    | label AR             | coins | bonus       | price USD | tier visual          |
| ---------------------- | ----------- | ----------- | -------------------- | ----- | ----------- | --------- | -------------------- |
| `rivala.coins.starter` | Starter     | Starter     | البداية              | 100   | 0           | $0.99     | bronze               |
| `rivala.coins.popular` | Popular     | Populaire   | الأكثر شعبية         | 500   | +50 (10%)   | $4.99     | silver               |
| `rivala.coins.fan`     | Fan         | Fan         | المعجب               | 1200  | +200 (16%)  | $9.99     | silver+              |
| `rivala.coins.pro`     | Pro         | Pro         | المحترف              | 3000  | +700 (23%)  | $19.99    | gold                 |
| `rivala.coins.legend`  | Legend      | Légende     | الأسطورة             | 8000  | +2500 (31%) | $49.99    | legend (gold + glow) |
| `rivala_wc2026`        | WC2026 Pack | Pack CM2026 | باقة كأس العالم 2026 | 5000  | TBD         | $7.99     | seasonal red+gold    |
| `rivala_season_pass`   | Season Pass | Pass Saison | تذكرة الموسم         | 15000 | TBD         | $14.99    | seasonal teal+gold   |

### 7.2 Assets pack (7 packs × 3 = 21 fichiers)

Pour chaque pack:

#### A. Pack hero PNG@3x 720×900

Carte 3D iso avec:

- **starter** (bronze): coins éparpillés en pile basse, lighting chaleureux
- **popular** (silver): coins moyenne pile, ribbon "+10%"
- **fan** (silver+): coins haute pile, ribbon "+16%", glow subtle
- **pro** (gold): coins en cascade, ribbon "+23%", gold glow
- **legend** (legend): coins explosion 3D, ribbon "+31%", aurora background, sparkles
- **wc2026**: coins + ballon WC2026 + drapeau Maroc subtle, gold ribbon "ÉDITION LIMITÉE"
- **season_pass**: coins + symbole saison + teal aurora, ribbon "PASS SAISON"

Filename: `pack_<sku-suffix>.png`
Path: `app/assets/packs/`

#### B. Pack badge ribbon SVG 200×64

Bandeau "+10%" / "+16%" / "+23%" / "+31%" / "ÉDITION LIMITÉE" / "PASS SAISON" en gradient or.

- Filename: `pack_ribbon_<bonus>.svg`
- Path: `app/assets/packs/`

#### C. Pack purchase celebration Lottie

Anim 2s: pack qui s'ouvre + R-coins shower scale + texte "+{coins} R-COINS" Anton 64px gold.

- Filename: `pack_purchase_<sku-suffix>.lottie`
- Path: `app/assets/lottie/`

---

## 8. BATTLE PASS WC2026

Source: `supabase/migrations/0106_wc2026_battle_pass.sql`. 60 tiers premium, 8 tiers free milestones (5, 10, 20, 30, 40, 50, 55, 60). $9.99 IAP `rivala.pass.wc2026`. Window 10 juin → 19 juillet 2026.

### 8.1 Assets battle pass (8 SVG + 3 PNG hero + 2 Lottie)

#### A. Pass hero PNG@3x 1080×1350

Banner: stade vue aérienne nuit + Pass card 3D + drapeau Maroc 🇲🇦 + ballon WC2026 + texte "BATTLE PASS WC2026" Anton 64px gold gradient.

- Filename: `bp_wc2026_hero.png`
- Path: `app/assets/battle_pass/`

#### B. Tier cards SVG (4 variants: free, premium, milestone, legendary)

Chaque tier card dans le tracker affiche un visual selon le track:

- `bp_tier_free.svg` 200×280: card gris translucide, label "GRATUIT", coin icon
- `bp_tier_premium.svg` 200×280: card or, label "PREMIUM", coin icon + sparkles
- `bp_tier_milestone.svg` 200×280: card with gold ribbon, label "PALIER", trophy icon
- `bp_tier_legendary.svg` 200×280: card with red+gold gradient, label "LÉGENDAIRE TIER 60", crown icon
- Path: `app/assets/battle_pass/`

#### C. Cosmetic packs (3 paliers à 10/25/40)

Source: `0106_wc2026_battle_pass.sql` ligne 142 `wc2026_avatar_pack_<1-3>`.

- `bp_cosmetic_pack_1.png` 720×900 — pack avatars Maroc-thème: jersey, drapeau, casquette
- `bp_cosmetic_pack_2.png` 720×900 — pack frames stade nocturne, particle aurora
- `bp_cosmetic_pack_3.png` 720×900 — pack legendary "wc2026_legendary": diamond + gold + WC trophy
- Path: `app/assets/battle_pass/`

#### D. Champion of Champions tier 60 hero

Source: `0106_wc2026_battle_pass.sql` ligne 139, badge `wc2026_champion_of_champions`.

- `bp_tier60_champion.png` 1080×1080 — trophée WC2026 + couronne or + flammes rouges + halo gold radial
- Path: `app/assets/battle_pass/`

#### E. Pass tier-up Lottie

Anim 2s: tier card qui flip avec scale + sparkles + texte "PALIER {n} DÉBLOQUÉ" Anton 48px.

- Filename: `bp_tier_unlock.lottie`
- Path: `app/assets/lottie/`

#### F. Champion finale Lottie

Anim 4s: trophée 3D rotation + confetti gold + ring expansion red + texte "CHAMPION OF CHAMPIONS" Anton 64px.

- Filename: `bp_champion_finale.lottie`
- Path: `app/assets/lottie/`

---

## 9. STORE BOOSTERS & CUSTOMIZATION

Source: `supabase/migrations/0028_store_revamp_logic.sql`. 4 items seedés.

### 9.1 Items

| code          | item_type     | label EN        | FR               | description                                | price | metadata          |
| ------------- | ------------- | --------------- | ---------------- | ------------------------------------------ | ----- | ----------------- |
| `booster_125` | booster       | 1.25x Booster   | Booster x1.25    | Augmente tes gains de 25% sur un pronostic | 100   | multiplier 1.25   |
| `booster_150` | booster       | 1.50x Booster   | Booster x1.50    | +50% sur un pronostic                      | 250   | multiplier 1.50   |
| `booster_200` | booster       | Double Win x2.0 | Double Gain x2.0 | Double tes gains                           | 600   | multiplier 2.00   |
| `ring_gold`   | customization | Golden Ring     | Cercle Doré      | Cercle permanent autour avatar             | 2000  | hex_color #FFD700 |

### 9.2 Assets store items

#### A. Booster icons SVG (3 boosters × 2 sizes = 6 fichiers)

Multiplicateur en chiffres Anton 32px sur badge teal halo:

- `store_booster_125.svg` (24×24 + 96×96)
- `store_booster_150.svg`
- `store_booster_200.svg` (legendary, gold halo)
- Path: `app/assets/store/`

#### B. Ring gold SVG 200×200

Anneau or massif avec specular highlight + lustre. Pour preview avatar.

- Filename: `store_ring_gold.svg`
- Path: `app/assets/store/`

#### C. Booster activation Lottie

Anim 1.5s: badge multiplicateur scale + halo expand + texte "x1.50 ACTIVÉ" Anton 48px teal.

- Filename: `store_booster_activate.lottie`
- Path: `app/assets/lottie/`

---

## 10. STAND SLOTS (Espaces sponsorisés)

Source: `supabase/migrations/0016_seed_stand_slots.sql`. 30 slots seedés. Les slots sont **vendus** aux tipsters/partenaires donc le visuel des "espaces vides" doit être propre.

### 10.1 Slots majeurs (focus visuel)

- `homepage_hero` — bannière Accueil top, $29-499/30j (1 actif)
- `homepage_tipster_1/2/3` — section tipsters Accueil (3 simultanés)
- `chat_room_pin_fr/ar/en` — pin haut de salon General langue
- `chat_room_pin_country_<MA|DZ|TN|FR>` — pin pays
- `chat_match_pin` — pin pendant match live
- `league_banner_<botola|premier_league>` — bannière page ligue
- `profile_suggested_1/2/3` — suggéré profils similaires

### 10.2 Assets stand slots

#### A. Empty state placeholders (par slot type)

- `stand_empty_hero.svg` 1080×360 — "Réserve cet espace" Anton 24px + CTA pill teal "BOOK"
- `stand_empty_tipster.svg` 360×120 — placeholder section tipster
- `stand_empty_pin.svg` 800×80 — placeholder pin chat
- `stand_empty_match.svg` 800×120 — placeholder pin match
- Path: `app/assets/stands/`

#### B. Stand card glass tile (composé en Flutter, pas un fichier)

Le `StandHeroBanner` widget existant doit être restylé en `GlassTile.gold` pour les sponsored stands. Pas d'asset séparé, juste vérifier le widget en Phase C.

#### C. "SPONSORED" ribbon SVG 120×32

Bandeau "SPONSORED" / "SPONSORISÉ" / "إعلان" amber `#D7972F` avec liseré.

- Filename: `stand_sponsored_<fr|en|ar>.svg`
- Path: `app/assets/stands/`

---

## 11. LEAGUES & TEAMS

Source: `supabase/migrations/0013_seed_leagues.sql`. 30 ligues seedées.

### 11.1 Ligues prioritaires (logos à scraper API-Football v3)

1. World Cup 2026 (id 1)
2. Botola Pro 🇲🇦
3. Ligue 1 🇫🇷
4. Premier League 🏴󠁧󠁢󠁥󠁮󠁧󠁿
5. La Liga 🇪🇸
6. Serie A 🇮🇹
7. Bundesliga 🇩🇪
8. Champions League
9. Europa League
10. CAF Champions League

### 11.2 Assets leagues

**N'avoir pas à les générer** — récupérer via API-Football v3 (`league.logo` URL) au runtime + cache via `cached_network_image`. Mais besoin d'un fallback:

#### A. League logo placeholder SVG 80×80

SVG ballon de foot stylisé sur fond surface3, à afficher si l'API ne renvoie pas de logo.

- Filename: `league_placeholder.svg`
- Path: `app/assets/leagues/`

#### B. League badge SVG 200×80 (par ligue prioritaire)

Card glass tile avec texte ligue Anton 18px + flag pays. Pour les chat rooms `league_botola`, etc.

- Filename: `league_badge_<botola|ligue1|premier_league|...>.svg`
- Path: `app/assets/leagues/`

---

## 12. COUNTRY FLAGS — déjà bundlés

`app/assets/flags/svg/` contient **250 drapeaux SVG** (collection complète ISO 3166-1 alpha-2 + variants `gb-eng/sct/wls/nir`). **Ne rien régénérer** — utiliser ce qui existe.

Verification: les 9 pays seedés en chat (`MA, DZ, TN, FR, EG, SA, CI, SN, CM`) ont tous leur SVG dans `flags/svg/{ma,dz,tn,fr,eg,sa,ci,sn,cm}.svg`. ✅

---

## 13. ONBOARDING FLOW

Source: `app/lib/features/onboarding/` + `0017_seed_feature_flags.sql`. 4 étapes principales.

### 13.1 Hero illustrations onboarding (4 illustrations)

| screen | titre            | sous-titre                                               | concept visuel                                                                |
| ------ | ---------------- | -------------------------------------------------------- | ----------------------------------------------------------------------------- |
| 1      | Vis la rivalité  | Chaque match, une bataille pour le prestige              | Stade nocturne vue aérienne, 2 équipes face-to-face, foule en silhouette néon |
| 2      | Prédis et grimpe | Lock-in tes picks, gagne des coins, monte les divisions  | 7 ribbons divisions empilées + main qui pose un pick lock                     |
| 3      | Joue et gagne    | Roulette, penalty, scratch — tente ta chance chaque jour | Trio mini-games en arc + R-coin shower                                        |
| 4      | Rejoins l'arène  | Compte créé en 10 secondes. Coins virtuels uniquement    | Logo R + ball + glow teal + tagline                                           |

#### A. PNG@3x 1080×1080 par étape

- `onb_hero_1_rivalry.png`
- `onb_hero_2_predict.png`
- `onb_hero_3_play.png`
- `onb_hero_4_arena.png`
- Path: `app/assets/onboarding/`

#### B. Lottie animation per screen (loop 3-4s)

- `onb_anim_1_rivalry.lottie`
- `onb_anim_2_predict.lottie`
- `onb_anim_3_play.lottie`
- `onb_anim_4_arena.lottie`
- Path: `app/assets/lottie/`

---

## 14. SPLASH SCREEN

Source: `app/lib/features/onboarding/presentation/screens/arena_splash_screen.dart`. Tagline lockée.

### 14.1 Assets splash (3 variants)

#### A. Splash native iOS LaunchImage

PNG@3x 1290×2796 avec logo R + ball centered, background `splashRadial #071A22` radial fade vers `#050E12`. Tagline absent (le widget Flutter le rajoute).

- Filename: `LaunchImage.png` + `LaunchImage@2x.png` + `LaunchImage@3x.png`
- Path: `app/ios/Runner/Assets.xcassets/LaunchImage.imageset/`

#### B. Splash native Android

- Filename: `launch_background.xml` (déjà présent, vérifier qu'il pointe sur `splash_logo.png`)
- `splash_logo.png` 512×512 + @2x @3x
- Path: `app/android/app/src/main/res/drawable/`

#### C. Logo wordmark animation Lottie

Anim 2.5s: logo R fade-in + ball roll-in + wordmark RIVALA italic Anton sweep + glow teal.

- Filename: `splash_wordmark.lottie`
- Path: `app/assets/lottie/`

---

## 15. APP ICON

Source: `app/assets/icon/icon_1024.png`. Existe en 1024 pour `flutter_launcher_icons`. À retravailler en 2026 grade.

### 15.1 Concept v18

Logo R géométrique + ball top-right, gradient teal-cyan, fond `#050E12` plein avec subtle stadium aurora. Coins arrondis 22.5% Apple-style.

#### A. iOS app icon

- `icon_1024.png` (master) — 1024×1024 PNG, **pas de transparency** (Apple req)
- Variants auto-générés par `flutter_launcher_icons`: 20pt, 29pt, 40pt, 60pt, 76pt, 83.5pt × @1x @2x @3x
- Path: `app/assets/icon/`

#### B. Android adaptive icon

- `icon_foreground.png` 432×432 (avec safe zone center 264×264)
- `icon_background.png` 432×432 (couleur unie `#050E12`) ou `icon_background_color.xml`
- `icon_monochrome.png` 432×432 (Android 13+ themed icons)
- Path: `app/assets/icon/`

#### C. Notification icon Android

PNG mono 96×96 silhouette R seul (Android requiert un mono pour la status bar).

- Filename: `notification_icon.png`
- Path: `app/android/app/src/main/res/drawable-xxxhdpi/`

---

## 16. NOTIFICATIONS — push card visuals

Source: `supabase/migrations/0113_reactivation_push_cron.sql` (V17 reactivation), `0017_seed_feature_flags.sql` (notif templates).

### 16.1 Notification icon set (par catégorie)

8 catégories de notifications mappées sur le `type` du model `Notification`:

| type               | icon SVG     | accent color    |
| ------------------ | ------------ | --------------- |
| `match_start`      | ball-rolling | accent #1FD5FF  |
| `pick_won`         | trophy       | profit #18C866  |
| `pick_lost`        | broken-heart | loss #E0455B    |
| `tipster_follow`   | user-plus    | gold #D4AF37    |
| `streak_milestone` | flame        | amber #D7972F   |
| `division_up`      | crown        | division color  |
| `reward_available` | gift         | gold #F5C518    |
| `chat_mention`     | at-sign      | primary #14E7B8 |

Filenames: `notif_<type>.svg`, path `app/assets/notifications/`.

---

## 17. EMPTY STATES & ERROR STATES

Source: `app/lib/shared/widgets/empty_state_widget.dart`, `error_state_widget.dart`. Aujourd'hui ils utilisent `Icons.sports_soccer_rounded` Material — à remplacer par illustrations custom.

### 17.1 Assets empty states (8 cas)

| screen              | message                     | illustration concept                  |
| ------------------- | --------------------------- | ------------------------------------- |
| home no matches     | "Pas de matchs aujourd'hui" | Stade vide vue aérienne nocturne      |
| chat no rooms       | "Aucun salon actif"         | Bench de stade vide                   |
| tipsters no follows | "Suis ton premier tipster"  | Silhouette + flèche cycle             |
| wallet no tx        | "Aucune transaction"        | R-coin déposée sur fond + flèche down |
| missions all done   | "Tout terminé !"            | Trophée + confetti subtle             |
| leaderboard empty   | "Sois le premier"           | Podium vide + spotlight               |
| store empty         | "Bientôt disponible"        | Coffre fermé                          |
| search no results   | "Aucun résultat"            | Loupe + ?                             |

PNG@3x 720×720 par cas, fond surface2 + illustration teal monochrome.

- Filename: `empty_<context>.png`
- Path: `app/assets/empty_states/`

### 17.2 Error states (3 cas)

| context           | message                  | illustration                 |
| ----------------- | ------------------------ | ---------------------------- |
| network down      | "Pas de connexion"       | Câble débranché + WiFi cassé |
| server error      | "Quelque chose a planté" | Bug dans engrenage           |
| permission denied | "Accès refusé"           | Cadenas teal                 |

PNG@3x 720×720 par cas.

- Filename: `error_<context>.png`
- Path: `app/assets/error_states/`

---

## 18. SOUNDS (Already bundled — `app/assets/sounds/`)

Vérifier que ces sons existent et sont cohérents. Sinon, à générer (8-bit ou Foley léger):

| event             | filename             | duration            |
| ----------------- | -------------------- | ------------------- |
| Pick lock confirm | `pick_lock.wav`      | 0.4s                |
| Pick won          | `pick_won.wav`       | 1.2s + applause     |
| Pick lost         | `pick_lost.wav`      | 0.6s                |
| Wheel spin        | `wheel_spin.wav`     | 3s loop             |
| Wheel jackpot     | `wheel_jackpot.wav`  | 2s celebrate        |
| Penalty kick      | `penalty_kick.wav`   | 0.3s                |
| Penalty goal      | `penalty_goal.wav`   | 1s + roar           |
| Penalty save      | `penalty_save.wav`   | 0.6s                |
| Scratch reveal    | `scratch_reveal.wav` | 0.5s                |
| Coin drop         | `coin_drop.wav`      | 0.3s                |
| Streak +1         | `streak_up.wav`      | 0.4s                |
| Notification      | `notif.wav`          | 0.5s                |
| Division up       | `division_up.wav`    | 1.5s ascending tone |

---

## 19. SOCIAL SHARE CARDS (OG / WhatsApp / Twitter)

Source: déjà partiellement traité dans `arena_share_sheet.dart`. Generated dynamiquement.

### 19.1 Templates à dessiner

1. **Pick won card** 1200×630 — score match + pick + R-coins gagnés + branding RIVALA
2. **Tipster profile card** 1200×630 — avatar + division + stats + RIVALA
3. **Leaderboard top1 card** 1200×630 — avatar + rank #1 + country + RIVALA
4. **Battle pass progress** 1200×630 — pass + tier number + RIVALA

Format: SVG templates Flutter avec `RepaintBoundary` exporté en PNG via `boundary.toImage()`.

---

## 20. RÉSUMÉ COMPTABLE

### Assets à générer (tous formats confondus)

| Catégorie                        | SVG     | PNG@3x | Lottie | Shader | Total               |
| -------------------------------- | ------- | ------ | ------ | ------ | ------------------- |
| Divisions (7 rangs × 5 variants) | 14 + 7  | 7      | 7      | 0      | **35**              |
| Badges (38 × 4 variants)         | 76      | 38     | 38     | 0      | **152**             |
| R-coin                           | 5       | 5      | 1      | 0      | **11**              |
| Wheel                            | 2       | 1      | 2      | 0      | **5**               |
| Penalty                          | 8 + 5   | 1      | 4      | 0      | **18**              |
| Scratch                          | 5       | 1      | 1      | 1      | **8**               |
| Coin packs (7 × 3)               | 7       | 7      | 7      | 0      | **21**              |
| Battle pass                      | 4       | 4      | 2      | 0      | **10**              |
| Store boosters                   | 6       | 0      | 1      | 0      | **7**               |
| Stand slots                      | 4 + 3   | 0      | 0      | 0      | **7**               |
| Leagues                          | 1 + 10  | 0      | 0      | 0      | **11**              |
| Onboarding                       | 0       | 4      | 4      | 0      | **8**               |
| Splash                           | 0       | 4      | 1      | 0      | **5**               |
| App icon                         | 0       | 5      | 0      | 0      | **5**               |
| Notifications (8 types)          | 8       | 0      | 0      | 0      | **8**               |
| Empty states (8)                 | 0       | 8      | 0      | 0      | **8**               |
| Error states (3)                 | 0       | 3      | 0      | 0      | **3**               |
| Sounds (13)                      | —       | —      | —      | —      | **13** wav          |
| Social share (4 templates)       | 4       | 0      | 0      | 0      | **4**               |
| **TOTAL**                        | **170** | **88** | **68** | **1**  | **339** + 13 sounds |

### Estimation effort

- Si Claude Design (vous) génère SVG en pur code (CustomPainter Flutter): 1-2j pour tout le SVG (l'essentiel)
- Lotties: 3-4j si vous concevez chaque animation; 1j si on récupère des assets opensource (Lottie Files marketplace) puis recoloration tokens v18
- PNG@3x: 2-3j pour les hero illustrations (Midjourney + retouche manuelle Photoshop)
- Sound: 1j (Foley pack royalty-free + remix Audacity)

**Total réaliste: 8-10j d'asset generation**.

### Priorité absolue (App Store ready 10 juin)

P0 (critique sans quoi rejet App Store):

- App icon 1024 + adaptive Android
- Splash screen native
- Empty states home/wallet/missions
- Coin packs hero (5 packs base)
- Wheel + Penalty + Scratch hero (3 mini-games)

P1 (différenciation premium):

- 38 badges × 4 variants
- 7 divisions × 5 variants
- Battle pass hero + tier 60 finale
- Onboarding 4 illustrations + Lottie
- 8 notif icons

P2 (polish post-launch):

- Sound pack complet
- Empty state full pack
- Social share templates
- League badges custom

---

## 21. Source DB exacte (pour vérif Claude Design)

```bash
# Tous les codes badges
SELECT code, name_fr, name_en, name_ar, rarity, category, display_priority, icon_emoji
  FROM badges WHERE is_active = true ORDER BY display_priority;

# Tous les divisions
SELECT enum_range(NULL::division_tier);
# → {rookie,starter,captain,ultra,elite,legend,icon}

# Tous les coin packs
SELECT sku, coins, bonus_coins, price_usd, label_fr, label_en, label_ar FROM coin_packs ORDER BY sort_order;

# Tous les store items
SELECT code, item_type, name_fr, name_en, price_coins FROM store_items ORDER BY sort_order;

# Wheel segments V17
SELECT value FROM feature_flags WHERE key = 'wheel_probability_table';

# Battle pass tiers
SELECT tier_number, xp_required, free_reward, premium_reward FROM battle_pass_tiers
  WHERE pass_id = (SELECT id FROM battle_passes WHERE code = 'wc2026') ORDER BY tier_number;
```

---

**Date doc**: 22 mai 2026
**Référence master prompt**: `docs/CLAUDE_DESIGN_MASTER_PROMPT.md`
**Référence audit UI**: `docs/RIVALA_v18_UI_AUDIT_CTO.md`
**HEAD repo au moment du brief**: après commit de ce document
