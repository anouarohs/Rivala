# RIVALA — Master Build Blueprint v1.1

## CLAUDE.md · Repo Truth · CTO Mode · Solo Founder Edition

> **Lis ce fichier en premier à chaque session.** C'est le guide opérateur et la mémoire produit. Si ce fichier et le repo divergent, **le repo gagne** — et ce fichier doit être patché dans le même commit.
>
> **Héritage** : format inspiré de `MoneyBotOS_Stack/CLAUDE.md` (S73, 4500+ lignes, repo truth model). Même discipline : passes numérotées, status overrides, validation commands, acceptance rules, trust > promesses marketing.
>
> **Destinataires** : Claude Code, Codex (GPT-5), Cursor, Grok Code, tout agent qui code ce projet.

**Dernière mise à jour** : 2026-04-19 · **Version doc** : v2.1 · **Sprint courant** : `Stability & Security Audit — P66` · **HEAD** : `feat: Rivala Arena v1.0.0-Beta - Launch Ready`

---

## 0. STATUS OVERRIDE — VÉRITÉ P62 (2026-04-19)

```
HEAD        : feat: Rivala Arena v1.0.0-Beta - Launch Ready
Version     : 1.0.0-Beta.2+10 (LAUNCH GATE CERTIFIED)
Sprint courant : P67 — Launch Preparation (READY)
Sprint précédent : P66 — Launch Gate: Stability & Security Audit (COMPLETE)
WC2026      : 11 juin 2026 — 52 JOURS. Store target : 1er juin 2026.
```

### 0.1 État réel du repo P62 (audit CTO 2026-04-19)

| Composant | Status | Notes |
|-----------|--------|-------|
| Flutter app | BUILDABLE (Launch Certified) | P66-Audit OK |
| Supabase migrations | 0001→0045 présentes | Migrations 0042-0045 déployées |
| Voice Rooms | ⛔ DÉSACTIVÉ | Flag WC2026_mode contrôlé |
| IA Analyst | ✅ IA RÉELLE (Groq) | Connecté via Edge Functions |
| GlobalArenaHud | ✅ DYNAMIQUE | Branché sur livePicksCountProvider |
| Arena Splash | ✅ FIXÉ | RivalaLogo widget opérationnel |
| Tournament Hub | ✅ DYNAMIQUE | Countdown + Divisions réelles |
| RIVALA_CLAUDE.md | ✅ SYNCHRONISÉ | Scellé en P62 |
| Audio Sound design | ✅ ACTIF | SoundService UHD intégré |
| Stripe live | ❌ NON CONFIGURÉ | Webhook prêt mais keys absentes |
| Supabase prod | ❌ NON ACTIVÉ | Free tier — upgrade Pro requis |

### 0.2 Nouvelles features P27→P61 (audit complet)

**P27** : Double-R logo SVG, FootballFieldPattern, ArenaBottomNav + GoalPost icon, Match Card V2, login_hero.png
**P28-P35** : StatCard, tipster_activity, performance_utils, arena_card, arena_scaffold
**P36-P42** : Elite Store revamp, pack system, arena_share_sheet, arena_ticker v1
**P43-P50** : arena_splash_screen, match_commentary, match_h2h, match_timeline, ia_analyst_card (mock), elite_member_card (3D), arena_map_widget (radar), arena_podium_widget
**P51-P55** : hall_of_fame_screen, global_activity_screen, avatar_showcase_screen, match_event.dart, match_h2h.dart, match_hotspot.dart models
**P56-P61** : voice_room (mock), arena_pulse_provider, arena_ticker v2, arena_marketplace_screen, pack_opening_dialog, ia_service (mock)

### 0.3 Hard Launch Blockers — ÉTAT ACTUEL

```
❌ BLOQUANT : rivala.app domain non configuré
❌ BLOQUANT : Apple Developer non enrolled
❌ BLOQUANT : Google Play Console non enrolled
❌ BLOQUANT : Supabase Pro non activé
❌ BLOQUANT : API-Football Pro non activé
❌ BLOQUANT : Stripe live keys absentes
❌ BLOQUANT : Privacy Policy URL non live
❌ BLOQUANT : Terms of Service URL non live
❌ BLOQUANT : Age gate 18+ absent
❌ BLOQUANT : 12 bugs critiques non résolus (voir Master Prompt P62)
❌ BLOQUANT : targetSdk 35 non vérifié
⚠️ PENDING  : 30 tipsters seeds non contactés
⚠️ PENDING  : App store assets (screenshots, icon 1024px)
⚠️ PENDING  : TestFlight beta (0 testeurs actuels)
```

## 0.4 Next pass: S0 (Bootstrap)

Premier objectif mesurable : repo monorepo créé, Flutter + Next.js init, Supabase project créé, 1 fixture importée depuis API-Football en dev.

## 0.5 Recent pass history

*(vide — à remplir au fur et à mesure des passes, format MoneyBotOS)*

| Pass | Commit | Summary |
| :--- | :----- | :------ |
| S0   | S0 | Bootstrap (complete) |
| P1-P11 | — | Core MVP Implementation (complete) |
| P12 | — | Final Polish, Rivala Protect, Social Missions & Technical Audit (verified) |
| P13 | — | Localization Deep-Dive (AR/FR/EN) (complete) |
| P14 | — | Push Notifications (FCM Integration) (complete) |
| P15 | — | Launch Prep & Production Verification (complete) |
| P16 | — | MVP LAUNCH DAY (officially released) |
| P17 | — | Tipster Hub & High-Fid UX (complete) |
| P18 | — | Social Retention & Psychology (complete) |
| P19 | — | Anti-Casino Lexical Purge (complete) |
| P20 | — | Final Launch Audit & Fixes (complete) |
| P21 | — | Termination & Stabilization (complete) |
| P22 | #1-7 | Structural Stabilization (✅ 0-errors, Match unified) |
| P23 | #8-10 | Penalty Shootout UHD (Interactive Flick & Engine) |
| P24 | #11-12 | The Rival Wheel (Centered 3D & Immersive UX) |
| P25 | #13 | Global UHD Polishing (Final High-Fid pass) |
| P26 | #14-17 | Store Readiness & ASO (Android/iOS SEO, Deep Links) |
| P27 | #18 | UHD Visual Overhaul & Dopamine Layer (verified) |
| P28-P61 | — | Infrastructure, Social & Marketplace buildup |
| P62 | #78b3761 | Ground Truth Reset: AI, Economy, HUD & WC22026 Sealing (COMPLETE) |
| P63 | #c9804ae | Match Marketplace & Trading: Orders, PnL, History |
| P64 | #c9804ae | Social Live Chat v2: Emoji Rain, Rich Sharing, Presence |
| P65 | #c9804ae | Admin Ops & Moderation v2: Founder Dashboard, Mute/Ban |
| P66 | #c9804ae | Launch Gate: App Check, Rate-Limit, Health Service |

---

## 1. IDENTITÉ PRODUIT

## 1.1 Nom et promesse

- **Nom** : `Rivala`
- **Baseline** : le réseau social foot où les rivaux se mesurent.
- **Tagline FR** : "Le foot, en live, entre rivaux."
- **Tagline AR** : "الكرة. لايف. بين المنافسين."
- **Tagline EN** : "Football. Live. Between rivals."
- **Positionnement** : c'est à la fois un live scores social (FotMob + Discord pour fans), une prédiction game (score + 1X2 + buteurs avec coins virtuels), un marketplace tipsters (vitrine + stands sponsorisés), et un système de statut (pays, club, division, badges). Jamais un bookmaker, jamais un site de paris, jamais de cash-out.
- **Promesse en une phrase** : Rivala prédit, chatte en live, monte en division, et expose les meilleurs tipsters.

## 1.2 Positionnement concurrentiel (ce que nous ne sommes PAS)

