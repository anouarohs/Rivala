# RIVALA — Stabilization Log 🛠️

## P23 : Audit Build Android, Runtime & Edge Hardening
**Statut** : COMPLETE (2026-04-23)
**Objectif** : Debloquer le build Android local, reduire les crashs runtime, et fermer les Edge Functions sensibles avant la suite launch.

### Resultats prouves

1. **Android/Flutter**
    - `flutter analyze --no-pub` : clean.
    - `flutter test --no-pub` : pass.
    - `flutter build apk --debug --no-pub` : pass, APK produit dans `build/app/outputs/flutter-apk/app-debug.apk`.

2. **Build system**
    - `scripts/flutter_safe.ps1` force un `PUB_CACHE` local au projet sur le lecteur `subst`, ce qui evite les erreurs Kotlin incremental cache entre `R:\app` et `C:\pub_cache`.
    - Android compile/target SDK est aligne sur 36 pour les plugins AndroidX recents.
    - Kotlin Gradle plugin est aligne sur une version compatible avec les plugins actuels.
    - `MainActivity` est aligne sur le namespace/package `app.rivala.mobile`.

3. **Runtime mobile**
    - Supabase local fallback fonctionne sur emulateur Android via `10.0.2.2`.
    - Les builds release exigent `SUPABASE_URL` et `SUPABASE_ANON_KEY` en `--dart-define` au lieu de pointer silencieusement vers le local.
    - FCM ne s'initialise plus si Firebase n'est pas configure, et ses subscriptions sont nettoyees.
    - Les sons UX ignorent proprement les assets absents.
    - Le router protege les routes detail qui dependent de `state.extra`.

4. **Backend / Edge Functions**
    - Les fonctions cron/admin sensibles utilisent `requireInternalOrAdmin`.
    - `send-push-notification`, `sync-*`, `settle-predictions`, `compute-rival-alerts`, `create-match-room`, et `archive-match-room` sont declarees avec `verify_jwt = true`.
    - `moderate-message` ne permet plus de moderer un message d'un autre user sans service role.
    - `submit-prediction` ne consomme plus le booster avant que debit, prediction et ledger soient durables; en cas d'echec ledger/booster, une compensation best-effort est lancee.

### Risques restants

- Deno n'est pas installe sur cette machine; les Edge Functions n'ont pas pu etre type-checkees localement.
- IAP Apple/Google et validation serveur des recus restent un blocker launch.
- Keystore release Android, secrets production, cron production, et deploiement Edge Functions restent a prouver hors local.

---

Ce journal trace les missions de stabilisation du repo Rivala. Chaque mission est divisée en **Passes** et chaque passe suit une progression numérique de commits pour une traçabilité totale.

---

## 🟢 P22 : Stabilisation Structurelle
**Statut** : ✅ COMPLETE (2026-04-18)  
**Objectif** : Atteindre un état "Zero Error" sur `flutter analyze` et unifié sur `RivalaMatch`.

### 📜 Commits de la P22

1. **[COMMIT #1]** : `refactor(core): rename Match to RivalaMatch and stabilize core theme/localization`
    - **Impact** : Résolution du conflit de nommage global avec Dart.
    - **Fichiers** : `lib/core/models/match.dart`, `lib/core/utils/localization_ext.dart`, etc.

2. **[COMMIT #2]** : `fix(home): stabilize home screen grouping and activity feed sorting`
    - **Impact** : Correction du groupement par date et des paramètres de tri Supabase.
    - **Fichiers** : `lib/features/home/presentation/screens/home_screen.dart`, etc.

3. **[COMMIT #3]** : `fix(chat): enable deep-linking and correct query filter order`
    - **Impact** : Support des liens directs vers les salons et correction de l'ordre Postgrest.
    - **Fichiers** : `lib/features/chat/presentation/screens/chat_room_screen.dart`, `app_router.dart`.

4. **[COMMIT #4]** : `fix(predict): stabilize prediction repository and sheet logic`
    - **Impact** : Typage strict des balances et restauration des imports Riverpod.
    - **Fichiers** : `lib/features/predict/data/prediction_repository.dart`, etc.

5. **[COMMIT #5]** : `fix(missions/store): resolve constant expression and casting errors`
    - **Impact** : Correction des `tr()` illégaux et casts JSON Supabase.
    - **Fichiers** : `lib/features/missions/data/missions_repository.dart`, etc.

6. **[COMMIT #6]** : `fix(ui): stabilize inventory, leaderboard and live match detail screens`
    - **Impact** : Intégration de `ProfileLocalRepository` et fix des TabBar constants.
    - **Fichiers** : `lib/features/live/presentation/screens/match_detail_screen.dart`, etc.

7. **[COMMIT #7]** : `chore: final cleanup and structural alignment across all modules`
    - **Impact** : Alignement final REPO-TRUTH et suppression des imports inutilisés.
    - **Fichiers** : `lib/main.dart`, `pubspec.yaml`, etc.

---

## 📈 Prochaines Passes Prévues

- **Pass 2 : Validation Fonctionnelle (E2E)** : Test des flows Auth, Prediction et Claims.
- **Pass 3 : Performance & Lints** : Nettoyage des 500+ infos d'analyse pour un score parfait.
