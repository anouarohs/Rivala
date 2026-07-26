# RIVALA v18 — TODO + Blockers Humains (recap consolidé)

Date 23 mai 2026 · D-19 hard launch · sync `HEAD = origin/main = 9078d0b`

Synthèse de:

- `docs/TODO.md` (TODO doc maintenu)
- `docs/LAUNCH_CHECKLIST.md` (checklist launch officielle)
- `RIVALA_TODO_HUMAN.md` (matrix bloqueurs humains [HUMAN-A-P])
- 11 commits v18 livrés depuis `b326767`

---

## 0. Ce qui est livré ce sprint v18

11 commits poussés sur origin/main (23 mai → 9078d0b):

| Commit    | Type  | Résumé                                                            |
| --------- | ----- | ----------------------------------------------------------------- |
| `9078d0b` | docs  | badge strategy AAA+                                               |
| `def3920` | feat  | 23 SVG glyphs + launcher icon migration                           |
| `c8ef25a` | feat  | atomic BadgeFrame + 38-code registry + storybook                  |
| `06360cb` | docs  | massive QA cross-ref DB ↔ Claude Design                           |
| `a710093` | feat  | C18 tokens + display1Desktop + labelCaps                          |
| `af9ca8a` | feat  | import 42 Claude Design hero PNGs                                 |
| `4caf9bd` | chore | sync script Claude Design assets                                  |
| `1544219` | chore | gitignore heavy design folders                                    |
| `7b95861` | docs  | exhaustive asset inventory (339 assets)                           |
| `d9b0b7a` | docs  | master prompt Claude Design handoff                               |
| `e10d2a8` | docs  | UI audit CTO master                                               |
| `5a82031` | feat  | glass system + crest + coin + live badge + score glow + hero card |
| `0282869` | feat  | tokens v13-aligned + Anton font bundled                           |
| `afcedd9` | fix   | rooms_screen list typing for web compile                          |
| `7bb9183` | chore | supabase ports remap to 64xxx                                     |
| `1d85f79` | fix   | repair 9 never-deployed migrations + seed                         |
| `64b1788` | chore | static migration audit script                                     |

**Net acquis**:

- Système de badges 100% maison maintenable (1 component master + 23 SVG + 38 codes)
- Tokens v18 alignés v13 + Anton font + extensions C18
- 6 primitives Flutter AAA grade (GlassTile, Specular, TeamCrest, RivalaCoinIcon, LiveBadge, ScoreGlow, HeroMatchCardV18)
- 42 PNG hero Claude Design importés et mappés DB
- Local Supabase opérationnel (114 migrations + seed appliqués clean)
- Audit static migrations + audit UI design

---

## 1. TODO Code (ce que je peux faire)

Découpé en P0 (launch blocker) / P1 (must) / P2 (post-launch).

### P0 — Code Launch Blockers

**Sprint Phase B (3-4 jours)** — primitives v18 complémentaires

- [ ] `arena_tab_bar.dart` — 5 slots + FAB GoalPost central avec ripple live (réutilise `goal_post_icon.dart` + `pulse_ripple.dart`)
- [ ] `dynamic_island_v18.dart` — morphing iOS state machine (idle/live/streak/coin), fallback floating chip Android
- [ ] `division_badge_v18.dart` — pill + grad dot + caption (étend `division_badge_widget.dart`)
- [ ] `streak_flame.dart` — emoji + glow + dance anim (refer v13-glyphs)
- [ ] `wordmark.dart` — Anton italic + linear-gradient text + glow
- [ ] `r_logo.dart` — réutilise `RivalaLogo` CustomPainter existant
- [ ] `confetti.dart` — 24 particles, palette teal/cyan/gold (port v13)
- [ ] `aurora_bg.dart` — radial drift 24s (port v13 keyframe)
- [ ] `crowd_split_bar.dart` — barres home/draw/away + my-pick highlight

**Sprint Phase C (3 jours)** — réécriture écrans P0

