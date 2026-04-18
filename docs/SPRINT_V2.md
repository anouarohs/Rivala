# SPRINT — Phase P16-FIX : Alignement & Résilience (The Truth)

**Statut** : 🔴 En cours (Sprints de correction critique)
**Objectif** : Transformer le "MVP survendu" en "MVP fonctionnel" en résolvant les 6 bloqueurs critiques et les 9 incohérences majeures.

## 🎯 Objectifs de la Phase
- [ ] **L0 : Intégrité DB** (Naming consistency : `coins_balance`, `language_pref`, `coin_tx_reason`)
- [ ] **L1 : Unification Logique** (Alignement `submit` vs `settle` sur les `pick_type` et structures JSON)
- [ ] **L2 : Infrastructure Flutter** (Migration vers `go_router`, correction des imports, alignement des modèles)
- [ ] **L3 : Assets & Polissage** (Gestion des dossiers vides, correction des crashs de polices)

## 🛠️ Journal des Tâches

### 1. Database (Supabase)
- [ ] **Task 1.1** : Créer la migration `0032_critical_fixes.sql`.
- [ ] **Task 1.2** : Renommer `profiles.coins` → `coins_balance`.
- [ ] **Task 1.3** : Résoudre le doublon `coin_transactions` (type de `reason`).
- [ ] **Task 1.4** : Réparer les types `external_id` (matches/leagues).
- [ ] **Task 1.5** : Sécuriser les RPC (`REVOKE authenticated`).

### 2. Edge Functions
- [ ] **Task 2.1** : Mapper `PickType` sur l'enum DB (sans `pred_`).
- [ ] **Task 2.2** : Aligner la structure de `pick_value` entre `submit` et `settle`.
- [ ] **Task 2.3** : Réparer `sync-fixtures` (logos, types).

### 3. Flutter App
- [ ] **Task 3.1** : Migrer `main.dart` vers `go_router`.
- [ ] **Task 3.2** : Aligner `AuthRepository` et `PredictionRepository`.
- [ ] **Task 3.3** : Sweep des imports `material.dart` manquants.
- [ ] **Task 3.4** : Gestion sécurisée des polices absentes.

## 📈 Suivi de Qualité
- [ ] Validation du flow complet (Submit -> Settle)
- [ ] `flutter analyze` clean
- [ ] `supabase db lint` clean

---
*Dernière mise à jour : 2026-04-18*
