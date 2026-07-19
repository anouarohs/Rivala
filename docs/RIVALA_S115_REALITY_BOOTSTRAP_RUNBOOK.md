# S115 — RUNBOOK « CONTACT RÉALITÉ » (à dérouler dès que le projet existe)

> Objectif : passer de « repo magnifique, zéro réalité » à « app réelle,
> testeurs réels » avec le MINIMUM d'actions founder. Une seule action humaine
> déverrouille tout : créer le projet Supabase.

## Étape 0 — 👤 FOUNDER (~10 min, la seule action bloquante)
1. supabase.com → **New project** (org perso, pas l'org `moneybotos`).
   - Nom : `rivala-prod` · Région : `eu-west-1` (ou `eu-central` — proche MENA)
   - Noter le **mot de passe DB** dans un gestionnaire.
2. Dire « c'est fait » en session. C'est tout — le reste est à moi via MCP.

## Étape 1 — 🤖 Migrations (première exécution réelle de 158 fichiers SQL)
- Appliquer `supabase/migrations/0001 → 0158` dans l'ordre via
  `apply_migration` (MCP). **Attendu : des échecs** — 115 sessions de SQL
  jamais exécuté en cascade complète (les collisions de numéros ont été
  auditées, pas la sémantique cumulée). Chaque échec = un fix append-only.
- Puis `get_advisors(security)` + `get_advisors(performance)` → tout advisor
  RLS/index se traite AVANT d'inviter qui que ce soit.
- Vérité à consigner : quelles migrations ont dû être corrigées (doc S115bis).

## Étape 2 — 🤖 Edge Functions
- Déployer les 27 fonctions (`supabase/functions/*`) via `deploy_edge_function`.
- Secrets requis (👤 fournit au fur et à mesure) : `API_FOOTBALL_KEY` (plan
  gratuit OK pour la beta). Les EF sans secret restent déployées mais inertes.

## Étape 3 — 🤖 Données vivantes
- Vérifier les crons 0088 (keep-warm) et **créer le cron `sync-live-scores`**
  (manque connu S109 — l'EF existe, personne ne l'appelle).
- Seed minimal : fixtures ligues MENA/EU top-5 via l'EF `sync-fixtures`.

## Étape 4 — 🤖 Première app RÉELLE
- Build : `flutter build web --release --dart-define=SUPABASE_URL=https://<ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon>`
  (l'assert release de `main.dart:119` passe enfin).
- Servir/déployer (Vercel/Netlify statique suffit) → **URL partageable aux
  premiers testeurs, sans stores**.
- Smoke E2E réel : signup → onboarding → 1 pick → wheel → scratch → shootout
  → claim POWER (×0.5 sans pub sur web : attendu) → parrainage entre 2
  comptes → vérifier `coin_transactions` + `mining_blocks` en base.

## Étape 5 — 🤖 Mesure (avant d'inviter au-delà de 5 personnes)
- Events analytics déjà câblés (`analyticsServiceProvider`) → vérifier la
  destination réelle (Firebase absent sur web : décider PostHog/Supabase
  events table si besoin).
- Tableau : D1/D7 · pubs/DAU · complétion onboarding · funnel parrainage.

## Interdits pendant ce runbook
- Aucun nouveau système. Aucune nouvelle surface. Le périmètre est GELÉ
  (S115 §3 P2) jusqu'à la première cohorte mesurée.

## État
- [ ] Étape 0 (👤) — **BLOQUANT, tout le reste attend**
- [ ] Étapes 1-5 (🤖) — prêtes, se déroulent en une session
