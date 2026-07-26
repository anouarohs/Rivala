# Rivala RC1 Store Submission Guide

Last updated: 2026-04-21
Status: S67 release pipeline in progress

This document captures the concrete assets, URLs, metadata, build commands, and rollout steps required to move Rivala from `1.0.0-Beta.4` to `1.0.0-RC1`.

---

## 1. Public URLs

- Marketing URL: `https://rivala.app`
- Privacy Policy: `https://rivala.app/privacy`
- Terms of Service: `https://rivala.app/terms`
- Support URL: `https://rivala.app/support`

These URLs must remain live and reachable before App Store submission.

---

## 2. App Store Metadata

### 2.1 iOS

- App Name: `Rivala - Football Social`
- Subtitle: `Live Picks and Tipster League`
- Category: `Sports`
- Age Rating target: `17+`
- Support URL: `https://rivala.app/support`
- Privacy Policy URL: `https://rivala.app/privacy`
- Terms URL: `https://rivala.app/terms`

### 2.2 Short Description

`Scores en direct, predictions sociales, chat football et tipsters verifies. Coins virtuels uniquement.`

### 2.3 Full Description (FR)

```text
Rivala est le reseau social football pour les vrais fans.

⚽ SCORES EN DIRECT
Suivez vos matchs en temps reel avec statistiques, evenements et commentaires.

⚡ PREDICTIONS SOCIALES
Utilisez des coins virtuels pour verrouiller vos picks et grimper au classement.
Coins virtuels uniquement - zero argent reel.

🏆 TIPSTERS VERIFIED
Decouvrez les meilleurs tipsters verifies, suivez leurs picks et rejoignez leurs communautes.

💬 CHAT COMMUNAUTAIRE
Discutez par match, pays ou competition avec club badges et identite de division.

🥇 DIVISIONS ET BADGES
Progressez de Rookie a Icon, collectionnez vos badges et montrez votre statut.

🌍 WC2026 READY
104 matchs. 48 equipes. Maroc vs Bresil le 13 juin 2026.

Rivala repose sur des coins virtuels uniquement. Aucun argent reel ne peut etre gagne ou perdu. 18+ uniquement.
```

### 2.4 Keywords

- `football`
- `soccer`
- `live score`
- `tipsters`
- `predictions`
- `chat`
- `MENA`
- `Maroc`
- `leaderboard`
- `virtual coins`

---

## 3. Screenshot Plan

Minimum required captures:

1. Home screen with coin balance, live hero and country rivalry surface
2. Match detail with score header, stats tabs and prediction CTA
3. Prediction sheet with selector, balance and legal disclaimer
4. Tipsters rail with verified cards and W/L/D form
5. Leaderboard with podium, division badges and sticky rank footer
6. Chat room with club badges and identity-rich message bubbles

Required size groups:

- `6.7"` iPhone
- `6.5"` iPhone
- optional `5.5"` compatibility capture

Suggested overlay lines:

- `Live football. Social predictions.`
- `Your coins. Your glory.`
- `Follow verified tipsters.`
- `Chat between rivals in real time.`

---

## 4. App Icon Package

Required deliverables:

- master icon: `app/assets/icon/icon_1024.png`
- iOS 1024 slot replacement in `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png`
- Android/web resized exports from the same master source

Visual law:

- deep navy background `#050E12 -> #071018`
- Rivala wordmark in teal `#14E7B8`
- football dot above the `R`
- no casino cues
- no outer glow touching the canvas edge

---

## 5. Build Commands

### Flutter runtime validation

```powershell
cd C:\Rivala\app
flutter analyze
flutter run -d chrome
```

### Release candidates

```powershell
cd C:\Rivala\app
flutter build appbundle --release
flutter build ios --release
```

### Web validation

```powershell
cd C:\Users\Anouar Ohsain\Rivala\web
npm run build
npm run type-check
```

---

## 6. TestFlight Beta Matrix

Target: `20+` testers minimum.

- `5` tipsters from Telegram/X in MENA
- `5` casual fans on real 4G conditions
- `5` competitive users focused on leaderboard and streak loops
- `3` French diaspora users validating FR content and chat discoverability
- `2` first-session testers focused on onboarding and first pick conversion

Feedback prompts:

- What was unclear in your first 5 minutes?
- Did you find the chat quickly?
- Did you place a pick? How many taps?
- Which screen felt the most premium?
- Which screen still felt unfinished?

---

## 7. WC2026 Feature Flag Rollout

Week of June 1:

```sql
UPDATE feature_flags SET value = 'true' WHERE key = 'pack_wc_available';
```

Week of June 8:

```sql
UPDATE feature_flags SET value = '2' WHERE key = 'xp_multiplier_wc';
```

June 11:

```sql
UPDATE feature_flags SET value = 'true' WHERE key = 'wc2026_mode';
UPDATE feature_flags SET value = '2026-07-19T20:00:00Z' WHERE key = 'tournament_end_date';
```

---

## 8. RC1 Exit Gate

- `flutter analyze` returns `ERROR_COUNT=0`
- public web pages are live for landing, privacy, terms, support
- screenshot set captured for the required device groups
- master icon package exported
- Android AAB build succeeds
- iOS release build succeeds
- TestFlight cohort invited