- [ ] **Home rails complets** — finir le scroll après le `HeroMatchCardV18` déjà wired: ActivePicks rail, CountryWar row, LiveNow row, Tipsters row, Mini-Games trio, ActivityFeed, TOTW gold glass (refer v13-home.jsx)
- [ ] **Match detail screen** — Dynamic Island actif + LiveTicker + crowd split + xG visu + lineups grass background (port v18/match.jsx)
- [ ] **Predict screen** — wheel d'odds 1·X·2 + stake slider Anton + booster pickers + lock-in CTA + confetti reveal (port v18/predict.jsx)
- [ ] **Mini-jeux trio** — réécrire en Flutter à partir de v19/games-{wheel,penalty,scratch}.jsx (88KB ref)
  - `wheel_screen.dart` — 9 segments custom paint + needle ombre + glow ring + haptic + reveal Anton 60px
  - `penalty_screen.dart` — GoalPost SVG plein écran + ball trajectoire bezier + 5 zones + GOAL/MISS/SAVED Anton 60px + ScoreGlow vert/rouge
  - `scratch_screen.dart` — holographic foil shader + thumb scratch path + reveal Anton 60px + confetti

**Sprint Phase D (2 jours)** — animations signature en lib
Créer `app/lib/shared/animations/`:

- [ ] `aurora_drift.dart` (24s radial transform)
- [ ] `flame_dance.dart` (1.6s skew/rotate)
- [ ] `pop_in.dart` (cubic-bezier(.34,1.56,.64,1))
- [ ] `ring_burst.dart` (utilisable hors LiveBadge)
- [ ] `goal_aura_pulse.dart`
- [ ] `confetti_field.dart` (24 particles)

**Sprint Phase E (2 jours)** — App Store polish final

- [ ] Haptic systématique sur tous les CTA + nav (`HapticFeedback.lightImpact`/`mediumImpact`/`heavyImpact`)
- [ ] Reduce-motion full audit (chaque animation contrôlée par `MediaQuery.disableAnimations`)
- [ ] Increase-contrast audit (border alpha bump)
- [ ] VoiceOver Semantics labels sur tous widgets custom
- [ ] Live Activity iOS via `live_activities` package (match live + score)
- [ ] Notification icon Android mono 96×96
- [ ] 5 screenshots iPhone 6.7" + 5 Android 6.5"

### P0 — TODO doc carry-over (depuis docs/TODO.md)

- [ ] manual verification POST_NOTIFICATIONS prompt + grant state sur Android 13+ device réel
- [ ] gérer `denied`/`notDetermined`/`provisional` branches dans `NotificationService.initialize()`
- [ ] **adjacent (B.2)**: décider sort des 3 `NS*UsageDescription` iOS (Camera/Photo/Location) — keep ou drop selon roadmap features
- [ ] sandbox E2E `verify-receipt` avec real TestFlight + Play internal-testing receipts
- [ ] idempotency soak test `verify-receipt` (replay 5× même `transaction_id`)
- [ ] cursor-based pagination pour `/profile/wallet` (today: 50 newest seulement)

### P1 — Trust + Coherence

- [ ] migrer `submit-prediction` errorCodeResponse pattern → **shootout-engine** (6 hardcoded FR strings) + **wheel-engine** (5 hardcoded FR strings) + ajouter `errors.shootout.*` / `errors.wheel.*` i18n
- [ ] **native-speaker tone QA** sur `ar.json` (Pass C fixed encoding mécaniquement, pas la qualité de traduction)
- [ ] finir Apple Sign In end-to-end (dep dans pubspec, usage non vérifié dans `login_screen.dart`)
- [ ] vérifier store metadata + IAP catalog dans consoles externes
- [ ] ship report/block UI + moderation acknowledgement path UGC (Apple 1.2 / Play UGC)
- [ ] compléter Data Safety form + App Store privacy nutrition label

### P2 — Post-launch

- [ ] cleaner remaining dynamic profile joins
- [ ] populate `shared/brand/` avec `logo.svg` / `logo-mono.svg` référencés par `docs/BRAND.md`, ou retire les références
- [ ] route `/dev/badges` debug-only vers `BadgeStorybook` (commit `c8ef25a`)
- [ ] flutter_launcher_icons regénère après update vers `icon_1024_v18.png` (commit `def3920` a changé pubspec)

---

## 2. Blockers Humains (BH-XX)

État actuel des 16 BH, ordonné par échéance:

### 🔴 Bloquant à FAIRE MAINTENANT (D-19)

