# Rivala — Brainstorm S68+

Last updated: 2026-04-21

Ce document est un brainstorm structuré basé sur l'état réel du repo S67.
Pas de marketing. Que des idées ancrées dans ce qui existe déjà.

---

## 1. Ce que le repo peut déjà faire mais n'expose pas encore

### 1.1 Rivala Protect visible après une perte

`settle_prediction_v3` crédite déjà 10% en cas de perte.
Mais l'app ne montre jamais ce remboursement à l'utilisateur.

**Idée:** Quand `settle-predictions` règle une prédiction perdue, déclencher `FloatingRewardOverlay` avec le montant remboursé + message "Rivala Protect — 10% récupérés". C'est un moment de rétention fort : transformer une perte en surprise positive.

**Effort:** 1 jour. Modifier `settle-predictions` pour inclure `cashback_amount` dans la notification push, puis afficher l'overlay dans l'app au retour sur l'écran.

---

### 1.2 Prediction history screen

`predictions` table existe. `coin_transactions` existe. Aucun écran ne les expose à l'utilisateur.

**Idée:** Écran `/profile/history` — liste paginée des picks passés avec filtre par statut (won/lost/pending), par league, par date. Chaque row montre le match, le pick, le stake, le résultat, le gain/perte net.

**Effort:** 2 jours. Provider + screen. Données déjà en base.

---

### 1.3 Badge equip

`user_badges` a une colonne `is_equipped`. Aucun écran ne permet de choisir quel badge afficher.

**Idée:** Dans `BadgesScreen`, ajouter un bouton "Équiper" sur les badges possédés. Le badge équipé apparaît dans le profil public et dans les bulles de chat (via `metadata.badge_url`).

**Effort:** 1 jour. RPC `equip_badge` + UI dans `BadgesScreen`.

---

### 1.4 Wallet view

`coin_transactions` est un ledger complet. Personne ne peut le consulter.

**Idée:** Onglet "Wallet" dans le profil — solde actuel + historique des 50 dernières transactions avec icône par type (pick_stake, pick_win, mission_reward, etc.).

**Effort:** 1 jour. Provider + screen simple.

---

### 1.5 Prediction lock countdown

`predictions.locked_at` est stocké. `matches.kickoff_at` est connu.

**Idée:** Sur `MatchCard` et `MatchDetailScreen`, afficher une barre de countdown qui se remplit jusqu'au coup d'envoi. Quand < 5 min, la barre devient rouge et le CTA "LOCK IN MY PICK" pulse.

**Effort:** 0.5 jour. Widget `_LockCountdown` dans `match_card.dart`.

---

### 1.6 Post-prediction share card

`ArenaShareSheet` existe déjà. `predictions` a toutes les données.

**Idée:** Après soumission d'un pick, proposer de partager une carte image générée (logos des équipes + pick + coins misés + "Can you beat me?"). Utilise `RepaintBoundary` + `RenderRepaintBoundary.toImage()`.

**Effort:** 1.5 jours. Génération d'image Flutter + share via `Share.shareXFiles`.

---

## 2. Fonctionnalités à fort impact sur la rétention

### 2.1 Streak danger push

`compute-rival-alerts` existe déjà. Il calcule les overtakes de rang.

**Idée:** Ajouter dans `compute-rival-alerts` une vérification : si `profiles.streak_days > 0` et `profiles.last_login_at < now() - 20h`, envoyer une push "🔥 Ton streak de {n} jours expire dans 4h. Joue maintenant."

**Effort:** 0.5 jour. Modifier `compute-rival-alerts/index.ts`.

---

### 2.2 Match alert personnalisé

`match_follows` table existe (migration 0005).

**Idée:** Quand un match suivi passe en `live`, envoyer une push "⚽ {HomeTeam} vs {AwayTeam} vient de commencer. Fais ton pick maintenant."

**Effort:** 1 jour. Ajouter une vérification dans `sync-live-scores` : quand `status` passe de `scheduled` à `live`, appeler `send-push-notification` pour tous les followers du match.

---

### 2.3 Tipster pick notification

