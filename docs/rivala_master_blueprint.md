# RIVALA — MASTER BLUEPRINT REPORT (v1.1)

Ce rapport dresse la carte complète de l'écosystème **Rivala** au terme de la phase P27. Il constitue la source de vérité pour l'architecture, le design et les fonctionnalités du produit.

---

## 1. IDENTITÉ & BRANDING
**Rivala** n'est pas un site de paris. C'est le réseau social où les fans de foot se mesurent.

- **Baseline** : *"Enter the Arena."*
- **Positionnement** : Hybride entre FotMob (Data), Discord (Social), et FIFA Ultimate Team (Progression/Statut).
- **Branding Signature** : Le **Double-R Miroir** (Duel Symbol).
- **Cible** : Fans de foot compétitifs (MENA + Europe FR/AR/EN).
- **Philosophie** : L'ego > l'argent. Le statut > les gains. La preuve (track record) > la promesse.

---

## 2. DESIGN SYSTEM & ESTHÉTIQUE
L'appli utilise une signature visuelle **UHD (Ultra-High Definition)** reposant sur une architecture de profondeurs et de micro-animations.

### Palette de Couleurs
- **Background** : `#050E12` (Deep Dark Navy)
- **Surface 2/3** : `#071018` / `#0D1924` (Glassmorphism containers)
- **Primary** : `#14E7B8` (Teal néon - Accent principal)
- **Accent** : `#1FD5FF` (Cyan - Live highlights)
- **Status** : `#18C866` (Profit), `#D93636` (Loss), `#F5A524` (Warning/Streak)

### Typographie & DNA
- **Headers/Display** : *Space Grotesk* (Géométrique, punchy).
- **Stats/Scores** : *JetBrains Mono* (Précision technique).
- **Body** : *Inter* (Lisibilité maximale).
- **Background Pattern** : Motif hexagonal `FootballFieldPattern` (3% opacité) injectant l'ADN foot partout.
- **Iconography** : Mix Outlined (minimalisme) et Custom UHD (ex: Cage de But Titanium).

### Composants Signature (P27)
- **FUT Cards** : Cartes premiums pour tipsters vérifiés (avec tracker WLD coloré).
- **Arena Nav** : Barre de navigation glassmorphic avec bouton central "Cage de But".
- **MatchCard V2** : Bordures néon animées pour le LIVE + Score Flip.
- **StatMuse Headers/Stats** : En-têtes à haute densité de données.

---

## 3. ÉCOSYSTÈME FONCTIONNEL

### A. Live Data & Prédictions
- **Scores en Temps Réel** : Données via API-Football (1000+ ligues).
- **Virtual Picks** : 1X2, Score Exact, Buteur, BTTS. Utilisation de **Coins Virtuels** uniquement (zéro cash-out).
- **Marketplace Tipsters** : Track record public, immuable et vérifié. Système de "Follow" et de "Sponsorized Stands".

### B. Couche Dopamine (Engagement)
- **Missions Quotidiennes** : Objectifs journaliers (ex: "Fais 3 pronos", "Gagne 100 coins").
- **Streaks** : Bonus journaliers cumulatifs (bannière enflammée).
- **Quizzes IQ** : Tests de connaissances foot avec récompenses.
- **Rival Wheel & Penalty Shootout** : Mini-jeux immersifs pour gagner des coins.

### C. Social & Statut
- **Chat Rooms** : Salons par match en temps réel (auto-gérés).
- **Divisions (XP)** : Progression du niveau Rookie à Icon.
- **Avatar Shop** : Personnalisation premium (cosmétiques).
- **Badges** : Récompenses de mérite (milestones).

---

## 4. ARCHITECTURE TECHNIQUE

### Frontend (Mobile App)
- **Stack** : Flutter 3.22+ 
- **State Management** : Riverpod 2.x (StreamProviders pour le temps réel)
- **Navigation** : go_router v14+ (Architecture 5 branches : Home, Explore, Arena, Chat, Profile).
- **Animations** : flutter_animate (Dopamine Layer)
- **L10n** : easy_localization (FR, AR, EN)

### Backend (Supabase Engine)
- **Base de Données** : PostgreSQL 15+ 
- **Realtime** : WebSockets pour les scores et le chat.
- **Edge Functions (Deno)** :
    - `sync-fixtures` / `sync-live-scores` : Pipeline de données.
    - `settle-predictions` : Arbitrage automatique des gains.
    - `moderate-message` : IA de modération.
    - `shootout-engine` / `wheel-engine` : Logique de probabilité mini-jeux.
    - `send-push-notification` : Engagement via FCM.
- **Storage** : Avatars, Stand Creatives, Badges.

---

## 5. FLUX UTILISATEUR (ACTIONS)

1. **Onboarding** : Phone/Social Auth → Choix pays/club → 500 Coins offerts.
2. **Engagement** : Check Fixtures → Chat Match → Pose Pick → Play Shootout.
3. **Récompense** : Claim Mission → Gain XP → Level Up → Unlock Badge.
4. **Socialized Betting** : Follow Tipster → Copie Stratégie → Monte en Division.

---

## 6. PROCHAINES ÉTAPES (V3 ROADMAP)
- [ ] **Généralisation FUT** : Étendre le style de cartes à tous les objets de l'inventaire (Badges, Avatars).
- [ ] **Tournament Mode** : Compétitions éphémères sponsorisées.
- [ ] **Voice Chat** : Salons vocaux limités aux tipsters Elite.
- [ ] **IA Analyst** : Résumés de matchs générés par IA.

> [!IMPORTANT]
> **Rivala** est maintenant stable, UHD, et prêt pour une montée en charge. Le système de persistance des streaks (SQL 0038) est le dernier maillon infrastructurel ajouté.