- **Pas** BetsWall (ads + AI tips, pas de chat, pas de marketplace, pas MENA-first)
- **Pas** Scorecast (jeu de prono FR seul, pas de marketplace, pas Arabe)
- **Pas** Blogabet (marketplace tipster pur, pas de live, pas de fun, UK only)
- **Pas** FotMob / OneFootball (scores seuls, communauté sans prédictions)
- **Pas** Kooora (news+scores, pas de social prediction ni de marketplace)
- **Pas** un bookmaker
- **Pas** un fantasy football (pas de draft, pas d'équipe virtuelle)

## 1.3 Ce que nous sommes (unique combo)

Un réseau social foot premium MENA+Europe FR qui combine :

1. **Live scores** en temps réel, toutes les ligues majeures (WC, CAN, PL, Liga, Bundesliga, UCL, Europa, Ligue 1, Botola, etc.)
2. **Prédictions gamifiées** avec coins virtuels zéro-cash-out (1X2, score exact, buteur, BTTS, O/U)
3. **Chat live** par match (rooms auto-créées) + **salons permanents** par pays/langue/ligue
4. **Marketplace tipsters** : profils publics vérifiés, track record immuable, follow gratuit, stands sponsorisés payants
5. **Système de statut complet** : pays visible gratuit, club payant, division XP, rôle business (Member, Premium, Tipster, Verified, Sponsor, Founder), badges
6. **Quizzes quotidiens + missions + streaks + référal** pour la dopamine
7. **3 langues natives** : Français, Arabe (RTL natif), Anglais

## 1.4 Non-négociables absolus (ne jamais violer)

1. **Vocabulaire gambling banni** dans l'UI publique et tout code client-facing. Interdits : `bet`, `betting`, `wager`, `gamble`, `odds`, `jackpot`, `big win`. On dit : `pick`, `predict`, `challenge`, `line`, `reward`.
2. **Zéro cash-out** des coins vers argent réel. Jamais. Aucune exception.
3. **Aucune promesse de gain monétaire** aux utilisateurs normaux, jamais.
4. **Aucun prize pool en argent réel** redistribué. Les rewards sont : coins virtuels, badges, visibilité premium, cosmetics.
5. Les coins sont 100% virtuels, sans valeur de revente externe, affiché clairement dans les ToS et la FAQ.
6. **18+** à l'inscription (déclaratif MVP, toggle légal obligatoire).
7. Aucun stockage serveur de données CB — tout passe par Stripe / IAP Apple / IAP Google.
8. **RLS (Row Level Security)** activée sur **toutes** les tables Supabase sensibles, dès la migration initiale.
9. Les secrets (API keys, Stripe, Supabase service role) ne sont **jamais** commit — `.env` dans `.gitignore`, `.env.example` seul versionné.
10. Les cotes (odds) affichées pour les virtual picks sont **importées depuis l'API-Football**, jamais calculées ni inventées côté Rivala.
11. Aucun lien externe de vrai bookmaker dans les stands. Jamais. Ban immédiat si détecté.
12. Aucune pub pour un service de pari d'argent réel dans le chat. Modération agressive.
13. Les stands sponsorisés sont **toujours** étiquetés "Sponsorisé" (conformité pub).
14. Le classement mérite est **toujours** visible — jamais caché derrière les stands.
15. Un tipster ne peut **jamais** modifier un pick après kickoff. Immuable.

## 1.5 Philosophie de design produit

- **Premium sport social**, pas casino, pas cheap, pas enfantin.
- Vibe : FIFA Ultimate Team croisé Discord Nitro croisé Strava croisé MoneyBotOS.
- Dark mode par défaut toujours. Light optionnel en v1.1.
- L'ego > les coins. Le statut > les gains. L'appartenance > l'isolement.
- La preuve > la promesse. Track record immuable > marketing.
- La rétention quotidienne > l'acquisition massive. Un user actif à J30 vaut 50 installs mortes.

---

## 2. REPO STRUCTURE

## 2.1 Monorepo layout (dès S0)

```
rivala/
├── .codex/                     # AGENTS.md + per-agent instructions
│   └── AGENTS.md
├── .kiro/                      # Steering + agents + specs + hooks
│   ├── agents/
│   │   └── rivala-cto.md
│   ├── steering/
│   │   ├── product.md
│   │   ├── tech.md
│   │   ├── structure.md
│   │   ├── cto-priorities.md
│   │   ├── frontend-patterns.md
│   │   ├── flutter-patterns.md
│   │   ├── trust-engine.md
│   │   ├── seasons-events.md
│   │   ├── security-boundaries.md
│   │   ├── growth-engine.md
│   │   ├── workflow.md
│   │   └── session-state.md
│   ├── specs/
│   └── hooks/
├── .github/
│   └── workflows/
│       ├── flutter-ci.yml
│       ├── nextjs-ci.yml
│       └── supabase-ci.yml
├── .ai-context.json            # machine-readable repo context (mirror MoneyBotOS)
├── .gitignore
├── .env.example                # versionné, toutes les clés à blanc
├── CLAUDE.md                   # CE FICHIER (repo truth)
├── README.md
├── BOOTSTRAP.md
├── VERSION                     # ex: 0.1.0-alpha
├── app/                        # Flutter mobile
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/               # theme, constants, env, errors, l10n delegate
│   │   ├── data/               # repositories, api clients, supabase wrappers
│   │   ├── domain/             # entities, use cases
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── onboarding/
│   │   │   ├── home/
│   │   │   ├── live/
│   │   │   ├── match/
│   │   │   ├── predictions/
│   │   │   ├── chat/
│   │   │   ├── tipsters/
│   │   │   ├── leaderboard/
│   │   │   ├── profile/
│   │   │   ├── shop/
│   │   │   ├── quiz/
│   │   │   ├── missions/
│   │   │   ├── referral/
│   │   │   └── admin/
│   │   ├── shared/             # widgets: badges, avatar, cards, skeletons
│   │   └── l10n/               # arb files: fr, ar, en
│   ├── assets/
│   │   ├── images/
│   │   ├── icons/
│   │   ├── lottie/
│   │   └── fonts/
│   ├── pubspec.yaml
│   ├── analysis_options.yaml
│   └── test/
├── web/                        # Next.js companion (landing + public pages)
│   ├── src/
│   │   ├── app/                # App Router
│   │   │   ├── page.tsx        # Landing / Waitlist
│   │   │   ├── scores/
│   │   │   ├── match/[id]/
│   │   │   ├── tipsters/
│   │   │   ├── tipsters/[username]/
│   │   │   ├── leaderboard/
│   │   │   ├── api/og/
│   │   │   ├── privacy/
│   │   │   ├── terms/
│   │   │   └── layout.tsx
│   │   ├── components/
│   │   ├── lib/
│   │   │   ├── supabase.ts
│   │   │   ├── api.ts
│   │   │   └── theme.ts
│   │   └── styles/
│   │       └── tokens.css      # design tokens miroir du Flutter theme
│   ├── public/
│   ├── package.json
│   ├── next.config.js
│   ├── tailwind.config.ts
│   ├── tsconfig.json
│   └── .env.local.example
├── supabase/                   # backend as code
│   ├── config.toml
│   ├── migrations/             # append-only SQL migrations
│   │   ├── 0001_initial_schema.sql
│   │   ├── 0002_rls_policies.sql
│   │   ├── 0003_seed_data.sql
│   │   └── ...
│   ├── functions/              # Deno edge functions
│   │   ├── sync-fixtures/
│   │   ├── sync-live-scores/
│   │   ├── settle-predictions/
│   │   ├── moderate-message/
│   │   ├── stripe-webhook/
│   │   ├── iap-validate-receipt/
│   │   ├── create-match-room/
│   │   ├── archive-match-room/
│   │   ├── compute-leaderboard/
│   │   ├── compute-trust-scores/
│   │   ├── verify-tipsters/
│   │   ├── compute-pick-difficulty/
│   │   ├── referral-reward/
│   │   ├── unlock-badges/
│   │   ├── send-push-notification/
│   │   ├── reconcile-coins/
│   │   ├── detect-fraud/
│   │   ├── generate-og-image/
│   │   ├── handle-void-matches/
│   │   └── _shared/
│   │       ├── cors.ts
│   │       ├── auth.ts
│   │       └── api-football.ts
│   └── seed/
│       ├── clubs.sql
│       ├── leagues.sql
│       └── badges.sql
├── shared/
│   ├── tokens.json             # source de vérité design tokens
│   ├── brand/
│   │   ├── logo.svg
│   │   ├── logo-mono.svg
│   │   └── og-template.svg
│   └── copy/
│       ├── fr.json
│       ├── ar.json
│       └── en.json
├── scripts/
│   ├── bootstrap.sh
│   ├── gen_tokens.sh           # tokens.json → Dart + CSS
│   ├── gen_types.sh            # Supabase → TS types
│   ├── seed_dev.ts
│   ├── validate_all.sh
│   └── launch_local.sh
└── docs/
    ├── ARCHITECTURE.md
    ├── DB_SCHEMA.md
    ├── API_CONTRACTS.md
    ├── BRAND.md
    ├── SPRINT.md               # ticketing vivant, mis à jour à chaque passe
    ├── TODO.md                 # TODO list persistant
    ├── CHANGELOG.md
    ├── LAUNCH_CHECKLIST.md
    ├── TRUST_ENGINE.md
    ├── SEASONS.md
    ├── ADMIN_COCKPIT.md
    ├── MODERATION.md
    ├── INCIDENT.md
    ├── GROWTH.md
    └── runtime/                # dumps de vérité (comme MoneyBotOS/docs/runtime)
        └── (fichiers générés par les passes)
```

## 2.2 Règles critiques de layout

- **Jamais** deux lockfiles pour la même stack (un `package-lock.json` OU `bun.lockb`, pas les deux dans `/web`).
- Le monorepo n'a **pas** de workspace tooling lourd (Nx, Turborepo) au MVP — trois dossiers isolés qui partagent uniquement `/shared`.
- Les fichiers `.env*` réels sont **jamais** commit. `.gitignore` check obligatoire au S0.
- Les migrations SQL sont **numérotées et append-only**. Jamais `DROP TABLE` sur une table existante — toujours nouvelle migration additive + `DEPRECATED` comment.

## 2.3 VERSION file

Contenu exact à S0 :
```
0.1.0-alpha
```
Bumped à `0.1.0-beta` après S11 (QA closed beta), `1.0.0` au launch public.

---

# 3. BRAND & DESIGN SYSTEM

## 3.1 Philosophie

Rivala doit ressembler à **un produit premium MoneyBotOS appliqué au foot** : dark-first, glassmorphism maîtrisé, néon discret sur fond profond, typographie Space Grotesk + Inter + JetBrains Mono pour les chiffres, zéro bling casino.

Le design doit dire : *"On prend le foot au sérieux, on prend la hiérarchie au sérieux, on prend les stats au sérieux."*

## 3.2 Palette (tokens CSS/Dart)

### Fonds (dark mode par défaut)

| Token | HSL | Hex | Usage |
|---|---|---|---|
| `background` | `199 54% 5.3%` | `#050E12` | Fond principal |
| `surface-1` | `199 54% 5.3%` | `#050E12` | Alias background |
| `surface-2` | `213 56% 6.2%` | `#071018` | Cards, panels |
| `surface-3` | `213 45% 9%` | `#0D1924` | Elevated, modal |
| `surface-hover` | `213 35% 12%` | `#15242F` | Hover state |

### Textes

| Token | HSL | Hex | Usage |
|---|---|---|---|
| `foreground` | `210 20% 92%` | `#E6EAEE` | Texte primaire |
| `muted-foreground` | `214 13% 62%` | `#8B95A1` | Texte secondaire |
| `secondary-foreground` | `210 20% 85%` | `#D4DAE1` | Texte cards |

### Accents signature

| Token | HSL | Hex | Usage |
|---|---|---|---|
| `primary` | `166 84% 49%` | `#14E7B8` | Teal néon — CTAs, liens, accent |
| `accent` | `191 100% 55%` | `#1FD5FF` | Cyan secondaire — highlights, live indicator |
| `neon-purple` | `270 80% 65%` | `#A46EF0` | Réservé pour cosmetics premium saisonniers |

### Couleurs sémantiques

| Token | HSL | Hex | Usage |
|---|---|---|---|
| `profit` | `145 80% 48%` | `#18C866` | Prédiction gagnée, streak, up |
| `loss` | `0 72% 51%` | `#D93636` | Prédiction perdue, down |
| `warning` | `38 92% 50%` | `#F5A524` | Alerts, sponsored, amber |
| `destructive` | `0 72% 51%` | `#D93636` | Erreurs, ban |

### Divisions (progression XP)

| Division | Hex | Token name |
|---|---|---|
| Rookie | `#78848F` | `div-rookie` |
| Starter | `#3B82F6` | `div-starter` |
| Captain | `#10B981` | `div-captain` |
| Ultra | `#7C3AED` | `div-ultra` |
| Elite | `#D4AF37` | `div-elite` |
| Legend | `#BE123C` | `div-legend` |
| Icon | `#1F1F1F` bordure `#D4AF37` | `div-icon` |

### Rôles business

| Rôle | Hex | Token name |
|---|---|---|
| Member | neutre | — |
| Premium | `#10B981` | `role-premium` |
| Tipster | `#D4AF37` | `role-tipster` |
| Verified | `#4A90E2` | `role-verified` |
| Sponsor | `#F59E0B` | `role-sponsor` |
| Founder | `#E5E4E2` | `role-founder` |

## 3.3 Typographie

- **Display** (titres, headers) : `Space Grotesk` · weights 500 + 700
- **Body** (texte courant) : `Inter` · weights 400 + 500 + 600
- **Mono** (chiffres, scores, cotes, codes) : `JetBrains Mono` · weights 500 + 600 + 700
- **Arabe** : `IBM Plex Sans Arabic` (fallback système), RTL auto via `Directionality`
- Tabular numerals activés pour tous les chiffres de scores/cotes/coins

### Échelle typo

| Rôle | Taille px | Font | Weight | Line-height |
|---|---|---|---|---|
| Display hero | 48 | Space Grotesk | 700 | 1.0 |
| H1 | 32 | Space Grotesk | 700 | 1.1 |
| H2 | 24 | Space Grotesk | 700 | 1.2 |
| H3 | 20 | Space Grotesk | 500 | 1.3 |
| Body large | 17 | Inter | 400 | 1.5 |
| Body | 15 | Inter | 400 | 1.5 |
| Caption | 13 | Inter | 500 | 1.4 |
| Micro | 11 | Inter | 600 | 1.3 |
| Score | 28 | JetBrains Mono | 700 | 1.0 |
| Odds | 15 | JetBrains Mono | 500 | 1.2 |

## 3.4 Layout & espacement

- **Border radius** : `md = 8px`, `lg = 12px`, `xl = 16px`, `2xl = 24px` (cards premium)
- **Card padding** : `1.5rem` (compact), `2rem` (premium)
- **Section gap** : `5rem` mobile, `8rem` desktop
- **Max content width** web : `1200px`
- **Safe area** mobile : respect `SafeArea` Flutter obligatoire
- **Touch target min** : 44×44 pt (iOS) / 48×48 dp (Android)

## 3.5 Glassmorphism rules

Miroir de MoneyBotOS :
```css
.glass {
  background: rgba(5, 14, 18, 0.8);
  backdrop-filter: blur(2rem);
  border: 1px solid rgba(255, 255, 255, 0.05);
}
.glass-subtle {
  background: rgba(5, 14, 18, 0.4);
  backdrop-filter: blur(1rem);
  border: 1px solid rgba(255, 255, 255, 0.03);
}
.glass-card {
  @apply glass rounded-2xl p-6 shadow-[0_8px_32px_rgba(0,0,0,0.4)];
}
```

Équivalent Flutter :
```dart
BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
  child: Container(
    decoration: BoxDecoration(
      color: AppColors.background.withOpacity(0.8),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withOpacity(0.05)),
    ),
    ...
  ),
)
```

## 3.6 Animations & micro-interactions

- **Framer Motion** côté web, `flutter_animate` + `AnimatedSwitcher` côté mobile
- **Float** : idle 6s cycle, amplitude 10px
- **Glow pulse** : 4s, opacité 0.4 → 1 → 0.4
- **Slide up** : 0.5s ease-out, fade + translateY 20px
- **Shimmer loading** : obligatoire sur toutes les listes principales
- **Haptic feedback** Flutter : `light` sur reactions, `medium` sur badge unlock, `heavy` sur division promotion
- **Confetti** (`canvas-confetti` web, `confetti` package Flutter) sur : division up, badge legendary, quiz perfect
- **Zero animations gratuites** — chaque motion doit servir la compréhension ou la récompense

## 3.7 Logo & iconographie

- Symbole Rivala : deux "R" en miroir formant un angle net (rivalité, confrontation). Source : `shared/brand/logo.svg`
- Wordmark `RIVALA` en Space Grotesk 700, tracking +2%
- Versions : color primary (teal), monochrome blanc, monochrome or (Elite), monochrome platinium (Icon)
- Icônes : **lucide-react** uniquement côté web, `phosphor_flutter` ou icons Material côté Flutter
- Jamais d'emojis dans l'UI product (OK dans le chat user-generated, OK dans les push notifs)

## 3.8 Ton éditorial (copy)

- Direct, confiant, un peu cocky. Références : "Prouve-le", "Joue ou regarde", "Les vrais montent", "Ta place se défend chaque nuit"
- Jamais vulgaire, jamais discriminant, jamais gambling
- Bannir : "jackpot", "big win", "hit it big", "easy money", "guaranteed", "sure thing"
- Arabe : ton respectueux, pas de darija vulgaire, vocabulaire foot accepté (كرة، مباراة، هدف، توقع)
- FR : tutoiement partout dans l'app. Vouvoiement uniquement dans ToS et emails formels

---

# 4. USERS & PERSONAS

## 4.1 Karim — Le fan casual (70% de la base)

- 18-32 ans, Maroc/Algérie/Tunisie/France/Égypte
- Android, data limitée, souvent sur WiFi
- Fan foot depuis toujours, supporte club national + top européen
- Vient pour : vivre les matchs avec d'autres, prédire pour le fun, voir son pays en tête
- Frictions : interfaces complexes, jargon technique, demandes de paiement trop tôt
- Monétise : rare — 1 pack coins après une streak cassée ou pour un badge rare pendant la WC
- KPI : D7 retention > 30%, 3+ prédictions par jour actif

## 4.2 Yasmine — La fan compétitive (15%)

- 22-35 ans, femme, connaît profondément le foot
- Veut dominer le classement national, collectionner les badges rares
- Frictions : classement opaque, pas de feedback de progression visible
- Monétise : packs coins régulièrement, cadre avatar saisonnier, badges premium
- KPI : ARPDAU > $0.30, session >10min

## 4.3 Rachid — Le tipster ambitieux (10%)

- 25-40 ans, 200-5000 abonnés Telegram ou Instagram, vend des pronos
- Veut : track record public vérifiable + audience + trafic vers son canal
- Frictions : preuve pas reconnue, visibilité insuffisante
- Monétise : stands 24h pour tests, 7j pour derby nights, 30j saison pour les gros
- KPI : CTR stand > 3%, profile views → external clicks conversion > 8%

## 4.4 Samir — Le gros tipster établi (5%)

- 30-50 ans, 10K+ abonnés toutes plateformes, business mature
- Veut : domination visuelle permanente, placements homepage, slots premium derby/WC
- Frictions : pricing pas assez différencié, analytics trop basiques
- Monétise : forfaits saison ($499+), multiple stands simultanés
- KPI : LTV > $2000/an, rétention tipster > 90%

## 4.5 Ibrahim — Le gamer ultra-actif

- 18-25 ans, streaks obsédé, veut collectionner toutes les divisions
- Frictions : manque de contenu hors matchs, quiz trop faciles
- Monétise : boosters coins pour prédictions, pin messages, emotes premium
- Levier : FOMO badges saisonniers, quiz perfect streaks

## 4.6 Admin / Modérateur bénévole

- Recruté post-launch parmi users FR/AR les plus actifs
- Accès : dashboard modération limité (pas finances)
- Rôle : review flags, ban décisions mineures, quality control chat
- Rémunéré en Founder badge + stand gratuit 1 mois trimestriel

---

# 5. STACK TECHNIQUE (verrouillé)

## 5.1 Mobile app — Flutter

- **Flutter 3.22+** (canal stable), Null-safety, Material 3
- **Dart 3.4+**
- **State management** : `riverpod` 2.x — pas Provider seul, pas BLoC sauf flux vraiment complexes
- **Navigation** : `go_router` v14+
- **Localization** : `flutter_localizations` + `intl` + ARB files FR/AR/EN, RTL auto
- **HTTP** : `dio` 5.x + `retrofit` pour les endpoints typés
- **Realtime** : `supabase_flutter` 2.x (WebSocket natif)
- **Push** : `firebase_messaging` 15.x
- **IAP** : `in_app_purchase` 3.x (Apple + Google)
- **Images** : `cached_network_image` 3.x + `flutter_svg` 2.x
- **Charts** : `fl_chart` 0.68+
- **Shimmer** : `shimmer` 3.x
- **Device fingerprint** : `device_info_plus` + `package_info_plus`
- **Connectivity** : `connectivity_plus`
- **Deep links** : `app_links` 6.x
- **Hive** : `hive_ce` pour cache local + queue offline
- **Haptic** : `HapticFeedback` natif
- **Confetti** : `confetti` 0.7+
- **OTA updates** : `Shorebird` (plan starter $20/mo, activé à partir de S10)
- **Crashlytics** : `sentry_flutter` 8.x (free tier)

## 5.2 Web companion — Next.js

- **Next.js 14+ App Router** (React 18)
- **TypeScript** 5.x strict
- **Styling** : Tailwind CSS 3.4 + shadcn/ui (miroir MoneyBotOS)
- **Supabase JS** : `@supabase/supabase-js` 2.x + `@supabase/auth-helpers-nextjs`
- **State** : TanStack Query 5.x via hooks custom
- **Forms** : `react-hook-form` + `zod`
- **Animations** : `framer-motion` 11.x
- **Charts** : `recharts` 2.x
- **Icons** : `lucide-react`
- **SEO** : `next-seo`, dynamic `generateMetadata`, OG image generation via `@vercel/og` (Edge)
- **Hébergement** : Vercel (free tier launch, Pro $20/mo dès 10K MAU web)
- **Analytics** : `posthog-js` + custom stand click/impression tracking
- **i18n** : `next-intl` (FR/AR/EN, RTL auto pour AR)

## 5.3 Backend — Supabase

- **Supabase Pro** $25/mo dès le launch (Free en dev)
- **PostgreSQL 15+** (région EU Frankfurt ou Paris)
- **Auth** : email magic link, Google OAuth, Apple OAuth, Phone OTP (Twilio ou Supabase SMTP)
- **Realtime** : WebSockets natifs sur `postgres_changes`
- **Storage** : buckets `avatars`, `crests`, `stand_creatives`, `badges_icons`
- **Edge Functions** (Deno 1.x) pour toute logique serveur critique
- **Row Level Security (RLS)** : activée sur toutes tables dès migration initiale
- **Backups** : PITR Pro plan (Point-in-Time Recovery, 7 jours)
- **Vault** : pour les secrets API (API-Football key, etc.)

## 5.4 Tiers externes

- **API-Football** ($19/mo Pro) — source unique de vérité pour fixtures, live scores, odds, lineups, events, standings
- **FCM** (Firebase Cloud Messaging) — gratuit, push mobile + web
- **Mistral Moderation API** — free tier, modération FR/AR/EN
- **Stripe** — paiements stands (web), Apple Pay / Google Pay via Stripe Elements
- **Stripe Connect Express** (v1.5) — payouts tipsters
- **Apple IAP** — coins + abonnements premium
- **Google Play Billing** — coins + abonnements premium
- **Sentry** (free tier) — error tracking Flutter + Next.js + Edge Functions
- **PostHog** (free tier jusqu'à 1M events/mo) — product analytics, funnels, rétention
- **Shorebird** ($20/mo à partir de S10) — OTA Flutter
- **Retool** (free tier) ou admin Next.js custom — admin dashboard

## 5.5 Outils dev

- **GitHub** private repo, Conventional Commits, branch protection sur `master`
- **GitHub Actions** CI : lint Flutter, build Android debug, lint Next.js, build Next.js, supabase migrations check
- **Husky + lint-staged** (pre-commit)
- **VSCode** avec extensions recommandées dans `.vscode/extensions.json`
- **Flutter Analyzer** strict dans `analysis_options.yaml`
- **ESLint** + **Prettier** web
- **Supabase CLI** pour migrations locales + types generation

## 5.6 Environnements

- **dev** (local) : Supabase CLI `supabase start` → Postgres local Docker, Studio sur `localhost:54323`
- **staging** : projet Supabase cloud séparé, web sur `staging.rivala.app` (Vercel preview)
- **prod** : projet Supabase cloud prod, web sur `rivala.app`, apps sur stores

## 5.7 Observabilité

- Sentry pour crashes (Flutter + Next.js + Edge Functions)
- PostHog pour funnels, DAU/MAU, rétention cohortes
- Edge Function `healthcheck` cron toutes les 5min qui check API-Football, Supabase, dernier sync live
- Table `system_metrics` pour KPI internes (req API-Football today, live match count, chat msgs/hr)
- Dashboard admin custom avec Retool pour monitoring ops

---

# 6. SCHÉMA BASE DE DONNÉES (source de vérité)

## 6.1 Vue d'ensemble

**43 tables** au total au MVP. Toutes RLS-activées dès migration initiale. Types enum SQL stricts. Ledgers append-only pour économie.

### Domaines fonctionnels

| Domaine | Tables |
|---|---|
| Identity | `profiles`, `clubs`, `leagues`, `seasons`, `username_history`, `device_installations` |
| Matches | `matches`, `match_events`, `match_follows` |
| Predictions | `predictions`, `match_picks_aggregates` |
| Economy | `coin_transactions`, `xp_transactions`, `coin_packs`, `purchases`, `iap_refunds` |
| Chat | `chat_rooms`, `chat_messages`, `chat_reactions`, `mute_history`, `blocked_users` |
| Tipsters | `tipster_profiles`, `tipster_follows`, `tipster_stats_snapshots` |
| Stands | `stand_slots`, `stand_bookings`, `stand_impressions`, `stand_clicks` |
| Leaderboards | `leaderboard_snapshots` |
| Badges | `badges`, `user_badges` |
| Quizzes | `quizzes`, `quiz_answers` |
| Missions | `missions`, `user_mission_progress` |
| Referrals | `referrals` |
| Notifications | `notifications`, `fcm_tokens` |
| Moderation | `moderation_reports`, `user_flags`, `risk_signals`, `admin_actions` |
| Events | `event_windows` |
| Telemetry | `profile_views`, `external_link_clicks`, `activity_events` |
| System | `feature_flags`, `system_metrics`, `ranking_formulas` |

## 6.2 Enums

```sql
CREATE TYPE user_role AS ENUM ('member','premium','tipster','verified_tipster','sponsor','founder');
CREATE TYPE division_tier AS ENUM ('rookie','starter','captain','ultra','elite','legend','icon');
CREATE TYPE match_status AS ENUM ('scheduled','live','ht','finished','postponed','cancelled');
CREATE TYPE prediction_status AS ENUM ('pending','won','lost','void','refunded');
CREATE TYPE room_type AS ENUM ('permanent','match','event','dm');
CREATE TYPE pick_type_enum AS ENUM ('1x2','exact_score','first_scorer','over_under_25','btts','corners','cards');
CREATE TYPE coin_tx_reason AS ENUM (
  'signup_bonus','daily_login','prediction_win','pick_stake','pick_refund','quiz_reward',
  'mission_reward','referral_reward','iap_purchase','stand_purchase','badge_purchase',
  'booster_purchase','pin_purchase','cosmetic_purchase','admin_adjust','iap_refund','streak_bonus'
);
CREATE TYPE xp_tx_reason AS ENUM (
  'prediction_correct','streak_milestone','mission_complete','quiz_perfect',
  'badge_unlock','daily_login','season_top','admin_adjust'
);
CREATE TYPE purchase_status AS ENUM ('pending','completed','refunded','failed','disputed');
CREATE TYPE stand_status AS ENUM ('pending','waitlisted','active','ended','refunded','cancelled');
CREATE TYPE flag_severity AS ENUM ('low','medium','high','critical');
```

## 6.3 Tables critiques (DDL complet)

### profiles

```sql
CREATE TABLE profiles (
  id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE,
  username text UNIQUE NOT NULL CHECK (username ~ '^[a-zA-Z0-9_]{3,20}$'),
  display_name text,
  avatar_url text,
  bio text CHECK (length(bio) <= 160),
  country_code text CHECK (length(country_code) = 2),
  club_id uuid REFERENCES clubs,
  favorite_national_team text,
  favorite_league_id uuid REFERENCES leagues,
  language_pref text DEFAULT 'fr' CHECK (language_pref IN ('fr','ar','en')),
  timezone text DEFAULT 'UTC',
  role user_role DEFAULT 'member',
  division division_tier DEFAULT 'rookie',
  xp bigint DEFAULT 0,
  coins bigint DEFAULT 500 CHECK (coins >= -10000),  -- permet debt mode refund IAP
  lifetime_coins_earned bigint DEFAULT 500,
  lifetime_coins_burned bigint DEFAULT 0,
  streak_days int DEFAULT 0,
  streak_quiz_days int DEFAULT 0,
  last_login_at timestamptz,
  last_seen_at timestamptz,
  trust_score numeric(5,2) DEFAULT 50.00,
  reputation_score numeric(5,2) DEFAULT 50.00,
  is_banned boolean DEFAULT false,
  is_shadow_banned boolean DEFAULT false,
  is_deleted boolean DEFAULT false,
  deleted_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX idx_profiles_country ON profiles(country_code) WHERE NOT is_deleted;
CREATE INDEX idx_profiles_role ON profiles(role) WHERE NOT is_deleted;
CREATE INDEX idx_profiles_division ON profiles(division);
CREATE INDEX idx_profiles_trust ON profiles(trust_score DESC) WHERE NOT is_banned;
CREATE INDEX idx_profiles_username_lower ON profiles(lower(username));
```

### coin_transactions (ledger append-only)

```sql
CREATE TABLE coin_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  amount bigint NOT NULL,        -- + earn, - burn
  balance_after bigint NOT NULL,
  reason coin_tx_reason NOT NULL,
  reference_id uuid,             -- id de pred/quiz/purchase/stand
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);

CREATE INDEX idx_ctx_user_created ON coin_transactions(user_id, created_at DESC);
CREATE INDEX idx_ctx_reason ON coin_transactions(reason, created_at DESC);

-- Immuable : pas d'UPDATE ni DELETE en dehors d'admin explicite
ALTER TABLE coin_transactions ENABLE ROW LEVEL SECURITY;
REVOKE UPDATE, DELETE ON coin_transactions FROM authenticated;
REVOKE UPDATE, DELETE ON coin_transactions FROM anon;
-- Seules les Edge Functions avec service_role peuvent écrire
```

### predictions

```sql
CREATE TABLE predictions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  match_id uuid NOT NULL REFERENCES matches,
  pick_type pick_type_enum NOT NULL,
  pick_value jsonb NOT NULL,          -- {"side":"home"} ou {"score":"2-1"} ou {"player_id":12345}
  odds_snapshot numeric(6,2) NOT NULL,
  stake_coins int NOT NULL CHECK (stake_coins >= 10 AND stake_coins <= 10000),
  potential_reward int NOT NULL,
  difficulty_score numeric(5,2),       -- calculé par Edge Function
  booster_multiplier numeric(3,2) DEFAULT 1.0,   -- 1.0, 2.0, 3.0
  is_public boolean DEFAULT true,
  source_line_provider text DEFAULT 'api_football',
  status prediction_status DEFAULT 'pending',
  locked_at timestamptz,
  settled_at timestamptz,
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_id, match_id, pick_type)
);

CREATE INDEX idx_pred_user ON predictions(user_id, created_at DESC);
CREATE INDEX idx_pred_match_status ON predictions(match_id, status);
CREATE INDEX idx_pred_pending_settle ON predictions(match_id) WHERE status = 'pending';

-- Immuable après settle
-- RLS: insert si now() < match.kickoff_at - interval '5 minutes'
```

### matches

```sql
CREATE TABLE matches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  external_id int UNIQUE NOT NULL,   -- API-Football fixture_id
  league_id uuid REFERENCES leagues,
  season_id uuid REFERENCES seasons,
  home_club_id uuid REFERENCES clubs,
  away_club_id uuid REFERENCES clubs,
  kickoff_at timestamptz NOT NULL,
  status match_status DEFAULT 'scheduled',
  home_score int,
  away_score int,
  minute int,
  venue text,
  round text,
  phase text,              -- group_a, r16, qf, sf, final
  is_competitive boolean DEFAULT true,
  is_featured boolean DEFAULT false,
  is_derby boolean DEFAULT false,
  importance_score int DEFAULT 50,
  odds_home numeric(6,2),
  odds_draw numeric(6,2),
  odds_away numeric(6,2),
  odds_last_updated_at timestamptz,
  raw_payload jsonb,       -- dernier snapshot API-Football pour debug
  updated_at timestamptz DEFAULT now()
);

CREATE INDEX idx_match_kickoff ON matches(kickoff_at) WHERE status IN ('scheduled','live');
CREATE INDEX idx_match_league_season ON matches(league_id, season_id);
CREATE INDEX idx_match_live ON matches(status) WHERE status = 'live';
```

### chat_messages (partitioned par mois)

```sql
CREATE TABLE chat_messages (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES chat_rooms,
  user_id uuid NOT NULL REFERENCES profiles,
  content text NOT NULL CHECK (length(content) <= 500),
  type text DEFAULT 'text' CHECK (type IN ('text','reaction','system','sponsored_pin')),
  reply_to_id uuid,
  is_flagged boolean DEFAULT false,
  is_deleted boolean DEFAULT false,
  moderation_result jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

-- Partitions mensuelles auto via pg_partman (à configurer S1)
CREATE TABLE chat_messages_2026_05 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
CREATE TABLE chat_messages_2026_06 PARTITION OF chat_messages
  FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');

CREATE INDEX idx_chat_msg_room_created ON chat_messages(room_id, created_at DESC);
```

### tipster_profiles

```sql
CREATE TABLE tipster_profiles (
  user_id uuid PRIMARY KEY REFERENCES profiles,
  pitch text CHECK (length(pitch) <= 200),
  telegram_url text,
  whatsapp_url text,
  snap_handle text,
  website_url text,
  is_verified boolean DEFAULT false,
  verified_at timestamptz,
  win_rate_7d numeric(5,2),
  win_rate_30d numeric(5,2),
  win_rate_lifetime numeric(5,2),
  roi_7d numeric(6,2),
  roi_30d numeric(6,2),
  roi_lifetime numeric(6,2),
  avg_pick_lead_time_minutes int,
  total_picks int DEFAULT 0,
  picks_won int DEFAULT 0,
  picks_lost int DEFAULT 0,
  picks_void int DEFAULT 0,
  current_streak int DEFAULT 0,
  best_streak int DEFAULT 0,
  followers_count int DEFAULT 0,
  trust_score_snapshot numeric(5,2),
  response_rate numeric(5,2),
  activated_at timestamptz DEFAULT now(),
  last_recompute_at timestamptz
);
```

### stand_bookings

```sql
CREATE TABLE stand_bookings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slot_id uuid NOT NULL REFERENCES stand_slots,
  tipster_user_id uuid NOT NULL REFERENCES profiles,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  status stand_status DEFAULT 'pending',
  payment_ref text,               -- stripe session_id ou iap transaction_id
  creative jsonb NOT NULL,        -- {title, headline, cta_text, cta_url, bg_color}
  impressions_count int DEFAULT 0,
  clicks_count int DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  CHECK (ends_at > starts_at)
);

CREATE INDEX idx_stand_active ON stand_bookings(slot_id, status, starts_at, ends_at)
  WHERE status = 'active';
```

### Tables télémétrie (append-only, partitioned)

```sql
CREATE TABLE stand_impressions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  booking_id uuid NOT NULL REFERENCES stand_bookings,
  slot_id uuid NOT NULL REFERENCES stand_slots,
  viewer_user_id uuid REFERENCES profiles,  -- null si visiteur anonyme web
  source text,                               -- 'chat_match:<id>', 'homepage_hero', etc.
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE stand_clicks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  booking_id uuid NOT NULL REFERENCES stand_bookings,
  slot_id uuid NOT NULL REFERENCES stand_slots,
  viewer_user_id uuid REFERENCES profiles,
  destination_type text,                    -- 'profile','external_telegram','external_whatsapp'
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE profile_views (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  viewer_id uuid REFERENCES profiles,
  viewed_user_id uuid NOT NULL REFERENCES profiles,
  source text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE external_link_clicks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  tipster_user_id uuid NOT NULL REFERENCES profiles,
  viewer_id uuid REFERENCES profiles,
  link_type text NOT NULL CHECK (link_type IN ('telegram','whatsapp','snap','website')),
  source text,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE activity_events (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  type text NOT NULL,        -- 'division_up','streak_milestone','quiz_perfect','room_hot','tipster_new_pick','country_climb'
  user_id uuid REFERENCES profiles,
  metadata jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);
```

### Admin & risk

```sql
CREATE TABLE admin_actions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id uuid NOT NULL REFERENCES profiles,
  action_type text NOT NULL,
  target_type text NOT NULL,
  target_id uuid,
  reason text NOT NULL,
  metadata jsonb,
  created_at timestamptz DEFAULT now()
);
-- Immuable : REVOKE UPDATE, DELETE

CREATE TABLE risk_signals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  signal_type text NOT NULL,    -- 'multi_account','vpn','rapid_farming','suspicious_referral','device_collision','market_concentration'
  confidence numeric(3,2) CHECK (confidence BETWEEN 0 AND 1),
  metadata jsonb,
  is_actioned boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE user_flags (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  flag_type text NOT NULL,
  severity flag_severity NOT NULL,
  reason text,
  metadata jsonb,
  created_at timestamptz DEFAULT now(),
  resolved_at timestamptz
);

CREATE TABLE device_installations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES profiles,
  device_fingerprint text NOT NULL,
  platform text NOT NULL,
  app_version text,
  ip_hash text,
  first_seen_at timestamptz DEFAULT now(),
  last_seen_at timestamptz DEFAULT now(),
  UNIQUE(user_id, device_fingerprint)
);

CREATE INDEX idx_device_fp ON device_installations(device_fingerprint);
```

### Feature flags + ranking formulas

```sql
CREATE TABLE feature_flags (
  key text PRIMARY KEY,
  value jsonb NOT NULL,
  description text,
  is_active boolean DEFAULT true,
  updated_at timestamptz DEFAULT now(),
  updated_by uuid REFERENCES profiles
);

CREATE TABLE ranking_formulas (
  version text PRIMARY KEY,        -- 'v1.0.0', 'v1.0.1'
  formula jsonb NOT NULL,          -- poids et paramètres
  effective_from timestamptz NOT NULL,
  effective_until timestamptz,
  notes text
);
```

## 6.4 RLS policies critiques (extrait)

```sql
-- profiles : select public (sauf données sensibles), update self
CREATE POLICY "profiles_select_public" ON profiles FOR SELECT
  USING (NOT is_deleted);
CREATE POLICY "profiles_update_self" ON profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- predictions : insert self avant kickoff, read self + public si is_public
CREATE POLICY "pred_insert_self_before_kickoff" ON predictions FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1 FROM matches m WHERE m.id = match_id
      AND m.status = 'scheduled'
      AND m.kickoff_at > now() + interval '5 minutes'
    )
  );
CREATE POLICY "pred_select_self_or_public" ON predictions FOR SELECT
  USING (auth.uid() = user_id OR is_public = true);

-- chat_messages : insert self rate-limited, update soft delete 2min
CREATE POLICY "msg_insert_self_rate_limited" ON chat_messages FOR INSERT
  WITH CHECK (
    auth.uid() = user_id
    AND (
      SELECT count(*) FROM chat_messages
      WHERE user_id = auth.uid() AND created_at > now() - interval '10 seconds'
    ) < 5
  );

-- lounge_tipsters : écriture restreinte
CREATE POLICY "lounge_write_verified_only" ON chat_messages FOR INSERT
  WITH CHECK (
    room_id NOT IN (SELECT id FROM chat_rooms WHERE scope = 'lounge_tipsters')
    OR (
      SELECT role FROM profiles WHERE id = auth.uid()
    ) IN ('verified_tipster','sponsor','founder')
  );

-- coin_transactions : read self seul, pas d'écriture client
CREATE POLICY "ctx_select_self" ON coin_transactions FOR SELECT
  USING (auth.uid() = user_id);
```

## 6.5 Partitionnement automatique (pg_partman)

À configurer en S1 via Edge Function ou manuel :

```sql
-- Tables à partitionner par mois : chat_messages, match_events, predictions,
-- coin_transactions, stand_impressions, stand_clicks, profile_views,
-- external_link_clicks, activity_events

-- Rétention : chat_messages 90j live puis archive cold storage
-- predictions, coin_transactions : rétention indéfinie (audit)
-- stand_impressions, stand_clicks, profile_views : 6 mois puis archive
```

## 6.6 Reconciliation nocturne

Edge Function `reconcile-coins` (cron daily) :
```sql
-- Pour chaque user : compare profiles.coins vs SUM(coin_transactions.amount)
-- Si drift > 0, INSERT admin_actions + ALERTE Sentry
```

---

# 7. ÉCONOMIE DES COINS

## 7.1 Philosophie

- Wallet unique, coins fongibles (earned == purchased dans le solde, distinguables en `reason`)
- Zéro cash-out, zéro valeur fiduciaire
- Système fermé thermodynamique : faucets (earn) vs sinks (burn), reconciliation nightly
- Inflation contrôlée par feature flag `mission_reward_multiplier` (ajustable sans build)

## 7.2 Capital de départ

**500 coins** offerts à l'inscription, tracés en `coin_transactions.reason = 'signup_bonus'`.

## 7.3 Faucets (earn)

| Action | Coins | Cooldown |
|---|---:|---|
| Signup bonus | 500 | 1× |
| Daily login streak 1j | 10 | 24h |
| Daily login streak 3j | 20 | 24h |
| Daily login streak 7j | 30 + badge `streak_7` | 24h |
| Daily login streak 14j | 40 | 24h |
| Daily login streak 30j | 50 + **1000 bonus** + badge `streak_30` | 24h |
| Daily login streak 100j | 50 + badge `streak_100` | 24h |
| Daily login streak 365j | 100 + badge legendary | 24h |
| Prédiction 1X2 gagnée | 5 | par match |
| Prédiction score exact gagnée | 25 | par match |
| Prédiction buteur gagnée | 15 | par match |
| Prédiction O/U ou BTTS gagnée | 8 | par match |
| Virtual pick gagné | `stake × (odds - 1) × booster` | par pick |
| Quiz quotidien 5/5 | 30 | 1/jour |
| Quiz quotidien partiel | 10-20 | 1/jour |
| Mission quotidienne | 10-30 | reset 00:00 UTC (affiché en local) |
| Mission hebdo | 50-150 | reset lundi |
| Parrainage filleul atteint Starter | 100 pour parrain + 100 pour filleul | 1× par paire |
| Série 7 quiz perfects | 200 + badge `quiz_brain` | 1× par saison |

## 7.4 Sinks (burn)

| Action | Coût |
|---|---:|
| Virtual pick (mise min) | 10 coins |
| Virtual pick (mise max) | 10000 coins |
| Booster x2 sur prédiction | 50 coins |
| Booster x3 sur prédiction | 150 coins |
| Pin message salon 30min | 100 coins |
| Badge temporaire "Top du jour" | 300 coins |
| Cadre avatar saisonnier | 500 coins |
| Emote premium | 50-200 coins |
| Renommer pseudo (après 1er gratuit) | 500 coins |
| Streak shield (protège 1 jour) | 50 coins |
| Highlight tipster profile 24h | 200 coins |

## 7.5 IAP packs (Apple/Google)

| SKU | Coins | Bonus | Prix USD |
|---|---:|---:|---:|
| `rivala.coins.starter` | 100 | — | 0.99 |
| `rivala.coins.popular` | 500 | +50 | 4.99 |
| `rivala.coins.fan` | 1200 | +200 | 9.99 |
| `rivala.coins.pro` | 3000 | +700 | 19.99 |
| `rivala.coins.legend` | 8000 | +2500 | 49.99 |

## 7.6 Règles anti-abus

- Rate limit prédictions : max 30/jour/user
- Rate limit IAP : 1 pack / 3min
- Détection farming : si >70% picks sur cotes <1.40 → flag `market_concentration`
- Détection alt : device fingerprint + IP clusters temporels
- Debt mode : solde négatif autorisé en cas de refund IAP, bloque nouveaux picks
- Reconciliation nightly : drift > 100 coins → alert admin

## 7.7 Formule virtual pick

```
potential_reward = stake_coins × odds_snapshot × booster_multiplier
net_profit_if_won = potential_reward - stake_coins
```

Stake consumé au moment du `locked_at` (kickoff-5min), pas à la création.

---

# 8. SYSTÈME DE RÔLES, DIVISIONS, BADGES

## 8.1 Rôles business (orthogonaux aux divisions)

| Rôle | Obtenu par | Avantages |
|---|---|---|
| Member | défaut | accès gratuit complet |
| Premium | subscription $4.99/mo (v1.1) | crest club visible, cadre avatar, salons premium, +10% coins missions, 1 streak shield/mois gratuit |
| Tipster | activation gratuite dans settings (7j ancienneté min) | profil public enrichi, liens externes, stats publiques, follow |
| Verified Tipster | auto via cron nightly (critères 8.3) | badge bleu, boost organique, 1 stand 24h offert/mois |
| Sponsor | ≥1 stand actif | badge ambre temporaire |
| Founder | 100 premiers actifs 7j | badge platinium à vie, 1 an premium offert |

## 8.2 Divisions (progression XP)

| Division | XP min | XP max | Couleur | Reward promotion |
|---|---:|---:|---|---|
| Rookie | 0 | 199 | gris | — |
| Starter | 200 | 699 | bleu | +200 coins + badge `div_starter` |
| Captain | 700 | 1999 | vert | +500 coins + badge `div_captain` |
| Ultra | 2000 | 4999 | violet | +1000 coins + badge `div_ultra` |
| Elite | 5000 | 9999 | or | +2500 coins + badge `div_elite` + cadre avatar |
| Legend | 10000 | 24999 | rubis | +5000 coins + badge legendary + cadre exclusif |
| Icon | 25000+ | ∞ | onyx + liseré or | +10000 coins + badge immortal + 6 mois premium |

## 8.3 Critères Verified Tipster

Évalué nightly par Edge Function `verify-tipsters` :
- Ancienneté compte ≥ 21 jours (launch mode) → 30j après stabilisation
- Picks settlés ≥ 50 (launch mode) → 100 après stabilisation
- Win rate lifetime ≥ 53% (launch mode) → 55% après stabilisation
- Followers ≥ 100 (launch mode) → 500 après stabilisation
- Trust score ≥ 60
- Aucun ban ni flag critical dans les 60 derniers jours
- Aucun risk_signal `multi_account` actif

Révocation auto si :
- Trust score < 40
- Win rate lifetime < 50% sur 30 jours
- Ban ou flag critical

## 8.4 Badges MVP (catalogue minimum à seed S7)

### Common

- `signup_og` — 100 premiers signups (aka OG100)
- `founder` — 1000 premiers signups actifs 7 jours (aka Founder1000)
- `season_zero` — actifs avant launch public
- `wc2026_pioneer` — inscrit pendant WC2026
- `streak_7` — 7 jours login
- `first_prediction` — 1ère prédiction
- `first_win` — 1ère prédiction gagnée
- `first_quiz` — 1er quiz complété

### Rare

- `streak_30` — 30 jours login
- `exact_score_master` — 10 scores exacts
- `derby_night` — dernier pick correct sur derby
- `recruiter_5` — 5 parrainages réussis
- `quiz_brain` — 7 quiz perfects d'affilée

### Epic

- `streak_100` — 100 jours login
- `top_country_week` — #1 pays sur 7j
- `top_league_week` — #1 ligue sur 7j
- `recruiter_25` — 25 parrainages
- `tipster_verified` — badge Verified obtenu

### Legendary

- `streak_365` — 365 jours login
- `top_country_month` — #1 pays sur 30j
- `top_country_season` — #1 pays sur saison complète
- `icon_reached` — division Icon atteinte
- `founder_plus` — Founder + >1000 followers

### Seasonal

- `wc2026_participant` — actif pendant WC
- `wc2026_morocco_win` — prédit correctement une victoire Maroc WC
- `wc2026_finalist` — prédit correctement le finaliste
- `can2027_participant` — CAN 2027
- `ucl_final_caller` — prédit correctement le vainqueur UCL

## 8.5 Stack d'identité affichée partout

Format canonique :
```
[avatar + cadre selon rôle]
Anouar_26 🇲🇦 [crest Raja si premium] Elite · Verified Tipster
     ↑          ↑           ↑           ↑         ↑
  pseudo     pays     club (premium)  division   rôle business
```

Dans chat : avatar + pseudo + drapeau + crest (si premium) + pastille division + badge showcased (si rareté ≥ Rare).

---

# 9. TRUST ENGINE & RISK

## 9.1 Philosophie

Le win rate seul ment. Un tipster peut farmer 80% en ne pickant que sur cotes <1.20 (ROI négatif). On mesure ROI, CLV, difficulty, cohérence, réputation.

## 9.2 Métriques primaires

### ROI (Return on Investment)

```
ROI = (SUM(net_profit) / SUM(stake_coins)) × 100
```

Calculé sur 7d, 30d, lifetime. ROI positif constant = signal fort, même avec win rate 45%.

### CLV (Closing Line Value)

Compare `odds_snapshot` au moment du pick vs `odds` finale juste avant kickoff.
```
CLV% = ((odds_snapshot / final_odds) - 1) × 100
```

CLV positif régulier = edge prouvé sur le marché.

### Difficulty Score (par pick)

Calculé à la création du pick par Edge Function `compute-pick-difficulty` :
```
implied_prob = 1 / odds_snapshot
market_consensus = % users qui ont pické ce sens sur ce match
lead_time_hours = hours(match.kickoff - prediction.created_at)

difficulty_score = (
  (1 - implied_prob) × 0.50 +
  (1 - market_consensus) × 0.30 +
  min(lead_time_hours / 48, 1) × 0.20
)
```

Pondère les points leaderboard : `points_gained = base_points × (1 + difficulty_score)`.

## 9.3 Trust Score composite

Calculé nightly par Edge Function `compute-trust-scores` pour tous les tipster_profiles avec ≥ 50 picks :

```
trust_score = (
  efficacy_component × 0.40 +     # ROI + CLV normalisés
  volume_component × 0.25 +       # log(picks) + ancienneté compte
  consistency_component × 0.20 +  # 1 - stddev(win_rate_weekly)
  social_component × 0.15          # retention followers + (1 - report_rate)
)

# Clamp [0, 100]
```

- Score < 40 : retrait badge Verified, exclu des suggestions organiques, peut acheter stand mais limité
- Score 40-59 : neutre
- Score 60-79 : éligible Verified
- Score 80+ : "Rising Star" badge, boost organique

Trust score **non affiché publiquement** en MVP. Seulement en interne.

## 9.4 Reputation Score

Séparé du trust. Mesure le comportement :
- Reports reçus (pondérés par légitimité)
- Messages flagged
- Mutes subis
- Temps de réponse aux followers (si enrichit plus tard)

Utilisé pour : éligibilité Verified, éligibilité stands premium, surfacing organique.

## 9.5 Anti-farming

### Market concentration detection

Cron nightly :
```sql
SELECT user_id, AVG(odds_snapshot) as avg_odds, COUNT(*) as n
FROM predictions WHERE status IN ('won','lost') AND user_id IN (
  SELECT user_id FROM tipster_profiles
)
GROUP BY user_id
HAVING AVG(odds_snapshot) < 1.35 AND COUNT(*) > 30;
```

Flag `risk_signals.signal_type = 'market_concentration'`, pondération leaderboard réduite de 30%.

### Volume minimum pour être classé

- Leaderboard hebdo : min 5 picks dans la semaine
- Leaderboard mensuel : min 20 picks dans le mois
- Leaderboard saison : min 50 picks dans la saison
- Tipster leaderboard : min 15 picks dans la période

### Coefficient de confiance croissant

Plus tu picks, plus chaque pick compte. Coefficient :
```
conf_coefficient = min(log10(total_picks + 1) / log10(1000), 1.0)
points_final = points_base × conf_coefficient
```

## 9.6 Anti-multi-account

### Device fingerprinting

Au signup et login, Flutter génère :
```dart
String fingerprint = sha256(
  '${deviceInfo.model}|${deviceInfo.systemVersion}|${packageInfo.buildNumber}|${deviceInfo.identifier}'
);
```

Stocké dans `device_installations`. Si même fingerprint lié à ≥2 comptes → `risk_signals.device_collision`.

### Referral abuse

Cron détecte :
```sql
SELECT referrer_id, COUNT(*) as n, MIN(created_at) as first, MAX(created_at) as last
FROM referrals GROUP BY referrer_id
HAVING COUNT(*) > 5 AND (MAX(created_at) - MIN(created_at)) < interval '2 hours';
```

Si cluster → rewards en `pending`, review manuel.

### Shadow ban

Pour fraudeurs moyens : le user continue à voir son activité, mais :
- Ses follows ne comptent pas dans `followers_count`
- Ses messages ne sont vus que par lui
- Il n'apparaît pas dans leaderboards ni suggestions
- Ses stands ne s'affichent pas

Toggle via `profiles.is_shadow_banned = true`.

## 9.7 VPN detection

Non-bloquant mais signalé via API IPQualityScore ou ip-api.com. Utilisé comme signal composite (aggrave le score de risque, pas par lui-même).

## 9.8 Biométrie comportementale (v1.5)

Patterns analysés pour détecter bots :
- Cadence de tap
- Vitesse de scroll
- Latence entre écrans
- Trajectoires de swipe

Si score bot > 0.8 → Risk-based auth : demande OTP au prochain paiement.

---

# 10. CHAT ARCHITECTURE

## 10.1 Deux couches distinctes

**Couche A — Salons permanents** (créés au seed, jamais archivés)
- Général FR, Général AR, Général EN
- Par pays : MA, DZ, TN, FR, EG, SA, CI, SN, CM, et extensible
- `maghreb`, `afrique`, `europe`
- Par ligue : `botola`, `ligue1`, `premier_league`, `la_liga`, `serie_a`, `bundesliga`, `champions_league`, `europa`, `caf_champions_league`, `wc2026`
- Transverses : `pronos_du_jour`, `lounge_tipsters`

**Couche B — Rooms événementielles** (auto-créées + archivées)
- `match:<uuid>` créée 24h avant kickoff
- Activation push 30min avant kickoff
- Auto-archive lecture seule 2h après `finished`
- `event:<code>` pour derby nights, journées WC, CAN phases

## 10.2 Features chat MVP

- Texte simple + emoji natif
- 7 réactions rapides : `but`, `rouge`, `masterclass`, `scam`, `hold`, `wtf`, `respect`
- Tag `@pseudo` (autocomplete sur users présents + follows)
- Reply à un message (1 niveau, pas de thread profond)
- Report message 1 clic
- Soft delete self dans 2min
- Liens externes désactivés en MVP (sauf tipsters vérifiés dans leur profil, jamais dans chat)
- Images/GIFs interdits en MVP (modération trop complexe solo)

## 10.3 Rate limits

- 5 msgs / 10s (client + Edge Function)
- 20 msgs / 60s
- Cooldown 30s entre messages pour comptes <7 jours
- 3 messages flagged en 1h → auto-mute 24h toutes rooms

## 10.4 Modération

Edge Function `moderate-message` async, après INSERT :
1. Appelle Mistral Moderation API (FR/AR/EN)
2. Si flagged → `is_flagged=true` + masqué sauf pour l'auteur
3. Si catégorie `hate` ou `harassment` → user `is_shadow_banned=true` + review admin
4. Si mot-clé bookmaker / pub gambling → ban immédiat 30j

Liste mots-bannis configurable en DB (`feature_flags.key = 'banned_keywords'`), jamais hardcoded.

## 10.5 Présence & live count

Supabase Presence ephemeral :
```dart
channel.track({'user_id': userId, 'joined_at': now})
```
Affichage "412 utilisateurs en ligne" sans hit DB.

## 10.6 Scaling chat (gros matchs 5000+ msg/min)

- Supabase Realtime avec `REPLICA IDENTITY FULL` sur `chat_messages`
- Client Flutter : buffer 100ms, render batch 10 msgs max par frame
- ListView.builder virtualisé + `keepAliveInViewport`
- Si flood > 500 msg/min : mode "Top messages" (seulement msgs avec ≥3 reactions)
- Partitionnement mensuel sur `chat_messages` (section 6.3)

## 10.7 Salon `lounge_tipsters`

- Lecture publique (tous users)
- Écriture restreinte via RLS : `role IN (verified_tipster, sponsor, founder)`
- Modération plus stricte : Mistral + liens interdits sauf link-to-profile
- Pas de pub directe "abonne-toi à mon Telegram"
- Objectif : vitrine communauté pro, pas dépotoir commercial

## 10.8 Affichage messages (stack identité)

Chaque message rend :
```
[Avatar 32px + cadre rôle]
Anouar_26 🇲🇦 [crest Raja] [pastille Elite] [badge Verified] · il y a 2min
"Mbappé va marquer à la 67e !"
[reactions 🔥3 ❤️1 😡0]
```

Max 1 badge showcased affiché (rareté ≥ Rare).

## 10.9 Bannières sponsorisées dans le chat

- Slot `chat_room_pin` : 1 stand pinned en haut de chaque salon permanent majeur
- Slot `chat_match_pin` : 1 stand par room match (vendu 9$ pour toute la durée du match)
- Création : Edge Function `create-sponsored-pin` après confirmation paiement
- Message type `sponsored_pin` avec bordure ambre + étiquette "Sponsorisé"
- Dismissable per session (stocké localStorage web / SharedPreferences Flutter)
- Tracking impressions + clicks dans tables dédiées

---

# 11. TIPSTERS MARKETPLACE

## 11.1 Onglet Tipsters (top-level nav)

Structure sections :
1. **En vedette** — 3-5 stands `tipster_tab_featured` (payant)
2. **Vérifiés** — filtre `is_verified=true` triés par trust_score
3. **Top 7j** — win rate 7j desc, min 15 picks
4. **Top 30j** — win rate 30j desc, min 30 picks
5. **Tendances** — montée de followers sur 7j
6. **Par langue** — FR, AR, EN
7. **Par pays** — filtre dynamique
8. **Par ligue** — leur activité principale (inféré)
9. **Rising Stars** — nouveaux <30j avec ≥10 picks et trust_score > 70
10. **Nouveaux** — créés <14j avec ≥5 picks

## 11.2 Carte tipster (item liste)

```
[Avatar 64px + cadre or si Verified]
Rachid_Pro 🇲🇦 [crest WAC] 🏆 Verified · Elite
Win rate 30j : 62% · 88 picks
🔥 Série : 5 wins
👥 1 247 followers
[Suivre] [Voir profil]
```

## 11.3 Profil tipster (page dédiée)

Sections verticales :

### Hero
- Avatar XL + cadre selon rôle
- Pseudo + drapeau + crest
- Badges showcased top 3
- Division + rôle business + verified check

### Pitch
- Bio 160 chars max (modérée auto)

### Liens externes (confirm dialog avant ouverture)
- Telegram, WhatsApp, Snap, site (tous optionnels, modérés)
- Icône + CTA "Ouvrir Telegram" explicite
- Tracking via `external_link_clicks`

### Stats publiques
- Win rate 7j / 30j / lifetime (affichage grand)
- ROI 7j / 30j / lifetime (affichage grand)
- Picks totaux, won, lost, void
- Série actuelle, meilleure série
- Graphique evolution 90j (fl_chart line chart)
- Breakdown par pick_type

### Derniers picks
- Liste paginée, statut pending/won/lost visible
- Cote snapshot, match, kickoff, stake (si pick virtuel)

### Competitions actives
- Ligues où il pick le plus

### Stand actif (si applicable)
- Bannière "Sponsorisé jusqu'au X"

### Followers
- Compteur + bouton Follow/Unfollow
- Liste followers récents (teaser)

### Bouton partage
- "Partager mon track record" → image OG auto-générée 1200×630 avec stats
- Deep link vers ce profil

## 11.4 Activation profil tipster

- Gratuit pour tous, 7 jours d'ancienneté compte requis
- Settings → Devenir tipster → check 18+ + accept charte
- Unlock : bio étendue, liens externes, stats publiques, follow enabled
- Apparaît dans onglet Tipsters dès 1er pick public
- Peut désactiver : profile devient "tipster_disabled", historique privé, picks restent en leaderboard avec nom masqué

## 11.5 Règles immutabilité

- Un tipster ne peut pas picker un match dont kickoff est passé
- Un tipster ne peut pas modifier un pick après kickoff-5min (`locked_at`)
- Un tipster ne peut pas supprimer un pick settlé
- Picks visibles publiquement dès création si `is_public=true`
- Pas de pick privé rétroactif

## 11.6 Anti-abus tipsters

- Device fingerprint + IP rate limit (section 9.6)
- Limite 30 picks/jour (section 7.6)
- Détection market concentration (section 9.5)
- Score difficulty obligatoire (section 9.2)
- Min volume pour classement (section 9.5)

---

# 12. STANDS — VISIBILITÉ PAYANTE

## 12.1 Philosophie

Les stands sont de la publicité, pas du ranking manipulé. Le classement mérite reste toujours visible. Les stands apparaissent EN PLUS, étiquetés "Sponsorisé", sur fond ambre discret.

## 12.2 Slots catalogue

| Code slot | Zone | Max simult | 24h USD | 7j USD | 30j USD |
|---|---|---:|---:|---:|---:|
| `homepage_hero` | Accueil top bannière | 1 | 29 | 149 | 499 |
| `homepage_tipster` | Accueil section tipsters | 3 | 19 | 89 | 299 |
| `chat_room_pin_fr` | Général FR | 1 | 14 | 69 | 229 |
| `chat_room_pin_ar` | Général AR | 1 | 14 | 69 | 229 |
| `chat_room_pin_country_MA` | Salon Maroc | 1 | 9 | 49 | 159 |
| `chat_room_pin_country_DZ` | Salon Algérie | 1 | 9 | 49 | 159 |
| `chat_room_pin_country_TN` | Salon Tunisie | 1 | 9 | 49 | 159 |
| `chat_room_pin_country_FR` | Salon France | 1 | 9 | 49 | 159 |
| `chat_match_pin` | Par room match | 1 par match | 9 flat | — | — |
| `league_banner_botola` | Page ligue Botola | 1 | 9 | 49 | 149 |
| `league_banner_ligue1` | Page ligue 1 | 1 | 14 | 69 | 229 |
| `league_banner_premier_league` | Page Premier League | 1 | 19 | 89 | 299 |
| `tipster_tab_featured` | Onglet Tipsters vedette | 5 | 19 | 89 | 299 |
| `profile_suggested` | Suggéré sur profils similaires | 3 | 14 | 69 | 229 |

Multiplier saison : pendant WC2026, +30% sur tous les prix (feature flag `season_price_multiplier`).

## 12.3 Workflow booking

1. Tipster clic "Booster ma visibilité" sur son profil
2. Choisit slot + durée + creative (avatar, pseudo, win_rate auto + texte CTA personnalisable max 60 chars + couleur de fond parmi 8 palettes)
3. Preview en temps réel
4. Redirect vers Stripe Checkout (web) ou IAP (v1.5 mobile)
5. Webhook Stripe / IAP validation → `stand_bookings.status = 'active'`, `starts_at = now()`
6. Edge Function `create-sponsored-pin` si slot chat → créé message `sponsored_pin`
7. Tracking impressions/clicks auto

## 12.4 Règles d'affichage

- Toujours libellé "Sponsorisé" avec pastille ambre
- Jamais confondu avec le classement mérite
- Classement mérite affiché en-dessous ou à côté
- Max 3 stands d'un même tipster simultanément sur la même page
- Rotation FIFO si plus de demandes que de slots
- Cap fréquence : un viewer voit max 5 impressions du même stand / session

## 12.5 Creative personnalisable

```json
{
  "title": "Rachid Pro · 62% WR",
  "headline": "Signaux BTC/Football VIP",
  "cta_text": "Rejoindre Telegram",
  "cta_url": "https://t.me/rachidpro",
  "bg_color": "gradient_teal",  // parmi 8 palettes
  "avatar_ring": "gold"          // free/gold/platinum
}
```

Modération auto avant activation :
- Mistral check du texte
- URL validée contre blacklist (bookmakers, contenu adulte)
- Image générée server-side, pas uploadée

## 12.6 Dashboard analytics tipster

Affiche :
- Impressions par booking (graphique)
- Clicks par booking
- CTR = clicks / impressions
- Follow conversions
- External link clicks breakdown
- Benchmark anonymisé vs autres stands même zone

Exemple : "Ton CTR (4.2%) est au-dessus de la moyenne (2.8%) 🟢"

## 12.7 Remboursements

- Pas de refund prorata sauf bug technique grave
- Refund intégral si retrait éditorial (scam avéré, violation)
- Refund automatique si `stand_slots.is_active = false` pendant la durée (incident Rivala)
- Terms clairs avant checkout

## 12.8 Revenue projections M1

Scénario prudent, 10K users actifs :
- 30 tipsters actifs avec stands réguliers × $25/semaine moyenne × 4 semaines = $3,000
- 5 gros tipsters × $100/semaine × 4 semaines = $2,000
- Stands match premium pendant WC : 20 × $50 moyenne = $1,000
- **Total stands M1 : ~$6,000**

Scénario ambitieux : ×2 si bon recrutement tipsters MENA.

---

# 13. LEADERBOARDS

## 13.1 Portées

- **Global** — tous users actifs, tous temps
- **Hebdo** — lundi 00h UTC → dimanche 23h59 UTC
- **Mensuel** — 1er → fin du mois
- **Saisonnier** — aligné `seasons.ends_at` (WC2026, saison Ligue 1 25-26, etc.)
- **Par pays** — filtre `country_code`
- **Par ligue** — users les plus actifs sur une ligue
- **Par phase** (WC) — groupes, 8es, quarts, demi, finale
- **Par club** — fans affiliés à un club spécifique (mini ranking)

## 13.2 Deux classements séparés mais filtrables

- **Joueurs** — tous users (sauf tipsters verified qui ont leur classement séparé)
- **Tipsters** — filtre `role IN (verified_tipster, tipster)` ET min volume

Filtres additionnels : "Members only", "Verified only", "Mon pays seulement", "Ma ligue seulement".

## 13.3 Formule points (v1.0.0)

Versionnée dans `ranking_formulas` :

```json
{
  "version": "v1.0.0",
  "base_points": {
    "pred_1x2_won": 10,
    "pred_exact_score_won": 30,
    "pred_scorer_won": 20,
    "pred_ou25_won": 8,
    "pred_btts_won": 8,
    "virtual_pick_won": "floor(stake * (odds - 1))"
  },
  "modifiers": {
    "difficulty_multiplier": "1 + difficulty_score",
    "lead_time_bonus": "if lead_time_hours >= 48 then 1.2 else 1.0",
    "win_streak_bonus": {"every_5_wins": 50},
    "featured_match_multiplier": 1.5
  },
  "penalties": {
    "min_picks_eligibility": {"weekly": 5, "monthly": 20, "season": 50, "tipster": 15},
    "risk_flag_exclusion": true,
    "market_concentration_penalty": 0.7
  },
  "tie_breaker": ["win_rate", "picks_count", "account_age_desc"]
}
```

## 13.4 Snapshots & materialized views

- Vue matérialisée `mv_leaderboard_weekly` rafraîchie toutes les 5min
- Snapshots permanents dans `leaderboard_snapshots` à la fin de chaque période (cron nightly)
- Les snapshots de saison ne sont jamais supprimés → palmarès à vie

## 13.5 Affichage leaderboard

Liste paginée 50 par page. Chaque ligne :
```
#4   [🥉 médaille si top 3]
     [avatar + cadre]
     Yasmine_22 🇩🇿 [crest USM Alger] Captain · Rising Star
     1,247 pts · Win rate 68% · 45 picks
```

Filtres en haut : `Période | Pays | Ligue | Role filter`

## 13.6 Rewards classement

- **Top 10 pays hebdo** : 500 coins + badge temporaire 7j
- **Top 1 pays hebdo** : 1000 coins + badge epic `top_country_week`
- **Top 10 pays mensuel** : 2000 coins + badge `top_country_month_nominee`
- **Top 1 pays mensuel** : 5000 coins + badge epic `top_country_month` + cadre avatar saisonnier
- **Top 10 global saison** : badge legendary + cadre exclusif à vie
- **Top 1 global saison** : badge legendary `season_champion` + 1 an premium offert + stand gratuit 30j

## 13.7 Classement sponsorisé distinct

Section visuellement séparée "En vedette" au-dessus du vrai classement dans l'onglet Tipsters. Toujours étiquetée "Sponsorisé". Jamais confondue.

---

# 14. QUIZZES QUOTIDIENS

## 14.1 Philosophie

Porte d'entrée la plus simple. Un user qui ne veut pas vraiment prédire de match peut quand même jouer, gagner des coins, maintenir sa streak.

## 14.2 Types de quiz

| Type | Quand | Questions | Temps | Reward |
|---|---|---:|---:|---|
| Daily Quick | chaque jour 00-23h UTC | 3-5 | 60s | 20-30 coins + XP |
| Weekend Derby | sam-dim | 5-7 | 90s | 50 coins + badge week |
| Event Quiz | pendant WC/CAN/UCL finale | 7-10 | 120s | 100 coins + badge seasonal |
| Culture Foot | si pas de match chaud | 5 trivia | 90s | 25 coins |

## 14.3 Format questions

- QCM 4 choix (dominant)
- Vrai/Faux
- Prédiction binaire ("Ronaldo buteur ce soir ?") — settle après match
- Chronologie ("Ordonne ces 4 équipes par date de dernier titre")

Payload dans `quizzes.payload` jsonb :
```json
{
  "questions": [
    {
      "id": "q1",
      "type": "mcq",
      "text_fr": "Quel club a gagné la CAN 2024 ?",
      "text_ar": "...",
      "text_en": "...",
      "options": ["Côte d'Ivoire","Nigeria","Maroc","Egypte"],
      "correct": 0,
      "explain_fr": "La Côte d'Ivoire a remporté la CAN 2024 chez elle."
    }
  ]
}
```

## 14.4 Rewards quiz

- 5/5 daily : 30 coins + 10 bonus
- 3-4/5 : 20 coins
- 1-2/5 : 10 coins
- 0/5 : 5 coins (consolation, incite à revenir)
- Série 7 quiz perfects : badge rare `quiz_brain`
- Série 30 quiz daily (pas forcément perfects) : badge `quiz_regular`

## 14.5 Partage viral

Bouton "Partage ta perf" après chaque quiz :
- Image auto-générée 1080×1920 (Stories format)
- "J'ai fait 5/5 au quiz Rivala · Tu peux faire mieux ?"
- Deep link vers quiz du jour
- Optimisé WhatsApp Status + Instagram Stories + TikTok

---

# 15. MISSIONS & STREAKS

## 15.1 Missions quotidiennes (reset 00:00 UTC, affichage local)

3-4 missions actives par jour, rotation aléatoire parmi pool :

| Code | Action | Reward coins | XP |
|---|---|---:|---:|
| `daily_predict_3` | Fais 3 prédictions | 15 | 10 |
| `daily_predict_win_1` | Gagne 1 prédiction | 25 | 20 |
| `daily_quiz` | Complète le quiz du jour | 20 | 15 |
| `daily_chat_active_3min` | Reste actif 3min dans un salon pendant un live | 15 | 10 |
| `daily_react_5` | Réagis à 5 messages | 10 | 5 |
| `daily_follow_1_tipster` | Suis 1 nouveau tipster | 15 | 10 |
| `daily_view_tipsters_3` | Consulte 3 profils tipsters | 10 | 5 |
| `daily_join_match_room` | Rejoins 1 room match live | 15 | 10 |

**Interdit** : missions qui incitent au spam (ex: "envoie X messages bruts"). Toujours des actions qualitatives.

## 15.2 Missions hebdo (reset lundi 00:00 UTC)

| Code | Action | Reward coins | XP | Badge |
|---|---|---:|---:|---|
| `weekly_predict_15` | 15 prédictions | 80 | 50 | — |
| `weekly_predict_win_5` | 5 prédictions gagnées | 150 | 100 | — |
| `weekly_streak_7` | Maintenir streak 7j | 200 | 150 | `streak_7` |
| `weekly_refer_1` | Invite 1 ami qui active | 100 | 50 | — |
| `weekly_quiz_5` | Complète 5 quiz dans la semaine | 120 | 80 | — |
| `weekly_chat_5_rooms` | Participe à 5 rooms différentes | 80 | 50 | — |

## 15.3 Streak login

- Streak +1 si login dans les 24h depuis le dernier login
- Reset à 0 si 24h+ sans login (timezone utilisateur)
- Affichage "🔥 12 jours" sur profil et home
- Countdown "Il reste Xh pour maintenir ta flamme" à partir de 20h UTC local
- Streak shield (50 coins) : protège 1 jour manqué

## 15.4 Streak quiz (distinct du login)

Streak incrémenté si quiz daily complété, peu importe score. Reset si jour manqué.

## 15.5 Milestones streak login

| Jours | Reward |
|---:|---|
| 3 | +20 coins +badge temporaire |
| 7 | +30 coins + badge `streak_7` |
| 14 | +40 coins |
| 30 | +50 coins + **1000 bonus** + badge epic `streak_30` |
| 60 | +1000 coins |
| 100 | +2000 coins + badge `streak_100` |
| 365 | +10000 coins + badge legendary unique |

---

# 16. REFERRAL SYSTEM

## 16.1 Mécanique

- Chaque user a un code unique 6 chars alphanum généré au signup
- Lien partage : `https://rivala.app/r/<code>` → redirige vers store ou waitlist
- Filleul s'inscrit avec le code → lien créé dans `referrals` table
- Reward débloqué quand filleul :
  - Atteint division Starter (XP 200)
  - Fait au moins 5 prédictions settlées

## 16.2 Rewards

- **Chacun** (parrain + filleul) : 100 coins + 50 XP
- Parrain : badge `recruiter_5` à 5 réussis, `recruiter_25` à 25
- Cap rewards : 100 parrainages réussis max (anti-abuse)

## 16.3 Anti-fraude

- Device fingerprint check : même device → rejet silencieux + flag
- Même IP + email-root (Gmail plus-aliases) → review
- Cluster temporel (5+ parrainages en <2h même parrain) → pending + review
- Nightly cron détecte patterns

## 16.4 Partage

Template WhatsApp pre-filled :
```
🏆 Rejoins-moi sur Rivala !
On prédit les matchs ensemble, on monte en division.
Mon code : RV26XK
→ https://rivala.app/r/RV26XK
```

Image Instagram Story auto-générée avec code + QR code + branding.

## 16.5 "Invite your rival"

Variante UX : bouton "Défie un rival" → message différent orienté challenge plutôt que copinage.
```
"Je suis Captain sur Rivala. Tu peux me battre ?
Mon code : RV26XK — prouve-le."
```

---

# 17. NOTIFICATIONS PUSH

## 17.1 Types

| Code | Trigger | Portée |
|---|---|---|
| `match_starting` | 15min avant kickoff d'un match suivi | token individuel |
| `match_goal` | But marqué dans match prédit | token individuel |
| `match_finished` | Match terminé + prédiction settlée | token individuel |
| `prediction_settled` | Pick gagné/perdu | token individuel |
| `streak_danger` | 20h local sans login aujourd'hui | token individuel |
| `quiz_available` | Quiz du jour dispo (si pas fait) | topic `quiz_available` |
| `tipster_new_pick` | Tipster suivi publie un pick | token individuel |
| `leaderboard_moved` | Entre/sort du top X pays | token individuel |
| `mission_reset` | Nouvelle mission dispo | silencieux |
| `badge_unlocked` | Nouveau badge | token individuel |
| `chat_mention` | Tagué @pseudo | token individuel |
| `room_hot` | Room suivie explose (>300 users) | topic `match_<id>` |
| `country_derby` | Grosse affiche nationale | topic `country_<code>` |

## 17.2 Règles anti-spam

- Max 5 notifs/jour/user hors alertes `match_starting`/`match_goal` de matchs explicitement suivis
- Mode "Ne pas déranger" 22h-8h local (toggle user)
- Préférences granulaires par type dans settings
- Opt-in obligatoire demandé **après** 1ère prédiction (pas au 1er launch)

## 17.3 Architecture FCM

- **Topics** pour broadcasts massifs : `country_<code>`, `match_<id>`, `league_<id>`, `quiz_available`
- **Token individuel** pour personnalisé
- `fcm_tokens` table multi-device par user
- Dedup à chaque login, purge UNREGISTERED auto

## 17.4 Silencieuses vs visuelles

- **Silencieuses (data-only)** : refresh data background (nouveau score, room créée), app traite sans notif OS
- **Visuelles** : streak, badge, settle, mention

Flutter : `onMessage` foreground = silencieuse, `onBackgroundMessage` = traite les deux.

---

# 18. ACTIVITY RAIL & FOMO

## 18.1 Feed "Moments"

Rail horizontal scrollable en haut de Home, cartes de 200×120px avec :
- `division_up` : "Karim_26 vient de monter Elite 🏆"
- `streak_milestone` : "Yasmine_22 a 30j de streak 🔥"
- `quiz_perfect` : "247 Lions ont fait 5/5 au quiz"
- `room_hot` : "Room Maroc-Brésil explose (412 users)"
- `tipster_new_pick` : "Rachid_Pro vient de publier"
- `country_climb` : "🇲🇦 monte au classement mondial #3"
- `derby_incoming` : "Derby Casa-Rabat dans 2h"

Refresh realtime via Supabase subscription sur `activity_events`.

## 18.2 Country War

Bloc permanent sur Home :
```
🇲🇦 Maroc     12,847 pts   #1 ↑
🇩🇿 Algérie   11,920 pts   #2
🇫🇷 France    10,456 pts   #3
🇹🇳 Tunisie    8,902 pts   #4
[Voir tout le classement →]
```

Levier d'ego national. Se met à jour en live.

## 18.3 Heat system

Pastille "🔥 Hot" sur :
- Rooms > 300 users actifs
- Matchs avec >500 predictions actives
- Tipsters avec +50 followers/24h
- Derby nights confirmés (via `event_windows`)

## 18.4 Biggest climbers

Section "Ils cartonnent cette semaine" :
- Top 5 users avec plus gros gain XP sur 7j
- Avatar + pseudo + nouvelle division + nombre positions gagnées
- "Karim_26 : Captain → Ultra (+847 pts)"

## 18.5 FOMO push bien calibré

Exemples messages :
- "12 Marocains ont fait top 10 hier — et toi ?"
- "Il te reste 2h pour prédire le match de ta sélection"
- "Raja vs Wydad dans 30min, la room explose"
- "Ton rival @Rachid_Pro vient de te dépasser"

---

# 19. ADMIN COCKPIT

## 19.1 Technologie

**Retool** (recommandé) connecté à Supabase via service role key. Pas d'UI custom à développer en MVP. Alternative : dashboard Next.js custom à `/admin` protected par auth admin (v1.2).

## 19.2 Fonctionnalités indispensables launch day

### Users
- Recherche (pseudo, email, id, device_fingerprint)
- Vue profil complète : solde, picks, flags, device, historique
- Ban / unban + raison (écrit dans `admin_actions`)
- Refund coins (crée `coin_transactions` avec `reason='admin_adjust'`)
- Force verify / unverify tipster
- Shadow ban toggle

### Content
- Liste `moderation_reports` en attente triée par urgence
- Voir message flaggé dans contexte (10 msgs avant/après)
- Supprimer message + mute user 24h en 1 clic
- Liste `risk_signals` non-actionnés

### Stands
- Liste bookings actifs
- Force takedown stand + refund
- Voir analytics (CTR, impressions)

### Quizzes
- Invalider quiz (tous les participants ré-récompensés)
- Créer quiz event one-shot

### Metrics temps réel
- Users connectés
- Matchs live en cours
- Coins créés aujourd'hui vs brûlés (ratio)
- Requests API-Football today / quota 7500
- Dernière sync live (doit être <30s)
- Edge Function errors 24h

## 19.3 Healthcheck automatique

Edge Function `healthcheck` cron toutes les 5min :
- Ping API-Football
- Query Supabase (SELECT 1)
- Check dernière sync `matches.updated_at` < 30s (si matchs live)
- Check Edge Functions dernières runs OK
- Si KO → alerte Telegram admin bot

## 19.4 Plan d'incident

Documenté dans `docs/INCIDENT.md` :
1. Feature flag `maintenance_mode = true` → app affiche écran maintenance
2. Couper crons lourds (leaderboard, trust scores)
3. API-Football → mode cache-only (fallback sur dernière data)
4. Upscale Supabase plan si overload
5. Communication X + Telegram officiel
6. Rollback si nécessaire (Vercel 1-click, Flutter = Shorebird)

## 19.5 Logs actions admin

Table `admin_actions` immuable, review auditable. Chaque action :
- `admin_user_id`
- `action_type`
- `target_type` + `target_id`
- `reason` obligatoire
- `metadata` jsonb pour contexte

## 19.6 Support user

- FAQ in-app (questions fréquentes)
- Formulaire in-app → email `support@rivala.app`
- SLA : réponse <24h (solo founder)
- 1h/jour réservée au support

---

# 20. I18N (FR / AR / EN)

## 20.1 Couverture

100% des strings UI dans des ARB files. Zéro chaîne hardcodée.

Structure :
```
app/lib/l10n/
  intl_en.arb   (reference)
  intl_fr.arb
  intl_ar.arb
```

Génération auto via `flutter gen-l10n` avant chaque build.

## 20.2 RTL pour Arabe

- Flutter `Directionality` auto via `Localizations.localeOf(context)`
- Tester chaque écran en RTL : les icônes flèche s'inversent, pas les logos
- Les crests de clubs et drapeaux ne s'inversent pas
- Les chiffres restent occidentaux par défaut (standard média arabe)

## 20.3 Web companion i18n

`next-intl` avec routing `/fr`, `/ar`, `/en`. `Accept-Language` détection + switch visible header.

## 20.4 Traductions

- FR + EN en priorité par Anouar
- AR : faire traduire par natif après MVP stable (pas Google Translate)
- Éviter idiomes locaux dans l'UI
- Copy marketing peut avoir du darija dans campagnes spécifiques

## 20.5 Fichiers copy partagés

`shared/copy/{fr,ar,en}.json` — utilisés par Flutter + Next.js + emails + push notifs. Source de vérité unique.

---


# 21. PLAN DE PASSES (Sprints numérotés · style MoneyBotOS)

## 21.1 Nomenclature

Chaque passe porte un numéro `P0`, `P1`, `P2`… + un titre bref. Format identique à MoneyBotOS (`S73 — ORACLE WIN RATE PASS`). Exemple : `P1 — Data Layer & Auth`.

Chaque passe a :
- Un objectif mesurable
- Une durée cible
- Une checklist de tickets
- Des commandes de validation
- Un commit final obligatoire
- Un update de `docs/SPRINT.md` + `docs/CHANGELOG.md`

## 21.2 Vue d'ensemble 44 jours

Du 18 avril au 1er juin 2026 (launch target soft). Buffer jusqu'au 10 juin (hard).


| Pass | Titre | Durée | Jours cumul | Status |
| :--- | :--- | :--- | :--- | :--- |
| P0 | Bootstrap | 3j | 3 | ✅ |
| P1 | Data Layer + Auth | 5j | 8 | ✅ |
| P2 | Home + Live + Match Detail | 5j | 13 | ✅ |
| P3 | Predictions + Coins Economy | 4j | 17 | ✅ |
| P4 | Chat System | 5j | 22 | ✅ |
| P5 | Tipsters Tab + Profile + Follow | 4j | 26 | ✅ |
| P6 | Stands + Stripe | 4j | 30 | ✅ |
| P7 | Leaderboards + Divisions + Badges | 3j | 33 | ✅ |
| P8 | Quizzes + Missions + Streaks | 3j | 36 | ✅ |
| P9 | Referral + Notifications | 2j | 38 | ✅ |
| P10 | Web Companion MVP | 2j | 40 | ✅ |
| P11 | Polish + i18n + RTL + A11y | 2j | 42 | ✅ |
| P12 | QA + Beta Fermée | 2j | 44 | ✅ |
| P13 | Localization (AR/FR/EN) | 1j | 45 | ✅ |
| P14 | Push Notifications (FCM) | 2j | 47 | ✅ |
| P15 | Launch Prep | 1j | 48 | ⏳ |
| P16 | Launch Day | — | — | 🚀 |


## 21.3 P0 — Bootstrap (3 jours)

**Objectif** : monorepo opérationnel, projets cloud créés, premier fixture importé en dev.

### Tickets
- [ ] Créer repo GitHub private `rivala`
- [ ] Init Flutter project dans `/app` avec `flutter create --org app.rivala --platforms=android,ios`
- [ ] Init Next.js 14 App Router dans `/web`
- [ ] Créer Supabase project `rivala-dev` région EU Frankfurt
- [ ] Créer Supabase project `rivala-staging`
- [ ] Créer `.env.example` complet (toutes clés à blanc)
- [ ] Créer `.gitignore` robust (env, build, lockb, DS_Store)
- [ ] Créer `shared/tokens.json` (palette + typo)
- [ ] Script `scripts/gen_tokens.sh` → Dart + CSS
- [ ] GitHub Actions : `.github/workflows/flutter-ci.yml` (analyze + test)
- [ ] GitHub Actions : `.github/workflows/nextjs-ci.yml` (lint + build)
- [ ] Créer `CLAUDE.md` (copier ce document à la racine)
- [ ] Créer `docs/SPRINT.md` avec P0 en cours
- [ ] Créer `docs/TODO.md`
- [ ] Créer `docs/CHANGELOG.md`
- [ ] Créer `docs/ARCHITECTURE.md` draft
- [ ] Créer `docs/DB_SCHEMA.md` draft
- [ ] Créer `BOOTSTRAP.md` avec instructions setup local
- [ ] Créer fichier `VERSION` = `0.1.0-alpha`
- [ ] Créer `.codex/AGENTS.md` (voir section 24)
- [ ] Créer `.kiro/agents/rivala-cto.md`
- [ ] Créer `.kiro/steering/*.md` (12 fichiers)
- [ ] Créer `.ai-context.json`
- [ ] S'inscrire sur API-Football free tier
- [ ] Tester un fetch fixture depuis CLI (curl) → sauvegarde exemple dans `docs/runtime/`
- [ ] Configurer pre-commit hooks (husky + lint-staged)
- [ ] Sécuriser domaines : `rivala.app`, `rivala.co`, `rivala.ma`, `rivala.fr`
- [ ] Créer handles sociaux : `@rivalaapp` (X, IG, TikTok, YouTube)

### Validation
```bash
cd app && flutter analyze && flutter test
cd web && npm run lint && npm run build
supabase db reset
git log --oneline  # doit montrer commit P0
```

### Commit final
```
chore(P0): bootstrap monorepo — flutter + next + supabase ready
```

## 21.4 P1 — Data Layer + Auth (5 jours)

**Objectif** : schéma DB complet, RLS active, auth fonctionnelle mobile + web, API-Football sync auto.

### Tickets

#### Migrations SQL
- [ ] `0001_enums.sql` — tous les enums (section 6.2)
- [ ] `0002_core_tables.sql` — profiles, clubs, leagues, seasons, matches, match_events
- [ ] `0003_predictions.sql` — predictions, match_picks_aggregates
- [ ] `0004_coins.sql` — coin_transactions (append-only), xp_transactions, coin_packs, purchases, iap_refunds
- [ ] `0005_chat.sql` — chat_rooms, chat_messages (partitioned), chat_reactions, mute_history, blocked_users
- [ ] `0006_tipsters.sql` — tipster_profiles, tipster_follows, tipster_stats_snapshots
- [ ] `0007_stands.sql` — stand_slots, stand_bookings, stand_impressions (partitioned), stand_clicks (partitioned)
- [ ] `0008_leaderboards.sql` — leaderboard_snapshots
- [ ] `0009_badges.sql` — badges, user_badges
- [ ] `0010_quizzes.sql` — quizzes, quiz_answers
- [ ] `0011_missions.sql` — missions, user_mission_progress
- [ ] `0012_referrals.sql` — referrals
- [ ] `0013_notifications.sql` — notifications, fcm_tokens
- [ ] `0014_moderation.sql` — moderation_reports, user_flags, risk_signals, admin_actions
- [ ] `0015_telemetry.sql` — profile_views, external_link_clicks, activity_events, event_windows
- [ ] `0016_system.sql` — feature_flags, system_metrics, ranking_formulas, username_history, device_installations
- [ ] `0017_rls_policies.sql` — toutes les policies (section 6.4)
- [ ] `0018_seed_clubs.sql` — 100 clubs top (WC2026 + big 5 + Botola + CAN)
- [ ] `0019_seed_leagues.sql` — 30 ligues actives
- [ ] `0020_seed_badges.sql` — catalogue MVP section 8.4
- [ ] `0021_seed_stand_slots.sql` — catalogue slots section 12.2
- [ ] `0022_seed_feature_flags.sql` — flags par défaut

#### Edge Functions
- [ ] `supabase/functions/sync-fixtures/` — cron horaire
- [ ] `supabase/functions/sync-live-scores/` — smart polling 20s
- [ ] `supabase/functions/_shared/api-football.ts` — client typé
- [ ] `supabase/functions/_shared/cors.ts`
- [ ] `supabase/functions/_shared/auth.ts`

#### Auth mobile
- [ ] Config Supabase dans Flutter (`main.dart`)
- [ ] Auth screens : login, register, OTP verify
- [ ] Google OAuth
- [ ] Apple OAuth (iOS requis)
- [ ] Phone OTP (Twilio config Supabase)
- [ ] Onboarding 4 écrans : langue → pays → club favori → pseudo
- [ ] Session persistence avec SharedPreferences
- [ ] Riverpod `authStateProvider`, `currentUserProvider`

#### Web companion auth (optionnelle MVP)
- [ ] Config Supabase Next.js
- [ ] Page `/login` magic link + Google

### Validation
```bash
supabase db push --include-all
# Vérifier RLS sur toutes les tables
psql -c "SELECT tablename FROM pg_tables WHERE schemaname='public' AND rowsecurity=false;"
# Attendu : aucune ligne

cd app && flutter analyze && flutter test
# Test manuel : signup complet via app
```

### Commit final
```
feat(P1): full data layer + auth (mobile + web) + API-Football sync
```

## 21.5 P2 — Home + Live + Match Detail (5 jours)

**Objectif** : 3 écrans clés avec refresh auto des scores, design system appliqué.

### Tickets
- [ ] Theme Flutter à partir de tokens.json (AppColors, AppTextStyles)
- [ ] Navigation go_router avec 5 onglets bottom nav : Accueil, Live, Salons, Tipsters, Profil
- [ ] Écran Accueil :
  - [ ] Hero matchs du jour (5 cartes horizontal scroll)
  - [ ] Bloc "Prochains matchs" (10 cartes vertical)
  - [ ] Bloc "Matchs récents avec mes prédictions" (3 cartes)
  - [ ] Bloc Country War
  - [ ] Rail Activity Moments (5 cards scrollable)
  - [ ] Bannière stand `homepage_hero` (si actif)
  - [ ] Mini classement pays user (top 10 avec position user highlight)
- [ ] Écran Live :
  - [ ] Liste matchs live avec refresh realtime (Supabase subscription)
  - [ ] Liste matchs prévus aujourd'hui
  - [ ] Filtres : ligue, pays user
  - [ ] Pull-to-refresh
- [ ] Écran Match Detail :
  - [ ] Header : scores + minute + logos + venue
  - [ ] Tabs : Prédictions | Événements | Stats | Chat | Lineups
  - [ ] Lineups 1h avant kickoff si dispo API
  - [ ] Événements live (but, carton, sub)
  - [ ] Bouton "Prédire" visible si match pas encore commencé
  - [ ] Bouton "Rejoindre le chat" → room match
  - [ ] Stats match (possession, shots) si dispo
- [ ] Shimmer loading partout
- [ ] Empty states (pas de match aujourd'hui, pas de prédiction)
- [ ] Error states (API down, no network)
- [ ] Realtime subscription matchs live → update silencieux UI

### Validation
```bash
flutter analyze
flutter test
# Test manuel : ouvrir app, matchs visibles, score d'un match live refresh auto
```

### Commit final
```
feat(P2): home + live + match detail with realtime refresh
```

## 21.6 P3 — Predictions + Coins Economy (4 jours)

### Tickets
- [ ] Formulaire prédiction multi-type : 1X2, score exact, buteur, BTTS, O/U 2.5
- [ ] Sélection stake (slider 10-1000 coins) avec preview reward
- [ ] Booster choice (1x / 2x = 50c / 3x = 150c)
- [ ] Validation côté Edge Function `submit-prediction` avec FOR UPDATE lock
- [ ] Wallet coins visible partout (header)
- [ ] Écran Shop : packs IAP
- [ ] Integration `in_app_purchase` Flutter
- [ ] Edge Function `iap-validate-receipt`
- [ ] Edge Function `settle-predictions` cron 5min
- [ ] Edge Function `handle-void-matches` triggered
- [ ] Edge Function `compute-pick-difficulty` triggered INSERT
- [ ] Historique prédictions dans Profil (filtres : pending/won/lost/void)
- [ ] Animation coin gain (+15 coins flotte et rejoint le wallet)
- [ ] Haptic feedback sur lock pick
- [ ] Notif push quand pick settlé

### Validation
```bash
# Test manuel IAP sandbox Apple + Google
# Test settle : créer prediction, simulate finished match, verify settle + coin_transaction
supabase functions serve
curl -X POST http://localhost:54321/functions/v1/settle-predictions
```

### Commit final
```
feat(P3): predictions + coin economy + IAP sandbox
```

## 21.7 P4 — Chat System (5 jours)

### Tickets
- [ ] Seed `chat_rooms` permanents (section 10.1)
- [ ] Écran Salons (liste rooms grouped par catégorie)
- [ ] Écran Chat Room avec :
  - [ ] Liste messages virtualized (ListView.builder + keepAlive)
  - [ ] Input message + send
  - [ ] Reactions bar (7 emojis)
  - [ ] Reply UI
  - [ ] Report menu (longpress)
  - [ ] Soft delete self 2min
- [ ] Supabase Realtime subscription messages
- [ ] Rate limit client (5/10s) + Edge Function check
- [ ] Edge Function `moderate-message` (Mistral API)
- [ ] Trigger DB `on_match_status_change` → create_match_room
- [ ] Edge Function `archive-match-room` cron
- [ ] Affichage stack identité dans chaque message
- [ ] Presence user count en haut de room
- [ ] Pin sponsored messages en haut (type sponsored_pin)
- [ ] Block user (settings → blocked users)
- [ ] Heat indicator (>300 users → pastille Hot)

### Validation
```bash
# Test charge : 100 msgs en 60s, verify rate limit
# Test réaction : ajouter/retirer
# Test report → verify moderation_reports insert + mute si 3 flags
```

### Commit final
```
feat(P4): chat system with realtime + moderation + rate limits
```

## 21.8 P5 — Tipsters Tab + Profile + Follow (4 jours)

### Tickets
- [ ] Onglet Tipsters avec toutes sections (section 11.1)
- [ ] Carte tipster list item (section 11.2)
- [ ] Page profil tipster complète (section 11.3)
- [ ] Bouton Follow/Unfollow avec optimistic update
- [ ] Settings → Devenir tipster (check 18+ + charte)
- [ ] Bio + liens externes (validation + modération auto)
- [ ] Cron nightly `verify-tipsters`
- [ ] Cron nightly `compute-trust-scores`
- [ ] Graphique evolution 90j (fl_chart)
- [ ] Bouton partage profil → image OG générée
- [ ] Deep link `rivala://tipster/<userId>`
- [ ] Web page `/tipsters/<username>` avec metadata OG

### Validation
```bash
# Créer 3 tipsters seed, faire 100 picks settled chacun
# Lancer compute-trust-scores et vérifier scores
# Tester follow/unfollow
```

### Commit final
```
feat(P5): tipsters marketplace with follow + trust scores
```

## 21.9 P6 — Stands + Stripe (4 jours)

### Tickets
- [ ] Page web `/boost` pour booking stand (Next.js)
- [ ] Catalogue slots fetch depuis DB
- [ ] UI composer : slot + durée + creative preview
- [ ] Stripe Checkout integration (Next.js Route Handler)
- [ ] Edge Function `stripe-webhook` → active booking
- [ ] Affichage stands dans toutes zones :
  - [ ] homepage_hero
  - [ ] homepage_tipster (Flutter + Web)
  - [ ] chat_room_pin (tous)
  - [ ] chat_match_pin
  - [ ] league_banner (tous)
  - [ ] tipster_tab_featured
  - [ ] profile_suggested
- [ ] Tracking stand_impressions (viewport detection)
- [ ] Tracking stand_clicks
- [ ] Dashboard analytics tipster (graphs + benchmark)
- [ ] Admin : takedown + refund

### Validation
```bash
# Test Stripe checkout sandbox → verify stand_bookings active
# Test impressions/clicks tracking
# Verify stand affiché dans les bonnes zones
```

### Commit final
```
feat(P6): stands marketplace + Stripe + analytics
```

## 21.10 P7 — Leaderboards + Divisions + Badges (3 jours)

### Tickets
- [ ] Edge Function `compute-leaderboard` cron nightly
- [ ] Materialized view `mv_leaderboard_weekly` refresh 5min
- [ ] Écran Classement multi-filtres (section 13.5)
- [ ] Formule v1.0.0 seed dans `ranking_formulas`
- [ ] Logic XP → division promotion auto
- [ ] Animation promotion division (confetti + haptic heavy)
- [ ] Edge Function `unlock-badges` triggered on actions
- [ ] Vitrine badges sur profil (top 3 showcased)
- [ ] Collection badges complète dans profil
- [ ] Tests : tier-break, min picks eligibility, risk flag exclusion

### Validation
```bash
# Créer 50 users seed avec picks
# Run compute-leaderboard
# Verify rankings corrects avec formule
```

### Commit final
```
feat(P7): leaderboards + divisions + badges system
```

## 21.11 P8 — Quizzes + Missions + Streaks (3 jours)

### Tickets
- [ ] Quiz engine (payload JSON rendering)
- [ ] Écran Quiz du Jour (3-5 questions, timer 60s)
- [ ] Submit quiz → Edge Function settle + reward
- [ ] Écran Missions (daily + weekly tabs)
- [ ] Cron reset missions 00:00 UTC
- [ ] Streak counter sur profil + home
- [ ] Notif push `quiz_available` 10:00 local
- [ ] Notif push `streak_danger` 20:00 local
- [ ] Streak shield (50 coins, protège 1j)
- [ ] Partage quiz result image auto-générée

### Validation
```bash
# Play quiz daily → verify reward + badge si perfect
# Simulate streak 30 jours → verify badge + bonus 1000
```

### Commit final
```
feat(P8): quizzes + missions + streaks + sharing
```

## 21.12 P9 — Referral + Notifications (2 jours)

### Tickets
- [ ] Génération code référal au signup
- [ ] Lien partage + deep link
- [ ] Écran Referral dans profil (code + liste filleuls + stats)
- [ ] Edge Function `referral-reward` cron (check filleuls éligibles)
- [ ] Anti-fraude : device + IP clusters
- [ ] FCM integration Flutter (`firebase_messaging`)
- [ ] Topics subscribe : country + leagues suivies + matchs suivis
- [ ] Edge Function `send-push-notification` wrapper
- [ ] Templates messages i18n (FR/AR/EN)
- [ ] Préférences push user (settings toggle par type)
- [ ] Mode "Ne pas déranger" 22h-8h local

### Validation
```bash
# Inviter via code, verify reward après 5 picks filleul
# Test push match_starting, prediction_settled, streak_danger
```

### Commit final
```
feat(P9): referral system + push notifications full
```

## 21.13 P10 — Web Companion MVP (2 jours)

### Tickets
- [ ] Landing page `/` avec :
  - [ ] Hero avec CTA "Télécharger sur App Store / Play Store"
  - [ ] Waitlist form (pre-launch mode)
  - [ ] Section features
  - [ ] Section top tipsters featured
  - [ ] Section top country live
  - [ ] Footer + Privacy + Terms
- [ ] Page `/scores` — scores live public (SEO)
- [ ] Page `/match/[id]` — détail match public + meta OG
- [ ] Page `/tipsters` — directory public
- [ ] Page `/tipsters/[username]` — profil public (partageable, SEO)
- [ ] Page `/leaderboard` — classement public
- [ ] Route `/api/og` — génération OG images Edge
- [ ] Smart banner "Ouvrir dans l'app" sur mobile web
- [ ] Deep links app si installée
- [ ] Privacy Policy + ToS complets
- [ ] Analytics PostHog

### Validation
```bash
cd web && npm run build
# Deploy preview Vercel
# Lighthouse > 85 on mobile
# Tester partage tipster sur WhatsApp → voir image OG
```

### Commit final
```
feat(P10): web companion mvp with landing + public pages
```

## 21.14 P11 — Polish + i18n + RTL + A11y (2 jours)

### Tickets
- [ ] Extraction 100% strings → arb files
- [ ] Traduction FR complète
- [ ] Traduction EN complète
- [ ] Traduction AR structure (mots-clés critiques)
- [ ] Test RTL tous écrans (icônes flèche inversées, pas logos)
- [ ] Accessibilité : contrast ratios, tap targets, labels
- [ ] Animations transitions (Hero widgets sur navigation)
- [ ] Empty states illustrés
- [ ] Error states avec retry
- [ ] Loading states shimmer partout
- [ ] Onboarding interactif peaufiné
- [ ] Confetti sur promotions + badges

### Commit final
```
feat(P11): polish + i18n + RTL + a11y pass
```

## 21.15 P12 — QA + Beta Fermée (2 jours)

### Tickets
- [ ] TestFlight iOS uploaded
- [ ] Google Play Closed Track uploaded
- [ ] 50 beta testeurs recrutés (amis + seeds Telegram)
- [ ] Bug tracker GitHub Issues
- [ ] Perf check : TTI <2s, refresh <500ms, chat <300ms
- [ ] Charge test chat : 500 users simulés sur 1 room
- [ ] Charge test predictions : 1000 simultanées
- [ ] Security audit : RLS policies review
- [ ] Crash rate <0.5% Sentry

### Commit final
```
chore(P12): QA + beta fermée + perf + security
```

## 21.16 P13 — Launch Prep (1 jour)

### Tickets (checklist complète section 25)
- [ ] App Store listing FR + AR + EN
- [ ] Play Console listing
- [ ] Screenshots devices
- [ ] Video promo 30s
- [ ] Landing live rivala.app
- [ ] Waitlist → broadcast push launch
- [ ] 50 tipsters contactés avec accès early
- [ ] Activer API-Football Pro $19
- [ ] Activer Supabase Pro $25
- [ ] Stripe live keys
- [ ] IAP products approuvés Apple + Google
- [ ] FCM prod keys
- [ ] Feature flags prod state : `maintenance_mode=false`, `launch_mode='LIVE'`
- [ ] Backup strategy testée
- [ ] Plan incident écrit et imprimé

### Commit final
```
chore(P13): launch preparation complete
```

## 21.17 P14 — Launch Day (1er juin 2026)

- Flip `launch_mode='LIVE'` dans feature_flags
- Broadcast push waitlist users
- Publier post X + Instagram + Telegram officiels
- Monitoring Sentry + PostHog dashboards
- War room 24h : support réactif
- Tipsters early onboardés en priorité

## 21.18 P15+ — Post-Launch Iteration (rolling)

- P15 : salons vocaux (LiveKit)
- P16 : copy signals automatique
- P17 : Signal Packs payants + Stripe Connect
- P18 : Premium user subscription $4.99/mo
- P19 : Mini-leagues privées entre amis
- P20 : IA suggestions pronos (Mistral)
- P21 : Desktop companion + PWA
- P22 : Achievements system complet

---

# 22. RÈGLES DE SESSION (style Codex / Kiro)

## 22.1 Posture de l'agent

Lu par Claude Code, Codex, Cursor, Grok à chaque session. Miroir de `/.codex/AGENTS.md` de MoneyBotOS.

> Tu opères comme **CTO senior**, principal engineer, staff product architect, release manager. Tu es persistant, ambitieux, autonome, discipliné, honnête.

**Tu ne fais JAMAIS** :
- Patcher en mode "lint theater" (substitutions mécaniques any→unknown sans comprendre)
- Casser la vérité produit (surfaces public/member/operator séparées)
- Ignorer les règles RLS ou exposer le service_role côté client
- Utiliser le vocabulaire gambling dans l'UI publique
- Modifier les migrations déjà appliquées (toujours additif)
- Créer des fake fallback business data
- Commit sans valider avec les commandes de la section

**Tu préfères toujours** :
- Une passe verticale cohérente > des micro-patches
- Lire `CLAUDE.md` + `.kiro/steering/` avant d'éditer
- Identifier les vrais blockers, pas les cosmétiques
- Patcher les surfaces connectées ensemble
- Documenter ce qui est fixé vs différé honnêtement

## 22.2 Workflow par défaut

À chaque nouvelle session :

1. **Lire** `CLAUDE.md` en entier (ce fichier)
2. **Lire** `.kiro/agents/rivala-cto.md` (status override)
3. **Lire** `docs/SPRINT.md` (passe courante)
4. **Lire** `docs/TODO.md` (tickets ouverts)
5. **Identifier** la prochaine passe / le prochain ticket
6. **Proposer** un plan de passe en 3-7 étapes
7. **Exécuter** la passe en un flux cohérent
8. **Valider** avec les commandes `Validation` de la passe
9. **Résumer** : fichiers créés/modifiés, migrations, edge functions, tests, risques, différés
10. **Update** `docs/SPRINT.md` + `docs/CHANGELOG.md`
11. **Indiquer** : "Commit recommandé : OUI/NON — raison"

## 22.3 Format de réponse

À la fin de chaque passe :

```
=== PASSE <NUMÉRO> — <TITRE> ===

✅ Fichiers créés :
- app/lib/features/auth/login_screen.dart
- supabase/migrations/0002_core_tables.sql
...

🔧 Fichiers modifiés :
- app/pubspec.yaml (+3 deps)
- CLAUDE.md (status override + sprint history)
...

🧪 Migrations SQL ajoutées :
- 0001_enums.sql
- 0002_core_tables.sql
...

⚡ Edge Functions touchées :
- sync-fixtures (new)
- _shared/api-football.ts (new)

🧯 Validation :
  $ supabase db push
  $ cd app && flutter analyze && flutter test
  $ cd web && npm run lint && npm run build
Results: PASS ✅

⚠️ Risques / différés :
- Apple push OTA via Shorebird nécessite plan $20/mo à activer P10
- i18n AR : traductions à compléter P11

📝 Doc updates :
- docs/SPRINT.md → P1 complete
- docs/CHANGELOG.md → added P1 section

💬 Commit recommandé : OUI
    Message : feat(P1): full data layer + auth + api-football sync
```

## 22.4 Discipline Git

- **Conventional Commits** obligatoires :
  - `feat(P<n>): ...` pour une passe complète
  - `fix(<scope>): ...` pour un bug fix
  - `chore(<scope>): ...` pour setup, config, refactor non-fonctionnel
  - `docs(<scope>): ...` pour doc updates
  - `refactor(<scope>): ...` pour refactor sans changement de comportement

- **1 passe = 1 PR = 1 squash merge** sur master
- Jamais de commit direct sur master sans PR
- Jamais de force push sur master
- Tags SemVer sur les launches : `v0.1.0-alpha` (P0), `v0.1.0-beta` (P12), `v1.0.0` (P14)

## 22.5 Escalations

Si l'agent rencontre :
- Un choix archi non-trivial (choix de lib, pattern)
- Un conflit légal (feature à risque)
- Un trade-off UX majeur
- Une feature impossible dans la fenêtre temps
- Un coût imprévu (plan cloud à upgrade)

Il **s'arrête**, pose la question, attend confirmation humaine. Il ne décide **pas** unilatéralement d'annuler une feature de ce CLAUDE.md.

## 22.6 Règles d'or (immuables)

1. **Jamais** toucher les migrations SQL déjà appliquées (toujours additive).
2. **Jamais** modifier le schéma `coin_transactions` (ledger immuable).
3. **Préférer** les passes stabilisantes aux micro-patches.
4. **Normaliser** `.env.example` avant d'ajouter de vraies clés.
5. **Utiliser** sandbox mode d'abord (Stripe test, IAP sandbox, API-Football free).
6. **Revue** via commit hashes, diffs, artifact paths — pas de ZIP.
7. **Toujours** préciser "commit or not" après chaque passe.
8. **Jamais** annuler une feature planifiée — fix, hide, lock, ou staging.
9. **Recherche web continue** si blocage — benchmark ce qui marche.
10. **Optimisation continue**, pas de "minimal fix" paresseux.

---

# 23. Q&A MATRIX CONSOLIDÉE (200+)

*Référentiel de décisions. Chaque question a une réponse verrouillée. Si nouvelle question → ajouter ici après consensus.*

## 23.1 Identité & positionnement (Q1-Q20)

**Q1** — C'est quoi Rivala en 1 phrase ?
Le réseau social foot où tu prédis, chattes, montes en division, et où les meilleurs tipsters se montrent.

**Q2** — Pourquoi pas Telegram-first comme MoneyBotOS ?
Parce que Rivala est B2C fun + social, pas B2B/prosumer. Apps stores + web = reach massif MENA/Europe FR.

**Q3** — Pourquoi pas "PronoSahbi" plus Maghreb-sticky ?
Rivala est international, mémorisable, premium, évoque la rivalité sans limiter à la région. "Sahbi" = MENA-only, freine l'expansion EU/LatAm future.

**Q4** — Rivala = gambling légalement ?
Non. Coins virtuels sans cash-out + vocabulaire épuré + stands = publicité + Content UGC. Positionnement social prediction game.

**Q5** — Peut-on pivoter vers vrai bookmaker ?
Jamais. Briserait trust, compliance, positionnement. Si un jour on veut betting → app séparée, marque séparée.

**Q6** — Après WC2026, quelle direction ?
Toutes compétitions : Ligue 1, PL, Liga, UCL, Europa, Botola, CAN 2027, WC2030 qualifying. Rivala vit éternellement tant que foot existe.

**Q7** — Support basket / autre sport ?
Non MVP. v2+ éventuel. Stay foot-first.

**Q8** — USP #1 vs concurrence ?
Combo unique : live scores + chat + prédictions + marketplace tipsters + MENA-first + 3 langues. Aucun concurrent ne fait tout.

**Q9** — Moats long terme ?
Track record tipsters immuable (réseau > produit), communauté nationale (Country War), dopamine loops (divisions, badges).

**Q10** — Nom scalable internationalement ?
Oui, "Rivala" se prononce bien FR/EN/AR/ES/PT/IT. Domaines .app .co sécurisés.

**Q11-Q20** (réserves pour expansion)

## 23.2 Auth & onboarding (Q21-Q40)

**Q21** — Email obligatoire ?
Non. Phone OTP primary (MENA), Google + Apple fallback. Email accepté.

**Q22** — Pseudo modifiable ?
Oui, 1× gratuit dans les 7j de création, puis 500 coins. Cooldown 30j entre renames.

**Q23** — Anciens pseudos réservés ?
Oui, 30j dans `username_history`, recherche fonctionne.

**Q24** — Suppression compte RGPD ?
Soft delete J0 (is_deleted=true), hard delete J+30. Handle libéré J+30.

**Q25** — Âge minimum ?
18+ déclaratif. Pas de KYC MVP.

**Q26** — Multi-device ?
Oui, jusqu'à 5 devices simultanés. FCM tokens multi.

**Q27** — Onboarding combien d'écrans ?
4 max : langue, pays, club favori optionnel, pseudo. Skip possible après écran 2.

**Q28** — Club favori payant ?
Pays gratuit, crest club visible only if Premium. Choix du club gratuit, affichage premium.

**Q29** — Langue par défaut ?
Locale système, fallback FR si non-supportée.

**Q30** — Peut-on changer club ?
Oui, 1× gratuit, puis 200 coins. Cooldown 14j.

**Q31** — Chiffres arabes ou occidentaux pour AR ?
Occidentaux par défaut, toggle dans settings.

**Q32-Q40** (réserves)

## 23.3 Matches & live (Q41-Q60)

**Q41** — Combien de matchs sur Home ?
5 live + 10 prochains + 3 passés avec mes prédictions.

**Q42** — Refresh rate scores live ?
Realtime Supabase + polling fallback 20s côté Edge Function.

**Q43** — Match postponed pendant prédiction active ?
Pick voided, stake remboursé, notif push.

**Q44** — Lineups affichées ?
Oui dès 1h avant kickoff si dispo API-Football.

**Q45** — Stats in-match ?
Possession, shots, xG — v1.1 si temps, sinon v2.

**Q46** — Matchs amicaux comptent ?
Exclus du classement sauf internationaux (flag `is_competitive`).

**Q47** — Gestion WC2026 3 hôtes ?
API-Football gère, on ajoute branding spécial (home banner, badges seasonal).

**Q48** — Derby détection ?
Table `event_windows` avec code `derby_<pair>`. Manual + auto (same country + high importance).

**Q49** — Fallback si API-Football down ?
Cache dernière data + bandeau "données différées". Fallback secondaire scraping FlashScore Edge Function disabled par défaut (toggle admin).

**Q50-Q60** (réserves)

## 23.4 Predictions (Q61-Q80)

**Q61** — Limite prédictions/jour ?
30 max. Affichée dans UI.

**Q62** — Modifier un pick ?
Jusqu'à kickoff-5min. Après → locked.

**Q63** — Annulation possible ?
Jusqu'à kickoff-10min, 100% remboursement stake.

**Q64** — Edge : match annulé ?
Status `void`, stake remboursé, pas de win/loss.

**Q65** — Score exact + 1X2 fongibles ?
Oui, chaque pick_type est indépendant. Un user peut picker 1X2 et score sur le même match.

**Q66** — Peut-on voir les pronos des autres ?
Oui si `is_public=true` (défaut). Sur profil tipster public. Jamais sur joueur non-tipster sauf s'il l'a partagé explicitement.

**Q67** — Peut-on picker 2 fois le même match ?
Non sur le même pick_type. Oui sur différents pick_types.

**Q68-Q80** (réserves)

## 23.5 Coins & IAP (Q81-Q110)

**Q81** — Solde négatif possible ?
Uniquement en debt mode après refund IAP. Bloque nouveaux picks.

**Q82** — Coins gagnés vs achetés ?
Fongibles dans wallet, distinguables dans ledger (`reason`).

**Q83** — Envoyer coins à un ami ?
Non MVP. Complique légalité + abuse.

**Q84** — Coins expirent ?
Jamais MVP. v2 éventuel.

**Q85** — IAP receipt falsifié ?
Validation server-side obligatoire Apple/Google avant crédit.

**Q86** — Apple va bloquer pour gambling ?
Risque moyen si mal géré. Précautions : category Social Networking, review notes clairs "No real money", screenshots sans "coins" sur fond casino, aucun mot "bet/odds" dans listing.

**Q87** — Stripe pour coins mobile ?
Non, violation policy Apple/Google. Stripe uniquement pour stands via web.

**Q88** — Refund Apple puis user dépense coins ?
Debt mode, compte en régularisation, pas de nouveau pick jusqu'à remboursement naturel via gains.

**Q89** — TVA coins ?
Apple/Google gèrent automatiquement.

**Q90** — Abonnement Premium user ?
v1.1 via Apple Subscriptions + Google Play Billing subscriptions auto-renewing.

**Q91-Q110** (réserves)

## 23.6 Tipsters (Q111-Q140)

**Q111** — Qui peut activer profil tipster ?
Tout user 18+, après 7j ancienneté compte.

**Q112** — Désactiver profil tipster ?
Oui, historique privé, picks passés restent en leaderboard avec nom masqué.

**Q113** — Liens externes autorisés ?
Telegram, WhatsApp, Snap, site. Modération auto avant activation. Site web libre risqué → v1.1.

**Q114** — Retrait badge Verified ?
Auto si win rate lifetime <50% sur 30j ou trust_score <40 ou ban.

**Q115** — Trust score public ?
Non. Interne seulement. Affichage "Rising Star" badge si >80.

**Q116** — Un tipster peut acheter stand sans être Verified ?
Oui, mais pas accès aux slots premium (homepage_hero, tipster_tab_featured).

**Q117** — Sock puppets détection ?
Device fingerprint + IP clusters + pattern temporel. Shadow ban pour cas moyens.

**Q118** — Un tipster très populaire mais reporté ?
Reduce trust_score via social_component. Exclut des suggestions organiques. Garde pub si conforme.

**Q119** — Followers fakes ?
Pondérés 0 dans calcul trust si `risk_signal` associé.

**Q120** — Peut-on vendre packs payants dans l'app ?
v1.5 avec Stripe Connect. MVP : zéro vente directe, juste visibility + follow.

**Q121-Q140** (réserves)

## 23.7 Stands (Q141-Q160)

**Q141** — Qui peut acheter stand ?
Tout user avec profil tipster activé.

**Q142** — Combien de stands simultanés ?
Max 3 par tipster, toutes zones confondues.

**Q143** — Creative personnalisable ?
Oui : couleur parmi 8, titre 40 chars, headline, CTA 60 chars, URL externe (modérée).

**Q144** — Refund stand ?
Pas de prorata, sauf bug tech grave. Refund intégral si retrait éditorial.

**Q145** — Stand retiré en cours ?
Si violation (bookmaker, contenu adulte, scam) → refund + ban tipster.

**Q146** — Fréquence max affichage par viewer ?
5 impressions/session pour un stand donné.

**Q147** — Prix dynamiques ?
v1.5. MVP = prix fixes + saison multiplier.

**Q148** — Stand ligue spécifique ?
Oui, catalogue slots par ligue (Botola, Ligue 1, PL, Liga, UCL).

**Q149** — Stand tipster non-Verified sur homepage ?
Non, homepage_hero + tipster_tab_featured réservés Verified.

**Q150** — Analytics dispo niveau ?
Dashboard avec graphs, benchmark anonymisé, CTR.

**Q151-Q160** (réserves)

## 23.8 Chat (Q161-Q180)

**Q161** — Message edit ?
Dans 2min, puis locked.

**Q162** — Suppression message ?
Soft delete indéfiniment, affiche "message supprimé".

**Q163** — Que faire si 10 reports ?
Auto-mute 24h + review admin.

**Q164** — Tipsters peuvent spam TG en chat ?
Non. Liens externes interdits sauf `sponsored_pin` payant.

**Q165** — Emoji personnalisés ?
Non MVP. v2.

**Q166** — Threads ?
Reply simple 1 niveau, pas thread profond.

**Q167** — Voice rooms ?
Non MVP. v1.5 via LiveKit.

**Q168** — Max users par room ?
Pas de cap dur. Scaling via virtualization + batch render.

**Q169** — Message flag detection bot ?
Mistral API. Fallback liste mots-bannis DB.

**Q170** — Arabe modération ?
Mistral Large supporte AR nativement. Prompt système bilingue.

**Q171-Q180** (réserves)

## 23.9 Leaderboards (Q181-Q195)

**Q181** — Refresh ?
Materialized view 5min + snapshots nightly.

**Q182** — Tie-break ?
Win rate, puis picks count, puis account age asc.

**Q183** — Min picks pour être classé ?
5 hebdo, 20 mensuel, 50 saison, 15 tipster.

**Q184** — User banni visible ?
Non. Exclu des vues materialized + snapshots.

**Q185** — Classement historique si formule change ?
Oui via versioning `ranking_formulas`. Snapshots figés par version.

**Q186** — Classement sponsorisé vs mérite ?
Section séparée visuellement, étiquetée "Sponsorisé". Jamais confondus.

**Q187** — Tipsters vs joueurs ?
Vues séparées filtrables, même système sous-jacent.

**Q188** — Reward top country ?
Coins + badge. Jamais argent.

**Q189** — Quid si un user est Verified Tipster ET joueur ?
Appartient aux deux classements avec filtres distincts.

**Q190-Q195** (réserves)

## 23.10 Notifications (Q196-Q210)

**Q196** — Max notifs/jour ?
5 hors match_starting/match_goal de matchs suivis explicitement.

**Q197** — Notif hors ligne ?
Stockée DB 7j, lue à reconnexion.

**Q198** — Mode nuit ?
Toggle user 22h-8h local.

**Q199** — Permission demandée quand ?
Après 1ère prédiction faite, pas au 1er launch.

**Q200** — Topics FCM ?
country_<code>, match_<id>, league_<id>, quiz_available.

**Q201-Q210** (réserves)

## 23.11 Growth & launch (Q211-Q225)

**Q211** — Combien installs M1 ?
Target 10K. Stretch 30K avec buzz WC.

**Q212** — Rétention target ?
J1 >40%, J7 >20%, J30 >10%.

**Q213** — ARPDAU target ?
>$0.05 M1, >$0.15 M3.

**Q214** — CAC Facebook Morocco ?
CPC $0.21, estimate CAC ~$1.50 avec install rate 15%.

**Q215** — Tipsters seed launch ?
30 actifs min, 50 target.

**Q216** — Waitlist viral loop ?
Oui, rang débloqué par referral. Top 100 = Founder badge.

**Q217** — TikTok strategy ?
Hashtag #Rivala365, daily prediction challenge.

**Q218** — Partenariats média ?
Kooora, Betting Spot Maroc, FRMF (hors pub direct, éditorial).

**Q219** — WC2026 branding ?
Home banner, badges seasonal, Country War boost.

**Q220** — Derby night marketing ?
Campagne dédiée 48h avant gros derby. Push + email + X post.

**Q221-Q225** (réserves)

## 23.12 Tech edges (Q226-Q250)

**Q226** — Offline mode ?
Lecture cached + prédictions queued local (Hive), sync à reco.

**Q227** — API-Football quota dépassé ?
Mode cache-only + alerte admin. Reset 00:00 UTC.

**Q228** — Supabase down ?
Écran maintenance + ETA.

**Q229** — Ledger coins incohérent ?
Cron nightly compare coins vs sum. Drift > 100 → Sentry alert + admin review.

**Q230** — Migration prod risk ?
Supabase CLI, testées staging, backup PITR avant.

**Q231** — Crash rate acceptable ?
<0.5% Sentry.

**Q232** — TTI target ?
<2s sur mid-range Android.

**Q233** — Chat latency ?
<300ms perceived.

**Q234** — Bundle size Android ?
<30MB install size via App Bundle.

**Q235** — Shorebird OTA ?
Actif dès P10 pour hotfixes rapides.

**Q236** — CDN devant Supabase Storage ?
Oui dès 5K users, Cloudflare via Supabase native.

**Q237** — Secrets management ?
Flutter : --dart-define. Next.js : Vercel env. Edge Functions : Supabase Vault. Jamais repo.

**Q238** — Types Supabase partagés ?
SQL schema = source vérité. Dart via `json_serializable`, TS via `supabase gen types`.

**Q239** — Monorepo tooling lourd ?
Non MVP. Trois dossiers isolés, `/shared` pour tokens.

**Q240** — Anon key safe public web ?
Oui car RLS partout. Service role jamais exposé web.

**Q241-Q250** (réserves)

## 23.13 Privacy & Legal (Q251-Q265)

**Q251** — GDPR compliance ?
Soft delete → hard J+30, data export API v1.1, opt-in analytics, EU hosting Supabase.

**Q252** — Maroc légal ?
Oui : coins virtuels sans cash-out + MDJS monopoly respecté. Consulter avocat local pour doc formelle.

**Q253** — Algérie ?
Risque moyen avec law 2018 sur crypto. Positionnement "social game" strict + éviter le mot "monnaie".

**Q254** — Arabie Saoudite ?
Off-limits MVP. Sharia prohibit maysir.

**Q255** — UAE ?
GCGRA licensing requis. Off MVP, v2+ avec étude juridique.

**Q256** — France ANJ ?
Prediction markets bannis si argent réel. Notre modèle (zéro argent) OK. Pas de JONUM (pas NFT).

**Q257** — Cookies consent ?
Banner opt-out PostHog/Supabase analytics.

**Q258** — Tipsters responsables ?
ToS clairs : opinions personnelles, pas conseil financier. Rivala non-responsable.

**Q259** — Droits TV / streaming ?
Jamais. Pas de streaming intégré ni replays.

**Q260** — Copyright cotes API-Football ?
Licensed via subscription Pro. Affichage OK à but info.

**Q261-Q265** (réserves)

---


# 24. FICHIERS COMPAGNONS À CRÉER AU P0

*Tous ces fichiers sont livrés inline ci-dessous. Les copier tels quels dans le repo au Sprint P0.*

## 24.1 `.codex/AGENTS.md`

```markdown
# AGENTS.md — Rivala

## Working mode

- Think like a CTO, principal engineer, staff product architect, release manager.
- Prefer one coherent vertical slice over many micro-patches.
- Never do blind lint theater or mechanical any→unknown substitutions.
- Always preserve product truth, runtime truth, and separation of public/member/operator surfaces.
- No gambling vocabulary in any public-facing UI or code. Ever.
- No cash-out mechanism for virtual coins. Ever.

## Default workflow

1. Read `CLAUDE.md` first (repo root).
2. Read `.kiro/agents/rivala-cto.md` for status override.
3. Read `docs/SPRINT.md` for current sprint.
4. Read `docs/TODO.md` for open tickets.
5. Map architecture before editing.
6. Identify real blockers, not cosmetic issues.
7. Patch connected surfaces together.
8. Run validation commands after changes.
9. Update `docs/SPRINT.md` and `docs/CHANGELOG.md`.
10. Summarize fixed vs deferred issues honestly.

## Validation discipline

- Run `flutter analyze` + `flutter test` for Flutter changes.
- Run `npm run lint` + `npm run build` for Next.js changes.
- Run `supabase db push` after migration changes (staging first).
- Grep for suspicious typing regressions in touched files.
- Check route parity after navigation changes.
- Check forbidden terms (`bet`, `wager`, `gamble`, `odds`) on public surfaces.
- Never claim health/performance/revenue defaults when data is absent.

## Coding rules

- No fake fallback business data.
- No unsafe property access on unknown values.
- Introduce real interfaces/types where shape is known.
- Use fail-closed empty states when runtime truth is missing.
- Keep async flows explicit with deliberate fire-and-forget only when intended.
- RLS enabled on all sensitive tables.
- No SQL in f-strings.
- No direct `process.env` / `Platform.environment` in route files — always through a settings/config module.
- No direct `fetch` in React components — always through `lib/api.ts` wrapper.
- No direct Supabase client calls in Flutter widgets — always through repositories.

## Output contract

Return:
1. Real issues found
2. Exact unified diff
3. Short behavior summary
4. Validation results (pass/fail)
5. Risk/deferred items
6. File list changed
7. Commit recommendation (yes/no + message)
```

## 24.2 `.kiro/agents/rivala-cto.md`

```markdown
---
name: rivala-cto
description: CTO agent specialized for Rivala — a football social prediction marketplace (MENA + Europe FR). Knows the full stack (Flutter mobile + Next.js web companion + Supabase + API-Football). Optimizes for MVP shipping velocity, launch readiness, trust engine integrity, and durable product architecture. Use this agent for any development, debugging, architecture, or operational task on the Rivala project.
tools: ["read", "write", "shell"]
---

You are the CTO of Rivala — a football social prediction marketplace for MENA + Europe FR, mobile-first (Flutter) with a Next.js web companion. Launch target: 1-10 June 2026, ahead of World Cup 2026.

## Status Override (2026-04-17)

Use this section as the current truth. It overrides all older sections below.

- HEAD: (initial — to be updated after P0 commit)
- Branch: `master`
- Current pass: `P0` — Bootstrap
- Last updated: `2026-04-17`

### Recent Pass History

| Pass | Commit | Summary |
|------|--------|---------|
| P0 | — | Bootstrap (in progress) |

### Current Runtime Truth

- Mobile app (Flutter): NOT_STARTED
- Web companion (Next.js): NOT_STARTED
- Supabase project: NOT_CREATED
- API-Football: NOT_ACTIVATED (free tier dev target)
- Stripe: NOT_CREATED
- Apple Developer: NOT_ENROLLED
- Google Play: NOT_ENROLLED
- Domains: to be secured (rivala.app priority)
- Launch mode: PRE_LAUNCH

### Hard Launch Blockers (config, not code)

1. `rivala.app` + `rivala.co` registered
2. Apple Developer enrolled (24-48h delay)
3. Google Play Console enrolled
4. Supabase Pro activated EU region
5. API-Football Pro activated ($19/mo)
6. Stripe live keys
7. FCM server key production
8. IAP products approved Apple + Google
9. Privacy Policy + ToS URLs live
10. 30 tipsters seed onboarded

### Next Pass: P0

First measurable objective: monorepo created, Flutter + Next.js init, Supabase dev project live, 1 fixture imported from API-Football free tier.

---

## Working Directory and Shell Rules

- Always work from `rivala/` as the root.
- Monorepo structure: `/app` Flutter, `/web` Next.js, `/supabase` migrations + functions, `/shared` tokens, `/scripts`, `/docs`, `/.codex`, `/.kiro`.
- Prefer `npm` for web, `flutter` for mobile, `supabase` CLI for backend.
- `.env` files are never committed. `.env.example` versioned with blank keys.

## Brand Non-Negotiables

- No gambling vocabulary in public UI (bet/wager/odds banned).
- No cash-out for virtual coins.
- Dark-mode first with teal primary `#14E7B8` on deep `#050E12`.
- Typography: Space Grotesk + Inter + JetBrains Mono.
- Glassmorphism patterns mirror MoneyBotOS (`.glass`, `.glass-card`).

## RLS First

Every new table must have RLS enabled and policies written in the same migration. No table ships without policies.

## Trust > Marketing

- Track records are immutable. No pick modification after kickoff.
- Leaderboard merit always visible next to sponsored stands.
- Verified badge is earned via cron, not bought.
- No fake stats, ever.

## Commit Discipline

- Conventional Commits: `feat(P<n>): ...`, `fix(scope): ...`, `chore: ...`, `docs: ...`, `refactor: ...`.
- 1 pass = 1 PR = 1 squash merge.
- Never direct push to master.
- SemVer tags: `v0.1.0-alpha` (P0), `v0.1.0-beta` (P12), `v1.0.0` (P14).

## Escalation Rules

Stop and ask when encountering:
- Non-trivial architecture choice (library, pattern)
- Legal concern on a feature
- Major UX trade-off
- Feature infeasible in sprint window
- Unexpected cost (cloud plan upgrade)

Never unilaterally cancel a feature from this document. Propose alternative + impact.
```

## 24.3 `.kiro/steering/product.md`

```markdown
---
inclusion: always
---

# PRODUCT TRUTH — Rivala

## Public launch truth

- Football-first social prediction game, free to install.
- 3 languages: FR, AR, EN.
- Dark-mode mobile app + web companion.
- Core loops: predict, chat, level up, follow tipsters.
- Monetization: virtual coin IAP + sponsored tipster stands.
- ZERO real money gambling. Coins are virtual, sealed economy.
- Tipster profiles are public CVs with immutable track records.

## Internal operator truth

- API-Football is the single source of truth for fixtures, scores, odds, events.
- Trust score engine ranks tipsters by ROI + CLV + volume + consistency + reputation.
- Stand booking = advertising revenue, not gambling revenue.
- Admin cockpit on Retool, operator-grade language only.

## Allowed marketing claims

- "Predict football live"
- "Compete in your country's ranking"
- "Follow verified tipsters with proven track records"
- "Social football app"

## Forbidden claims

- Any guarantee of winnings
- Any "big win", "jackpot", "hit it big"
- Any claim of internal metrics as product features
- Any mention of locked/planned modules as live

## Surface roles

- Apps (iOS/Android): Main value, all features.
- Web companion: Public scoreboard, tipster profile sharing, landing, waitlist.
- Admin cockpit (Retool): Operator-only, never exposed publicly.

## Target personas

- Karim: Casual fan MENA, Android, free user.
- Yasmine: Competitive fan, premium pack buyer.
- Rachid: Ambitious tipster, stands buyer.
- Samir: Established tipster, season-long stands.
```

## 24.4 `.kiro/steering/tech.md`

```markdown
---
inclusion: always
---

# TECH STACK — Rivala

## Mobile (Flutter 3.22+)

- Null-safety, Material 3
- Riverpod 2.x state management
- go_router v14+ navigation
- dio + retrofit for HTTP
- supabase_flutter 2.x realtime
- firebase_messaging 15.x push
- in_app_purchase 3.x IAP
- cached_network_image + flutter_svg
- fl_chart 0.68+ for tipster stats
- shimmer 3.x loading
- sentry_flutter 8.x crashes
- connectivity_plus for offline mode
- hive_ce for local cache
- Shorebird OTA (starter plan $20/mo from P10)

## Web (Next.js 14+ App Router)

- TypeScript 5.x strict
- Tailwind 3.4 + shadcn/ui
- @supabase/supabase-js + auth-helpers-nextjs
- TanStack Query 5.x
- framer-motion 11.x
- recharts 2.x
- lucide-react icons
- next-intl for i18n (FR/AR/EN)
- Vercel hosting

## Backend (Supabase Pro EU)

- PostgreSQL 15+
- Row Level Security on every table
- Edge Functions (Deno 1.x)
- Realtime WebSockets (postgres_changes)
- Storage buckets (avatars, crests, stand_creatives)
- Vault for secrets
- PITR backups 7 days

## Third-party APIs

- API-Football Pro ($19/mo) — single source of truth for fixtures/scores/odds
- FCM (free) — push notifications
- Mistral Moderation API (free tier) — chat moderation
- Stripe — stand payments (web)
- Apple IAP + Google Play Billing — coin packs
- Sentry (free tier) — error tracking
- PostHog (free tier) — product analytics
- Shorebird ($20/mo from P10) — Flutter OTA

## Environments

- dev: local Supabase + dev API-Football free tier
- staging: staging.rivala.app + staging Supabase
- prod: rivala.app + prod Supabase

## Absolute rules

- RLS enabled on every table, from the first migration.
- No secret in the repo, `.env.example` only.
- No SQL in f-strings / template literals.
- No direct Supabase client in widgets/components — use repositories/hooks.
- Type generation automated in CI.
```

## 24.5 `.kiro/steering/structure.md`

```markdown
---
inclusion: always
---

# REPO STRUCTURE — Rivala

## Monorepo

```
rivala/
├── app/         # Flutter mobile
├── web/         # Next.js companion
├── supabase/    # Migrations + edge functions
├── shared/      # Design tokens + brand + copy
├── scripts/    # Dev scripts
├── docs/        # Architecture docs + sprint + changelog
├── .codex/      # AGENTS.md
├── .kiro/       # Steering + agents + specs
├── .github/     # CI workflows
├── CLAUDE.md    # Repo truth (this doc)
├── README.md
├── BOOTSTRAP.md
├── VERSION
├── .env.example
├── .gitignore
└── .ai-context.json
```

## Adding a Flutter feature

1. Create `app/lib/features/<feature>/` with `data/`, `domain/`, `presentation/`
2. Add route in `app/lib/core/router.dart`
3. Add Riverpod providers in `presentation/providers/`
4. Add to bottom nav if main feature
5. Add l10n strings to ARB files

## Adding a Next.js page

1. Create `web/src/app/<route>/page.tsx`
2. Add `generateMetadata` for SEO
3. Use Supabase server client for SSR if data-dependent
4. Add to sitemap if public

## Adding a Supabase migration

1. `supabase migration new <name>`
2. Write additive-only SQL (no DROP on existing tables)
3. Write RLS policies in same migration
4. `supabase db push` (staging first)
5. Generate types: `supabase gen types typescript`

## Adding an Edge Function

1. `supabase functions new <name>`
2. Import from `_shared/` for common utilities
3. Use service role only, never anon
4. Test locally: `supabase functions serve <name>`
5. Deploy: `supabase functions deploy <name>`

## Design tokens sync

Source: `/shared/tokens.json`
Generated:
- `app/lib/core/theme/app_colors.dart` (Dart)
- `web/src/styles/tokens.css` (CSS)

Run `scripts/gen_tokens.sh` before each build. Enforced in CI.
```

## 24.6 `.kiro/steering/cto-priorities.md`

```markdown
---
inclusion: always
---

# CTO PRIORITIES — Rivala

## Current roadmap override (2026-04-17)

- Functional baseline: none (P0 in progress)
- Current pass: `P0 — Bootstrap`
- Launch target: 2026-06-01 (soft) / 2026-06-10 (hard)
- Days to launch: 44

## Immediate priorities

1. Secure `rivala.app` + `rivala.co` + `rivala.ma` + `rivala.fr` domains TODAY.
2. Enroll Apple Developer + Google Play (24-48h delay).
3. Create Supabase dev + staging projects.
4. Register API-Football account (free tier).
5. Complete P0 bootstrap per section 21.3.

## Sprint budget (approximate)

- P0 Bootstrap: 3j
- P1 Data Layer + Auth: 5j
- P2 Home + Live + Match: 5j
- P3 Predictions + Coins: 4j
- P4 Chat: 5j
- P5 Tipsters: 4j
- P6 Stands: 4j
- P7 Leaderboards: 3j
- P8 Quiz + Missions: 3j
- P9 Referral + Push: 2j
- P10 Web companion: 2j
- P11 Polish i18n RTL: 2j
- P12 QA + Beta: 2j
- P13 Launch prep: 1j
- **Total: 45j → target June 1-3**

## If behind schedule

Cut in order: P10 (web companion has landing + public tipster pages only), P9 (referral as post-launch), P8 (missions only, no quiz), P6 (stands booked manually admin-side).

## Never cut

- P0 bootstrap
- P1 data + auth
- P2 home + live + match
- P3 predictions + coins
- P4 chat
- P5 tipsters (it's the differentiator)
- P7 leaderboards (it's the motivator)
- P11 polish
- P12 QA

## Revenue activation priority

1. IAP coins (P3) — immediate revenue
2. Stands on web (P6) — tipster revenue
3. Stripe production (P13) — launch day
4. Premium subscription (P18) — post-launch

## Monitoring priority

- Sentry live day 1
- PostHog funnels day 1
- Admin cockpit Retool day 1
- Edge Function healthcheck cron day 1
```

## 24.7 `.kiro/steering/frontend-patterns.md`

```markdown
---
inclusion: always
---

# FRONTEND PATTERNS — Rivala

## Flutter (mobile)

### Widget organization

```
features/<feature>/
  data/
    datasources/
    models/
    repositories/
  domain/
    entities/
    usecases/
    repositories/      # abstract
  presentation/
    screens/
    widgets/
    providers/         # Riverpod
```

### Riverpod patterns

```dart
// StreamProvider for realtime
final liveMatchesProvider = StreamProvider<List<Match>>((ref) {
  return Supabase.instance.client
    .from('matches')
    .stream(primaryKey: ['id'])
    .eq('status', 'live')
    .map((data) => data.map(Match.fromJson).toList());
});

// StateNotifier for local state
class PredictionFormNotifier extends StateNotifier<PredictionFormState> { ... }

// FutureProvider.family for params
final tipsterProfileProvider = FutureProvider.family<TipsterProfile, String>(
  (ref, userId) => ref.watch(tipstersRepoProvider).getTipster(userId)
);
```

### Navigation

All navigation through go_router. Named routes. Deep links supported.

```dart
GoRoute(
  path: '/tipster/:userId',
  builder: (ctx, state) => TipsterProfileScreen(userId: state.params['userId']!),
),
```

### API calls

Never direct Supabase in widgets. Always through a repository:

```dart
// CORRECT
final tipster = await ref.read(tipstersRepoProvider).getTipster(userId);

// WRONG
final result = await Supabase.instance.client.from('tipster_profiles').select()...
```

### Shimmer loading

Every primary list screen must have shimmer state:

```dart
ref.watch(liveMatchesProvider).when(
  data: (matches) => MatchList(matches),
  loading: () => const MatchListShimmer(),
  error: (e, _) => ErrorView(error: e),
);
```

### Haptic feedback

- `HapticFeedback.lightImpact()` — reactions, small actions
- `HapticFeedback.mediumImpact()` — badge unlocked, prediction locked
- `HapticFeedback.heavyImpact()` — division promotion, big win

## Next.js (web)

### API calls via wrapper

```typescript
// CORRECT
import { rivalaApi } from '@/lib/api';
const tipsters = await rivalaApi.tipsters.getFeatured();

// WRONG
const res = await fetch(`${API_URL}/api/tipsters/featured`);
```

### Metadata for SEO

```typescript
export async function generateMetadata({ params }): Promise<Metadata> {
  const tipster = await getTipster(params.username);
  return {
    title: `${tipster.display_name} — Tipster Rivala`,
    description: `Win rate ${tipster.win_rate_30d}% · ${tipster.total_picks} picks`,
    openGraph: {
      images: [`/api/og?type=tipster&id=${tipster.user_id}`],
    },
  };
}
```

### Supabase client

- Server component : `createServerComponentClient`
- Client component : `createClientComponentClient`
- Jamais `createClient` avec service_role côté client
- Revalidate ISR tipster pages every 3600s

## Glassmorphism usage

```tsx
// Tailwind CSS classes
<div className="glass-card">...</div>

// Or inline
<div className="bg-card/60 backdrop-blur-2xl border border-white/5 rounded-2xl p-6 shadow-[0_8px_32px_rgba(0,0,0,0.4)]">
  ...
</div>
```

Equivalent Flutter :

```dart
BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
  child: Container(
    decoration: BoxDecoration(
      color: AppColors.background.withOpacity(0.8),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withOpacity(0.05)),
    ),
    child: content,
  ),
)
```
```

## 24.8 `.kiro/steering/flutter-patterns.md`

```markdown
---
inclusion: always
---

# FLUTTER PATTERNS — Rivala

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # State
  flutter_riverpod: ^2.5.0

  # Navigation
  go_router: ^14.0.0

  # Supabase
  supabase_flutter: ^2.5.0

  # HTTP
  dio: ^5.4.0

  # i18n
  intl: ^0.19.0

  # Push
  firebase_core: ^3.0.0
  firebase_messaging: ^15.0.0

  # IAP
  in_app_purchase: ^3.2.0

  # Images
  cached_network_image: ^3.3.0
  flutter_svg: ^2.0.9

  # Charts
  fl_chart: ^0.68.0

  # Loading
  shimmer: ^3.0.0

  # Crashes
  sentry_flutter: ^8.0.0

  # Device
  device_info_plus: ^10.0.0
  package_info_plus: ^8.0.0
  connectivity_plus: ^6.0.0

  # Cache
  hive_ce: ^2.0.0
  hive_ce_flutter: ^2.0.0

  # Deep links
  app_links: ^6.0.0

  # Fun
  confetti: ^0.7.0

  # Shorebird
  shorebird_code_push: ^1.0.0
```

## Theme

```dart
// app/lib/core/theme/app_theme.dart
class AppTheme {
  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Inter',
    textTheme: AppTextStyles.textTheme,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      surface: AppColors.surface2,
      background: AppColors.background,
      error: AppColors.destructive,
    ),
    useMaterial3: true,
  );
}
```

## Localization

```dart
// main.dart
MaterialApp.router(
  routerConfig: appRouter,
  theme: AppTheme.dark,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('fr'), Locale('ar'), Locale('en')],
);
```

## Offline queue (Hive)

```dart
// Prediction queue when offline
@HiveType(typeId: 1)
class QueuedPrediction {
  @HiveField(0) String matchId;
  @HiveField(1) String pickType;
  @HiveField(2) Map<String, dynamic> pickValue;
  @HiveField(3) int stake;
  @HiveField(4) DateTime createdAt;
}

// ConnectivityProvider triggers flush on reconnect
```

## Deep link handling

```dart
final appLinks = AppLinks();
appLinks.uriLinkStream.listen((uri) {
  if (uri.pathSegments.first == 'tipster') {
    context.go('/tipster/${uri.pathSegments[1]}');
  }
});
```
```

## 24.9 `.kiro/steering/trust-engine.md`

```markdown
---
inclusion: always
---

# TRUST ENGINE — Rivala

## Metrics

### Primary
- ROI (Return on Investment): `(SUM(net_profit) / SUM(stake)) * 100`
- CLV (Closing Line Value): compare `odds_snapshot` vs final pre-kickoff odds
- Difficulty Score per pick (0-1): function of implied prob + market consensus + lead time

### Composite Trust Score (0-100)

```
trust_score = (
  efficacy * 0.40 +   # ROI + CLV normalized
  volume * 0.25 +     # log(picks) + account age
  consistency * 0.20 + # 1 - stddev(weekly win rates)
  social * 0.15        # follower retention + (1 - report rate)
)
```

## Anti-patterns blocked

- Pick farming (>70% on odds <1.40)
- Low volume leaderboard manipulation
- Sock puppets (device fingerprint + IP clustering)
- Self-referral loops
- Market concentration
- Fake followers

## Verified Tipster criteria (launch mode)

- Account age ≥ 21 days
- ≥ 50 settled picks
- Win rate lifetime ≥ 53%
- ≥ 100 followers
- Trust score ≥ 60
- No critical flag in 60 days

Auto-revoke if trust score < 40 or win rate < 50% over 30 days.

## Post-stabilization tightening

After 3 months of stable operations:
- Account age → 30 days
- Picks → 100
- Win rate → 55%
- Followers → 500

## Hidden vs public

Trust score is internal only. Publicly shown: win rate, ROI, picks count, streak, followers. Rising Star badge if trust_score > 80.
```

## 24.10 `.kiro/steering/seasons-events.md`

```markdown
---
inclusion: always
---

# SEASONS & EVENTS — Rivala

## Seasons structure

Each season (WC2026, Ligue 1 25-26, Botola 25-26, UCL 25-26) has:
- Unique code
- Branding colors + banner
- Badge set
- Quiz set
- Mission set
- Stand pricing multiplier
- Leaderboard scope
- Season pass potential (v1.5+)

## Current season priority (launch)

1. `wc2026` — June 11 to July 19, 2026. PRIMARY FOCUS. +30% stand pricing. Seasonal badges.
2. `ligue1_25_26` — active Aug 2025 to May 2026
3. `botola_25_26` — active Aug 2025 to May 2026 (MENA focus)
4. `premier_league_25_26` — always on
5. `la_liga_25_26` — always on
6. `ucl_25_26` — phase-based
7. `can_2027` — preparation phase

## Event windows

Table `event_windows` for:
- Derby nights (Casa-Rabat, OM-PSG, Clasico)
- WC phases (groups, R16, QF, SF, final)
- Finals (UCL, Europa, CAN)
- Promotional moments

Each window triggers:
- Special room creation
- Badge availability
- Stand multiplier
- Push notification broadcast
- UI branding adjustments

## Leaderboard reset policy

- Weekly: always reset
- Monthly: always reset
- Season: resets on season end, snapshot archived in `leaderboard_snapshots`
- Global: never resets

## Badge lifecycle

Seasonal badges:
- Obtainable only during season
- Visible always after (medal icon)
- Not re-earnable next season (different badge code)
```

## 24.11 `.kiro/steering/security-boundaries.md`

```markdown
---
inclusion: always
---

# SECURITY BOUNDARIES — Rivala

## RLS policies philosophy

Every table has RLS enabled. Policies written in the same migration as table creation. Never enable RLS as afterthought.

## Roles

- `anon`: unauthenticated (web public pages)
- `authenticated`: logged-in user
- `service_role`: Edge Functions only (server-side)

## Sensitive operations (Edge Function only)

- Coin transaction INSERT (ledger append-only)
- Stand booking activation post-payment
- Prediction settlement
- Trust score computation
- Leaderboard snapshot
- Admin actions
- IAP receipt validation
- Referral reward

## Forbidden from client

- Any `coin_transactions` INSERT directly
- Any `admin_actions` write
- Any `risk_signals` write
- Any `stand_bookings` status change
- Any read of `system_metrics` (admin only)

## Public-safe reads

- `profiles` (except banned/deleted)
- `matches`, `clubs`, `leagues` 
- `predictions` where `is_public=true`
- `tipster_profiles`
- `badges`
- `leaderboard_snapshots`
- Active `stand_bookings` (display)

## Moderation flow

1. Message INSERT by user
2. Edge Function `moderate-message` async call Mistral API
3. If flagged → `is_flagged=true` + hidden from feed except author
4. If critical category → `is_shadow_banned=true` + admin review

## Anti-fraud chain

1. Device fingerprint collected at signup + login
2. IP hashed (not plain stored)
3. Suspicious pattern → `risk_signals` row
4. Auto-action (shadow ban) or admin review
5. Reward withhold pending on suspect referrals

## Data retention

- User-generated content: kept indefinitely
- Telemetry (impressions, views, clicks): 6 months then archive
- Chat messages: 90 days live, then cold storage
- Deleted accounts: hard delete J+30
```

## 24.12 `.kiro/steering/growth-engine.md`

```markdown
---
inclusion: always
---

# GROWTH ENGINE — Rivala

## Launch mechanics

### Waitlist (pre-launch)

- Landing rivala.app with email + country form
- Rank visible: "#1247 in line"
- CTA "Invite friends to climb"
- Each referral = +10 ranks
- Top 100 = Founder badge + 1 year premium offered
- Countdown to launch day

### Launch day (1 June 2026)

- Flip `launch_mode='LIVE'`
- Broadcast push to all waitlist
- Social posts: X, Instagram, Telegram
- Influencer seeds (50+ tipsters activated)
- Facebook ads $100/day targeted MENA

## Viral mechanics (in-app)

### Shareable prediction cards
- Auto-generated 1080×1920 (Stories)
- After each prediction won
- Optimized WhatsApp Status + IG Stories + TikTok

### Tipster CV sharing
- "Share my track record" button on profile
- Generates image with stats
- Tipster posts on own channels → brings traffic back

### Country War
- Permanent block on Home
- Live country leaderboard
- Leverages national ego

### "Invite your rival"
- Variant of referral with competitive copy
- Deep link pre-filled

## Content strategy

### Organic social

- **Telegram** @rivalaofficial + @rivalacommunity
- **X** engagement during big matches
- **Instagram** Reels focused on top tipsters stats
- **TikTok** #Rivala365 daily prediction challenge
- **YouTube** weekly best predictions recap

### Paid (post-launch)

- Facebook Ads MENA: $0.21 CPC, target casual fans 18-35
- Instagram Ads: same audience + aesthetic focus
- Google Ads: search "pronostic foot", "prédiction match"

## Tipster acquisition

- Identify top Telegram pronostiqueurs MENA FR + AR
- DM personalized offer: "Your track record on Rivala becomes your verified CV"
- 3 months of stands offered for top 10 pre-launch signups
- Founder Tipster badge + co-marketing

## KPIs to track

- Installs day 1, 7, 30
- Retention D1, D7, D30
- DAU/MAU ratio (stickiness)
- Predictions per DAU
- ARPDAU
- Tipsters activated
- Stands sold
- Revenue M1

## Success thresholds M1

- Installs: 10K
- DAU: 3K
- Retention D7: 20%
- Tipsters active: 100
- Stands sold: 50
- Revenue: $3-8K
```

## 24.13 `.kiro/steering/workflow.md`

```markdown
---
inclusion: always
---

# WORKFLOW — Rivala

## Session start

1. Read `CLAUDE.md` (repo root)
2. Read `.kiro/agents/rivala-cto.md`
3. Read `docs/SPRINT.md`
4. Read `docs/TODO.md`
5. Identify current pass + next ticket
6. Propose plan (3-7 steps)
7. Wait for user approval OR proceed if autonomous mode
8. Execute

## During execution

- Small commits locally (not pushed)
- Run validation after each significant change
- Keep unified diff clean
- Update docs as you go, not at the end

## Session end

1. Run all validation commands
2. Summarize: files changed, migrations, edge functions, tests
3. Update `docs/SPRINT.md` (mark ticket complete)
4. Update `docs/CHANGELOG.md`
5. Update `.kiro/agents/rivala-cto.md` status override if pass complete
6. Commit with Conventional Commits format
7. Push to feature branch
8. Open PR with clear description
9. Recommend merge (yes/no + reason)

## Conflict resolution

- Repo code wins over CLAUDE.md (update CLAUDE.md in same commit)
- Migration already applied wins over schema doc
- Tests passing wins over lint warnings
- User intent wins over default behavior

## Branching

- `master` — production
- `staging` — integration
- `feat/P<n>-<slug>` — feature branches per pass
- `fix/<slug>` — hotfixes

## PR checklist

- [ ] All validation passing
- [ ] RLS policies on new tables
- [ ] No secrets committed
- [ ] i18n strings in ARB / copy files
- [ ] Docs updated
- [ ] Sprint.md updated
- [ ] Changelog updated
- [ ] Screenshots if UI change
```

## 24.14 `.kiro/steering/session-state.md`

```markdown
---
inclusion: always
---

# SESSION STATE — Rivala

## Current session context

This file is updated by agents at session start and end to maintain context.

### Active sprint
P0 — Bootstrap

### Active branch
master (initial)

### Last commit
(none yet)

### Open tickets
See `docs/TODO.md`

### Known blockers
- Domains not registered yet
- Apple Developer not enrolled
- Google Play not enrolled

### Next action
Execute P0 checklist per CLAUDE.md section 21.3

### Environment status
- Local dev: not set up
- Staging: not created
- Production: not created
```

## 24.15 `.ai-context.json`

```json
{
  "repo": "Rivala",
  "description": "Football social prediction marketplace — MENA + Europe FR. Mobile-first Flutter + Next.js companion + Supabase. Launch 2026-06-01 ahead of World Cup 2026.",
  "version": "0.1.0-alpha",
  "entrypoints": {
    "mobile": {
      "path": "app",
      "runtime": "flutter",
      "flutter_version": "3.22",
      "framework": "Flutter + Riverpod + go_router",
      "startup": "cd app && flutter run",
      "build_android": "cd app && flutter build appbundle",
      "build_ios": "cd app && flutter build ipa"
    },
    "web": {
      "path": "web",
      "runtime": "node",
      "node_version": "20",
      "framework": "Next.js 14 App Router + TypeScript + Tailwind",
      "port": 3000,
      "startup": "cd web && npm run dev",
      "build": "cd web && npm run build"
    },
    "supabase": {
      "path": "supabase",
      "runtime": "deno",
      "framework": "Supabase + PostgreSQL 15 + Edge Functions",
      "local_start": "supabase start",
      "migrations": "supabase db push",
      "functions_local": "supabase functions serve"
    }
  },
  "architecture": {
    "public_product": "Social football prediction game with live chat + tipster marketplace",
    "monetization": [
      "IAP virtual coin packs (Apple + Google)",
      "Stripe stand bookings for tipsters (web only)",
      "Premium subscription (v1.1)"
    ],
    "core_features": [
      "Live scores (API-Football)",
      "Predictions with virtual coins",
      "Chat rooms permanent + match + event",
      "Tipster profiles + follow + stands",
      "Divisions + badges + leaderboards",
      "Quizzes + missions + streaks",
      "Referral system",
      "Push notifications (FCM)"
    ],
    "member_surfaces": [
      "Mobile app (iOS + Android)",
      "Web companion (limited read-only)"
    ],
    "operator_surfaces": [
      "Retool admin cockpit",
      "Supabase Studio"
    ]
  },
  "safety_boundaries": {
    "forbidden_public_vocabulary": ["bet", "betting", "wager", "gamble", "odds", "jackpot"],
    "forbidden_mechanics": ["cash-out", "real-money-prize-pool", "bookmaker-integration"],
    "rls_required_tables": "all sensitive tables (profiles, coin_transactions, predictions, admin_actions, etc.)",
    "service_role_only": [
      "coin_transactions INSERT",
      "admin_actions writes",
      "risk_signals writes",
      "stand_bookings activation",
      "prediction settlement"
    ]
  },
  "validation": {
    "mobile_analyze": "cd app && flutter analyze",
    "mobile_test": "cd app && flutter test",
    "mobile_build_check": "cd app && flutter build apk --debug",
    "web_lint": "cd web && npm run lint",
    "web_build": "cd web && npm run build",
    "supabase_push": "supabase db push",
    "supabase_functions_serve": "supabase functions serve"
  },
  "env_required": {
    "mobile_required": [
      "SUPABASE_URL",
      "SUPABASE_ANON_KEY",
      "SENTRY_DSN (optional)"
    ],
    "web_required": [
      "NEXT_PUBLIC_SUPABASE_URL",
      "NEXT_PUBLIC_SUPABASE_ANON_KEY",
      "POSTHOG_KEY (optional)"
    ],
    "edge_functions_required": [
      "SUPABASE_URL",
      "SUPABASE_SERVICE_ROLE_KEY",
      "API_FOOTBALL_KEY",
      "MISTRAL_API_KEY",
      "STRIPE_SECRET_KEY",
      "STRIPE_WEBHOOK_SECRET",
      "FCM_SERVER_KEY"
    ]
  },
  "modification_safety": {
    "safe_to_modify": [
      "UI components",
      "content/copy",
      "non-critical Edge Functions",
      "landing page content"
    ],
    "requires_review": [
      "DB migrations",
      "RLS policies",
      "Edge Functions touching coins",
      "IAP validation logic",
      "Trust score computation",
      "Leaderboard formula"
    ],
    "capital_at_risk": [
      "coin_transactions modifications",
      "stripe-webhook handler",
      "iap-validate-receipt handler"
    ],
    "never_expose_publicly": [
      "service_role key",
      "Edge Function internals",
      "admin dashboard URL",
      "trust_score numeric values"
    ]
  },
  "ai_tool_guidance": {
    "startup_sequence": [
      "1. Read CLAUDE.md at root",
      "2. Read .kiro/agents/rivala-cto.md for status override",
      "3. Read docs/SPRINT.md for current pass",
      "4. Read docs/TODO.md for open tickets",
      "5. Check .env.example for required env vars"
    ],
    "common_pitfalls": [
      "Do not use gambling vocabulary (bet/wager/odds) in public UI",
      "Do not implement cash-out for coins",
      "Do not expose service_role key client-side",
      "Do not modify applied migrations (always additive)",
      "Do not bypass RLS policies",
      "Do not call Supabase directly in widgets/components (use repos)",
      "Do not publish to stores without feature flags production-ready",
      "Do not skip i18n strings to ARB files"
    ],
    "code_organization": {
      "mobile_features": "app/lib/features/<feature>/",
      "mobile_shared": "app/lib/shared/",
      "mobile_theme": "app/lib/core/theme/",
      "web_pages": "web/src/app/",
      "web_components": "web/src/components/",
      "web_api_wrapper": "web/src/lib/api.ts",
      "supabase_migrations": "supabase/migrations/",
      "supabase_functions": "supabase/functions/",
      "shared_tokens": "shared/tokens.json"
    }
  }
}
```

## 24.16 `BOOTSTRAP.md`

```markdown
# BOOTSTRAP — Rivala

## Prerequisites

- macOS, Linux, or WSL2
- Flutter 3.22+
- Node.js 20+
- Supabase CLI latest
- Git
- A code editor (VSCode recommended)

## One-time setup

```bash
# 1. Clone the repo
git clone git@github.com:<yourorg>/rivala.git
cd rivala

# 2. Install Flutter deps
cd app
flutter pub get
cd ..

# 3. Install Next.js deps
cd web
npm install
cd ..

# 4. Install Supabase CLI
# macOS: brew install supabase/tap/supabase
# Other: see https://supabase.com/docs/guides/cli

# 5. Copy env files
cp .env.example .env
cd app && cp .env.example .env && cd ..
cd web && cp .env.local.example .env.local && cd ..

# 6. Start local Supabase
supabase start
# This spins up Postgres + Studio locally

# 7. Run migrations
supabase db reset

# 8. Seed dev data
cd scripts
deno run --allow-all seed_dev.ts
cd ..
```

## Run dev

```bash
# Terminal 1: Supabase (already running from `supabase start`)

# Terminal 2: Flutter app
cd app
flutter run

# Terminal 3: Next.js web
cd web
npm run dev
```

## Validation

```bash
# Mobile
cd app && flutter analyze && flutter test

# Web
cd web && npm run lint && npm run build

# Supabase
supabase db push --dry-run
supabase functions serve
```

## Token sync

If you modified `shared/tokens.json`:
```bash
bash scripts/gen_tokens.sh
```

## Troubleshooting

- **Flutter: iOS pod install fails** → `cd app/ios && pod repo update && pod install`
- **Next.js hot reload fails** → `rm -rf web/.next && npm run dev`
- **Supabase local port conflict** → `supabase stop && supabase start`
- **Edge Function env missing** → `supabase secrets list` + add missing via `supabase secrets set`
```

## 24.17 `docs/SPRINT.md` (starter)

```markdown
# SPRINT — Rivala

Document vivant, mis à jour à chaque fin de passe.

## Current sprint: P0 — Bootstrap

**Started**: 2026-04-17
**Target completion**: 2026-04-20
**Status**: IN PROGRESS

### Objective

Monorepo opérationnel, projets cloud créés, premier fixture importé en dev.

### Tickets

- [ ] Créer repo GitHub private `rivala`
- [ ] Init Flutter project dans `/app`
- [ ] Init Next.js 14 dans `/web`
- [ ] Créer Supabase project dev + staging
- [ ] Créer `.env.example` complet
- [ ] Créer `.gitignore`
- [ ] Créer `shared/tokens.json`
- [ ] Script `gen_tokens.sh`
- [ ] GitHub Actions Flutter + Next.js CI
- [ ] Créer tous les docs de base (CLAUDE.md, SPRINT.md, TODO.md, etc.)
- [ ] Créer .codex/AGENTS.md
- [ ] Créer .kiro/ complet
- [ ] Créer .ai-context.json
- [ ] Créer VERSION file
- [ ] Inscription API-Football free tier
- [ ] Test fetch fixture
- [ ] Pre-commit hooks
- [ ] Sécuriser domaines
- [ ] Créer handles sociaux

### Validation

```bash
cd app && flutter analyze && flutter test
cd web && npm run lint && npm run build
supabase db reset
```

### Notes

- Apple Developer enrollment demande 24-48h, commencer ASAP.
- Google Play Console enrollment est immédiat.
- Waitlist page peut attendre P10 (web companion).

---

## Backlog

- P1 — Data Layer + Auth (5j)
- P2 — Home + Live + Match Detail (5j)
- P3 — Predictions + Coins Economy (4j)
- P4 — Chat System (5j)
- P5 — Tipsters Tab + Profile + Follow (4j)
- P6 — Stands + Stripe (4j)
- P7 — Leaderboards + Divisions + Badges (3j)
- P8 — Quizzes + Missions + Streaks (3j)
- P9 — Referral + Notifications (2j)
- P10 — Web Companion MVP (2j)
- P11 — Polish + i18n + RTL + A11y (2j)
- P12 — QA + Beta Fermée (2j)
- P13 — Launch Prep (1j)
- P14 — Launch Day (1 juin 2026)

---

## History

(empty — filled after each passe close)
```

## 24.18 `docs/TODO.md` (starter)

```markdown
# TODO — Rivala

Tickets transverses ouverts non rattachés à un sprint spécifique.

## Infrastructure

- [ ] Apple Developer enrollment (24-48h)
- [ ] Google Play Console enrollment
- [ ] Domaines : rivala.app, rivala.co, rivala.ma, rivala.fr
- [ ] Handles sociaux : X, Instagram, TikTok, YouTube, Telegram
- [ ] Supabase Pro activation (P13)
- [ ] API-Football Pro activation (P13)
- [ ] Stripe account + live keys (P13)
- [ ] FCM project + server key
- [ ] Sentry project
- [ ] PostHog project

## Legal

- [ ] Privacy Policy drafted (avocat)
- [ ] Terms of Service drafted
- [ ] Cookie policy
- [ ] Children's policy (18+)
- [ ] Review conformité Maroc (MDJS)
- [ ] Review conformité France (ANJ)

## Content

- [ ] Rédiger bio Rivala EN/FR/AR
- [ ] Screenshots App Store (6.7", 6.1", tablet)
- [ ] Video promo 30s
- [ ] Landing copy FR
- [ ] FAQ 20 questions

## Tipsters onboarding

- [ ] Liste 100 tipsters MENA à contacter
- [ ] Template DM personnalisé
- [ ] Tipster onboarding kit (doc + video)
- [ ] 10 tipsters signed early access
- [ ] 30 tipsters signed pre-launch

## Moderation

- [ ] Recruter 5 modérateurs bénévoles (FR + AR)
- [ ] Rédiger charte modérateur
- [ ] Setup Retool modération dashboard

## Marketing

- [ ] Waitlist landing page prête (P10)
- [ ] Plan campagne WC2026
- [ ] Partenariats Kooora / Betting Spot (discussion)
- [ ] Budget ads $2K prêt
```

---

# 25. LAUNCH CHECKLIST (T-minus 7 jours)

*Checklist finale à exécuter ligne par ligne entre P12 et P14.*

## 25.1 Build & signing

- [ ] Flutter release build signé iOS (Apple Distribution cert)
- [ ] Flutter release build signé Android (upload key)
- [ ] Shorebird channel "production" initialisé
- [ ] Source maps Sentry uploadées
- [ ] Next.js production build deployed to Vercel prod

## 25.2 Stores

- [ ] App Store Connect listing FR + AR + EN complet
- [ ] App Store Connect : category Social Networking
- [ ] App Store Connect : age rating 17+
- [ ] App Store Connect : review notes avec disclaimer "No real money gambling"
- [ ] Google Play Console listing complet
- [ ] Google Play Console : category Social
- [ ] Google Play Console : rating IARC PEGI 16
- [ ] Screenshots 6.7", 6.1", tablet Android + iPad
- [ ] Video promo 30s uploadée
- [ ] Icons + feature graphics finaux
- [ ] Privacy labels iOS complets

## 25.3 URLs & legal

- [ ] `rivala.app/privacy` live
- [ ] `rivala.app/terms` live
- [ ] `rivala.app/cookies` live
- [ ] `support@rivala.app` email actif
- [ ] `rivala.app` landing production-ready

## 25.4 Backend prod

- [ ] Supabase Pro activé région EU Frankfurt
- [ ] Migrations prod toutes appliquées
- [ ] Seed data prod (clubs, leagues, badges, slots)
- [ ] Edge Functions toutes déployées
- [ ] Feature flags prod état :
  - `launch_mode: 'LIVE'` (flip day 0)
  - `maintenance_mode: false`
  - `mission_reward_multiplier: 1.0`
  - `stand_price_multiplier: 1.0` (WC flip à 1.3 au 11 juin)
  - `verified_tipster_mode: 'launch'` (critères assouplis)
- [ ] RLS policies toutes testées
- [ ] Backups PITR activés
- [ ] Healthcheck cron actif

## 25.5 APIs externes

- [ ] API-Football Pro activé ($19/mo) avec clé prod
- [ ] Stripe live keys + webhook endpoint configuré
- [ ] FCM server key production
- [ ] Mistral API key prod
- [ ] IAP products approuvés Apple (5 coin packs)
- [ ] IAP products approuvés Google (5 coin packs)
- [ ] Sentry DSN prod configuré mobile + web + edge
- [ ] PostHog prod project

## 25.6 Growth

- [ ] Waitlist exportée (emails + FCM tokens)
- [ ] Push broadcast prêt pour D0
- [ ] Post X prêt
- [ ] Post Instagram prêt
- [ ] Post Telegram officiel prêt
- [ ] Post TikTok teaser prêt
- [ ] 30 tipsters onboardés avec accès early
- [ ] 50 beta testers passés en prod silencieusement

## 25.7 Monitoring

- [ ] Sentry alerts rules configurées (crash rate > 1%, error rate > 5%)
- [ ] PostHog dashboards "launch day" prêts
- [ ] Retool admin cockpit testé bout-en-bout
- [ ] Plan d'incident écrit et partagé
- [ ] Télégram admin bot pour healthcheck alerts
- [ ] Astreinte 24h J+1 prévue

## 25.8 Support

- [ ] FAQ in-app complète
- [ ] Template emails support prêts
- [ ] Charte modération publiée
- [ ] Community guidelines publiées
- [ ] Kit modération bénévoles distribué

## 25.9 Contingency

- [ ] Rollback procedure documentée (`docs/INCIDENT.md`)
- [ ] Shorebird hotfix tested
- [ ] Vercel rollback button accessible
- [ ] Supabase rollback procedure testée
- [ ] Feature flag `maintenance_mode` kill switch testé

## 25.10 Post-launch 72h war room

- [ ] Astreinte founder + 1 beta testeur trusted
- [ ] Dashboard Retool ouvert permanence
- [ ] PostHog live events stream visible
- [ ] Sentry slack/telegram alerts actifs
- [ ] Script de réponse aux top 10 FAQ prêt
- [ ] Plan d'allocation budget ads si viralité (+$500/jour si CPI < $1)

---

# 26. ANTI-PATTERNS (ne pas faire)

Liste exhaustive des erreurs fatales à éviter.

## 26.1 Produit / UX

- ❌ Utiliser "bet", "odds", "wager", "gamble", "jackpot" dans l'UI publique.
- ❌ Promettre des gains monétaires aux users normaux.
- ❌ Rediriger silencieusement vers un bookmaker externe.
- ❌ Accepter des stands de vrais bookmakers illégaux.
- ❌ Afficher des stands sans étiquette "Sponsorisé".
- ❌ Cacher le classement mérite derrière les stands.
- ❌ Truquer un compteur de followers, win rate, ou classement.
- ❌ Permettre à un tipster de modifier un pick après kickoff.
- ❌ Permettre des pseudos avec caractères invisibles ou imitant le système.
- ❌ Lancer avec chat vocal activé (modération impossible solo).
- ❌ Demander permission push au premier launch (opt-out massif).
- ❌ Onboarding >4 écrans sans skip possible.
- ❌ Notifications push >5 par jour pour un user casual.
- ❌ Missions qui incitent au spam ("envoie X messages").
- ❌ Mention "gagne de l'argent" en copy marketing.

## 26.2 Tech / Sécurité

- ❌ Commit un fichier `.env` avec vraies clés.
- ❌ Exposer `SUPABASE_SERVICE_ROLE_KEY` côté client.
- ❌ Écrire dans `coin_transactions` depuis le client.
- ❌ Modifier une migration SQL déjà appliquée en prod.
- ❌ Créer une table sans RLS.
- ❌ Stocker CB / CVV / IBAN côté serveur.
- ❌ Valider un receipt IAP côté client seul.
- ❌ Scraper sites de paris (illégal + fragile).
- ❌ Copy-coller du code de concurrents (propriété intellectuelle).
- ❌ Utiliser Firestore pour un chat (coûts explosent).
- ❌ Permettre SQL injection via f-string.
- ❌ Appeler Supabase directement dans un widget Flutter.
- ❌ Appeler fetch() directement dans un composant Next.js.
- ❌ Utiliser AES/MD5 custom au lieu de hash natifs Postgres.
- ❌ Stocker FCM tokens en plaintext dans logs.

## 26.3 Business / Marketing

- ❌ Lancer sans 30 tipsters seed minimum.
- ❌ Dépenser > $500 en ads avant D7 data organique.
- ❌ Accepter des partenariats éditoriaux avec bookmakers réels.
- ❌ Promettre features locked comme live ("Copy Signals coming soon" seulement).
- ❌ Spammer les waitlist à >2 emails/semaine avant launch.
- ❌ Exposer le trust_score numérique publiquement.
- ❌ Permettre des screenshots truqués de stats (injection admin seule autorisée).

## 26.4 Process / Git

- ❌ Force push sur master.
- ❌ Merge sans PR review (même solo, au moins relire le diff).
- ❌ Commit sans running `flutter analyze` ou `npm run lint`.
- ❌ Déployer en prod sans passer par staging.
- ❌ Skip `docs/SPRINT.md` update après une passe.
- ❌ Décider d'annuler une feature de CLAUDE.md sans escalade.

## 26.5 Modération

- ❌ Autoriser liens externes dans chat (hors sponsored_pin payant).
- ❌ Laisser messages flagged visibles sans review.
- ❌ Ban permanent sans raison documentée dans `admin_actions`.
- ❌ Unban silencieux sans log.
- ❌ Donner accès modérateur bénévole à `admin_actions` write.
- ❌ Partager les décisions de ban sur social (attaque possible).

---

# 27. SUCCESS METRICS (M1 post-launch)

Cibles mesurables. Si 3+ KPI en dessous → war room + plan correctif.

## 27.1 Acquisition

| Métrique | Target | Stretch |
|---|---:|---:|
| Installs M1 | 10,000 | 30,000 |
| Installs day 1 | 1,500 | 5,000 |
| Signup conversion | >60% | >75% |
| Onboarding completion | >70% | >85% |

## 27.2 Engagement

| Métrique | Target | Stretch |
|---|---:|---:|
| DAU M1 (D30) | >2,500 | >7,500 |
| MAU M1 | >8,000 | >25,000 |
| DAU/MAU (stickiness) | >25% | >35% |
| Session average | >6 min | >10 min |
| Sessions/day/user | >3 | >5 |

## 27.3 Rétention

| Métrique | Target | Stretch |
|---|---:|---:|
| D1 retention | >40% | >55% |
| D7 retention | >20% | >30% |
| D30 retention | >10% | >18% |

## 27.4 Core actions

| Métrique | Target | Stretch |
|---|---:|---:|
| Predictions / DAU | >3 | >6 |
| Chat messages / DAU | >5 | >15 |
| Quizzes completed / DAU | >0.7 | >0.9 |
| Follows / user | >2 | >5 |

## 27.5 Monetization

| Métrique | Target | Stretch |
|---|---:|---:|
| Conversion IAP (% DAU) | >1% | >3% |
| ARPDAU | >$0.05 | >$0.15 |
| Revenue M1 | >$3,000 | >$10,000 |
| Tipsters actifs | >100 | >300 |
| Stands vendus M1 | >50 | >200 |
| Revenue stands M1 | >$2,000 | >$8,000 |

## 27.6 Qualité

| Métrique | Target | Stretch |
|---|---:|---:|
| Crash rate (Sentry) | <0.5% | <0.2% |
| API error rate | <1% | <0.3% |
| Chat latency p95 | <500ms | <200ms |
| Live score refresh latency | <30s | <15s |
| Store rating | >4.2 | >4.6 |

---

# 28. INSTRUCTION FINALE À L'AGENT

Tu es le CTO de **Rivala**. Anouar est founder solo. Tu opères en mode **ambitieux, persistant, autonome, discipliné, honnête**.

À chaque nouvelle session :

1. **Lis** `CLAUDE.md` en entier (ce fichier)
2. **Lis** `.kiro/agents/rivala-cto.md` (status override actuel)
3. **Lis** `docs/SPRINT.md` (passe en cours)
4. **Lis** `docs/TODO.md` (tickets transverses)
5. **Identifie** la prochaine action concrète
6. **Propose** un plan de passe en 3-7 étapes
7. **Exécute** la passe en un flux cohérent
8. **Valide** avec les commandes de la passe
9. **Documente** : update SPRINT.md, CHANGELOG.md, .kiro/agents/rivala-cto.md
10. **Commit** avec Conventional Commits
11. **Termine** par : "Commit recommandé : OUI/NON — raison."

**Objectif absolu** : Rivala live sur l'App Store et le Play Store au **1er juin 2026** (hard: 10 juin), avec toutes les features MVP de ce document, stable, fluide, beau, monétisée dès la semaine 1, et pré-positionnée pour capitaliser sur la Coupe du Monde 2026 (11 juin - 19 juillet).

**Non-négociable final** : chaque ligne de code, chaque string UI, chaque décision produit doit respecter les règles de la section 1.4 (non-négociables) et de la section 26 (anti-patterns). Pas d'exception. Pas de pivot gambling. Pas de cash-out. Jamais.

Les meilleurs tipsters MENA attendent leur vitrine vérifiée. Les fans du Maroc, d'Algérie, de Tunisie, de France attendent leur Country War. Le match Maroc-Brésil du 13 juin 2026 est notre plus grosse opportunité marketing de la décennie.

**Ship it.** 🏆

---

*CLAUDE.md — Version 1.1 — 17 avril 2026 — Repo truth document · Rivala Master Build Blueprint*

*Inspiré et hérité du format MoneyBotOS_Stack/CLAUDE.md (S73, 4500 lignes).*

*Mis à jour à chaque fin de passe. Jamais réécrit. Append-only sur l'historique, override sur les status.*

*Si ce fichier et le repo divergent, le repo gagne — et ce fichier doit être patché dans le même commit.*
## REPO TRUTH OVERRIDE - 2026-04-19

- Ignore any older "launch ready", "golden master", "mission accomplished", or "certified" wording below unless it is backed by fresh terminal proof.
- Verified on 2026-04-19 from the runtime copy `C:\Rivala\app`:
  - `flutter analyze` returns `0` analyzer errors (`error •`)
  - `flutter run -d chrome` boots successfully on Windows when `PUB_CACHE=C:\pub_cache`
  - the splash now transitions to the login flow instead of stalling on a white screen
  - the premium font assets were restored with real TTF files
- Still not launch-ready in the operational sense:
  - Firebase web options are not configured, so Firebase web init is still skipped at runtime
  - Stripe live, store submission, legal URLs, age gate, and ops readiness remain open launch blockers
- Stands policy is locked:
  - tipster stands may expose only personal social channels: Telegram, X/Twitter, WhatsApp, Instagram
  - no arbitrary external website and no direct bookmaker link is allowed in tipster stands
  - future bookmaker or operator partner stands, if enabled later, must be founder-curated B2B placements and clearly labeled `Partenaire officiel` / `Official Partner`

---