| Code             | Titre                            | Statut      | Action concrète                                                                                                                            |
| ---------------- | -------------------------------- | ----------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| **BH-A / BH-07** | Apple Developer Program $99/an   | 🔴 PENDING  | Aller `developer.apple.com/programs/enroll`, payer carte Wise/Revolut, attendre 3-5 jours review. Bloque TestFlight + App Store submission |
| **BH-B / BH-06** | Google Play Console $25 one-time | 🔴 PENDING  | `play.google.com/console/signup`, payer $25 carte virtuelle. Bloque APK release                                                            |
| **BH-E / BH-08** | Domain rivala.app + DNS Vercel   | 🔴 PENDING  | Cloudflare → Register `rivala.app` (~$12/an), config A record vers Vercel. Bloque privacy URL + deep links + OG                            |
| **BH-CARD**      | Carte virtuelle Wise/Revolut     | 🔴 PENDING  | wise.com → carte virtuelle EUR/USD. Prérequis pour A/B/E ci-dessus (cartes marocaines refusées)                                            |
| **BH-O**         | Telegram bot @RivalaVerifyBot    | 🟡 SOUHAITÉ | @BotFather → `/newbot` → garder token. 10min. Pas bloquant launch mais souhaitable S81                                                     |

### 🔴 Bloquant à FAIRE SEMAINE -3 (24 mai)

| Code                 | Titre                                       | Statut     | Action                                                                                                                                                                                               |
| -------------------- | ------------------------------------------- | ---------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **BH-C / BH-12**     | Supabase Pro EU Frankfurt + DPA             | 🔴 PENDING | Settings → Billing → Upgrade Pro $25/mo, région EU, signer DPA. Seeder secrets SUPABASE_URL/ANON_KEY/SERVICE_ROLE_KEY                                                                                |
| **BH-D**             | API-Football Pro $19/mo                     | 🔴 PENDING | api-football.com/pricing → Pro plan (consider Ultra $79 pour WC2026). Coller key dans Supabase secrets                                                                                               |
| **BH-J / BH-11**     | Firebase project + FCM + Sentry             | 🔴 PENDING | Firebase: créer "Rivala", iOS bundle `app.rivala`, Android `app.rivala`, télécharger `google-services.json` + `GoogleService-Info.plist`. Sentry: créer projet Flutter, copier DSN dans dart-defines |
| **BH-H**             | Apple IAP — 7 SKUs créés ASC                | 🔴 PENDING | Prérequis: BH-A approuvé. Créer dans App Store Connect: `rivala.coins.starter/popular/fan/pro/legend` (consumables) + `rivala.pro.weekly` $1.49 + `rivala.pass.wc2026` $9.99                         |
| **BH-I**             | Google Play IAP — mêmes 7 SKUs              | 🔴 PENDING | Prérequis: BH-B + APK uploadé internal testing. Créer mêmes SKUs                                                                                                                                     |
| **BH-D2 (env vars)** | 7 secrets verify-receipt EF                 | 🔴 PENDING | Supabase Vault: `APPLE_PRIVATE_KEY_P8`, `APPLE_ISSUER_ID`, `APPLE_KEY_ID`, `APPLE_BUNDLE_ID`, `APPLE_STORE_ENV`, `GOOGLE_SERVICE_ACCOUNT_JSON`, `GOOGLE_PACKAGE_NAME`                                |
| **BH-14**            | Replace `YOUR_PROJECT_REF` dans 0105 + 0113 | 🔴 PENDING | `supabase/migrations/0105_*.sql` + `0113_reactivation_push_cron.sql` ont des placeholders. Remplacer par le project ref Supabase Pro après BH-C                                                      |

### 🟡 Bloquant SEMAINE -2 (31 mai)