`tipster_follows` existe. Quand un tipster suivi soumet un pick public, notifier ses followers.

**Idée:** Dans `submit-prediction`, si `is_public = true` et que l'utilisateur a des followers, déclencher `send-push-notification` en batch pour les followers.

**Effort:** 1 jour. Modifier `submit-prediction/index.ts`.

---

### 2.4 Division promotion celebration

`update_user_stats` RPC recalcule la division. Mais aucune notification n'est envoyée.

**Idée:** Dans `update_user_stats`, si la division change vers le haut, insérer dans `notifications` avec `type = 'division_promotion'`. L'app écoute ce type et déclenche `FloatingRewardOverlay` + confetti full-screen.

**Effort:** 1 jour. Modifier le RPC + ajouter listener dans `profile_screen.dart`.

---

### 2.5 Weekly digest push

Chaque lundi matin, envoyer à chaque utilisateur actif : "Ta semaine Rivala : {n} picks, rang #{rank}, {coins} coins gagnés."

**Idée:** Nouveau Edge Function `weekly-digest` déclenché par cron le lundi 8h. Lit `leaderboard_snapshots` pour la semaine précédente.

**Effort:** 1 jour. Nouvelle Edge Function simple.

---

## 3. Monétisation — ce qui manque encore

### 3.1 Premium membership screen

`user_role` a `premium`. `in_app_purchase` est dans `pubspec.yaml`. Mais aucun écran ne permet de s'abonner.

**Idée:** Écran `/profile/premium` — présente les avantages premium (booster x3 gratuit, badge PRO dans le chat, accès aux tournois premium, XP x1.5). Bouton "S'abonner — 4.99€/mois" déclenche le flow IAP.

**Effort:** 2 jours. Screen + IAP integration + RPC `upgrade_to_premium`.

---

### 3.2 Upsell post-victoire

Après une prédiction gagnante, l'utilisateur est dans un état émotionnel positif.

**Idée:** Dans le dialog de succès de `settle-predictions`, si l'utilisateur a gagné, afficher "🎉 +{coins} coins ! Envie de doubler la mise sur le prochain match ?" avec un CTA vers le store.

**Effort:** 0.5 jour. Modifier le dialog de résultat dans l'app.

---

### 3.3 Coin pack gifting

**Idée:** Permettre d'acheter des coins en cadeau pour un ami via son username. Flow : sélectionner un pack → entrer un username → paiement IAP → `credit_coins` sur le compte destinataire.

**Effort:** 2 jours. Nouveau RPC + screen.

---

### 3.4 Season Pass WC2026

**Idée:** Pack unique à $19.99 pour toute la durée du WC2026 (11 juin → 19 juillet). Inclut : badge exclusif WC2026, XP x2 sur tous les picks du tournoi, accès aux tournois premium, 5000 coins de départ.

**Effort:** 1 jour. Nouveau produit IAP + feature flag `season_pass_wc2026`.

---

## 4. Web companion — ce qui peut être ajouté rapidement

### 4.1 Page tipster public

Chaque tipster vérifié devrait avoir une page publique `rivala.app/tipster/{username}` avec ses stats, son win rate, ses derniers picks publics, et un lien "Suivre sur Rivala".

**Idée:** Route dynamique Next.js `/tipster/[username]/page.tsx` — fetch depuis Supabase public API. Deep link vers l'app.

**Effort:** 1 jour.

---

### 4.2 Open Graph dynamique par match

**Idée:** Route `/match/[id]/page.tsx` avec OG image générée dynamiquement (logos des équipes + score + "Fais ton pick sur Rivala"). Utilisé quand quelqu'un partage un pick depuis l'app.

**Effort:** 1.5 jours. Next.js `ImageResponse` pour OG dynamique.

---

### 4.3 Leaderboard public

**Idée:** Page `/leaderboard` sur le web — top 50 de la semaine avec division badges. Shareable. Incite à télécharger l'app.

**Effort:** 1 jour.

---

### 4.4 Admin dashboard web

