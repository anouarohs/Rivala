# Rivala — État de l'Arène (S118)

> **Rapport CTO de fin de sprint S118** — audit stack complet, timeline S100→S118, roadmap M1-M3, Claude Design v2→v4, inventaire des 121 docs.
>
> Produit par 6 agents en parallèle (~684k tokens), synthèse main-thread. HEAD = `9f00725` — 797 commits, 162 migrations, 27 Edge Functions, 331 fichiers Dart, 343 tests verts.

## Table des matières

1. [Pitch — ce qu'est Rivala aujourd'hui](#1--pitch--ce-quest-rivala-aujourdhui)
2. [Audit stack technique](#2--audit-stack-technique)
3. [Timeline S100 → S118 (les 60 derniers commits)](#3--timeline-s100--s118-les-60-derniers-commits)
4. [Claude Design v2 → v3 → v3.5 → v4](#4--claude-design-v2--v3--v35--v4)
5. [Roadmap — M+2sem, M+6sem, pré-launch](#5--roadmap--m2sem-m6sem-pré-launch)
6. [Inventaire des 121 docs — classification](#6--inventaire-des-121-docs--classification)

---

## 1 · Pitch — ce qu'est Rivala aujourd'hui

### En un paragraphe

Rivala est une super-app mobile-first de pronostics football gamifiee et sociale pour la meno MENA + Francophone (18+, halal-friendly, virtual-coins, ZERO cash-out — Apple 5.3.4 clean). Positionnement verrouille dans docs/rivala_master_blueprint.md:11-14 : "Le reseau social ou les fans de foot se mesurent" — hybride FotMob (data) x Discord (social) x FIFA Ultimate Team (progression/statut), baseline "Enter the Arena", devise "L'ego > l'argent, le statut > les gains, la preuve > la promesse". La these S89 (docs/RIVALA_S89_COMPETITIVE_POSITIONING_SKILLS.md:10-12) : Rivala fusionne 4 moteurs de retention prouves — social gaming (Hamster Kombat), social football (Prodefy), tipster economy (BetMines), node mining (Pi Network) — dans une seule boucle native foot. Aucun concurrent ne fait les 4. Le launch a slippe post-WC2026 vers septembre 2026 (CLAUDE.md:11, docs/RIVALA_S117B_ADDENDUM.md:5-8) : positionnement EVERGREEN, aucun hook WC2026 sur les surfaces utilisateur, gel Apple/Google/Supabase-prod tant que le local n'est pas 100% vert. Stack : Flutter 3.41 (app/ — 331 fichiers Dart, 19 features, 64 fichiers de test, suite 343/343 verte) + Supabase Postgres 15 (162 migrations, 29 Edge Functions Deno, RLS partout, Realtime) + Next.js web companion (web/). Tokenomics : chaque coin gagne est SHA-256 hash-chaine dans mining_blocks (base future d'airdrop $RIV — jamais vendu, jamais dit "crypto" in-app — docs/RIVALA_S117B_ADDENDUM.md:19-25, migrations 0115/0143/0151).

### Les 4 piliers

Les 4 piliers viennent de CLAUDE.md:16-21 et docs/rivala_master_blueprint.md :

1. **PREDICTION + TIPSTER + LEADERBOARD (le SKILL CORE, sacre + ad-free — CLAUDE.md doctrine)** — Live scores API-Football (1000+ ligues, blueprint sect.3.A), picks 1X2/score exact/buteur/BTTS en coins virtuels, marketplace tipster avec track-record public immuable ("la preuve > la promesse"), rank via points de picks regles seulement (formule migration 0017, x0.7 anti-herd). Rang = INACHETABLE et jamais ad-gated (LAW S91). Les tipsters vendent des STANDS (B2B, USD initialement, migres vers Gems suite au blocage Stripe-Maroc — docs/RIVALA_S117B_ADDENDUM.md:71-76).

2. **COIN FARMING (la boucle dopamine, VR 70% / VI 20% / FR 10% — HOOK_MODEL_RIVALA.md:95-107)** — POWER mining 3-slots x 8h (Pi-like, docs/RIVALA_S89:22), Rival Wheel (1/jour), Penalty Shootout, Scratch card holographique, Quiz IQ, Daily login escalator, Derby Combo (Hamster-cipher steal, docs/RIVALA_S89:35-36). Tout crediting passe par credit_coins (single faucet), tout ecrit auto un mining_block hash-chaine. Halving vivant : v_reward = GREATEST(1, base x mult / power(2, epoch)) (0115:419-421).

3. **SOCIAL (rooms + tribu + identite)** — Chatrooms auto-generees par match/ligue/pays/continent avec moderation IA (moderate-message EF), goal celebration overlays, Country War, Global Arena HUD (activite mondiale live), badges + divisions Rookie->Icon (7 tiers, materiau evolutif — la matiere est le rang, doctrine FUT S100 sect.5). Chat = seul endroit ou les emojis sont autorises (BRAND.md:187).

4. **MONETISATION (le moteur de revenus scalable — CLAUDE.md:19-21 + docs/RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md)** — 3 axes : (a) rewarded ADS opt-in (cap 3/jour, 50c/vue depuis S91 recalibration = +50% d'impressions vs old), (b) IAP = premium x1.5 mensuel/annuel + cosmetiques + WC pass + coin packs (docs/PRICING_MATRIX.md), (c) STANDS tipster B2B (~70% du revenu vise). Doctrine LAW S91 : on GAGNE par le skill (gratuit + egalitaire), on ACHETE l'expression (cosmetiques/premium) — JAMAIS le power ni le rang. Post-S117-B, ajout d'une hard-currency Gems payable IAP uniquement (flag gems_enabled, P1) qui revive les stands sans Stripe.

### Stack en une ligne

Flutter 3.41 (Riverpod 2 + go_router StatefulShellRoute 5 tabs + easy_localization fr/en/ar-RTL + fpdart Either + flutter_svg + flutter_animate) sur Supabase Postgres 15 (162 migrations RLS partout + 29 Edge Functions Deno + Realtime WebSockets) + Next.js web companion + Firebase FCM push, avec API-Football pour 1000+ ligues et test-suite 343 verte gatee par 4 non-negociables (flutter analyze 0/0, tests verts via junction C:\RivalaNoSpace, i18n parity 3 langues, migrations append-only).

### Signature moments

8 moments visuels signature du kit S100+ (le "pas generique" — docs/RIVALA_S100_SIGNATURE_KIT.md) :

1. **Floodlight Material** (app/lib/shared/widgets/arena_scaffold.dart:1-50 + web globals.css) — LA surface maison : anchor #050E12 + aurora teal/cyan/gold radiaux 24s + grain 4-6% (assets/textures/grain_128.png) + carte glass + bordure gradient 1px teal->cyan->transparent->blanc a 135deg. Shippe sur les 32 ecrans app + site-wide web. La signature.

2. **Cloth Warp shader** (app/lib/shared/primitives/cloth_warp_bg.dart) — GPU FragmentProgram (shaders/cloth_warp.frag) : etoffe tissee qui respire derriere le hero match, teintee aux couleurs des 2 clubs (Arena Wash). Le geste Apple Sports. Fallback triple-degradation prudent (commit 453dcc4 v18.3.46 "FLAGSHIP cloth-warp shader").

3. **LED Matrix Text** (app/lib/shared/primitives/led_matrix_text.dart:1-30) — panneau d'arene 5x7 dots par glyphe pour countdowns POWER, minute live, momentum. CustomPaint pur, RepaintBoundary, dots ON glow + dots OFF a 7% alpha. Ride Fontfabric "Digital Narrative" 2026 (commit 97e6af0 v18.3.44).

4. **Coin Odometer + R-Coin frappe** (coin_odometer.dart:1-30 + rivala_coin_icon.dart:1-40) — le "number go up" : roule de PREVIOUS->NEW en 550ms cubic-bezier(.2,.8,.2,1), en Archivo condensed-heavy (Scoreboard Numerals wght 750/wdth 75/tabular figures), avec glow bloom + light haptic UNIQUEMENT sur augmentation. La piece elle-meme est un CustomPainter (rim deep gold #5C3F0A, body radial #FFE36A->#F5C518->#A0801A, R embosse Anton) — S106/S107, plus jamais un disque plat.

5. **The Minted Stub** (app/lib/shared/primitives/minted_stub.dart:1-30) — l'asset le plus ownable : chaque coin gagne s'affiche comme un ticket perfore (bord crante CustomClipper) qui porte le VRAI prefixe SHA-256 du mining_blocks row en strip code-barres. "La chaine n'oublie rien". FotMob n'a pas d'economie, les cryptos SIMULENT la provenance ; la notre est cryptographiquement reelle. Surfaces : pick confirm, wallet, mining celebration (commit 24d47ff v18.3.43).

6. **Evolving Division Materials** (app/lib/shared/identity/division_material.dart:1-40) — renderer parametrique 7 tiers : Rookie graphite mat -> Starter -> Captain -> Ultra (SEULE exception purple #7C3AED autorisee, doctrine) -> Elite gold brosse -> Legend crimson -> Icon black+gold. metallic + shimmer sweep + glow reserves aux top tiers. La matiere COMMUNIQUE le rang (lecon G+D "exclusivite par la retenue"). Applique partout ou une division s'affiche (commit 8469ad3 v18.3.44).

7. **Hologrid backdrop** (app/lib/shared/primitives/hologrid_backdrop.dart, S118 v4) — sol teal en perspective avec horizon lumineux (assets/fx/hologrid.svg 780x300), toujours ancre bas, sous le contenu, jamais derriere du texte. Se blend dans le Floodlight stack sans darkener 2e. Le dernier gain visuel Claude Design v4 (commit 0c927b7 S118).

8. **Liquid Glass Tile** (app/lib/shared/primitives/liquid_glass_tile.dart:1-30) — iOS 26 grammar + tuile stat v11 : verre frotte translucide avec edge-light teal glow depuis le bas. Blur bake (jamais anime). Utilise pour stat tiles, AI-analyst cards, sheets (commit 30c3dfd S112).

Bonus non listes : ArenaCard (glass premium avec _FloodlightBorderPainter), GlobalArenaHud (ticker activite mondiale temps reel), MiningHero (bouton mining sur le home S114/S116), PulseRipple (feedback social live), Speed Slant -8deg pour tout ce qui bouge (LiveBadge, chips "EN DIRECT").

### Ce qui nous différencie

5 differenciateurs vs FotMob/Sofascore/OneFootball et vs marches predictifs (Polymarket/Kalshi) :

1. **Le FUSION MOAT (docs/RIVALA_S89:10-12, :84-86)** — Personne ne combine social-gaming (habit quotidien Hamster) + social-football (tribu live Prodefy) + tipster-economy (copy-pick BetMines) + node-mining (compound-by-network Pi). Les 4 arms sont unifies par la SPINE mining_blocks (chaque action ecrit un bloc) — deja shipped (auto-mine trigger v18.2.6). Aucun concurrent n'occupe le centre.

2. **Tokenomics REELLE, pas simulee** — Chaque coin gagne est SHA-256 hash-chaine (migration 0115 + 0151 chain v2 + 0143 tokenomics views). La base airdrop $RIV se mesure DEJA (v_user_mining_ledger). Le Minted Stub imprime le prefixe SHA-256 reel sur le ticket. FotMob n'a pas d'economie. Les cryptos-tap-to-earn simulent la provenance. Rivala prouve cryptographiquement. Halving vivant (epoch = height/1M) avec doctrine "jamais dire crypto in-app" (protection legale Apple 3.1.1 + narrative airdrop hors-app pour attirer les communautes GameFi mondiales — SEA, LatAm, Turquie, Nigeria).

3. **Halal-friendly + Apple 5.3.4 clean by design** — Virtual coins, no cashout, no chance-for-cash. Lexique de jeu d'argent BANNI (LAW-13 : bet/wager/odds/jackpot/big win/easy money/guaranteed/sure thing — BRAND.md:143-148 + copy_audit.py automated). Rang par SKILL uniquement, JAMAIS achetable (LAW-32 quality gate). Sinks (double-down derby, contests) sont skill-based en virtual coin. Compatible strictement avec les stores + le marche musulman MENA.

4. **RTL native premier-classe + tri-lingue rigoureux** — Arabic n'est pas un afterthought (BRAND.md:96 + IBM Plex Sans Arabic bundlee). i18n parity est LAW-27 : chaque cle existe dans fr/en/ar avec meme nesting, verifie par scripts/verify_i18n.py a chaque commit. FotMob et OneFootball ont RTL, mais pas d'identite arabe native + le lexicon copy est cure par langue (skill copy-dopamine).

5. **Fair economy doctrine (S91) + governance server-authoritative** — On GAGNE par le skill (gratuit, egal), on ACHETE l'expression (cosmetiques/premium — jamais power/rank), on WATCH ads pour accelerer le farming (opt-in, cap 3/jour). Tout est feature_flags server-side (hot-swap sans deploy). credit_coins = single faucet. Rewarded ads cappees a 3/jour mais +50% impressions apres calibration S91. Zero pay-to-win. La combinaison halal + fair + tokenomics chained = un profil ETHIQUE que ni Draft Kings ni Polymarket ne peuvent revendiquer.

### Monétisation — réalité

3 axes structurels (CLAUDE.md:19-21 + docs/PRICING_MATRIX.md + docs/RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md sect.4-7) :

**1. Rewarded ADS = le moteur scalable** (opt-in, cap 3/jour depuis S91 vs 2 avant = +50% d'impressions ; 50 coins/vue vs 75 avant = base plus faible mais volume plus haut ; -23% de faucet POWER — 175->135 coins par claim). Net : ~150 coins/jour d'ads-earn constant mais 50% de revenu-ads en plus. NativeAdCard + AdMob wiring en place. La seule source scalable a MAU car les stands sont B2B lents et l'IAP est ~1-3% conversion.

**2. IAP (In-App Purchase) via App Store / Google Play** :
- Coin packs (docs/PRICING_MATRIX.md:13-21) : 0.99 USD (100c) -> 79.99 USD (10000c + 3000 bonus WC2026 — fenetre juin-juillet 2026 GELEE par le S117-B slip septembre). MENA-native pricing MAD/DZD/EGP/TND/SAR/AED. Bonus additifs server-side. Repositionne comme "gifting/convenience" (flag coin_packs_role=gift) apres S91 — pas la vitrine principale.
- Premium abonnement (docs/PRICING_MATRIX.md:31-36) : rivala.pro.monthly 9.99 USD / 8.99 EUR / 99 MAD, rivala.pro.yearly 59.99 USD (blended -50% vs 12x monthly), 7-day free trial. Donne x1.5 multiplier + perks. Flag store_lead_with=premium apres S91 = c'est la vitrine.
- Cosmetiques ladder (S91 sect.4.2) : common 1000c ~7 USD -> legendary 40000c ~285 USD, l'echelle aspirational (1 mois de grind libre OU cash shortcut = fair-play).
- WC2026 Pass : rivala.pass.wc2026 (GELE par S117-B).
- **Gems 💎 (hard currency, P1 post-septembre)** : IAP ONLY, jamais farmable, JAMAIS dans la base airdrop. Ressuscite les stands en contournant Stripe-Maroc mort (S117-B:71-76). Flag gems_enabled OFF-able.

**3. STANDS tipster (B2B, ~70% du revenu vise, cf. S91 sect.5)** — creatives sponsorises dans la marketplace tipster, migres de Stripe USD (0010) vers Gems suite au blocage Stripe-Maroc. "Stripe Atlas devient un chantier v1.1 optionnel, plus un bloquant." Uniquement pour canaux sociaux (Telegram/X/WhatsApp/Instagram) — pas de champ website ouvert, pas de bookmaker link, doctrine Repo Truth Override (rivala_master_blueprint.md:163-167).

**Anti-fraude & compliance** : Family Sharing premium only (coin packs exclus per Apple), promo codes off au launch, refund webhook (next sprint) qui REVOKE premium_until + DEBIT coins. Doctrine LAW-32 : coins server-authoritative, jamais trusted du client. Rank par SKILL uniquement, JAMAIS achetable. Zero pay-to-win. Zero chance-for-cash (Apple 5.3.4 clean).

---

## 2 · Audit stack technique

### Verdict exécutif

Rivala est une app **Flutter 3.41 / Supabase / Next.js** structurellement cohérente et **sérieusement patchée sur les points chauds économie+RLS** (12+ hardening ships entre 0130 et 0163), mais la surface est large : 331 fichiers Dart, 162 migrations avec **1 trou (0095)**, 27 Edge Functions, 787 lignes de router monolithique, plusieurs god-widgets (1360+ LoC), et 2 providers Riverpod qui ouvrent le MÊME stream Realtime sur `profiles`. La sécurité tient parce que le founder + Claude ont payé les leçons (**permissive-OR chat 0153, GRANT colonne profiles 0156, double-credit 0130, digest schema 0130**), mais rien n'est automatisé : `audit_migrations.py` et `gate_all.ps1` ne tournent QUE localement, la CI GitHub se contente d'un `grep CREATE|ALTER` et n'applique jamais les migrations. Verdict CTO : **prod-viable si le founder est le seul commiter et Windows le seul cockpit** ; risque majeur dès le premier dev externe ou la première MR mergée sans passer par la machine Windows du founder.

### Frontend

## Stack Flutter
| Élément | Version | Source |
|---|---|---|
| Flutter SDK | 3.41.0 | `.github/workflows/flutter-ci.yml:24` |
| Dart | `>=3.4.0 <4.0.0` | `app/pubspec.yaml:7` |
| Riverpod | `^2.5.1` + `riverpod_annotation ^2.3.5` | `pubspec.yaml:17-18` |
| Router | `go_router ^14.0.0` (StatefulShellRoute) | `pubspec.yaml:21` |
| i18n | `easy_localization ^3.0.7` fr/en/**ar RTL** | `pubspec.yaml:49`, `main.dart:66-73` |
| State/Errors | `fpdart ^1.1.0` (pilot only, tipster) | `pubspec.yaml:85` |
| Réseau | `supabase_flutter ^2.5.0`, `dio ^5.4.3` + `retrofit ^4.1.0` | `pubspec.yaml:27-32` |
| Storage | `hive ^2.2.3`, `shared_preferences ^2.2.3` | `pubspec.yaml:35-37` |
| Ads/IAP | `google_mobile_ads ^5.1.0`, `in_app_purchase ^3.2.0` | `pubspec.yaml:60-64` |
| Errors/Push | `sentry_flutter ^8.2.0`, `firebase_messaging ^15.0.0` | `pubspec.yaml:56-71` |
| Codegen | `build_runner`, `riverpod_generator`, `retrofit_generator`, `hive_generator` | `pubspec.yaml:95-100` |

## Structure lib/ (331 fichiers .dart)
- `main.dart` (259 lignes) : bootstrap Firebase→Supabase (5s timeout, cf. `main.dart:47-54`) → Ads bootstrap non-await → SharedPreferences → EasyLocalization → Sentry conditionnel.
- `core/` : `analytics/`, `branding/`, `config/`, `constants/`, `demo/`, `errors/`, `models/`, `network/`, `preferences/`, `providers/` (**4 providers globaux**), `router/`, `services/` (**14 services**), `theme/`, `utils/`.
- `features/` : **19 sous-dossiers** (`admin, ads, auth, chat, home, inventory, leaderboard, live, marketplace, missions, notifications, onboarding, predict, profile, search, stands, store, tipsters, wallet`). Chaque feature suit `data/` + `presentation/{screens,widgets}`.
- `shared/` : `brand`, `dopamine`, `identity`, `primitives`, `widgets`.
- `domain/` et `data/` au top-level sont **VIDES** (`ls C:/Users/Anouar Ohsain/Rivala/app/lib/domain` → 0 fichier). Scaffold clean-architecture initial jamais rempli → toute la logique métier vit dans `features/*/data/*_repository.dart` + `presentation/`.
- `l10n/` : vide aussi (l'i18n est en JSON via `assets/translations/{en,fr,ar}.json`, **1422 lignes chacun, 1164 clés**).

## Providers Riverpod
- **178 déclarations `final xxxProvider =` réparties sur 74 fichiers** (grep sur `^final \w+Provider\s*=`).
- Core (`app/lib/core/providers/`) : `supabaseClientProvider` (`supabase_provider.dart:8`), `sharedPreferencesProvider` (`:18` — override obligatoire dans `main.dart:77`), `supabaseSessionProvider` (`:22`, StreamProvider), `authStateProvider` (`:30`), `currentUserProvider` (`:38`), `coinBalanceProvider` (`:50`), `cachedCoinBalanceProvider` (`:89`, fallback anti-flicker), `resolvedCoinBalanceProvider` (`:102`), `notificationsStreamProvider` (`:124`), `featureFlagProvider` (`:175`), `currentProfileStreamProvider` (`:201`), `myRoleProvider` (`:229`).
- **DUPLICATION IDENTIFIÉE** : `currentProfileStreamProvider` (`supabase_provider.dart:201-216`) et `currentUserProfileProvider` (`profile_provider.dart:4-14`) ouvrent **deux streams Realtime distincts sur la MÊME ligne `profiles`** → double abonnement channel, doublage de quota Realtime, potentielle divergence si l'un est watch et l'autre pas.

## Router (go_router)
- **`core/router/app_router.dart` = 787 lignes, 80 imports** — méga-fichier centralisé qui déclare toutes les routes + le `redirect` d'auth (`:91-141`) + la `StatefulShellRoute` à 5 branches (`:250+`). Redirect fait un `await supabase.from('profiles').select('username').eq('id', session.user.id).maybeSingle()` **à chaque changement de route** (`:121-125`) — pas de cache, un fetch profil par navigation.
- Chaque nouvelle route ajoutée = un import de plus + une modif d'un même fichier → point de conflit merge garanti sitôt qu'il y a un 2e dev.

## i18n, theming, assets
- 3 locales fr/en/ar, fallback EN (`main.dart:73`), `startLocale: Locale('en')` (`:73`).
- Text scaling clamp 1.0-1.3× (`main.dart:162-165`) — protège les layouts.
- Fonts bundlées : Anton, Archivo Variable, SpaceGrotesk, Inter, JetBrainsMono, **IBM Plex Sans Arabic 4 poids ~ 240 KB × 4** (`pubspec.yaml:201-210`). Payload polices ≈ **1.5 MB**, compensable en split-per-abi.
- Assets déclarés : 21 dossiers (`badges/v2/`, `divisions/v2/`, `coins/v2/`, `branding/v2/`, `wheel/v2/`, `avatars/v2/` — signal net qu'on porte 2 générations d'assets en parallèle).
- Doctrine visuelle : dark-only (`main.dart:149`), BouncingScrollPhysics forcé (`:252-258`), StatusBar/NavBar verrouillés (`:170-183`).

## God-widgets (top 8 par LoC, hors demo_fixtures)
| Fichier | LoC |
|---|---|
| `features/store/presentation/widgets/store_widgets.dart` | 1405 |
| `features/predict/presentation/widgets/prediction_sheet.dart` | 1360 |
| `features/chat/presentation/widgets/chat_message_views.dart` | 1218 |
| `features/chat/data/chat_repository.dart` | 1033 |
| `features/home/presentation/widgets/my_club_card.dart` | 1007 |
| `features/home/presentation/widgets/hero_match_card_v18.dart` | 812 |
| `core/router/app_router.dart` | 787 |
| `features/missions/presentation/screens/shootout_screen.dart` | 745 |

## Gotchas Flutter (leçons payées, cf. `CLAUDE.md`)
- `flutter_animate` `dispose()` fait `_delayed?.ignore()` qui **n'annule pas** le Timer → tests bornés (voir 152 usages de `flutter_animate|Timer|_delayed` sur 83 fichiers).
- `.tr()` dans `const` = erreur de compile (dé-const localement).
- Preview onglet throttlé (pas d'rAF) → vérifier par DOM, jamais par screenshot.
- `pumpAndSettle` sur anim infinie (aurora/shimmer/repeat) = boucle.
- `demo_fixtures.dart` (1896 lignes) shipped en prod-build via `kLocalView` — surface non triviale de dead-code potentielle et de dérive fixture vs schéma.

### Backend

## Migrations (162 fichiers, 0001 → 0163)
- **1 GAP confirmé : `0095` manque** (diff seq expected vs actual → `95d94 < 0095`). L'audit `scripts/audit_migrations.py` couvre les collisions et le drift schema/INSERT mais **ne détecte pas les gaps** — à ajouter.
- Nommage : `NNNN_slug_v18_x_yy.sql` depuis 0119. Append-only strictement respecté (LAW-06) : les fixes vitaux passent par `CREATE OR REPLACE` (188 usages sur 95 fichiers) + `DROP POLICY IF EXISTS` + `CREATE POLICY`.
- Volume : ~22 000 lignes SQL cumulées ; plus grosses migrations = `0064_tipster_of_the_week.sql:587`, `0115_v18_consistency_fixes.sql:538`, `0062_amplified_picks.sql:524`, `0130_economy_integrity_fixes:414` (le multi-critical fix), `0127_derby_of_the_day:381`.
- **Hardening économie/sécurité 2025** (chronologie critique) :
  - `0130` : (1) `extensions.digest()` schema fix → auto-mine trigger silencieusement mort avant, (2) double-credit `claim_power_slot` (75 → 187 coins), (3) IDOR `get_mining_dashboard(uuid)`, (4) `derby_current_streak` leading-gap.
  - `0151` : mining_chain v2 sérialisé + `pg_advisory_xact_lock`, table `mining_block_failures` (fin des silent drops). Flag OFF par défaut.
  - `0153` : « trou permissive-OR » du chat — `lounge_write_verified_only` + `msg_insert_self_rate_limited` = OR → chacune annulait l'autre. Fix = 1 policy canonique ANDée + shadow-ban SELECT réel.
  - `0156` : `profiles` GRANT colonne (whitelist 9 colonnes). Avant : `PATCH /rest/v1/profiles?id=eq.<soi> {"coins_balance": 1e9, "xp": 9e9, "division": "icon"}` passait. **`REVOKE UPDATE, INSERT FROM PUBLIC/anon/authenticated` puis GRANT (whitelist) TO authenticated**.
  - `0163` : `search_v1` renvoyait EN pour les noms d'équipe et 0 pour AR league — les 3 colonnes `*_ar` existent depuis `0031` mais la RPC ne les demandait pas.

## RLS
- **221 CREATE POLICY sur 54 fichiers** ; **108 `ENABLE ROW LEVEL SECURITY` sur 49 tables**. Ratio ~2 policies/table en moyenne.
- Vagues de refonte : `0120/0121/0122_rls_auth_subselect_wrap` (v18.1.11-13, 8+21+47 policies) enrobent `auth.uid()` en `(select auth.uid())` pour la perf (init-plan hint Postgres).
- **Piège structurel** documenté dans CLAUDE.md + `0153`+`0156` : deux policies PERMISSIVES sur la même action = OR. **Aucun gate CI ni script ne détecte l'ajout d'une 2e policy PERMISSIVE** — c'est de la discipline humaine.
- **Column-level lockdown = 1 table seulement** (`profiles`, 0156). Aucune autre table n'a de `GRANT UPDATE (col1, col2, ...)` (`GRANT UPDATE|INSERT` grep → uniquement `0156` × 5). Si une autre table user-writable a des colonnes sensibles (badges granted flags, tipster ROI overrides, wc_points ailleurs), le même trou existe encore.

## RPCs & fonctions
- **188 `CREATE OR REPLACE FUNCTION` sur 95 fichiers**, **176 `SECURITY DEFINER` sur 87 fichiers**.
- Faucet unique : `credit_coins` (SECURITY DEFINER, cf. `0033`). Trigger `trg_auto_mine_after_coin_credit` (`0130:50-146`) appose automatiquement le bloc `mining_blocks` (skip IAP/refund/sinks).
- Advisory locks : 81 usages `pg_advisory|FOR UPDATE` sur 50 fichiers — sérialisation économique correcte sur les hot paths.

## Edge Functions (28 dossiers, 27 EF + `_shared/`)
`apply-referral, archive-match-room, assign-leaderboard-stands, award-reaction-boost, chat-bypass-purchase, claim-power-slot, coin-drop-broadcast, compute-rival-alerts, create-match-room, delete-account, expire-follow-tiers, export-user-data, ia-analyst, match-goal-broadcast, moderate-message, reactivation-push-cron, scratch-card-engine, send-push-notification, settle-predictions, shootout-engine, stripe-webhook, submit-prediction, sync-fixtures, sync-live-scores, totw-cron, verify-receipt, wheel-engine`.
- `_shared/auth.ts` : `createAdminClient()` (service_role), `createUserClient()` (respect RLS), `requireAuth()`, `requireAdmin(role='founder')` (`:80`), `hasServiceRoleAuth()`, `requireInternalOrAdmin()`. Contrat sain.
- `verify-receipt/index.ts` (545 LoC) : bien commenté, RPC `credit_iap_purchase_v1` idempotente par UNIQUE `transaction_id`.
- `submit-prediction/index.ts` (475 LoC) : rate-limit `20 preds / 60min` (`:57-58`), lock 5 min avant kickoff, pick types stricts.
- `stripe-webhook/index.ts` (72 LoC) : **verify_jwt = false correct** (webhook signé). Handle uniquement `checkout.session.completed`. Update direct `stand_bookings` — pas d'idempotency table visible ici (à vérifier).

## Cron jobs (pg_cron, 10 fichiers)
`0088_ef_keep_warm_cron, 0092_sync_fixtures_cron_6h, 0105_assign_leaderboard_cron, 0113_reactivation_push_cron, 0115_v18_consistency_fixes, 0124_halving_network_boost, 0126_network_boost_security_circle, 0142_verified_tipster_promotion_engine, 0154_leaderboard_cron_revoke, 0155_trust_score_engine`. Le `0154_leaderboard_cron_revoke` suggère qu'un cron a été laissé exposé jusque récemment.

## Config Supabase
- `supabase/config.toml` : ports isolés (64321-64328), `extra_search_path = ["public", "extensions"]` (`:9`) — assure `extensions.digest()` fonctionne, mais le trigger 0130 le qualifie explicitement (défense en profondeur).
- 22 EF avec `verify_jwt=true`, 1 avec `verify_jwt=false` (stripe-webhook, correct).

### Testing

## Suite
- **64 fichiers `_test.dart`** dans `app/test/`, **299 invocations `test|testWidgets|testGoldens`** — cohérent avec le chiffre annoncé (343 tests verts).
- Découpage :
  - **unit** (`app/test/unit/`) : 2 fichiers (`rivala_tokens_test`, `wheel_segments_test`) — dossier sous-utilisé.
  - **widget** (`app/test/widget/`) : 18 fichiers (age gate, animated check, arena card, cloth_warp_bg, club_crest, count_up, empty/error state, follow button, min_touch_target, my_club_card_hero, premium_paywall, referral_progress_ring, rivala_snackbar, RTL harness, shimmer, statmuse stat card).
  - **golden** (`app/test/golden/`) : 18 tests + **18 PNGs de référence** (`arena_card`, `badges_v2`, `brand_set`, `field_pattern`, `hero_match_card`, `led_matrix_board`, `liquid_glass_tile`, `match_card`, `mining_hero`, `rivala_avatar`, `rivala_button`, `rivala_coin_mint`, `rivala_logo_v2`, `screen_divisions_v4`, `screen_games_hub_hologrid`, `screen_onboarding_language`, `screen_splash_hologrid`, `shootout_keeper`).
  - **top-level flat** (`app/test/*.dart`) : ~28 tests modèles/pricing/économie (`age_gate`, `amplified_pick`, `chat_pin_model`, `coin_drop`, `derby_combo`, `follow_tier`, `stand_pricing`, `streak_multiplier`, `match_goal_choreography`, `mining_dashboard_model`, `referrals_repository`, `responsible_play`, `translations_parity`, `wcag_contrast`, `tipster_xp_level`, etc.).
- Aucun **integration test** ni E2E (pas d'`app/integration_test/`, pas de mock Supabase runner). Le comportement Edge Function n'est testé qu'unitairement (models côté client).

## Gates automatisés (`scripts/` + `gate_all.ps1`)
| Gate | Script | LoC | Ce qu'il fait | Ce qu'il rate |
|---|---|---|---|---|
| 1/5 analyze | `flutter.bat analyze --no-fatal-infos` via junction | – | 0 error/0 warning obligatoire | Infos ~1000+ ignorés (baseline noise) |
| 2/5 test | `flutter.bat test` via junction | – | Passe sur PowerShell + `C:\RivalaNoSpace` (contourne bug objective_c native asset) | **Windows/PowerShell-only** ; Git Bash canonicalise et retombe sur le bug |
| 3/5 i18n parity | `scripts/verify_i18n.py` | 67 | Compte les clés en/fr/ar, dot-flatten, exit 1 si drift | Ne vérifie ni les valeurs vides, ni les mojibake |
| 4/5 copy audit | `scripts/copy_audit.py` | 435 | LAW-13 anti-gambling (bet/wager/pari/رهان), mojibake, `Error: $var` leaks, hardcoded EN dans widgets Dart | « Ne voit que ce qu'on lui apprend » (CLAUDE.md) — nouveau pattern = nouveau règle à ajouter |
| 5/5 migrations | `scripts/audit_migrations.py` | 389 | Cumul CREATE+ALTER, valide INSERT contre colonnes présentes ; extra check : `now()` dans WHERE d'index partiel ; COMMENT ON FUNCTION sans args pour cron | **Ne détecte pas les gaps de numérotation (0095 absent, non signalé)** ; n'applique pas les migrations sur un Postgres réel |
| — | `scripts/i18n_audit.py` | 133 | Complément de `verify_i18n` | Non appelé par `gate_all.ps1` (redondance avec `copy_audit`) |
| — | `scripts/rls_audit.sql` | ? | Existe (`scripts/rls_audit.sql`) mais **non invoqué par les gates** | Aucun runner CI |

## Hook TaskCompleted
`.claude/settings.json:10-27` — chaque fin de tâche déclenche `gate_all.ps1` (timeout 900 s). **Cette barrière n'existe que sur la machine Windows du founder** ; un dev externe qui pousserait sans l'exécuter contournerait les 5 gates. `flutter analyze` ~3 min → le hook est PAR TÂCHE (pas par édit) pour éviter la boucle infinie (commentaire `gate_all.ps1:5`).

### CI / Ops

## CI GitHub Actions (3 workflows)
### `flutter-ci.yml` (140 lignes)
- **Jobs** : `analyze` (Ubuntu, `flutter analyze` + `dart format --set-exit-if-changed`) → `test` (Ubuntu, `flutter test`) → `build-android` (`flutter build apk --debug`) → `apk-debug` (main push only, upload artefact 14j).
- Flutter fixe à **3.41.0 stable**.
- ⚠️ `apk-debug` job (`:117-131`) baked-in secrets : `SUPABASE_URL: http://10.0.2.2:64321` + **legacy public anon key JWT hard-codée dans le YAML** (commentaire explicite : « placeholders », mais à surveiller pour ne pas dériver).
- Formatting gate = `dart format --set-exit-if-changed .` (`:37`) — strict.
- ⚠️ **CI Ubuntu → les goldens Windows-only ne tournent pas dans ce pipe** (documenté CLAUDE.md).

### `supabase-ci.yml` (44 lignes) — MAILLON LE PLUS FAIBLE
- Le job « validate-migrations » (`:15-35`) : `ls -la migrations/` + `grep -q "CREATE\|ALTER\|DROP\|INSERT"` par fichier. C'est tout.
- Grep secrets : cherche `sk_live_|pk_live_|service_role` en littéral. Un service_role token pushé sans le mot littéral passerait.
- **N'invoque PAS `scripts/audit_migrations.py`**. Le gap `0095`, un INSERT sur colonne inexistante, un COMMENT sur fonction overloaded, un index partiel avec `now()` — rien de tout ça n'est bloqué en CI.
- **N'applique pas les migrations** sur un Postgres scratch (aucun `supabase db reset` ni `psql -f`). Une migration syntaxiquement invalide passerait la CI et casserait la prod.

### `nextjs-ci.yml` (43 lignes)
- Node 20, `npm install` → `npm run lint` → `npm run type-check` → `npm run build` avec `NEXT_PUBLIC_APP_URL=https://rivala.app`. Contrat minimal correct pour un companion.

## Scripts locaux (`scripts/`, 17 fichiers)
`audit_migrations.py, bootstrap.sh, bootstrap_windows.ps1, copy_audit.py, fetch_premium_assets.py, flutter_safe.ps1, gate_all.ps1, gen_brand_colors_dart.py, gen_club_crests.py, gen_crest_dart_map.py, gen_tokens.sh, gen_web_brand_assets.py, i18n_audit.py, launch_local.sh, rls_audit.sql, serve_mobile_web.ps1, sweep_unused_imports.py, sync_design_assets.ps1, validate_all.sh, validate_local.sh, verify_i18n.py`. Bien fourni, mais **PS ASCII pur obligatoire** (CLAUDE.md — PS 5.1 sans BOM lit UTF-8 en ANSI).

## Hooks git
- `.git/hooks/*` : **uniquement les `.sample`** (aucun hook actif). Pas de pre-commit ni pre-push local branché.
- La seule barrière déterministe = le hook Claude Code (`TaskCompleted` → `gate_all.ps1`), inexistant hors machine founder.

## Secrets/config
- Client Flutter : `SUPABASE_URL` / `SUPABASE_ANON_KEY` via `--dart-define`, assert en `kReleaseMode` (`main.dart:116-124`). Fallback local anon key JWT baked (`main.dart:22-23`) — publique donc pas critique, mais habitude à surveiller.
- Sentry : DSN via dart-define, actif seulement en `kReleaseMode` + DSN non vide (`main.dart:88-102`). `tracesSampleRate: 0.2`, `sendDefaultPii: false`.
- Edge Functions : `Deno.env.get('SUPABASE_URL')`, `SUPABASE_SERVICE_ROLE_KEY`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `API_FOOTBALL_KEY`. Convention Supabase Dashboard.
- **Aucune convention de secret rotation, aucun sops/git-crypt.**

## Runbook déploiement (inféré)
- Flutter → CI Ubuntu construit APK debug → artefact GitHub → founder installe manuellement (pas de device par le founder, cf. CLAUDE.md ; APK debug = smoke test sur device tiers).
- Supabase → migrations pushées sur main → **aucun apply CI** → le founder tape `supabase db push` manuellement (inféré du `supabase_start.err.log` en racine).
- Next.js web → CI build seulement, pas de deploy (probablement Vercel via git-integration hors du repo).

### Top 5 risques

## RISK 1 — CI Supabase ne teste RIEN de sémantique (SÉVÉRITÉ CRITIQUE)
**Impact** : `supabase-ci.yml:32-34` fait un `grep -q "CREATE|ALTER|DROP|INSERT"`, rien de plus. `scripts/audit_migrations.py` (389 lignes, qui aurait attrapé la collision 0134 et le drift schema/INSERT) n'est **pas invoqué en CI**. Le gap `0095` (confirmé : `diff seq 1..163 vs actual → 95 manquant`) n'a jamais été signalé. Une migration syntaxiquement invalide, un INSERT vers une colonne droppée, un `now()` dans WHERE d'index partiel — tout passe le gate. Le founder est le seul dev, donc les migrations vraiment cassées se voient au moment du `supabase db push` manuel, mais dès qu'un dev tiers push → SEV1 en prod.
**Mitigation** : ajouter à `.github/workflows/supabase-ci.yml` (a) `python scripts/audit_migrations.py` étape bloquante, (b) `supabase db reset` sur un Postgres scratch avec l'action `supabase/setup-cli` déjà présente (`:22-24`), (c) `psql` diff schema entre `main` et `PR` avec échec sur DROP COLUMN non annoncé, (d) un simple script `find migrations -name "*.sql" | sort | awk -F_ '{print $1}' | diff - <(seq -f "%04g" 1 N)` pour bloquer les gaps.

## RISK 2 — RLS trap permissive-OR pas linté (SÉVÉRITÉ HAUTE)
**Impact** : 221 `CREATE POLICY` sur 54 fichiers. La leçon a été payée DEUX fois en 2 mois : `0153` (chat, 2 policies INSERT chacune annulant l'autre → verified-only lounge cassé + shadow-ban no-op + burst cap bypass) et implicitement dans le raisonnement de `0156` (« LEÇON PAYÉE (0153)… on DROP dynamiquement TOUTES les policies »). Aucun script ne vérifie que **chaque `(table, cmd)` a une SEULE policy PERMISSIVE** ; c'est de la discipline humaine. Le prochain refactor RLS rouvrira le même trou.
**Mitigation** : (a) requête SQL en CI : `SELECT tablename, cmd, count(*) FROM pg_policies WHERE permissive='PERMISSIVE' GROUP BY 1,2 HAVING count(*) > 1;` → fail si >0, (b) intégrer `scripts/rls_audit.sql` (déjà présent, jamais lancé) au `gate_all.ps1` et à `supabase-ci.yml`, (c) convention nommage `<table>_<cmd>_canonical` (le seul autorisé par action).

## RISK 3 — Column-level lockdown à 1 table (SÉVÉRITÉ HAUTE)
**Impact** : `0156` a fermé le trou massif « client peut PATCH ses propres coins/xp/division ». Mais **seule `profiles` a un `GRANT UPDATE (col_whitelist)`** (grep exhaustif : 5 hits, tous dans `0156`). RLS ne peut PAS restreindre les colonnes (voir `0156:22-25`). Toute autre table user-writable exposée en PostgREST hérite de `authenticated → UPDATE *`. À auditer d'urgence : `predictions.stake_coins/booster_multiplier`, `tipster_follows.tier`, `user_settings.*` (si existe), `stand_bookings.status`, `chat_messages.is_pinned` — quel client peut écrire quelle colonne aujourd'hui ?
**Mitigation** : (a) inventaire `\dp public.*` en dry-run vs whitelist client réelle (grep `.update({` et `.upsert({` dans `app/lib`), (b) migration `NNNN_client_write_lockdown_all.sql` reproduisant le pattern 0156 sur chaque table user-writable, (c) ajouter un gate SQL : « aucune table sensible n'a `UPDATE` GRANT-é à `authenticated` sans whitelist colonne ».

## RISK 4 — Router monolithique + provider duplication (SÉVÉRITÉ MOYENNE)
**Impact** : `app/lib/core/router/app_router.dart` = **787 lignes, 80 imports**, chaque nouvelle route touche ce fichier → merge conflict pratiquement garanti dès le 2e dev. Le `redirect` fait un `await supabase.from('profiles').select('username')` **à chaque navigation** (`:121-125`), pas de cache — chaque tap sur une nav-bar = 1 requête réseau. Séparément, `currentProfileStreamProvider` (`supabase_provider.dart:201`) et `currentUserProfileProvider` (`profile_provider.dart:4`) **ouvrent deux streams Realtime distincts sur la même ligne `profiles`** → double abonnement channel Supabase (quota Realtime doublé), risque de valeurs incohérentes si un widget écoute A et un autre B.
**Mitigation** : (a) router split par feature via `routes:` composition (chaque feature exporte `List<GoRoute> get routes`), (b) cacher `hasCompletedOnboarding` en Provider dédié après le premier fetch (invalidation sur `auth.onAuthStateChange`), (c) supprimer `currentUserProfileProvider` (le plus ancien) et rerouter les 2 seuls consumers vers `currentProfileStreamProvider`.

## RISK 5 — Tests + gates PowerShell-only, CI ≠ local (SÉVÉRITÉ MOYENNE)
**Impact** : `flutter test` ne tourne localement **qu'en PowerShell via `C:\RivalaNoSpace`** (junction anti-bug `objective_c` sur paths avec espaces, CLAUDE.md). Les 18 goldens sont Windows-only par design → CI Ubuntu les skip, seule la machine founder les vérifie. Le hook `TaskCompleted` (`gate_all.ps1`) qui orchestre analyze+test+i18n+copy+migrations n'existe **que sur cette machine**. Résultat : la vérité sur l'état vert de la suite dépend d'un unique poste physique. Si le founder change de machine, casse Windows, ou si un dev externe push, tous les gates 3-5 sautent et 2 dérives silencieuses (mojibake, gambling copy, migration cassée) peuvent atterrir sur main.
**Mitigation** : (a) porter `gate_all.ps1` en `gate_all.sh` (les 3 scripts Python sont déjà cross-platform), (b) ajouter jobs GitHub Actions séparés : `python scripts/verify_i18n.py`, `python scripts/copy_audit.py`, `python scripts/audit_migrations.py` (bloquants), (c) documenter dans `README.md` que les goldens sont Windows-only et fournir un artefact CI Windows-runner ou marquer explicitement les tests golden `@Tags(['golden-windows'])` pour skip explicite ailleurs, (d) golden CI sur `windows-latest` runner GitHub (~5 min extra).

---

## 3 · Timeline S100 → S118 (les 60 derniers commits)

**Période** : S100 (2026-07-03, e65b270) → S118 (2026-07-26, 9f00725) — 24 jours calendaires, cadence brutale.

**Stats agrégées** : 109 commits sur la fenêtre (48 feat / 26 fix / 22 docs / 11 refactor / 2 chore). 11 migrations Supabase nouvelles (0153→0163 : chat RLS, leaderboard revoke, trust_score, profiles lockdown, avatar catalog, referral flags, shootout cap, mining_blocks index, missions locales, badges locales, search v1). 0 nouvelle Edge Function (le sprint est visuel + hardening, pas backend neuf). ~19 tags de sprint (S100→S118) — soit ~1 sprint tous les 1.3 jour, avec des jours à 6-7 commits (S102 le 04-07, S106→S111 tous concentrés le 13-07).

### S100 — Signature kit phase 2 — la grammaire typo sport atterrit

**Commits** :

```
e65b270 Archivo variable app+web (S100 phase 2). Phase 1 (Floodlight Material + Speed Slant) était le commit-pivot 9cbb19c juste avant.
```

**Livré** : Bascule complète app+web sur Archivo variable comme typo scoreboard/farming. Fin du hand-picking de tailles/graisses : les moments 'sport' passent par speed()/swagger() (cf. skill scoreboard-numerals). Le S100 pose les 3 primitives qui vont irriguer les 18 sprints suivants : Floodlight Material, Speed Slant, Archivo grammaire.

**Cicatrices / pièges découverts** : Aucun scar documenté dans le commit S100 lui-même — mais tout le S102 sera une chasse aux surfaces qui n'ont pas encore migré (45/52 écrans aurora, 20+ speed manquants), preuve que le rollout initial était partiel.

### S101 — Mise au point maître P0/P1/P2 + landing web signature

**Commits** :

```
ea08edc docs mise au point vérité-terrain vs master-prompt externe. 3fb7731 landing web P0 (CTA signature, Arena Wash derby, ticker tribal, lexique copy S101).
```

**Livré** : Recadrage stratégique : le master-prompt externe (design shop) dit une chose, l'app en dit une autre — le doc S101 tranche P0/P1/P2 depuis le code réel. Landing web reçoit sa signature (CTA + Arena Wash + ticker) et introduit le lexique 'copy S101' qui deviendra la skill copy-dopamine.

**Cicatrices / pièges découverts** : Le master-prompt externe est déjà en dérive vs le repo — pattern qui va se répéter (v1 → v2 → v3 → v4 en 3 semaines : cf. 7288399, 49ee59a, f6d3ebb, c27fc1f).

### S102 — Le gros sprint visuel — 45/52 écrans aurora, Minted Stub, Arena Wash, simulation éco 5000×90j

**Commits** :

```
5cf3490 agent hardening (hooks exit-2 + 3 skills). b1dd83d landing GAP-3/4/5. e7c7435+36b624d Scoreboard Numerals lot 1+2 → 45/52 écrans. f321f27+24d47ff Minted Stub SHA-256 (wallet+pick). 55190b7 Arena Wash 2-clubs sur match hub. 4e21c4e Coin Odometer. 8469ad3 Evolving Division Materials. 97e6af0 Stadium LED matrix. 3427bd3 RivalaTokens ThemeExtension. 45eca55 sim éco 5000 users × 90j.
```

**Livré** : Le sprint où la 'langue visuelle' devient réellement systémique : ThemeExtension RivalaTokens câble le motion Kowalski, Minted Stub introduit le SHA-256 réel côté client (miroir du hash-chain serveur), Arena Wash teint chaque match aux 2 clubs, Coin Odometer fait rouler le solde prev→new, Evolving Division Materials donne à chaque rang une matière (la leçon FUT). Sur 24h : 45/52 écrans passent en aurora, +31 wraps speed/swagger. Web : landing rebuild + PhoneMockup partagé + sweep S100 routes. Doc : simulation économique multi-profils qui verra que le farmer ad-max nettoie ~1950 coins/j (4 propositions founder-gated).

**Cicatrices / pièges découverts** : 81bcbd6 : barre de nav trouvée avec labels 'Home/Explore/Chat/Profile' hardcodés EN — LAW-27 violation flagrante trouvée par pur audit visuel. 6dbad2d : purge des getters morts rankMedal 🥇 (0 usages restants) — l'ancienne couche emoji-flag pourrit encore le code.

### S103 — PRODUCT READINESS + copy_audit durci

**Commits** :

```
fe348d4 doc PRODUCT READINESS capstone #14 GO-list founder. ff0b09b copy_audit durci — détecteur de labels UI EN hardcodés + purge des 15 violations.
```

**Livré** : Capstone software-ready : le doc dit 'côté logiciel c'est prêt, la liste GO est chez le founder'. copy_audit.py apprend un nouveau détecteur (labels UI EN dans les .dart) et exécute une purge de 15 violations dans la foulée — pattern 'apprends au script à voir, corrige'.

**Cicatrices / pièges découverts** : Confirmation empirique que copy_audit ne voit que ce qu'on lui apprend (leçon inscrite plus tard dans CLAUDE.md 'WHAT CLAUDE GETS WRONG'). Les 15 violations flottaient dans le code sans que la gate les attrape.

### S104 — Cloth-warp flagship + campagne serveur : RLS chat, trust_score, anti-farm IP

**Commits** :

```
453dcc4 FLAGSHIP cloth-warp shader hero match. 02c14b3 rollout RivalaTokens sur 9 surfaces. c2706c2 P0 chat RLS trou permissive-OR + leaderboard cron revoke (0153+0154). a2007b4 P2 lounge tipsters writeable + bannière localisée ×3. e8fea03 C26 assign-leaderboard-stands table inexistante. f9bbfc6 B16 moteur trust_score (0155). 544c460 B17 partiel signup_ip_hash → ip_cluster anti-farm réactivé. 482735b web CTA finale. 741090d tooling app-mobile-dans-navigateur (build web profile).
```

**Livré** : Deux moves de fond : (1) le shader cloth-warp derrière le hero match (l'étoffe qui respire, primitive visuelle flagship). (2) Campagne serveur : le trou 'permissive-OR' du chat (2 policies PERMISSIVES → OR → chacune annule l'autre) est bouché (0153) ; leaderboard cron revoke (0154) ; moteur trust_score né (0155) réactive l'économie 'verified' ; anti-farm IP revit (signup_ip_hash côté serveur). Bonus : découverte que l'app Flutter build en profile-web tourne → le founder sans device peut enfin VOIR ses écrans (scripts/serve_mobile_web.ps1).

**Cicatrices / pièges découverts** : La leçon 0153 (2 policies PERMISSIVES = OR) est inscrite au patrimoine dans CLAUDE.md 'WHAT CLAUDE GETS WRONG' (ligne 1). e8fea03 : une Edge Function lisait une table inexistante — silencieusement en prod. Rappel : l'auto-mine trigger fait le même piège quand digest() n'est pas qualifié extensions.digest (leçon 0130).

### S105 — Outillage refonte visuelle — voir les écrans pour de vrai

**Commits** :

```
beceb6a outillage golden+fonts + contrat craft premium.
```

**Livré** : Une seule frappe mais fondatrice : mise en place du harness golden + chargement des vraies fonts pour que les golden reflètent le rendu réel — pré-requis pour tout le S106→S118 qui va bombarder d'itérations visuelles. Le 'contrat craft premium' inscrit noir sur blanc la barre à ne pas passer sous.

**Cicatrices / pièges découverts** : Le harness golden a un piège révélé plus tard (0da6408, S116) : le harness RTL était aveugle — un texte AR pouvait 'passer' sans être vraiment layouté RTL.

### S106 — Refonte mini-jeux — R-Coin frappé, gardien silhouette, purge casino

**Commits** :

```
72ccdde R-Coin premium mint 3D vectoriel. 4740fb7 goalkeeper silhouette iconique (fin du cartoon 5 couleurs). c489db8 scratch fond stade 3D au lieu de scene CASINO. a6d7880 error states brandés → 3 branches ad-hoc → ErrorStateWidget. b8dd13b Archivo sur les moments scoreboard farming.
```

**Livré** : Le nettoyage visuel des mini-jeux. Le R-Coin passe d'un disque plat à une pièce frappée 3D vectorielle (fondement pour tout ce qui parle 'coin' ensuite). Le gardien de shootout perd son look cartoon 5-couleurs pour une silhouette iconique. Le scratch quitte l'imagerie casino (doctrine LAW-13 : jamais de langage jeu-d'argent) pour un fond stade 3D. 3 error states ad-hoc convergent vers ErrorStateWidget.

**Cicatrices / pièges découverts** : c489db8 : la scène CASINO du scratch était en prod — leak doctrine LAW-13 non attrapé jusqu'à cet audit visuel. Confirme que copy_audit ne couvre que le texte, pas l'imagerie.

### S107 — i18n mini-jeux + scratch hero R-Coin

**Commits** :

```
c902864 i18n mini-jeux : 28 littéraux FR/EN → clés tr() ×3 locales. c6c6cf3 scratch hero : vrai R-Coin frappé au lieu du disque plat.
```

**Livré** : 28 littéraux hardcodés (FR ou EN) dans les mini-jeux passent en clés tr() ×3 locales — LAW-27 durci. Le scratch hero adopte le R-Coin 3D du S106 (cohérence).

**Cicatrices / pièges découverts** : 28 littéraux qui traînaient — même leçon que S103 (copy_audit ne voit que ce qu'on lui apprend). Le pattern 'scratch' n'était pas dans les détecteurs.

### S108 — Logo canonique + shootout balistique + purge violet scratch

**Commits** :

```
e2e88b6 logo pass UN wordmark canonique + code mort. e6ff2d9 shootout vol de balle balistique (arc+spin+perspective). 8accd7a scratch foil : purge violet doctrine S92 + hint i18n.
```

**Livré** : Un seul wordmark canonique désormais — le code mort autour supprimé. Le shootout gagne une trajectoire balistique (arc + spin + perspective) au lieu d'une translation linéaire. Scratch débarrasse un dernier reliquat violet (doctrine S92 : violet réservé à Ultra + wheel).

**Cicatrices / pièges découverts** : Violet qui fuyait sur le scratch — encore une entorse à la doctrine visuelle S92, découverte tardivement.

### S109 — Hero match card bol de stade + matrice de vérité données

**Commits** :

```
e17d86c hero match card : bol de stade vectoriel + 3 fixes doctrine. 9b64826 docs matrice de vérité données réel vs mock — audit CTO matriciel.
```

**Livré** : Le hero match adopte un bol de stade vectoriel (fond signature). Doc-audit matriciel qui aligne, écran par écran, quelles données sont RÉELLES (Supabase) vs MOCK (fixtures) — outil de vérité pour toute la suite (le S116 s'en servira pour brancher fixtures + 8 providers).

**Cicatrices / pièges découverts** : 3 fixes doctrine dans le même commit hero match — les vieux écrans avaient encore des transgressions non attrapées par les gates.

### S110 — RivalaButton canonique — fin des 132 boutons ad-hoc

**Commits** :

```
4594543 RivalaButton (le bouton canonique). 3138184 adoption trilogie mini-jeux (preuve). 726b31e docs doctrine tokens & composants + pill 99→999.
```

**Livré** : Naissance de RivalaButton pour tuer les 132 déclinaisons ad-hoc. D'abord adopté sur la trilogie mini-jeux comme preuve (S110), rollout massif au S111. Doc de doctrine tokens & composants publiée en même temps (le pill '99+' devient '999+' canonique).

**Cicatrices / pièges découverts** : 132 boutons ad-hoc en prod — dette design accumulée depuis avant S100. Le comptage est un aveu.

### S111 — RivalaButton rollout — 6 features en 1 jour

**Commits** :

```
1a7f700 auth. d6650ce predict. ae2aa2e onboarding. f62f579 store. 5182f42 missions complete. 8f4d0a5 profile + predict amplify straggler.
```

**Livré** : 6 commits de rollout en séquence (13-07). Chaque feature migre ses boutons vers RivalaButton. Le 6e commit ('straggler') montre qu'on a raté un usage dans predict au premier passage — pattern classique de sweep.

**Cicatrices / pièges découverts** : Le 'straggler' predict-amplify raté au 1er passage : les sweeps mécaniques laissent toujours 1 rescapé. À automatiser dans une gate 'no ad-hoc Button()'.

### S112 — Logo v2 + LiquidGlass iOS26 + MiningHero + 14 badges 3D + LOCAL_VIEW

**Commits** :

```
8f82b18 logo v2 (RIVALA + ballon + slash). 30c3dfd LiquidGlassTile (verre iOS 26). ae6a6bb MiningHero (bouton mining hero enfin visible). 26ff57d badges premium câble les 14 vrais rendus 3D. 09b614c LOCAL_VIEW + splash wordmark pro + badges VÉRIFIÉS EN LIGNE.
```

**Livré** : Le logo v2 (RIVALA + ballon + slash) devient le mark de marque définitif. LiquidGlassTile importe la matière verre iOS 26 (tuile stat v11). Le bouton mining hero passe d'invisible à hero. Les 14 badges 3D sont câblés (fin du bricolage). LOCAL_VIEW arrive comme mode qui laisse l'app rendre sans backend (fondation du mode démo S116).

**Cicatrices / pièges découverts** : Le bouton mining hero était 'invisible' avant ae6a6bb — un CTA-clé du farming qui ne se voyait pas sur le home. Le bricolage badges avait duré.

### S113 — Master prompt Claude Design v1 — asset library + proto final

**Commits** :

```
7288399 docs master prompt Claude Design — asset library + proto final.
```

**Livré** : Émission du master prompt qui va servir à faire tourner 'Claude Design' comme prototype externe (une instance Claude qui pond un HTML/CSS ambitieux, hors Flutter, qu'on rétro-intègre ensuite). Livre l'asset library et le proto final v1.

**Cicatrices / pièges découverts** : Ce v1 sera obsolète 4 jours plus tard (v2 le 18-07, v3 le 21-07, v4 le 21-07). Le prototype externe dérive plus vite que l'intégration — pattern à conscientiser.

### S114 — Campagne de vérité serveur↔client — 4 P0 + 14 divergences, tous P0/P1 clos

**Commits** :

```
49ee59a docs audit ClaudeDesign v2.0 + plan intégration. 68d919e badges V2 (51 badges vectoriels ×2 états). 6a16644 boutique de coins : colonne de tri n'existait pas. 53fb82f audit contrats serveur↔client (4 P0, 14 div). 6f1a82d économie SERVER-AUTHORITATIVE (D1+D2, migrations 0156+0157). 5274fa1 roue rendue depuis serveur (D9) : 4 labels faux + 1 segment fantôme. 9098714 welcome ne promet plus coins inexistants (D6). a18d7f6 POWER multiplicateur pub GAGNÉ pas déclaré (D5, 0158+0159). 06c4534 scratch 12h + streak escalator + avatars catalogués (D8+D10+D11+D15). 4608a1e moteur viral parrainage en flags (D7). 70c17a0 tableau de bord — tous P0+P1 clos.
```

**Livré** : Le sprint le plus lourd de la fenêtre. L'audit 53fb82f débusque 4 P0 + 14 divergences entre ce que le client affiche/promet et ce que le serveur fait. Réponses : profiles client-write lockdown (0156), avatar catalog server-side (0157), referral rewards en flags (0158), shootout cap honors flag (0159). La roue livrait 4 labels faux et 1 segment fantôme côté client. L'écran de bienvenue promettait des coins qui n'existaient pas. Le multiplicateur POWER était 'déclaré' au lieu d'être vraiment gagné à l'ad-view. 51 badges V2 vectoriels ×2 états (unlocked/locked) remplacent l'existant. Fin de sprint : dashboard 'campagne de vérité terminée, tous P0+P1 clos'.

**Cicatrices / pièges découverts** : 6a16644 : la boutique de coins ÉTAIT MORTE — un ORDER BY sur une colonne inexistante. Bug de production silencieux. La leçon générale : le client mentait sur presque tous les axes économiques (welcome, scratch cooldown, streak, avatars, POWER, roue, parrainage) → toute nouvelle surface éco doit maintenant montrer un audit contrat avant merge.

### S115 — Purge WC2026 + lexique casino sur surfaces cœur (LAW-13)

**Commits** :

```
7a7b74e purge WC2026 + lexique jeu-d'argent (D14+D16+LAW-13). e9c7f47 docs remise en question totale + runbook contact-réalité.
```

**Livré** : Nettoyage doctrine : les surfaces cœur perdent leurs derniers résidus 'WC2026' (le launch a slippé post-WC → CLAUDE.md dit EVERGREEN) et leur vocabulaire casino (paris/miser/etc.). Doc 'remise en question totale' + runbook 'contact-réalité' — l'agent doit systématiquement checker le rendu réel avant de dire 'fait'.

**Cicatrices / pièges découverts** : Que la purge WC2026 arrive à S115 (post-S97 remap) prouve que la doctrine EVERGREEN n'était pas encore complètement appliquée — 18 sprints après la décision produit.

### S116 — Master plan refonte + mode démo + fixtures + hexagones + cap shootout

**Commits** :

```
2189d46 MASTER PLAN 13 passes ordonnées. 522e6c7 R du coin devient italique (cohérence coin/logo). 64e38b8 master plan corrigé par recherche (Arène centre, actu RSS). b92c091 prototype Claude Design REGARDÉ pas juste lu. 63b3ba1 DopamineSpecs — la boucle récompense d'une seule voix. ccedb98 D12 : cap tirs gratuits mord à la racine. 47ce710 texture hexagonale de fond. 0da6408 index manquant mining_blocks + harness RTL aveugle (0160). 5c65faf carte de match adopte signaux premium du prototype. 356c1b0 socle mode démo (garde-fou + 3 écrans). b3d2779 app se peuple en local (fixtures + 8 providers).
```

**Livré** : Reprise stratégique après S115 : le MASTER PLAN (2189d46) découpe la refonte en 13 passes ordonnées 'rien d'oublié', corrigé par recherche externe (64e38b8) qui remet l'Arène au centre et l'actu en RSS. b92c091 = décision : on REGARDE le prototype Claude Design (screenshots réels) au lieu de le lire. DopamineSpecs unifie la boucle récompense côté copy. Cap shootout attaqué à la racine (0159). Texture hexagonale + 'R' italique pour cohérence coin/logo. 0da6408 : index manquant mining_blocks (0160) trouvé + le harness RTL était aveugle (leçon inscrite CLAUDE.md). Le socle mode démo (356c1b0 + b3d2779) permet à l'app de se peupler LOCALEMENT via fixtures + 8 providers — le founder voit enfin des écrans PLEINS.

**Cicatrices / pièges découverts** : 0da6408 : mining_blocks (la table sacrée du hash-chain airdrop) tournait sans index sur (user_id, created_at) — perf. Le harness RTL AVEUGLE aurait laissé passer n'importe quel bug de mise en page arabe. ccedb98 : le cap tirs gratuits n'avait jamais mordu — bug économique silencieux jusque là.

### S117 — Claude Design v1 versé + ASO 18+ aligné + assets remplacent le maison

**Commits** :

```
e6a60b5 verser livrables Claude Design dans dépôt. e312bbc P0/DA-1 ASO cesse contredire l'app — 18+ partout. 8cf07db docs recentrage septembre/local-first + monnaie tranchée + halving vérifié. 14cd45f assets Claude Design remplacent mon coin et mon logo. 796a5a5 roue + tir au but passent aux assets Claude Design (2 agents).
```

**Livré** : Les livrables du prototype Claude Design (v1) sont enfin versés dans le dépôt (avant, ils vivaient à l'extérieur). Le coin et le logo passent aux assets Claude Design (remplacent les miens). Roue + shootout aussi. Alignement ASO : 18+ partout (l'ASO promettait un rating qui contredisait le contenu farming/coins). Doc S117-B tranche : launch recentré sur septembre, local-first, monnaie tranchée, halving vérifié.

**Cicatrices / pièges découverts** : L'ASO contredisait l'app côté rating avant e312bbc — risque store majeur (Apple 5.3.4 clean si <18+ et coins). Le paralléllisme 'j'ai fait un coin/logo maison, remplaçons par les assets pro' révèle qu'on a construit sur des placeholders sans le dire.

### S118 — Claude Design v4.0 intégration + audit i18n round 2 — la clôture

**Commits** :

```
f6d3ebb master prompt Claude Design v3.0. c27fc1f intégration v4.0 (assets premium + vrais crests). 2eda091 échelle de surfaces v4 (cartes se détachent). 61394e7 3 défauts audit v4 (1 introduit par Claude). 9a11a68 ambiance stade v4 hero + garde-fou glyphes. 59557c6 Explore/Classement/Social/Portefeuille/historique se peuplent. 0c927b7 assets v4 câblés + hologrid + missions/quiz/stands. 4f87085 audit i18n : 3 bugs EN et AR fuyaient en FR. f3dc2a6 3 goldens v4 passent en 2s (3 traps stops). f458b11 audit round 2 partial (badges 3 langues, EN-first fallback). 9f00725 audit round 2 fin — 15 sites match, search 3 langues, push i18n (0161+0162+0163).
```

**Livré** : L'intégration Claude Design v4.0 : assets premium + vrais crests remplaçant les placeholders, hologrid ambiance stade, échelle de surfaces recalibrée pour que les cartes se détachent enfin. 5 écrans majeurs (Explore/Classement/Social/Portefeuille/Historique) et 3 secondaires (missions/quiz/stands) se peuplent avec fixtures + assets v4. Audit i18n round 1 puis round 2 : EN et AR fuyaient vers FR sur badges, missions_progress, search — corrigés côté serveur via 3 migrations (0161 missions locales, 0162 badges locales, 0163 search v1 all locales) et côté client (15 sites match, EN-first fallback, push i18n). Les 3 goldens v4 verrouillent le rendu en 2s (avec 3 traps 'flutter_animate' repérés).

**Cicatrices / pièges découverts** : 61394e7 aveu direct : 'un défaut introduit par moi' dans les 3 défauts d'audit v4 — le sprint se stabilise en s'auto-corrigeant. 4f87085/9f00725 : EN et AR fuyaient en FR silencieusement — le bug était côté SERVEUR (pas juste client) : les colonnes badge.description / missions.i18n n'exposaient qu'une locale. Confirme que LAW-27 doit s'étendre aux tables SQL qui portent du texte user-facing (0161-0163).

---

## 4 · Claude Design v2 → v3 → v3.5 → v4

### v2 (S113 → S114)

**V2 (Claude Design V2.0) — livrée S114, folder `ClaudeDesignv2.0/`**

Docs source :
- `docs/RIVALA_S113_CLAUDE_DESIGN_MASTER_PROMPT.md` (291L) — le premier master prompt CTO/visionnaire écrit par Claude Code
- `docs/RIVALA_S114_AUDIT_CLAUDE_DESIGN_V2.md` (149L) — audit du livrable
- `ClaudeDesignv2.0/` (10 dossiers assets + 6 docs, 8 Mo, 177 SVG) — versé au repo en S117 par commit `e6a60b5` (avant, il vivait "hors du dépôt sur un seul disque")

**Verdict d'audit S114 (`RIVALA_S114_AUDIT_CLAUDE_DESIGN_V2.md:6`) : "~80% intégrable tel quel, 3 blocages fonctionnels, 2 régressions à ne PAS importer."**

Ce qui a été gardé (intégré dans l'app) :
- **Badges v2** : 51 codes × 2 états = 102 SVG + `registry.json`. Zéro rgba, zéro <text>, couvre les 50 codes de `rivala_badge.dart` + `div_rookie` bonus. Intégré par commit `68d919e` (S114) dans `app/assets/badges/v2/` (103 fichiers vérifiés)
- **Glyphes** (22 SVG, `currentColor` = pattern correct)
- **Coin + branding** : 2 coin SVG + 7 branding SVG
- **FX/textures** (4 fichiers)
- **Roue** : chrome uniquement — labels rendus en Flutter depuis `wheel_probability_table` serveur (blocage §3 de l'audit)

Ce qui a été REJETÉ :
- **Drapeaux du proto (17)** — régression : l'app en a **255** (`RIVALA_S114_AUDIT_CLAUDE_DESIGN_V2.md:21`)
- **Crests clubs fallback (22)** — régression : l'app en a **366** (`:22`)
- **Tap-to-earn Notcoin (+5R/tap, énergie 100)** — divergence server-authoritative (`:41-63`). Décision : **garder mécanique réelle (3 slots × 8h + pub récompensée), adopter uniquement le juice visuel** (squash, shockwave, +N flottant, odometer) branché sur `claim_power_slot`
- **8 segments roue avec valeurs gravées** — le serveur a 9 segments dynamiques via `feature_flags` (`:67-89`)
- **Google Fonts** proposé par le TODO — régression : app bundle déjà Anton+Archivo+Space Grotesk+Inter+JetBrains+IBM Plex Arabic en local
- **La proposition de reconstruire les écrans** : "l'app en a 52 déjà câblés au backend. On adopte le langage visuel, pas la reconstruction" (`:114-116`)

Bugs propres au proto v2 corrigés par Claude Design en cours de route (documentés dans `rivalaClaudeDesign4.0/HANDOFF_HISTORIQUE.md:41-52`) : glyphes invisibles (`currentColor` non résolu au `<img>` → cuits en hex), `rgba()` incompatible flutter_svg partout, badges nation refaits avec vrais drapeaux inlinés.

### v3 (S116, master prompt)

**V3 (master prompt seul) — jamais livré comme prototype physique**

Docs source :
- `docs/CLAUDE_DESIGN_MASTER_PROMPT.md` (612L) — nouvelle version du master prompt
- `docs/RIVALA_S118_CLAUDE_DESIGN_V3_PROMPT.md` (543L) — le prompt final v3.0 baptisé "prototype complet et portable"

Statut : **il n'existe PAS de dossier `rivalaClaudeDesign3.0/`** — v3 est un prompt de brief seul, jamais matérialisé côté livrable. Le fichier prototype HTML porte le nom `Rivala App V3.dc.html` mais vit dans les dossiers v3.5 et v4 (base commune).

Commits liés :
- `f6d3ebb docs(S118): master prompt Claude Design v3.0 — prototype complet et portable`
- Le prompt corrige explicitement 2 échecs de la v2 (`RIVALA_S118_CLAUDE_DESIGN_V3_PROMPT.md:276-298`) :
  1. **6.1 MINING POWER** — "PAS de tap-to-earn. La v2.0 a livré TAPE POUR MINER avec barre d'énergie 86/100 et +5R par tap. C'est faux."
  2. **6.2 ROUE** — "9 segments serveur, la v2.0 a gravé 8 segments avec des prix inventés"

Autres corrections doctrinales du prompt v3 vs v2 :
- **5 onglets plats + Social** : "La v2.0 avait supprimé l'onglet social. Le chat est une feature livrée. Il DOIT avoir son onglet." (`:149-150`)
- **Nav plate uniquement** : "IMPÉRATIF : barre PLATE. Pas de bouton central surélevé, pas de FAB encoché" (`:143`)
- LAW-13 renforcée + LAW-27 tri-lingue strict + LAW-28 anti-faux-chiffres (`:106-125`)

**Ce qui manque côté matérialisation** : rien à intégrer côté code de v3 pur — c'est la spec qui définit v3.5 et v4.

### v3.5 (dossier reçu)

**V3.5 (liquid glass + dopamine) — folder `rivalaClaudeDesign3.5/`, réponse à "ça manque de peps"**

Structure : mêmes 13 sous-dossiers d'assets que v4 (`avatars badges branding clubs coin divisions flags fx game glyphs stadiums textures wheel`), + docs (`SPECS COLORS MAPPING CLUBS HANDOFF README_V3`), + `Rivala App V3.dc.html` (2048 lignes) + `Rivala V3 - Écrans.dc.html` (galerie).

Ce que le founder a demandé (`rivalaClaudeDesign4.0/CHANGELOG_V4.md:5`) : "ça manque de peps — liquid glass iOS-26, plus de dopamine, app moins ennuyeuse, stand tipster + leaderboard atteignables en 1 tap depuis l'accueil, sub-menus plus faciles."

Ce que v3.5 livre (documenté dans `rivalaClaudeDesign4.0/CHANGELOG_V4.md:12-17` + `SPECS.md §10:48-54`) :
- **Matériau verre partout** : `rgba(13,24,34,.55-.68)` + bordure white .09-.1 + reflet spéculaire `inset 0 1px 0 white .07-.08`, `blur(14-30px) saturate(1.4-1.7)`
- **Nav pilule flottante** (12px des bords, radius 28)
- **Accès 1-tap depuis l'accueil** : 5 bulles glass (tipster ring or, classement, quêtes pastille, roue qui tourne, jeux) + carrousel "Experts à suivre"
- **Dopamine** : aurora du fond qui dérive (16s/21s), CHARGER pulsé or continu, press-scale universel (.92-.985), sheen hero, rays derrière le n°1 podium, pastilles non-lus pulsées, bannière stade sur profil
- **Fix majeur v3.5** : 43 clés i18n manquantes ajoutées (titres écrans, CTA onboarding, placeholder chat, notes roue/états)

**Statut d'intégration** : `rivalaClaudeDesign3.5/` a été livré au founder mais **le repo n'a jamais commit "intégration v3.5"** — v3.5 a été superposée par v4 avant que Claude Code ait le temps de la câbler. Assets binaires identiques entre v3.5 et v4 sur `avatars badges clubs coin fx (sauf hologrid) flags game glyphs stadiums textures wheel`, seuls **badges (102 fichiers), coin, divisions (7 blasons), hologrid.svg** diffèrent = c'est exactement le delta v4. Le prototype v3.5 est un jalon documentaire — pas une itération intégrée.

### v4 (S118 — actuel)

**V4 (UHD + web3, LA livraison courante) — folder `rivalaClaudeDesign4.0/`**

Demande founder (`CHANGELOG_V4.md:6`) : "encore plus UHD, premium, futuriste, web3 — uplift de TOUS les assets (coin, badges, couleurs), logo du coin au centre de la nav (onglet Jeux)."

Delta v3.5 → v4 (mesuré, `CHANGELOG_V4.md:19-25`) :
- **Coin R v4** : 8 facettes rotatives, double reeding (grènetis + pointillé lumineux), gravure double offset, rim 4 stops or
- **102 badges regen** : fond intérieur radial (profondeur), arc de lumière supérieur white .22, sheen renforcé .2, legendary = double rim or clair, blasons resynchronisés
- **Wheel frame v4** : 24 LED triple halo + cœur blanc, bezel or 3 stops, studs chrome 2 tons
- **App icon v4** : anneau or dégradé + ligne de lumière + glow teal
- **Hologrid web3 NOUVEAU** (`assets/fx/hologrid.svg`) — grille perspective teal, seul nouveau fichier vs v3.5
- **Nav** : l'onglet central JEUX porte le coin doré à la place d'icône générique

Docs v4 :`CHANGELOG_V4.md` (31L), `README_V3.md` (19L), `SPECS.md` (54L), `MAPPING.md` (36L), `COLORS.md` (27L), `CLUBS.md` (32L), `HANDOFF_HISTORIQUE.md` (89L)

**INTÉGRATION CÔTÉ APP (câblé, vérifié)** :

| Asset v4 | App path | Consommateur Dart | Commit |
|---|---|---|---|
| 102 badges v4 | `app/assets/badges/v2/` | `RivalaBadge` widget | `68d919e` (S114) + regen `c27fc1f` (S118) |
| Coin R + small | `app/assets/coins/v2/` | `RivalaIcons.coin` (`app/lib/shared/identity/rivala_icons.dart:33-34`) | `14cd45f` (S117) |
| 5 branding | `app/assets/branding/v2/` | `RivalaLogo`, `RivalaMark` | `14cd45f` + fix mono `61394e7` (S118) |
| 7 blasons + 7 sigils | `app/assets/divisions/v2/` | `divisions_screen.dart` | `c27fc1f` + repaint glyphes `61394e7` (S118) |
| Wheel frame/hub/pointer | `app/assets/wheel/v2/` | `rival_wheel_screen.dart` (labels serveur) | `796a5a5` (S117) → officialisé `c27fc1f` |
| Hologrid | `app/assets/fx/hologrid.svg` | `HologridBackdrop` sur Splash + Games hub + Wheel | `0c927b7` (S118) |
| Stadiums derby + night | `app/assets/stadiums/` | `hero_match_card_v18.dart:347` | `9a11a68` (S118) |
| Flames 1-3 + game/ball + game/keeper | `app/assets/fx/`, `app/assets/game/` | `field_pattern_bg.dart`, `shootout_painters.dart` | dispersés |

Preuve : `app/pubspec.yaml` déclare `assets/avatars/v2/ badges/v2/ divisions/v2/ coins/v2/ branding/v2/ fx/ stadiums/ game/ wheel/v2/` (lignes 110-140).

**Bug notable réparé en S118** (`c27fc1f`) : 94/102 badges v4 ré-avaient perdu la peinture des glyphes (`fill="none" stroke=...`) en inlinant Lucide → tous les traits retombaient sur `fill` NOIR par défaut et disparaissaient sur plaque sombre. Le même bug qu'en v2. Script consolidé (peinture dérivée du 1er stop du gradient `<id>-m`, plancher luminance .45, tous les enfants dessinables — pas juste `<path>`).

**3 goldens verts** (`v4_hologrid_divisions_golden_test.dart`) : screen_splash_hologrid, screen_games_hub_hologrid, screen_divisions_v4 (`0c927b7` + `f3dc2a6`).

### Items ouverts

**Assets v4 livrés dans `rivalaClaudeDesign4.0/assets/` mais PAS câblés côté app** :

1. **12 avatars/frames SVG** (`avatars/v2/avatar_{bolt,crown,flame,globe,shield,star,swords,target}.svg` + `frame_{bronze,gold,legendary,silver}.svg`). Copiés dans `app/assets/avatars/v2/` et déclarés au `pubspec.yaml:110` **mais aucun `.dart` ne les référence par nom** (`grep -rlE "avatar_(bolt|crown|...)"` → 0 hits). Cause : `RivalaAvatar` (`app/lib/shared/widgets/rivala_avatar.dart:40`) délègue à DiceBear runtime au lieu de servir les 8 SVG bundle. **Les 12 SVG sont morts sur étagère.**

2. **2 ambiances stade sur 4** — `stadium_cyan.svg` et `stadium_gold.svg` **jamais référencées**. Seuls `stadium_derby` (matches derby) et `stadium_night` (fallback) sont wired à `hero_match_card_v18.dart:347`. La sélection selon tag de compétition prescrite par `MAPPING.md` n'est pas complète.

3. **`fx_rays.svg` + `frame_premium.svg`** : `frame_premium.svg` déclaré au pubspec mais aucune référence Dart directe ; `fx_rays.svg` référencé uniquement en COMMENTAIRE dans `field_pattern_bg.dart:125` — la primitive Dart re-implémente la géométrie en `CustomPainter` au lieu de servir le SVG. Le fichier est un artefact documentaire, pas une source consommée.

4. **`game/scratch_foil.svg`, `game/goal.svg`, `game/timer.svg`** : le dossier `assets/game/` est déclaré au pubspec (ligne 120) mais seuls `ball.svg` + `keeper.svg` ont un consommateur Dart (`shootout_painters.dart`). Les 3 autres sont sur étagère.

**Écrans qui n'ont probablement PAS encore l'ambiance v4 complète** — ambiances v3.5 non intégrées côté code :
- **Liquid glass / matériau verre systématique** (spec `SPECS.md §10`) : l'app a un `floodlight-surface` skill/matériau S100 mais l'audit des cartes vs recette v3.5 (rgba .55-.68 + reflet spéculaire inset) n'a jamais été mené écran par écran
- **Nav pilule flottante 12px des bords, radius 28, ligne de lumière supérieure** : la doctrine parle de "nav plate" tout court — pas de trace du wrapping pilule liquid-glass dans les commits S118
- **Aurora du fond qui dérive (16s/21s)** : présence sous la forme historique, mais le tempo v3.5 exact non vérifié
- **Accès 1-tap depuis l'accueil** (5 bulles glass tipster/classement/quêtes/roue/jeux + carrousel Experts) : `59557c6` a peuplé Explore/Classement/Social/Portefeuille mais **la rangée de 5 bulles glass sous le header et le carrousel Experts** ne sont pas mentionnés dans les commits S118
- **Press-scale universel .92-.985 sur toute rangée/bouton/carte** : granularité non auditée
- **CHARGER pulsé or 2.2s continu** quand un créneau est prêt : signal dopamine v3.5 non vérifié dans MiningHero

**Régression connue mais assumée** (`9a11a68`) : "les ambiances stades v4 sont volontairement très sombres (stops #050E12 → #08131C → #0A1824, quasi noirs), conçues pour passer SOUS le contenu. Ce n'est pas le bond visuel qu'on pourrait attendre du mot stade." Le hero peut lire comme un aplat plus qu'une ambiance.

### Verdict alignement app ↔ proto

**Alignement app <-> proto v4 estimé : ~60-70% côté ASSETS, ~35-45% côté LANGAGE VISUEL v3.5.**

Ce qui EST le proto :
- **Le kit d'identité v4 est bien la source de vérité côté app** : coin, mark/wordmark, blasons, sigils, badges (avec repaint), hologrid, wheel scindé. 8/13 dossiers d'assets sont "vus" par le code Dart (par grep de références par nom de fichier).
- **Les 3 goldens v4 passent** — c'est la preuve automatisée que Splash, Games hub, Divisions sont exactement l'ambiance du proto.
- **Les corrections de doctrine v3 sont appliquées** : nav 5 onglets plate avec Social (S116), 3 slots × 8h + pub (pas de tap-to-earn), roue 9 segments serveur (5274fa1), LAW-13/27/28 audités (`f458b11`, `9f00725`).

Ce qui MANQUE pour dire "l'app est le proto" :
1. **Écran par écran, la matière v3.5 (liquid glass + dopamine)** n'a jamais été passée en revue systématique. Le prompt v3 défini 25 écrans, l'app en a 52 câblés. Personne n'a produit d'audit "écran X du proto vs écran X de l'app". C'est le trou le plus gros.
2. **12 avatars SVG + 4 frames** sur étagère : soit on décide de les servir à la place de DiceBear, soit on retire du pubspec — mais en l'état, c'est du bruit de poids d'app.
3. **2 stades sur 4 non wired** : la logique de sélection par compétition/ambiance prescrite par MAPPING.md n'est pas implémentée.
4. **Fichiers artefacts `fx_rays.svg` + `frame_premium.svg`** : re-implémentés en Dart ou jamais consommés — soit clean up, soit vraiment câbler.
5. **Aucun test golden pour Home / Pronos / Feuille de prono / Match detail / Chat** avec assets v4 → régression toujours possible à chaque commit sur ces écrans.

**Fait qui rassure** : la boucle "founder livre folder → Claude Code câble + audits" a un rythme (v2 juillet 20, v4 juillet 21, câblage jusqu'au 25). Le CHANGELOG_V4 documente ce qui a changé, `MAPPING.md` documente asset → écran, les commits sont détaillés. Le prochain sprint peut prendre `MAPPING.md` comme checklist et fermer les 5 items ci-dessus en ~1 semaine.

**Fait qui inquiète** : le founder juge encore le rendu "cheap" (contexte `2eda091:14` "cause concrète du ressenti cheap que le founder signale depuis des mois") et le commit S118 `9a11a68` admet "le gain est SUBTIL, ce n'est pas le bond visuel qu'on pourrait attendre du mot stade". Les assets v4 sont là, mais **l'ambiance globale reste bridée par la doctrine "l'ambiance passe SOUS le contenu"** — le proto v3.5 dit l'inverse (dopamine partout, aurora qui dérive, glass saturé). Il y a une tension non résolue entre "premium calme" doctrinal et "peps futuriste web3" que le founder a demandé.

---

## 5 · Roadmap — M+2sem, M+6sem, pré-launch

### Où on est aujourd'hui

**HEAD** : `9f00725` — 2026-07-26 (S118 audit round 2 clos). Suite complete **343 verts** (commit body 9f00725), analyze 0/0, i18n `1164×3`, migrations `0001→0163` append-only propres. 797 commits, 121 docs.

**Livre a date, en local (mode demo)** :
- **Design system v4.0 cable** : assets Claude Design v4 integres (`c27fc1f` "integration v4.0", `2eda091` "echelle surfaces v4", `9a11a68` "ambiance stade v4", `0c927b7` "assets v4 + hologrid missions/quiz/stands"). Coin+logo coherents en italique (S117 `14cd45f`), roue+tir au but sur assets v4 (S117 `796a5a5`).
- **Mode demo peuple l'app** (`docs/RIVALA_S116_DEMO_WIRING_MAP.md`) : `core/demo/demo_mode.dart` = garde-fou unique + `demo_fixtures.dart` (1542 lignes, 12 matchs 3 jours dont 3 live incl. Raja-Wydad+Clasico, 8 pronos, 20 classement, 6 tipsters, 5 salons 15 msgs, 15 tx, mining ledger reellement SHA-256 chaine) — commits `356c1b0`+`b3d2779`+`59557c6`+`0c927b7`. Le founder VOIT enfin une app vivante sur `127.0.0.1:8899` (script `serve_mobile_web.ps1`).
- **Economie 100% server-authoritative** (S114 D1→D17 clos) : RLS colonne-verrouillee (0156), catalog cosmetics serveur (0157), montants parrainage en flags (0158), shootout cap flag qui mord (0159, D12 tranche `ccedb98`), mining_blocks indexe (0160).
- **i18n durci en profondeur** (S118) : 3 bugs round 1 (`4f87085` missions/badges/notifications EN-fallback), 9 findings round 2 confirmes/resolus (`f458b11` + `9f00725`: 15 sites match names via `getLocalizedHomeTeamName`, migration 0161-0163 exposent EN/AR partout, search_v1 tsvector 3-langues, push notification cron re-cable sur les 6 champs raw).
- **Doctrine 18+ acte partout** (S117 `e312bbc` DA-1) : plus de contradiction ASO(12+)↔age_gate_hint(18+).

**Ne tourne PAS encore** (design decide, code pas migre) :
- **Refonte navigation en 5 hubs plats** (S116 DECISION 1 revisee, `docs/RIVALA_S116_DECISIONS.md:94-122`) — barre cible `Accueil · Pronos · Jeux · Social · Profil`. L'app est encore sur l'ancien `StatefulShellRoute` (5 branches historiques, cf. CLAUDE.md L24). C'est la **passe P4 du master plan S116** — bloque tout hub Pronos/Jeux/Social propre en dessous.
- **Gems 💎 (hard currency)** — decide en S117-B §1, pas encore construit. Rails P1 : `profiles.gems_balance` server-only, `credit_gems/debit_gems`, ledger `gem_transactions`, `verify-receipt` credit Gems, `cosmetics.premium_only`, stands re-prices en Gems (contourne Stripe-Maroc mort).
- **Hub NEWS** (S116 passe P9) : zero fichier, zero route, RSS-ingest a construire. Risque documente : aucun RSS arabe (Kooora/Yallakora/FilGoal) verifie.

**Positionnement** : evergreen post-WC2026, **launch cible septembre 2026** (S117-B, 2026-07-20 recentrage founder). Portee elargie : accelerateur d'acquisition monde via narrative airdrop (SEA/LatAm/TR/NG/IN).

### Blockers launch septembre 2026

**Le blocker n°1 est structurel et non-technique** (`docs/RIVALA_S115_REMISE_EN_QUESTION_CTO.md:10-36`) : **Rivala n'a jamais touche la realite**. Verifie 2026-07-19 :
- **Aucun projet Supabase prod n'existe** (le seul projet du compte = `moneybotos`, INACTIVE, autre venture).
- Aucun `supabase.co` URL dans le repo hors node_modules ; `main.dart:19-23` pointe fallback local `127.0.0.1:54321`.
- **Aucun build release n'a jamais tourne** — `main.dart:119-123` throw sans dart-defines.
- Les **163 migrations n'ont jamais ete appliquees sur aucune base**.
- Zero compte Apple Developer, zero Play Console, zero domaine, zero cle API-Football, zero AdMob prod (IDs de test dans `AndroidManifest:56` + `Info.plist:79`), zero FCM/Sentry/PostHog.

**Blockers founder-only pour launch septembre 2026** (source consolidee `docs/RIVALA_HUMAN_ACTIONS_REPORT.md` + `RIVALA_S103_PRODUCT_READINESS.md:50-58` + `RIVALA_S117B_ADDENDUM.md:6-11`) :

| Ordre | Action | Cout | Delai | Bloque |
|---|---|---|---|---|
| 1 | **HUMAN-CARD** carte USD virtuelle (Wise/Revolut) | 0$ | 1-2j | tout le reste (Maroc refuse par Apple/Google/Vercel) |
| 2 | **Etape 0 S115** creer projet Supabase `rivala-prod` (eu-west-1) | 25$/mo | 10 min | 163 migrations, 27 EF, TOUT le server |
| 3 | **HUMAN-A** Apple Developer Program | 99$/an | **3-5j review** | TestFlight, App Store, TEAM_ID deep-links — **plus long pole** |
| 4 | **HUMAN-B** Google Play Console | 25$ one-shot | 1-2j | Android release, assetlinks.json SHA-256 |
| 5 | **HUMAN-E** domaine `rivala.app` + DNS Vercel | 12$/an | 1-24h DNS | privacy URL, deep links, OG |
| 6 | **HUMAN-D** API-Football (Pro 19$ ou Ultra 79$) | 19-79$/mo | 1h | **l'app est vide sans fixtures — pas de matchs, pas de pronos, pas de derby** |
| 7 | **HUMAN-J** Firebase + FCM service files | 0 | 1h | push retention, cron win-back |
| 8 | **HUMAN-K** Sentry DSN | 0-26$/mo | 30min | visibilite crashs prod |
| 9 | **HUMAN-H/I** SKUs IAP Apple+Google (`rivala.coins.starter/popular/fan/pro/legend` + `rivala.pro.weekly` + `rivala.pass.wc2026` a renommer evergreen) | 0 | 1h | monetisation |
| 10 | Placeholders a remplacer : `YOUR_PROJECT_REF` (0105/0113), `TEAM_ID` (assoc), SHA-256 (assetlinks), AdMob prod app IDs | code | 15min | universal links, cron, ads compliance |
| 11 | **HUMAN-M** 96 screenshots stores (4 devices × 3 langues × 8 surfaces) | tps | jours | soumission Apple |
| 12 | Privacy Policy + Terms publies (drafts prets dans `web/`) | 0 | 1h | soumission stores |
| 13 | Questionnaire Apple + IARC : **18+, Simulated Gambling Frequent/Intense** (arme argumentaire `docs/RIVALA_S117_AGE_RATING.md:22-77`) | 0 | 30min | note stores |

**Cout mensuel run-rate post-setup** : ~70-140$/mo (Supabase Pro + API-Football + Sentry + domaine). One-shot ~130$ + Apple 99$/an.

**Blocker code restant coeur (P0)** : le **verdict S103 tient toujours** — cote logiciel c'est PRET, dependance uniquement founder. Les seules dettes code qui pourraient ecraser P10 : (a) refonte des hubs pas encore migree, (b) Gems pas construite (mais **flag OFF-able**, non-bloquant pour launch), (c) hub NEWS a zero (**peut lancer sans si Accueil s'auto-suffit**).

### M+2 semaines

**Objectif M+2sem : atteindre la DoD P10 "LOCAL 100%"** — la seule porte vers les demarches stores (S117-B §3). Aujourd'hui on est ~60% dedans (mode demo + fixtures + assets v4 branches).

**Technique (Claude, non-bloquant founder)** :

| # | Item | Preuve/ref |
|---|---|---|
| 1 | **Cloturer audit S118 round 3** : stands + leaderboard + economy-flags (annonce dans `9f00725` commit body). Meme workflow adversarial round 2 = 12 agents, verificateur skeptique par finding. | commit 9f00725 tail |
| 2 | **Passe P10 seed enrichie** : ecrire `scripts/run_local_full.ps1` (une commande leve `supabase start` + `functions serve` + Flutter web `LOCAL_VIEW`, ouvre 127.0.0.1:8899). | S117-B §3 |
| 3 | **Peupler les ~9 providers encore VIDE + les ~45 PEND** restants (carte S116_DEMO_WIRING_MAP) — apres S116 `b3d2779` on a debloque 8 providers cle (matchs×5, coinBalance, featureFlag, profil, mining, ledger, transactions, tipsters). Restent Explore/Classement/Social/Portefeuille (partiellement fait `59557c6`) + les 5 fail-soft. | S116_DEMO_WIRING_MAP.md L34-52 |
| 4 | **Refonte hubs — passe P4** : migrer `StatefulShellRoute` vers barre plate `Accueil · Pronos · Jeux · Social · Profil` (decision revisee S116 DECISION 1). Demanteler Arene en 3 segments internes `Matchs / Mes picks / Tipsters&Stands`. Redirections legacy pour zero regression. **Founder-gated** (structurel). | S116_DECISIONS.md:94-122 |
| 5 | **Hub Pronos passe P5** : implementer la spec `RIVALA_S116_PRONOS_SCREEN_SPEC.md` (date rail, sticky headers ligue, chip "Ferme bientot" 3 paliers, auto-lock au coup d'envoi, filtres 3-etats `Suivis/Tout/Live`) + D13 (afficher vraie regle promotion victoires+win-rate 30→60%, corriger `profile_panels.dart:154`). | S116_MASTER_PLAN.md §PASSE 5 |
| 6 | **Purge mocks S109 (LAW-28)** : `getMatchH2H` (hash%5 deguise, LAW-13), badge H2H `2.1` en dur, `matchCommentaryProvider`, pings map, stade `my_club`. Rendre vide plutot que faux tant qu'API pas branchee. | S116_MASTER_PLAN.md §PASSE 10 |
| 7 | **UI admin parrainages fraud/review** (constat S114 §b : parques sans moyen de traiter — dette d'exploitation qui exploserait a la beta). | S116_MASTER_PLAN.md §PASSE 13 |

**Founder-gated (a demarrer en parallele — les delais courent)** :

| # | Action | Delai | Cascade |
|---|---|---|---|
| A | **Carte USD virtuelle** (Wise/Revolut) | 1-2j | debloque B/C/D/E |
| B | **Apple Developer Program** (99$/an) | **3-5j review — plus long pole, a lancer J0** | TestFlight |
| C | **Play Console** (25$) | 1-2j | Android internal testing |
| D | **Domaine rivala.app + DNS Vercel** | 1-24h | deep links, privacy URL |
| E | **DECISION Gems** : GO/NO-GO construire les rails Gems flag-gates OFF ? (S117-B §1 recommande GO — resout Stripe-Maroc mort pour stands via IAP Apple/Google) | 10min | passe P1 economie |
| F | **DECISION hubs** : valider architecture plate (S116 decision revisee) — bloque passe P4 tant que pas confirme. | 10min | tout Pronos/Jeux/Social propre |

### M+6 semaines

**Objectif M+6sem : app 100% fonctionnelle en local, toutes fonctions vertes** (DoD P10 stricte) — pret pour **Etape 1-5 du runbook S115** (deploiement Supabase reel + beta URL partageable sans stores).

**Technique (les passes P1→P13 du master plan S116, ordonnees)** :

| Passe | Livrable | Priorite |
|---|---|---|
| **P1 economie + Gems** | Rails Gems (schema, credit/debit, ledger separe exclu auto-mine, verify-receipt) flag OFF ; `cosmetics.premium_only` ; stands re-prices en Gems ; halving unifie (double schema `mine_block`↔trigger 0123) + `verify_mining_chain` ; `RIVALA_TOKENOMICS_v1.md` trilingue narrative engagement sans mot "token". | P0 |
| **P2 RTL + timezone** | Resets quotidiens (roue/scratch/POWER/shootout) et countdowns en **heure locale user** (bug UTC `0159:60`) — enable la portee mondiale. Verifier glyphes directionnels (trending-up, share, link) miroites arabe. | P0 |
| **P6 hub Jeux** | 5 mini-jeux avec langage visuel v4, brancher capacites serveur orphelines (`ad_coin_topup_amount`, `ad_derby_dd_discount_pct`). D12 deja clos `ccedb98`. | P0 |
| **P7 hub Social** | Chat + tipsters/stands fusion 2 segments, badges de role, StandHeroBanner domicilie. | P0 |
| **P8 hub Profil** | Unifier les 2 boutiques cosmetiques (avatar_shop_screen lit `cosmetics` serveur), brancher premium 5000 coins (RPC `activate_premium_coins_v1` existe, aucun bouton). | P1 |
| **P9 hub Accueil + NEWS** | Fil actu RSS ingere serveur + pg_cron (0$/mo, Newsdata.io backup arabe 200req/j gratuit). ⚠️ Verifier a la main /rss sur Kooora/Yallakora/FilGoal/Goal Arabic/beIN Arabic. Si arabe sans flux : Newsdata payant 25€/mo obligatoire. **Aussi : creer cron `sync-live-scores` (EF existe, personne ne l'appelle S109).** | P0 |
| **P11 web companion** | 13 pages Next.js meme palette/langage/primitives — surface de demo du founder. | P1 |
| **P12 design system dette** | RivalaButton sur ~27 constructeurs restants (par feature, jamais sweep — casserait 40+ goldens). Passes radius/opacite/spacing hors-grille. | P2 |
| **P13 outillage** | Ecran de sante (quels flags sont lus, quels crons tournent). | P2 |
| **Ligues elargies** | `sync-fixtures` whitelist etendue aux geos web3 : Brasileirao, Liga MX, Super Lig, ligues asiatiques (accelerateur airdrop). | P1 |
| **Sim v2 mix geo eCPM** | Modeliser tier-1 rewarded 15-40$ vs SEA/LatAm 2-5$ (pas MENA+FR seul). Trancher decision founder `ad_bonus_daily_coin_cap ≈ 600` (S103 §4). | P1 |
| **i18n slots** | Preparer structure ES/PT-BR/TR/ID (pas traduction forcee v1). | P2 |

**Founder-gated (a caler dans la fenetre)** :

| # | Action | Timing optimal |
|---|---|---|
| G | Supabase Pro EU-Frankfurt + signer DPA | S+3 |
| H | **API-Football key** en dev → seed staging avec vrais fixtures | S+3 |
| I | Firebase project + FCM service files | S+4 |
| J | Sentry DSN + PostHog key | S+4 |
| K | AdMob production app IDs (remplacer test IDs) | S+5 |
| L | Arabic native-speaker QA (~40$ Fiverr, `ar.json` 1164 keys) | S+5 |
| M | Trancher cap emission ad-max (DECISION-1 S94/S102, ~600 pour ramener ad-max farmer dans fourchette skill) **AVANT** activer `mining_chain_v2` prod (sinon ledger inflate part dans snapshot airdrop) | S+5 |
| N | B2B stand-advertiser contract template | S+6 |
| O | Curer les 5 marquee matches → `feature_flags.marquee_match_ids` | S+6 |

**Etape 1-5 runbook S115** (Claude, MCP Supabase, une session) : appliquer 163 migrations dans l'ordre (attendu : echecs sur la semantique cumulee jamais executee — chaque echec = fix append-only en `RIVALA_S115bis`), deployer 27 EF, `get_advisors(security)` + `get_advisors(performance)`, seed minimal fixtures MENA+EU top-5, smoke E2E reel.

### Séquence pré-launch

**Objectif : soumission stores + launch public septembre 2026**. Une fois DoD P10 verte + comptes/keys fournis, la fenetre pre-launch se sequence en 3-4 semaines :

**Semaines -6 a -4 : beta fermee URL-only (pas de stores)**
- Build release web avec vrais dart-defines : `flutter build web --release --dart-define=SUPABASE_URL=https://<ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon>` — **premiere fois qu'assert `main.dart:119` passe en 115 sessions**.
- Deployer Vercel/Netlify statique → URL partageable **20-50 joueurs communaute founder** (S115 §P1).
- Smoke E2E reel : signup → onboarding (4 ecrans max, langue → 3 favoris → 1er prono offert → compte APRES, cf. S116 §3bis) → 1 pick → wheel → scratch → shootout → claim POWER (web = ×0.5 sans pub, attendu) → parrainage 2 comptes → verifier `coin_transactions` + `mining_blocks` en base.
- **Mesurer, pas deviner** (S115 P1) : D1/D7, pubs/DAU, complétion onboarding, funnel parrainage. **C'est la que les hypotheses H1/H2/H6 vivent ou meurent** (S115 §2).
- Activer `mining_chain_v2` staging → drift=0 → prod (S98 §4, prerequis snapshot airdrop propre).
- **GEL DE PERIMETRE** (S115 P2) : park stands B2B, contests, voice rooms, voice rooms, saisons battle-pass, premium-en-coins-bouton, toute nouvelle surface. Keep : pronos + leaderboard + mining + wheel/scratch/shootout + missions + parrainage + chat basique.

**Semaines -4 a -2 : cascade stores** (Apple review = plus long pole, ~3-7j)
- **App Store Connect + Play Console** : creer les 7 SKUs IAP definitifs (`rivala.coins.starter/popular/fan/pro/legend` prices 0.99/4.99/9.99/19.99/49.99$ + `rivala.pro.weekly` 1.49$ + `rivala.pass.evergreen` 9.99$ — renommer les WC2026 (S117-B).
- **Questionnaire age** : recopier tableau `docs/RIVALA_S117_AGE_RATING.md:52-77` verbatim — Simulated Gambling **Frequent/Intense**, Gambling real money **Non**, UGC Oui, developer minimum age **18**. Verifier note **18+ obtenue AVANT** de preparer les screenshots.
- **96 screenshots** (HUMAN-M) : 4 devices × 3 langues × 8 surfaces. Biggest content lift. Faire depuis LOCAL_VIEW + fixtures demo enrichies.
- **ASO metadata** trilingue FR+EN+AR (evergreen, zero WC2026, zero mot "paris/bet/رهان" LAW-13).
- **Notes reviewer a joindre** (S117 §5) : R-Coins virtuels non-echangeables, mini-jeux hasard emettent zero valeur monetisable, rang gagne exclusivement par pronos, age gate 18+ dur au premier lancement, `copy_audit.py` interdit auto le lexique jeu d'argent 3 langues.
- **Privacy Nutrition (Apple) + Data Safety (Google)** — declarer : analytics (PostHog), crash (Sentry), ads (AdMob/ATT), push (FCM).
- **`PrivacyInfo.xcprivacy`** pour required-reason APIs (iOS 2024+ obligatoire).

**Semaines -2 a -1 : activation crons + tokenomics live**
- Crons Supabase : `sync-fixtures` (whitelist elargie), `sync-live-scores` (nouveau, EF existait sans caller), `reactivation-push-cron` (S118 F6 fix push-i18n applique), `keep-warm` (0088), `leaderboard-cron` (revoke publique 0154).
- Flag `wc2026_mode` confirme **OFF** en prod.
- Battle pass : creer la ligne `battle_passes` de la vraie saison (fenetre starts_at/ends_at).
- Q7-Q21 device-QA humain (S103 §7) : Derby avec fixtures reelles, market-concentration ×0.7 sur 5 accounts, paid stand checkout→placement→expiry, 30-picks/day cap serveur, layout RTL Derby/MyClub/mining sans overflow, push H+18/D+3 iOS+Android, IAP sandbox 2 stores, universal links `rivala.app/r/CODE`.

**Semaine -1 a J0 : marketing + go-live**
- Soumission Apple **D-7 minimum** (review lag).
- Curation editoriale : 5 marquee matches → `feature_flags.marquee_match_ids`.
- Stand pricing sign-off ladder 9-499$ (0016).
- Marketing acquisition : narrative airdrop (SEA/LatAm/TR/NG/IN — les geos web3) + MENA halal-friendly + francophonie ; **repondre a H6** (d'ou viennent les 100 premiers users ?).
- Post-launch immediate (v1.1) : Stripe Atlas LLC devient optionnel (Gems payes en IAP contournent Stripe-Maroc mort), Rive animations polish, referral fraud UI si beta l'a stressee.

### Audits ouverts (S118 round 3)

**Audit S118 en cours** (workflow adversarial spawn parallele, verificateur skeptique par finding, default `refuted=true`) :

**Round 1 clos** (`4f87085`) : 3 bugs i18n confirmes/resolus
- F1: `get_missions_with_progress_v2` n'exposait pas `name_en/description_en/description_ar` → hub Jeux sans titre pour user EN. Fix `0161`.
- F2: badges `description_fr` seul depuis 0011 → EN/AR voyaient FR partout. Fix `0162` ADD COLUMN + backfill.
- F3: EN-first fallback des convenience getters RivalaMatch.

**Round 2 clos** (`f458b11` + `9f00725`) : 9/9 findings resolus
- F1-F3 badges : 3 langues + EN-first fallback partout (badge grid, detail sheet, semantics, share, tooltip).
- F4-F5-F8-F9 match team names : 15 sites migres vers `context.getLocalizedHomeTeamName(match)` — home_hero_section, hero_match_card_v18, featured_match_hero_card, active_predictions_rail, match_marketplace_screen, match_trade_detail_screen, trading_history_screen, prediction_sheet, profile_pin_editor_sheet, tutorial_pick_screen, app_router.
- F6 reactivation-push-cron : passait `title:copy.title` single-language a `send-push-notification` qui attend 6 champs raw → FCM push vide + audit `notifications` rows locales NULL. Fix : spread `variant.title_*/body_*` verbatim, `localizedCopy` helper devenu dead code, supprime.
- F7 search_v1 : migration `0163` widen SELECT + tsvector regenere 3 langues (avant : Arabic query ne matchait jamais) + `SearchMatchResult` refactored resolvers.

**Round 3 a lancer prochaine session** (annonce commit body `9f00725`) :
1. **Stands** — verifier i18n locales stand names/descriptions, RLS access, prix serveur (le S114 D1 economy audit avait ferme les prix client mais pas re-audite stands specifiquement post-S118 pattern).
2. **Leaderboard** — verifier les rows profiles fusionnees `profiles!inner{…}`, les 3 langues de `country_name/league_name` sur country-war/hall-of-fame, les fallbacks EN/AR quand un joueur n'a pas set son country locale.
3. **Economy-flags** — audit exhaustif des 13 flags "finances mais jamais branches" (constat S114 §c) : quels flags sont lus par le client, quels ne le sont pas, quels devraient ; verifier `contest_entry_cost`, `ad_coin_topup_amount`, `ad_derby_dd_discount_pct`, `premium_coins_price` (RPC `activate_premium_coins_v1` existe sans bouton), etc.

**Audits deja consommes non re-executer** (S103 §5) — S94 B1-B15 economie serveur, S96 stack map, S97 IA remap, S98 chain plan, S100 signature kit, S101 copy lexicon, S102 econ resim, S109 data-truth matrix, S110 design token doctrine, S114 contrats serveur-client (D1-D17 clos), S115 remise en question totale.

**Dettes assumees non-bloquantes** (S103 §3) :
- Cloth-warp FragmentShader (flagship P2) — non commence, risque plateforme, fallback prudent prevu.
- Maquettes dupliquees ×4 (`rivalaClaudeDesign3.5/`, `4.0/`, `stitch/`, `claude_design_v11`) — a consolider.
- Rollout RivalaTokens ThemeExtension sur ms ad-hoc restants (adopte sur ArenaCard/63 sites).
- `copy_audit.py` ne scanne pas les literaux Dart de labels — durcissement fait v18.3.45 (S118 le renforce mais tout nouveau motif de fuite doit etre **enseigne au script, pas juste corrige** — CLAUDE.md L127-128).
- copy_audit i18n : chaque nouveau pattern → apprendre au script (leçon payee dans CLAUDE.md).

---

## 6 · Inventaire des 121 docs — classification

**Répartition** : total=122 · current=20 · needs_update=21 · archive=78 · delete=3

### À GARDER — doctrine active

- **`docs/rivala_master_blueprint.md`** — Vision produit canonique 'Enter the Arena' (FotMob×Discord×FUT). Explicitement pointe par CLAUDE.md comme source de verite produit.
- **`docs/BRAND.md`** — Brand canon (palette #050E12/#14E7B8, no-purple, taglines FR/EN/AR). Reference vivante par S100/S110/floodlight-surface skill.
- **`docs/BRAND_VOICE.md`** — Guide de voix, encore applique par le skill copy-dopamine et par LAW-13.
- **`docs/RIVALA_TOKENOMICS_V1.md`** — Source de verite tokenomics R-Coins/mining_blocks/airdrop. Reference par S103, S117B, disclaimer store.
- **`docs/RIVALA_S100_SIGNATURE_KIT.md`** — Contrat visuel (Floodlight, Numerals, Minted Stub, Division Materials, LED). Skill floodlight-surface le charge; S110/S117B/S118 s'y appuient.
- **`docs/RIVALA_S101_COPY_LEXICON.md`** — Lexique dopamine + web3 (fr-tu, rouges LAW-13). Le skill copy-dopamine est la version condensee de ce doc — LE consommer directement quand on ecrit du user-facing.
- **`docs/RIVALA_S105_PREMIUM_CRAFT.md`** — 12-rule checklist premium (spacing/radius/contrast). Applique a chaque ecran; sert d'outil golden pour la refonte S110→S118.
- **`docs/RIVALA_S110_DESIGN_TOKEN_DOCTRINE.md`** — Doctrine tokens Linear-8pt/M3 encore en vigueur — enforced sur les passes UI courantes. AppSpacing/AppRadius/AppElevation vivants dans le code.
- **`docs/RIVALA_S115_REALITY_BOOTSTRAP_RUNBOOK.md`** — Runbook 'passer du repo a la realite' — pas encore execute (S117B: 'aucun Supabase prod'). Actionnable des que le founder cree le projet.
- **`docs/RIVALA_S115_REMISE_EN_QUESTION_CTO.md`** — Red-team foundational qui a declenche le pivot S116 (app locale d'abord). Toujours d'actualite tant que Supabase prod n'existe pas.
- **`docs/RIVALA_S116_MASTER_PLAN.md`** — PLAN DE REFERENCE explicite du repo. 'Toute session le lit d'abord, execute la passe non terminee la plus haute'. Actif jusqu'a DoD locale (P10).
- **`docs/RIVALA_S116_DECISIONS.md`** — Arbitrages architecturaux (5 onglets, D12). Decisions tranchees et executables — pas d'obsolescence.
- **`docs/RIVALA_S116_DEMO_WIRING_MAP.md`** — Carte de branchement demo LOCAL_VIEW pour peupler tous les ecrans en local (Passe P10). Direct input pour l'objectif S117B 'app finie en local'.
- **`docs/RIVALA_S116_PRONOS_SCREEN_SPEC.md`** — Spec ecran Pronos (Passe 5) — encore a executer, references sourcees FotMob/Material.
- **`docs/RIVALA_S117_AGE_RATING.md`** — Piece de conformite 18+ (Apple 5.3.4, IARC). Argumentaire vivant pour repondre aux reviewers.
- **`docs/RIVALA_S117B_ADDENDUM.md`** — Recentrage founder 2026-07-20 : launch glisse a septembre, aucun compte store, tout en local. C'est LA doctrine active actuelle.
- **`docs/RIVALA_S118_CLAUDE_DESIGN_V3_PROMPT.md`** — Brief Claude Design v3 EN COURS d'execution (HEAD = 9f00725 S118 audit round 2). Prototype cible pret a porter.
- **`docs/RLS_PATTERNS.md`** — Reference des patterns RLS, encore enforced par le CI assertion de 0084. Chaque nouvelle migration RLS s'y aligne.
- **`docs/REALTIME_PATTERNS.md`** — Arbre de decision Postgres Changes / Broadcast / Presence. Toujours consulte quand un ecran doit passer en realtime.
- **`docs/HAPTIC_TAXONOMY.md`** — Taxonomie haptique 6-niveaux, encore possedee par audio_haptic_service.dart. Les helpers semantiques (coinEarn, pickLock) tapent dessus.

### À METTRE À JOUR — 1-3 sections stale

- **`docs/DOC_INDEX.md`**
  - *stale* : Cite 'la migration actuelle 137' — on est a 162. Aucune section S100→S118 (60+ sprints de refonte visuelle absents de l'index). Le tableau des 'docs a lire' pointe encore vers S94 comme worklist courant.
  - *fix suggéré* : Regenerer l'index post-tri : recategoriser par 3 buckets (LIVE / ARCHIVE / RUNBOOKS), pointer explicitement vers S116_MASTER_PLAN comme entry point courant, retirer les refs sprints S88-S104 archives.
- **`docs/RIVALA_HUMAN_ACTIONS_REPORT.md`**
  - *stale* : Dated 2026-05-29, launch target '13 June 2026 (WC2026) → ~2 weeks'. Le launch a glisse a septembre 2026 (S117B). Toute la critical path 2-weeks est morte.
  - *fix suggéré* : Refaire integralement contre S117B addendum + S115 reality runbook : actions bloquantes = creer projet Supabase, valider IARC 18+, creer comptes stores. Pas plus de 10 items.
- **`docs/CHANGELOG.md`**
  - *stale* : Derniere entree S88 (2026-05-26). Manque 30 sprints (S89 → S118) et 100+ commits (dont S100 signature kit, S104 0153 RLS chat, S110 tokens, S115-S118 pivot local).
  - *fix suggéré* : Bulk-append les entrees S89-S118 par sprint (une section chacune, commit hashes en cluster). Ou basculer sur git log automatise + tags de version.
- **`docs/ARCHITECTURE.md`**
  - *stale* : Dated 2026-04-23, 'S69 repo-truth hardening'. Ne mentionne pas les 5 tabs S97, les 5 signatures S100, l'infra tests Windows (junction C:\RivalaNoSpace).
  - *fix suggéré* : Rewrite avec les chiffres actuels (162 migrations, 29 EFs, 331 .dart, 5 onglets, 3 locales, PowerShell-only tests) et pointer vers rivala_master_blueprint pour la vision.
- **`docs/DB_SCHEMA.md`**
  - *stale* : Dated 2026-04-23, base '49 committed migrations'. Ecart de 113 migrations (49 → 162). Tables mining_blocks/v2, coin_transactions, feature_flags, trust_score absentes.
  - *fix suggéré* : Regenerer par introspection de la base locale (`pg_dump --schema-only`) et lister par domaine (economy/social/games/tokenomics).
- **`docs/REPO_MAP.md`**
  - *stale* : Snapshot 2026-04-23, 393 fichiers trackes. Aujourd'hui ~700+ (331 .dart, 162 migrations, 29 EFs, 121 docs, dossier web + rivalaClaudeDesign3.5/4.0).
  - *fix suggéré* : Regenerer via `git ls-files | wc` + arbre par top-level directory. Utile comme carte d'entree pour un nouveau dev.
- **`docs/API_CONTRACTS.md`**
  - *stale* : Dated 2026-04-23, mentionne 25 EFs. Aujourd'hui 29. RPC set drift (get_mining_dashboard IDOR fix 0130, trust_score 0155, halving 0115 pas documentes).
  - *fix suggéré* : Bulk-refresh en scannant supabase/functions/*/index.ts + supabase/migrations/*.sql grep 'CREATE.*FUNCTION'. Ajouter les 12 error codes IAP.
- **`docs/RIVALA_ARCHITECTURE_MAP.md`**
  - *stale* : Snapshot 2026-05-19, 98 migrations. Aujourd'hui 162. Ecart de 64 migrations non refletees dans le map fullstack.
  - *fix suggéré* : Regenerer sur HEAD 9f00725 avec les vrais chiffres (S96 stack map est plus recent 2026-07 mais deja obsolete lui aussi).
- **`docs/HOOK_MODEL_RIVALA.md`**
  - *stale* : Dated 2026-05-16. Modele Hook (Trigger→Action→Reward→Investment) toujours valide mais les ecrans references (chatrooms, wheel, POWER) ont bouge depuis S97 remap et S100 refonte visuelle.
  - *fix suggéré* : Retable rapide (1 pass) : verifier que chaque loop citee existe encore, ajouter Derby (0127) et TOTW (S104), retirer les loops WC2026-locked.
- **`docs/DEPLOYMENT_RUNBOOK.md`**
  - *stale* : Dated 2026-05-15, structure Supabase/Vercel/stores encore valide mais les dates de launch (juin) et l'ordre exact des etapes sont perimes par S117B (launch septembre, tout local d'abord).
  - *fix suggéré* : Ajouter une section 0 'Prealables S117B : app locale verte avant de deployer quoi que ce soit'. Reorganiser en 3 phases : provision (S115 runbook), staging, prod.
- **`docs/PRICING_MATRIX.md`**
  - *stale* : Dated 2026-05-16 pre-launch. IAP tiers definis mais le launch a glisse — arbitrages pricing peuvent avoir change (Kalshi/Polymarket $24B/mois, S117B mentionne des ajustements).
  - *fix suggéré* : Verifier que les 7 IAP catalog rows en base (0007 + iap_catalog.dart) matchent encore la matrice. Sinon refaire par tier PPP.
- **`docs/PRE_LAUNCH_QA.md`**
  - *stale* : 50 items manual QA. Structure encore valide mais dates de sign-off, versions cibles et la date de launch (10 juin) sont perimes.
  - *fix suggéré* : Reset des dates, versionner comme template QA_TEMPLATE.md, ajouter les blockers post-S104 (RLS chat, trust_score) qui n'existaient pas au moment de la redaction.
- **`docs/ASO_STRATEGY.md`**
  - *stale* : Dated 2026-04-18 pre-refonte. Positionnement encore valide mais le titre '+ Predictions' peut poser probleme avec la classification 18+ decidee en S117.
  - *fix suggéré* : Aligner sur S117 (18+ assume), retirer toute reference WC2026 (S97 remap → evergreen), tenir compte du recentrage 'gamified social layer sur le prediction boom'.
- **`docs/ASO_METADATA.md`**
  - *stale* : Dated 2026-07-20 (recent, S117). Aligne sur 18+. Mais deviendra stale des la premiere iteration store — a versionner par soumission.
  - *fix suggéré* : OK pour maintenant, mais renommer en ASO_METADATA_v1.md a la premiere submission pour lock. Sinon reste NEEDS_UPDATE au fil de S118+.
- **`docs/RIVALA_S109_DATA_TRUTH_MATRIX.md`**
  - *stale* : Snapshot 2026-07-13 real-vs-mock. Encore utile comme reference mais la classe A/B/C des repos (S116 demo wiring) a evolue depuis + le blocker sync-live-scores cron n'est peut-etre plus le meme.
  - *fix suggéré* : Rafraichir avec les 3 classes S116 (PEND/VIDE/FAIL-SOFT), croiser avec le status LOCAL_VIEW actuel. Peut aussi etre archive si S116_DEMO_WIRING_MAP l'a totalement absorbe.
- **`docs/RIVALA_S104_TRUST_SCORE.md`**
  - *stale* : Formule 0155 shippee, encore valide. Mais les poids par defaut n'ont jamais ete calibres sur donnees reelles (Supabase prod n'existe pas encore).
  - *fix suggéré* : Marquer 'formule stable, poids provisoires' en haut. A revisiter apres S115 (donnees reelles disponibles).
- **`docs/SENTRY_RUNBOOK.md`**
  - *stale* : Dated 2026-05-16. Backup contact 'to be defined', URLs et vault 1Password may drift.
  - *fix suggéré* : Verifier acces avant le prochain incident, definir backup contact, ajouter les 3 canaux d'alerte S117B (email/telegram/push).
- **`docs/INCIDENT_RUNBOOK.md`**
  - *stale* : Dated 2026-05-16. Sev matrix OK. Launch dates et 24/7 on-call bases sur 10 juin — a re-baser sur septembre.
  - *fix suggéré* : Refresh dates, ajouter le pattern S104 (RLS permissives OR = casse silencieuse) comme incident-type prevu.
- **`docs/IMPELLER_VALIDATION.md`**
  - *stale* : Dated 2026-05-16. Runbook Impeller valide, Flutter 3.41 supporte, mais references API 29+ Android peuvent avoir bouge.
  - *fix suggéré* : Verifier commande de release sur Flutter 3.41, ajouter le pattern goldens Windows-only.
- **`docs/PERF_MONITORING.md`**
  - *stale* : Dated 2026-05-16. Budgets v15 (frame times, TTFB) toujours cibles mais aucune mesure prod (Sentry pas connecte, S115).
  - *fix suggéré* : Marquer 'baseline cibles, mesures reelles a faire post-S115'. Ajouter la meta 'preview throttled → verifier via javascript_tool, pas screenshot'.
- **`docs/RUN_LOCAL.md`**
  - *stale* : Dated 2026-05-23. La methode 'cmd Windows fenetre' est valide mais le script canonique aujourd'hui est scripts/serve_mobile_web.ps1 (S117B — LOCAL_VIEW sur 127.0.0.1:8899).
  - *fix suggéré* : Mettre serve_mobile_web.ps1 comme methode #1, garder la fenetre cmd en fallback. Ajouter les 3 outils de verif (javascript_tool, planche-contact, pixel mesure).

### À ARCHIVER — snapshot historique (docs/archive/)

- **`docs/RIVALA_v15_CTO_MATRIX_RESPONSES.md`** — v15 QA matrix 2026-05-17, 505 items across 17 profils. Sprint clos, snapshot historique.
- **`docs/RIVALA_v16_CTO_MATRIX_RESPONSES.md`** — v16 QA matrix 2026-05-18, 520 items across 11 profils. Sprint clos, superseded par audits ulterieurs.
- **`docs/RIVALA_v17_3STAND_ARCHITECTURE.md`** — Brainstorm 3-stand system 2026-05-23. Le systeme est shippe (0010/0016/0061/0077) — le doc = archeologie.
- **`docs/RIVALA_v17_50USER_SIMULATION.md`** — Simulation 50-user 2026-05-22. Remplace par S102 multi-persona 5000×90j (2026-07-05).
- **`docs/RIVALA_v17_EXECUTION_LOG.md`** — Journal d'execution v17 2026-05-22. Historique sprint, plus consomme.
- **`docs/RIVALA_v18_ASSET_INVENTORY.md`** — Inventaire assets v18 2026-05-22. Remplace par S92 asset strategy v2 puis S100 signature kit puis Claude Design V3 (S118).
- **`docs/RIVALA_v18_AUDIT_MASTER_CTO_USER.md`** — Audit v18 2026-05-23 pre-refonte. Snapshot historique.
- **`docs/RIVALA_v18_AUDIT_MATRIX_FINAL.md`** — Audit matrix v18 2026-05-23, 300 QA items. Remplace par S88_MASTER_CTO_AUDIT puis S94 puis S103.
- **`docs/RIVALA_v18_AUDIT_VERIFIED_DELTA.md`** — Delta de verification du precedent, 2026-05-23. Snapshot historique.
- **`docs/RIVALA_v18_BADGE_STRATEGY.md`** — Strategie badges 2026-05-23. Remplace par S100 signature + Claude Design V2 badges (S114) puis V3 (S118).
- **`docs/RIVALA_v18_COMPLETE_MAPPING_AUDIT.md`** — Mapping audit 2026-05-23. Snapshot historique.
- **`docs/RIVALA_v18_CTO_DESIGNER_AUDIT.md`** — Audit designer 2026-05-23 pre-refonte visuelle S100. Snapshot historique.
- **`docs/RIVALA_v18_MASTER_CTO_TABLE_V3.md`** — V3 finale du triptyque MASTER_CTO_TABLE (v18.1.4→16, 2026-05-25). Garder comme snapshot historique de la vague v18.1 (V1 et V2 → delete).
- **`docs/RIVALA_v18_QA_MASSIVE.md`** — QA massif 2026-05-23 pre-refonte. Snapshot historique.
- **`docs/RIVALA_v18_SPRINT_FINAL.md`** — Cloture sprint v18 2026-05-23, D-19 launch. Launch a glisse — historique.
- **`docs/RIVALA_v18_TODO_BLOCKERS_FINAL.md`** — TODO+blockers v18 2026-05-23 D-19. Superseded par S117B (recentrage local).
- **`docs/RIVALA_v18_UI_AUDIT_CTO.md`** — UI audit v18 2026-05-22 pre-refonte S100. Snapshot historique.
- **`docs/RIVALA_v18_0_2_SHIPPED.md`** — Shipped log v18.0.2 (crests + web SVGs), 2026-05-23. Sprint clos, sujet retraite depuis.
- **`docs/RIVALA_v18_0_3_VISUAL_UPGRADE.md`** — Visual upgrade v18.0.3 apres 1er local launch, 2026-05-23. Pre-refonte S100.
- **`docs/RIVALA_v18_0_6_MASTER_CTO_PROMPT.md`** — Master CTO prompt v18.0.6 (89KB), 2026-05-23. Sprint plan de mai, remplace par S116_MASTER_PLAN.
- **`docs/RIVALA_v18_0_6_P01_POWER.md`** — P01 POWER rebrand shipped log, 2026-05-23. Historique.
- **`docs/RIVALA_v18_0_6_SPRINT_STATUS.md`** — Status sprint v18.0.6, 2026-05-23. Historique.
- **`docs/RIVALA_v18_0_8_BRAND_CANON_SHIPPED.md`** — Brand canon sprint shipped v18.0.8, 2026-05-24. Historique.
- **`docs/RIVALA_v18_0_9_DESIGN_INSPIRATION_BRIEF.md`** — Brief inspiration Liquid Glass, 2026-05-24. Superseded par S100 signature.
- **`docs/RIVALA_v18_0_9_INSPIRATION_REFACTOR_SHIPPED.md`** — Shipped log refactor v18.0.9, 2026-05-24. Historique.
- **`docs/RIVALA_v18_0_10_HOME_SCREEN_SPLIT_SHIPPED.md`** — Shipped log home split v18.0.10 (-43%LOC), 2026-05-24. Refactor historique.
- **`docs/RIVALA_v18_0_11_HOME_SCREEN_FINAL_SPLIT_SHIPPED.md`** — Shipped log home split final v18.0.11 (-81%LOC), 2026-05-24. Refactor historique.
- **`docs/RIVALA_v18_0_12_CHAT_SPLIT_PHASE_A_SHIPPED.md`** — Shipped log chat split A v18.0.12, 2026-05-24. Refactor historique.
- **`docs/RIVALA_v18_0_13_CHAT_SPLIT_COMPLETE_SHIPPED.md`** — Shipped log chat split complet v18.0.13 (-79%LOC), 2026-05-24. Refactor historique.
- **`docs/RIVALA_v18_0_15_FOLLOWS_REFERRALS_PREMIUM_BRIEF.md`** — Brief follows+referrals+premium v18.0.15, 2026-05-24. Sprint clos.
- **`docs/RIVALA_v18_0_24_MEGA_SCREEN_QUEUE_CLOSED.md`** — Cloture mega-screen queue v18.0.24, 2026-05-25. Refactor termine, historique.
- **`docs/RIVALA_v18_1_5_to_9_SPRINT_REPORT.md`** — Rapport cluster sprints v18.1.5-9, 2026-05-25. Historique.
- **`docs/RIVALA_v18_1_7_RLS_PERF_AUDIT.md`** — Audit RLS/perf indexes v18.1.7 (migration 0119), 2026-05-25. Migration shippee, audit clos.
- **`docs/RIVALA_v18_1_10_to_14_SPRINT_REPORT.md`** — Rapport cluster sprints v18.1.10-14, 2026-05-25. Historique.
- **`docs/RIVALA_v18_1_PREMIUM_UX_SHIPPED.md`** — Shipped log premium UX v18.1 (CountUp+skeleton), 2026-05-25. Historique.
- **`docs/RIVALA_v18_2_0_to_5_SPRINT_REPORT.md`** — Rapport cluster sprints v18.1.18-v18.2.5 foot-social, 2026-05-25. Historique.
- **`docs/RIVALA_v18_2_10_SPRINT_CLOSURE.md`** — Cloture sprint v18.2.10 halving end-to-end, 2026-05-26. Migration 0115 vivante, sprint clos.
- **`docs/RIVALA_v18_2_ECONOMY_WEB3_MASTER_MAP.md`** — Economy+web3 master map 2026-05-25. Fondateur pour la tokenomics mais superseded par RIVALA_TOKENOMICS_V1.md + S91 fair economy + S117B addendum.
- **`docs/RIVALA_v18_3_FLAGSHIP_CLUSTER_CLOSURE.md`** — Cloture cluster v18.3.x flagship, 2026-05-29. Historique.
- **`docs/AUDIT_S74_7_STABILIZATION.md`** — Audit post S74.7 stabilization 2026-05-13. Phase 0 stabilisation locale close. Historique.
- **`docs/S74_MATCH_DETAIL_AUDIT.md`** — Audit match detail S74 2026-05-09. Ecran refait depuis, superseded.
- **`docs/DESIGN_V10_AUDIT.md`** — Audit prototype design v10 S72 (ingestion gate). Design system a bouge 3 versions depuis (v13 → S100 → S118).
- **`docs/CLAUDE_DESIGN_MASTER_PROMPT.md`** — Master prompt Claude Design v18 (22 mai 2026). Superseded par S113 → S118 CLAUDE_DESIGN_V3_PROMPT.
- **`docs/SPRINT.md`** — Self-labeled STALE/ARCHIVED (P16-FIX). Explicitement pointe SPRINT.md → CHANGELOG comme suite. Historique.
- **`docs/SPRINT_V2.md`** — Sprint S70 status 2026-04-23. Historique.
- **`docs/SPRINT_S79_MARKETING_SEO.md`** — Sprint S79 marketing/SEO 2026-05-09. Sprint clos, contenu absorbe par ASO_METADATA.
- **`docs/STABILIZATION_LOG.md`** — Journal stabilisation P23 (2026-04-23). Historique.
- **`docs/STORE_SUBMISSION_RC1.md`** — Guide store submission RC1 2026-04-21. Launch a glisse 2 fois, RC1 depasse. Historique.
- **`docs/WAR_ROOM_PLAYBOOK_2026-06-10.md`** — Playbook war-room 10 juin 2026 (WC2026 kickoff). Date passee, launch glisse a septembre — LE cas d'ecole de doc a archiver.
- **`docs/LAUNCH_CHECKLIST.md`** — Checklist launch 2026-04-23. Launch glisse. Refaire une checklist alignee S117B ou reutiliser comme template.
- **`docs/ROADMAP.md`** — Roadmap 2026-05-09 (S73.7). 45 sprints de retard sur la realite (S118). Remplace de fait par S116_MASTER_PLAN comme plan de reference.
- **`docs/TODO.md`** — TODO 2026-04-24 (S70). Absolument depasse. La to-do vivante est S116_MASTER_PLAN + TASKS.md (productivity skill).
- **`docs/TIPSTER_ECONOMY_AUDIT.md`** — Audit S73.7 tipster economy 2026-05-09. Sprint S73 clos, doctrine tipster stable.
- **`docs/RIVALA_S88_ASSET_STRATEGY_PREMIUM.md`** — Strategie assets S88 2026-05-26. Superseded par S92 v2 puis S100 signature kit.
- **`docs/RIVALA_S88_MASTER_CTO_AUDIT.md`** — Master CTO audit S88 2026-05-26 (verdict 9.65 → 9.85). Superseded par S94/S103.
- **`docs/RIVALA_S88_UX_MATRIX_MASTER.md`** — UX matrix S88 2026-05-26. Superseded par S96 stack map puis S116.
- **`docs/RIVALA_S89_COMPETITIVE_POSITIONING_SKILLS.md`** — Teardown competitif S89 2026-05-29. Positionnement encore valide mais absorbe dans CLAUDE.md et S93; sprint clos.
- **`docs/RIVALA_S90_ECONOMY_SIMULATION_QA.md`** — Simulation eco+QA S90 2026-05-29. F1-F4 fixes shippes (0130-0131), F5 remap dans S91/S117B. Sprint clos.
- **`docs/RIVALA_S91_FAIR_ECONOMY_BLUEPRINT.md`** — Blueprint fair economy S91 2026-05-29. Doctrine WIN-by-skill / BUY-expression est dans CLAUDE.md ; migration 0133 shippee ; blueprint archive.
- **`docs/RIVALA_S92_ASSET_STRATEGY_V2.md`** — Asset strategy v2 S92 2026-05-30. Superseded par S100 signature + S114 Claude Design v2 + S118 v3.
- **`docs/RIVALA_S92_UI_MASTER_TRACKER.md`** — Tracker UI S92 2026-05-30. Superseded par S116_MASTER_PLAN comme plan de reference.
- **`docs/RIVALA_S93_MASTER_CTO_BRAINSTORM.md`** — Brainstorm ad-monetized S93 2026-07-01. Positionnement absorbe dans CLAUDE.md; sprint clos.
- **`docs/RIVALA_S94_QA_AUDIT_MASTER.md`** — QA audit master S94 2026-07-03, 12 launch-blockers. CLAUDE.md 'current worklist' mais S103 confirme B1→B15 fermes. Sprint clos.
- **`docs/RIVALA_S95_PREMIUM_AGENTIC_PLAN.md`** — Plan premium+agentic S95 2026-07-01. Methode partiellement adoptee (.claude/agents/ existent); sprint clos.
- **`docs/RIVALA_S96_STACK_MAP_AUDIT_QA.md`** — Stack map S96 2026-07-01 (143 migrations). Deja stale (162 aujourd'hui); superseded par S109 puis S116.
- **`docs/RIVALA_S97_IA_REMAP.md`** — IA remap S97 2026-07-02 (de-WC2026, evergreen). Shippe (5 onglets, evergreen copy); sprint clos.
- **`docs/RIVALA_S98_B9_CHAIN_PLAN.md`** — Plan chaine airdrop-grade S98 2026-07-02. Migration 0151 v2 chain shippee; plan execute.
- **`docs/RIVALA_S101_MISE_AU_POINT.md`** — Tableau P0/P1/P2 S101 2026-07-04. Sprint clos, actions rejouees en S102-S105.
- **`docs/RIVALA_S102_ECON_RESIM.md`** — Re-sim eco S102 2026-07-04. Complementaire de S102_MULTIPERSONA; propositions integrees; sprint clos.
- **`docs/RIVALA_S102_ECON_SIM_MULTIPERSONA.md`** — Sim Monte-Carlo 5000×90j S102 2026-07-05. Reference chiffree utile mais sprint clos; a rejouer post-S115 avec donnees reelles.
- **`docs/RIVALA_S103_PRODUCT_READINESS.md`** — Product readiness capstone S103 2026-07-05 (verdict 'PRET cote logiciel'). Verdict invalide par S115 remise-en-question (aucun Supabase prod). Historique.
- **`docs/RIVALA_S104_QA_SOCIAL_AUDIT.md`** — QA social S104 2026-07-05 (chat RLS OR, leaderboard cron). Migrations 0153/0154 shippees; board clos.
- **`docs/RIVALA_S113_CLAUDE_DESIGN_MASTER_PROMPT.md`** — Master prompt Claude Design S113 2026-07-16. Superseded par S118 V3 prompt.
- **`docs/RIVALA_S114_AUDIT_CLAUDE_DESIGN_V2.md`** — Audit livrable Claude Design V2 S114 2026-07-18. V2 traite, V3 existe; audit clos.
- **`docs/RIVALA_S114_AUDIT_CONTRATS_SERVEUR_CLIENT.md`** — Audit contrats serveur↔client S114 2026-07-19. D1-D5 FERMES (0156, commits cites); audit clos.
- **`docs/RIVALA_S114_ONBOARDING_ECONOMY_BRAINSTORM.md`** — Brainstorm onboarding economy S114 2026-07-18 (payer l'identite). Absorbe dans S116/S117B; sprint clos.
- **`docs/runtime/S0_COMPLETION_REPORT.md`** — Rapport S0 runtime setup, extremement ancien. Historique — deja dans un sous-dossier semi-archive.
- **`docs/ASO_LISTINGS.md`** — ASO listings 2026-05-16 (D9.001-D9.008). Superseded par ASO_METADATA.md 2026-07-20 qui est character-counted.

### À SUPPRIMER — doublons / obsolètes sans valeur

- **`docs/QUICK_START_PROMPT.md`** — Copy-paste prompt pour v18.0.6 sprint (2026-05-23), 33 lignes. Pur snippet operationnel obsolete (mentionne HEAD 9f55950, launch 10 juin, Riverpod 3.0 erronement). Zero valeur historique — pas un audit, pas une decision, juste un prompt jetable.
- **`docs/RIVALA_v18_MASTER_CTO_TABLE.md`** — V1 de la trilogie MASTER_CTO_TABLE (2026-05-24, 4 sprints v18.0.8-11). Contenu integralement re-couvert par V2 puis V3. Aucune ligne unique — pur bruit historique. Garder V3 comme snapshot suffit.
- **`docs/RIVALA_v18_MASTER_CTO_TABLE_V2.md`** — V2 de la trilogie (2026-05-25, v18.0.8-v18.1.3). Superseded 2 jours plus tard par V3 avec meme structure. Doublon strict.

---

## Origine du rapport

Généré au commit `9f00725` (S118 clos). Sources : `git log`, `docs/`, `supabase/migrations/`, `app/lib/`, `CLAUDE.md`, `RIVALA_CLAUDE.md`, `docs/rivala_master_blueprint.md`.

Workflow ID : `wf_9c90fc72-890` (6 agents QA-auditor + general-purpose, adversarial verification, 684k tokens).