| Code             | Titre                                                         | Statut     | Action                                                                                                                                                                   |
| ---------------- | ------------------------------------------------------------- | ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **BH-N**         | Privacy Policy + Terms of Service publiés                     | 🟡 PENDING | Pages déjà draftées dans `web/`. Relire conformité RGPD + loi marocaine 09-08. Publier sur rivala.app/privacy + rivala.app/terms                                         |
| **BH-13**        | Privacy nutrition labels Apple + Data Safety form Google      | 🟡 PENDING | Remplir dans ASC + Play Console après que ts les SDKs soient figés (Firebase, AdMob, Sentry, etc.)                                                                       |
| **BH-L / BH-10** | QA Arabic native speaker — proof tone + cultural fit          | 🟡 PENDING | Fiverr "Arabic proofreading" → envoyer `ar.json` (Pass C a fix l'encoding mécaniquement, pas la tonalité). ~$40, 2-3 jours                                               |
| **BH-M**         | 96 screenshots App Store (4 devices × 3 langues × 8 surfaces) | 🟡 PENDING | iPhone 6.7"/6.1", iPad 12.9", Android phone × FR/EN/AR × Home/Match/Predict/Leaderboard/Tipster/Wheel/Chat/Onboarding. DIY Flutter screenshot ou Fiverr designer $50-200 |
| **BH-15**        | Marquee curation manuelle (5 marquee matchs WC2026)           | 🟡 PENDING | Anouar pick 5 matchs à mettre en avant dans `feature_flags.marquee_match_ids`                                                                                            |
| **BH-16**        | Partner contract template B2B                                 | 🟡 PENDING | Pour stand_partner_contracts (référencé dans 0102_stand_kinds.sql), template signed PDF                                                                                  |

### 🟢 Post-launch (Juillet 2026+)

| Code              | Titre                           | Statut         | Action                                                                                                     |
| ----------------- | ------------------------------- | -------------- | ---------------------------------------------------------------------------------------------------------- |
| **BH-F**          | Twilio WhatsApp Business        | 🟢 POST-LAUNCH | Activer Verify service, demander WhatsApp Business approval (1-2 semaines), copier `TWILIO_*` secrets      |
| **BH-G**          | Stripe Atlas LLC US             | 🟢 POST-LAUNCH | Création LLC Delaware $500 + $30/mo, pour Stripe Connect web payments. PAS bloquant M1 (IAP mobile suffit) |
| **BH-AD / BH-05** | Google AdMob — units IDs        | 🟢 J+14        | admob.google.com → app iOS+Android → ad units (banner + rewarded). Activer après stabilité confirmée       |
| **BH-01**         | Ad reward final amount          | 🟢 J+14        | Déterminer XP/coins per rewarded ad view après mesure CTR/eCPM                                             |
| **BH-03**         | Stand pricing tier finalization | 🟢 POST-LAUNCH | Valider pricing $14-$499 par slot après data 7 jours                                                       |
| **BH-04**         | Rive animation budget           | 🟢 POST-LAUNCH | Décider si upgrade Lottie → Rive runtime ($20/mo) après QA Lighthouse                                      |
| **BH-09**         | Impeller QA report iOS+Android  | 🟢 POST-LAUNCH | Run `flutter run --profile --trace-skia` sur iPhone 12 + Pixel 6, archive timeline                         |
| **BH-P**          | Designer Logo R polish          | 🟢 OPTIONAL    | $60-120 Fiverr. Cosmétique, le `RivalaLogo` CustomPainter actuel suffit pour launch                        |

---

## 3. Budget total humain

| Catégorie                        | Montant         | Quand            |
| -------------------------------- | --------------- | ---------------- |
| Apple Developer                  | $99/an          | Maintenant       |
| Google Play                      | $25 one-time    | Maintenant       |
| Domain rivala.app                | $12/an          | Maintenant       |
| Supabase Pro                     | $25/mo          | Semaine -3       |
| API-Football Pro                 | $19/mo          | Semaine -3       |
| Firebase / Sentry / FCM          | $0 (free tiers) | Semaine -3       |
| QA Arabic                        | $40             | Semaine -2       |
| Screenshots Fiverr (optionnel)   | $50-200         | Semaine -2       |
| Stripe Atlas LLC                 | $500 + $30/mo   | M3 (post-launch) |
| Designer Logo polish (optionnel) | $60-120         | Optional         |
| **TOTAL setup**                  | **~$840**       | Jusqu'à launch   |
| **TOTAL running M1**             | **~$102/mo**    | Post-launch      |

---

## 4. Calendrier serré launch (D-19 = 10 juin 11h Casablanca)

```
J-19 (auj 23 mai) ── Phase B start (primitives v18 complémentaires)
J-18              ── Phase B continue
J-17              ── Phase B fini
J-16              ── Phase C start (Home rails + Match detail)
J-15              ── Phase C continue
J-14              ── Phase C continue (mini-jeux)
J-13              ── Phase D animations
J-12              ── Phase D fini
J-11              ── Phase E polish
J-10              ── Phase E fini
J-9               ── BUILD + TestFlight beta envoyée
J-8               ── Beta feedback intégré
J-7               ── Submit App Store + Play Store
J-3 à J-1         ── Apple review (3-5 jours typique)
J-day 10 juin     ── Launch officielle WC2026 Maroc-Brésil J-3 (14 juin)
J+3 (14 juin)     ── Marketing trigger Maroc-Brésil
```

**Critique**: BH-A (Apple Developer) DOIT être inscrit immédiatement (3-5 jours review). Sinon la chaîne entière glisse.

---

## 5. Checklist exécution pour TOI (Anouar)

### Cette semaine (23-29 mai)

- [ ] Carte Wise/Revolut alimentée
- [ ] BH-A Apple Developer inscrit ($99)
- [ ] BH-B Google Play Console ($25)
- [ ] BH-E Domain rivala.app enregistré
- [ ] BH-O Telegram bot créé (token sauvegardé)

### Semaine prochaine (30 mai - 5 juin)

- [ ] BH-C Supabase Pro EU + DPA signé + secrets seedés
- [ ] BH-D API-Football Pro key
- [ ] BH-J Firebase project + iOS/Android service files téléchargés
- [ ] BH-J Sentry DSN ajouté en dart-define
- [ ] BH-H Apple IAP 7 SKUs créés (après BH-A approval)
- [ ] BH-I Google IAP 7 SKUs créés
- [ ] BH-D2 7 env vars verify-receipt seedés Supabase Vault
- [ ] BH-14 Replace YOUR_PROJECT_REF dans 0105 + 0113

### Avant launch (5-10 juin)

- [ ] BH-N Privacy + Terms publiés rivala.app
- [ ] BH-13 App Privacy nutrition + Data Safety form remplis
- [ ] BH-L QA Arabic Fiverr lancé
- [ ] BH-M 96 screenshots produits
- [ ] TestFlight beta 30 testeurs
- [ ] Play Internal Track 30 testeurs

### Post-launch

- [ ] BH-F Twilio WhatsApp
- [ ] BH-G Stripe Atlas (M3)
- [ ] BH-AD AdMob activation (J+14)
- [ ] Hotfixes selon Sentry

---

## 6. Si tu manques de temps

**Option fast-track**: skip les BH "souhaités" (BH-O, BH-P, BH-04, BH-AD, BH-G), focus sur les 11 BH critiques:

```
Critiques absolus (sinon launch impossible):
BH-A   Apple Dev          $99
BH-B   Google Play        $25
BH-E   Domain             $12
BH-CARD Carte virtuelle    $0
BH-C   Supabase Pro       $25/mo
BH-D   API-Football Pro   $19/mo
BH-J   Firebase + Sentry  $0
BH-H   Apple IAP          $0 (30% commission post-launch)
BH-I   Google IAP         $0 (30% commission post-launch)
BH-N   Privacy + Terms    $0 (déjà draftés)
BH-13  Nutrition + Safety $0
```

**Total minimum**: $99 + $25 + $12 + $44/mo running = **$136 setup + $44/mo**.

Tout le reste peut attendre J+14 sans bloquer la mise en ligne.

---

## 7. Métadonnées doc

- **HEAD repo**: `9078d0b` sur `main` (origin sync)
- **Hard launch**: 10 juin 2026 11h Casablanca
- **Marketing trigger**: 14 juin 2026 — Maroc-Brésil WC2026
- **Sources**:
  - `docs/TODO.md` (TODO maintained)
  - `docs/LAUNCH_CHECKLIST.md` (official launch checklist)
  - `RIVALA_TODO_HUMAN.md` (BH matrix)
  - `docs/RIVALA_v18_QA_MASSIVE.md` (badge QA findings)
  - `docs/RIVALA_v18_BADGE_STRATEGY.md` (final badge system)
  - `docs/CLAUDE_DESIGN_MASTER_PROMPT.md` (design handoff)

---

**Date doc**: 23 mai 2026 · D-19 launch · 11 commits v18 livrés ce sprint · 0 errors flutter analyze · working tree clean · ready for Phase B-E execution.
