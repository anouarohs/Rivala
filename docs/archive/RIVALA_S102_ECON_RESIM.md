# S102 — P1-ECON-RESIM : le net coins/jour du farmer ad-max

> 2026-07-04 · Re-simulation demandée par l'audit S102 (« après les 6 slots
> ad→bonus, un joueur ad-max peut dépasser la cible ~200c/j de S91 »).
> **Aucun changement appliqué** — ce doc chiffre et PROPOSE. Tout cap est une
> action founder (valeurs serveur dans `feature_flags`, LAW server-authoritative).

## Valeurs sources (citées migration:ligne)

| Source | Flag / valeur | Réf |
|---|---|---|
| POWER mining | `power_slot_rewards = [25,50,100]`, 3×8h slots/jour | `0117:50` |
| Daily login (J30) | `daily_login_escalator` day_30 = **200** | `0073:8` |
| Ad reward direct | base **25** × cap **8**/jour = **200** | `0136:26,28` |
| Shootout | `shootout_goal_reward = 75`/but | `0036:36` |
| Ad slots (caps/jour) | wheel +2 spins · scratch +1 · quiz retry +1 · daily double +1 · quest double +2 | `0136:36-50` |
| Halving | réduit l'émission POWER dans le temps | `0124` |

Valeurs **seed-dépendantes** (non figées ici, à confirmer sur le catalogue) :
wheel `prize_value` (0037), quiz `reward_perfect/partial/minimal` (0033), totaux
missions quotidiennes (0026/0030). Traitées en fourchette.

## Plafond quotidien J30 ad-max (borne haute défendable)

| Poste | Base | Avec ads | Note |
|---|---|---|---|
| POWER mining 3 slots | 175 | 175 | pré-halving ; ×multiplicateurs streak non comptés |
| Daily login J30 | 200 | ~400 | `ad_daily_bonus_double_cap = 1` → ×2 une fois |
| Ad reward direct | 0 | 200 | 25 × 8 (le cap global rewarded-ad) |
| Shootout (5 tirs, ~3 buts) | ~225 | ~300 | + tirs pub |
| Wheel (1+2 spins) | ~100 | ~300 | prize_value variable |
| Scratch (1+1) | ~60 | ~120 | variable |
| Quiz (+retry) | ~80 | ~160 | reward_perfect variable |
| Missions/quests (+double ×2) | ~150 | ~300 | totaux variables |
| **TOTAL** | **~990** | **~1955** | |

## Verdict

- **La cible S91 « ~200c/j » n'a jamais décrit le total** — c'était le net
  *maîtrisé par les ads* (S91 : « les ads accélèrent le farming, émission ~plate »).
  Le total base J30 est déjà ~990 ; le farmer ad-max quasi-double à **~1950/j**.
- **Le point de vérité de l'audit tient** : les 6 slots ad→bonus (via
  `try_consume_ad_game_bonus`) s'empilent SUR le cap `ad_reward_daily_cap = 8`
  du rewarded direct — deux budgets pub distincts. Un ad-max regarde donc
  bien plus que 8 pubs/jour effectives (8 direct + 2+1+1+1+2 = 7 slots jeux).
- **Ce n'est pas un bug bloquant** (rank reste unbuyable, sinks existent), mais
  l'inflation de l'émission accélère le halving et dilue le ledger d'airdrop.

## Propositions (👤 founder décide — NE PAS appliquer sans validation)

1. **Un budget pub unifié** : faire décompter les slots jeux du même compteur
   que `ad_reward_daily_cap` (un seul plafond ~10-12 pubs/jour, tous usages
   confondus). Chirurgie serveur dans `try_consume_ad_game_bonus` — nouvelle
   migration.
2. **Sinon, borner l'émission ad-max** : ajouter `ad_bonus_daily_coin_cap`
   (~600/j) plafonnant la SOMME des bonus pub jeux, indépendamment des slots.
3. **Re-tune le halving** pour absorber ~2000/j si (1) et (2) sont refusés
   (garde l'émission plate côté offre plutôt que côté demande).
4. Décision requise avant activation `mining_chain_v2` prod (le ledger inflaté
   part sinon dans le snapshot d'airdrop — cf. S98 §B9).

## Ce que je n'ai PAS fait
Aucune valeur `feature_flags` modifiée, aucune migration écrite. Les fourchettes
seed (wheel/quiz/missions) doivent être figées depuis le catalogue prod réel
avant tout cap chiffré définitif.
