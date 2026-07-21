# S116 — Carte de branchement des données de démo (LOCAL_VIEW)

> Audit read-only rendu par un qa-auditor, condensé ici. Objectif : peupler
> **chaque écran** en local sans backend, pour que le founder juge une app
> vivante et non des skeletons. Prérequis de la passe P10 « local 100 % ».

## Le constat qui commande tout : 3 classes, pas 2

| Classe | Signature | Effet écran | Volume |
|---|---|---|---|
| **A — PEND** | pas de garde session **et** `await` sans `.timeout()` | skeleton **infini** | ~45 |
| **B — VIDE** | `if (userId == null) return <vide>` | écran rendu mais **mort** | ~22 |
| **C — FAIL-SOFT** | garde + fallback typé (`MiningStats.empty`) | cohérent, valeurs à 0 | ~9 |

### ⚠️ Piège n°1 — un `try/catch` ne protège de RIEN ici
Le `catch` ne se déclenche jamais **parce que l'`await` ne se résout jamais**
(le client Supabase local ne throw pas, il PEND). Tous les providers réputés
« fail-soft » mais **sans garde de session** sont en réalité classe A.
→ Seules deux choses sauvent : la **garde de session en amont** (patron
`badges_repository.dart:152-155`) ou un **`.timeout()`**
(`badges_repository.dart:160`). C'est exactement ce qu'encode
`core/demo/demo_mode.dart`.

### ⚠️ Piège n°2 — deux familles de gardes, une seule interceptable
- **Famille P** — `ref.watch(currentUserProvider)` : interceptable par un
  `overrideWith` Riverpod. 8 sites.
- **Famille C** — `_client.auth.currentUser` lu **dans le corps du repo** :
  **non interceptable**. Majoritaire (wallet, prediction, mining_ledger,
  referrals, derby, tipster_roi, marketplace, cosmetics, tipster, power…).

→ **Injecter une fausse session ne peuplerait PAS la famille C.** Le patron
« brancher dans le provider » est le seul uniforme. Décision confirmée.

## Les 10 branchements qui débloquent le plus

| # | Branchement | Fichier:ligne | Écrans débloqués |
|---|---|---|---|
| 1 | `List<RivalaMatch>` (~12 matchs) → upcoming/live/watchLive/byId/watch | `matches_repository.dart:125,129,136,142,148` | **home entier, match hub, derby, HUD live, marketplace** |
| 2 | `leaderboardProvider` → ~50 entrées | `tipster_repository.dart:573` | leaderboard, hall of fame, country-war |
| 3 | `tipstersByFilter` + 4 variantes → ~20 tipsters | `tipster_repository.dart:533-557` | **onglet Explore entier + top_tipster_bar** |
| 4 | `profileProvider` **+ garde écran** | `avatar_repository.dart:223` + `profile_screen.dart:53` | **onglet Profil, tournament hub, avatar shop** |
| 5 | `permanentRoomsProvider` → ~15 salons | `chat_repository.dart:758` | **onglet Chat + active_rooms_row** |
| 6 | `missionsWithProgress` + `activeQuizzes` | `missions_repository.dart:97,101` | **onglet Missions + daily_tasks_ring** |
| 7 | `coinBalanceProvider` → valeur fixe | `supabase_provider.dart:48` | HUD, chips, prediction_sheet, shops (**~6 surfaces, 1 ligne**) |
| 8 | `currentProfileStreamProvider` → 1 Map | `supabase_provider.dart:187` | my_club_card, historique + **débloque tout l'état premium** |
| 9 | `powerStateProvider` | `power_service.dart:205` | my_club_card, trophy cabinet (**seul provider en AsyncError**) |
| 10 | `myPredictionHistory` (join `matches` imbriqué) | `prediction_repository.dart:338` | active_predictions_rail, historique |

**Bonus quasi-gratuits** : `activeStandsProvider` · `myMiningStats`/`miningDashboard`
(`.empty` → `.demo` : l'odomètre passe de 0 à vivant) · `recentCoinTransactions` ·
**`featureFlagProvider`** (une petite Map démo tue la cascade PEND sur
wheel/scratch/shootout/tournament — trois providers font `.future` dessus).

## Pièges à respecter en écrivant les fixtures

- **Jointures** : le mock doit être **imbriqué**, pas plat. Formes exactes :
  tipsters `profiles:user_id{…}` · leaderboard `profiles!inner{…}` puis fusion
  à plat · picks `matches{…}` imbriqué lu tel quel · messages chat 2 niveaux
  `profiles:user_id{… club:club_id{…}}` ré-aplati en `author_*`.
- **Maps brutes** : respecter les clés exactes. `missions` casse en dur sur
  `progress`/`target` non-nullables (`missions_views.dart:215-216`).
- **Streams realtime** : ceux qui passent par un `StreamController` + `refresh()`
  n'émettent **jamais** — `AsyncLoading` éternel même avec un `catch`.
- **Gardes UI avant provider** (C7) : `profile_screen`, `rival_wheel`,
  `shootout` court-circuitaient avant leur provider → **corrigé S116** avec le
  patron `?? (kLocalView ? 'demo' : null)` de `badges_screen.dart:27`.
- **Ne pas toucher** aux fail-soft déjà corrects (badges, wheel segments +
  fallback, `MatchStats.mock`, `DerbyCombo.none`, `MiningStats.empty`…) —
  les re-remplir de valeurs démo **sans changer le contrat**.
- **LAW-27** : deux mocks existants contiennent du français en dur
  (`arena_pulse_provider.dart:17-24`, `matches_repository.dart:162-186`).
  Les nouvelles fixtures privilégient des **littéraux neutres** (noms de
  clubs, nombres) plutôt que des phrases — `copy_audit.py` ne voit que ce
  qu'on lui apprend.
