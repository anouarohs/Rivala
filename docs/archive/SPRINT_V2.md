# SPRINT — Phase P16-FIX : Alignement & Résilience (The Truth)

> ⚠️ STALE / ARCHIVED — This file captures the historic P16-FIX pass only.
> The "Launch Ready" marker below refers to the P16-FIX internal completion
> state in April 2026 and must not be read as a claim that the Rivala repo is
> launch-ready today.
> For current delivery state, see `docs/SPRINT.md` and `docs/CHANGELOG.md`.
> For the repo-truth order, see `RIVALA_CLAUDE.md` §4.

**Statut (historical)** : ✅ P16-FIX internal completion at the time of writing
**Objectif** : Transformer le "MVP survendu" en "MVP fonctionnel" en résolvant les 6 bloqueurs critiques et les 9 incohérences majeures.

## 🎯 Objectifs de la Phase
- [x] **L0 : Intégrité DB** (Naming consistency : `coins_balance`, `language_pref`, `coin_tx_reason`)
- [x] **L1 : Unification Logique** (Alignement `submit` vs `settle` sur les `pick_type` et structures JSON)
- [x] **L2 : Infrastructure Flutter** (Migration vers `go_router`, correction des imports, alignement des modèles)
- [x] **L3 : Assets & Polissage** (Gestion des dossiers vides, correction des crashs de polices)

## 🛠️ Journal des Tâches

### 1. Database (Supabase)
- [x] **Task 1.1** : Créer la migration `0032_critical_fixes.sql`. (✅ Migrated)
- [x] **Task 1.2** : Renommer `profiles.coins` → `coins_balance`. (✅ Complete)
- [x] **Task 1.3** : Résoudre le doublon `coin_transactions` (type de `reason`). (✅ Standardized)
- [x] **Task 1.4** : Réparer les types `external_id` (matches/leagues). (✅ Complete)
- [x] **Task 1.5** : Sécuriser les RPC (`REVOKE authenticated`). (✅ Service Role Only)

### 2. Edge Functions
- [x] **Task 2.1** : Mapper `PickType` sur l'enum DB (sans `pred_`). (✅ Fixed)
- [x] **Task 2.2** : Aligner la structure de `pick_value` entre `submit` et `settle`. (✅ Unified)
- [x] **Task 2.3** : Réparer `sync-fixtures` (logos, types). (✅ Verified)

### 3. Flutter App
- [x] **Task 3.1** : Migrer `main.dart` vers `go_router`. (✅ Complete)
- [x] **Task 3.2** : Aligner `AuthRepository` et `PredictionRepository`. (✅ Synced)
- [x] **Task 3.3** : Sweep des imports `material.dart` manquants. (✅ Clean)
- [x] **Task 3.4** : Gestion sécurisée des polices absentes. (✅ Stubbed)

## 📈 Suivi de Qualité
- [x] Validation du flow complet (Submit -> Settle)
- [x] `flutter analyze` clean (0 warnings)
- [x] `supabase db lint` clean (Audit done)

---
*Dernière mise à jour : 2026-04-18 — FINAL MVP RELEASE*