**Idée:** Route protégée `/admin` sur le web — gestion des stands (approbation/rejet), modération des messages signalés, activation des feature flags, stats opérateur (DAU, prédictions/jour, MRR).

**Effort:** 3 jours. Supabase admin client + tables `admin_actions`, `moderation_reports`.

---

## 5. Backend — optimisations critiques pour le scale

### 5.1 Index manquant sur predictions

```sql
CREATE INDEX idx_predictions_user_status ON predictions(user_id, status);
```

Sans cet index, la query leaderboard est lente à 10K users.

**Effort:** Migration 0046. 5 minutes.

---

### 5.2 Index GIN sur chat_messages.metadata

```sql
CREATE INDEX idx_chat_messages_metadata ON chat_messages USING GIN(metadata);
```

Pour les lookups de badges dans les bulles de chat à grande échelle.

**Effort:** Migration 0046. 5 minutes.

---

### 5.3 Stands active boolean

`stand_bookings` n'a pas de colonne `is_active` calculée. Les queries filtrent sur `status = 'active' AND ends_at > now()` à chaque fois.

**Idée:** Ajouter une colonne `is_active boolean GENERATED ALWAYS AS (status = 'active' AND ends_at > now()) STORED` + index dessus.

**Effort:** Migration 0046. 10 minutes.

---

### 5.4 Rate limiting sur submit-prediction

Actuellement aucun rate limit. Un bot peut drainer des coins en soumettant des prédictions en boucle.

**Idée:** Ajouter dans `submit-prediction` : vérifier que l'utilisateur n'a pas soumis plus de 20 prédictions dans les dernières 24h.

**Effort:** 0.5 jour. Modifier `submit-prediction/index.ts`.

---

### 5.5 Soft-delete sur profiles

`is_deleted` existe mais les comptes bannis peuvent se ré-inscrire avec le même email.

**Idée:** Dans `auth_repository.dart`, vérifier `is_deleted = true` après login et rediriger vers un écran "Compte suspendu".

**Effort:** 0.5 jour.

---

## 6. Idées à plus long terme (S71+)

### 6.1 Copy pick

Voir un bon pick dans le chat et le recréer en 1 tap. Le message de pick partagé dans le chat contient déjà `match_id`, `pick_type`, `pick_value` dans les métadonnées. Il suffit d'ajouter un bouton "Copier ce pick" qui ouvre le `PredictionSheet` pré-rempli.

### 6.2 Head-to-head challenge

Deux utilisateurs s'affrontent sur le même match. Chacun mise des coins. Le gagnant prend tout. Nécessite une table `challenges` + RPC `create_challenge` + `accept_challenge`.

### 6.3 Prediction consensus

Avant la fermeture des picks, afficher le % d'utilisateurs sur chaque option (ex: "67% misent sur la victoire à domicile"). Données déjà disponibles dans `predictions` — juste une query agrégée.

### 6.4 Rival suggest

Suggérer automatiquement des rivaux de niveau similaire (même division, même win rate). Query sur `leaderboard_snapshots` avec filtre sur `division` et `win_rate`.

### 6.5 Match trading system

`match_trading_system` est déjà en migration 0042. Routes existent dans le router. Mais l'implémentation est partielle. Compléter le flow de trading de positions sur des matchs en cours.

### 6.6 Voice rooms

`voice_rooms_enabled` feature flag existe. Route `/voice-room/:id` existe. Implémentation : stub. Nécessite Agora ou LiveKit SDK.

---

## 7. Priorité recommandée pour S68

En ordre d'impact / effort :

1. **Rate limiting submit-prediction** (0.5j, P0 sécurité)
2. **Apple Sign In** (1j, P0 App Store)
3. **flutter_launcher_icons run** (0.5h, P0 store)
4. **Prediction lock countdown** (0.5j, UX fort)
5. **Streak danger push** (0.5j, rétention forte)
6. **Rivala Protect visible** (1j, rétention + différenciation)
7. **Prediction history screen** (2j, feature manquante évidente)
8. **Badge equip** (1j, feature manquante évidente)
9. **Index DB manquants** (0.5h, perf)
10. **Premium membership screen** (2j, revenu)
