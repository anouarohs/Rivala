# S102 — Simulation économique multi-profils (5000 users × 90 jours)

> 2026-07-05 · Monte-Carlo sur les VRAIES valeurs serveur (chaque constante
> citée migration:ligne). Script : `scratchpad/econ_sim.py` (seed 1729,
> reproductible). But : vérifier que l'économie est cohérente et dynamique
> à travers des profils différents, + auditer la nav/IA au passage.

## Méthode
5000 users tirés sur 6 personas pondérés, 90 jours, actions quotidiennes
stochastiques (proba d'ouverture, intensité jeux, intensité pub, premium,
propension aux sinks, churn quotidien). Émission = somme des vraies
récompenses ; sinks = cosmetic ladder (1k/5k/15k/40k, 0135) + shields
(200c, 0049) + scratch payant (200c, 0072). Constantes : POWER
`[25,50,100]` (0117), escalator `{j1:10…j30:200}` (0073), ad direct
`25×cap 8` (0136), shootout `75×5 tirs` (0036), roue EV≈52 sur la table
`wheel_probability_table` (0073), missions `[10,20,25,30,50]` (0026).

## Résultats

| Persona | part | net/jour | p90/j | solde D90 | pubs/j | rétention D30 |
|---|---|---|---|---|---|---|
| Casual-dropout | 40% | **176** | 279 | 2 045 | 0.1 | 12% |
| Casual-regular | 28% | 436 | 491 | 22 312 | 0.2 | 72% |
| Skill-player | 15% | 609 | 674 | 30 970 | 0.6 | 87% |
| Ad-max-farmer | 8% | **1 159** | 1 259 | 52 060 | 4.9 | 96% |
| Whale-premium | 5% | 800 | 901 | 21 368 | 0.5 | 89% |
| Social-referrer | 4% | 383 | 430 | 14 835 | 0.4 | 81% |

**Émission totale** : 156 M coins · **Sinks** : 67 M (**43%** de l'émission) ·
**Net circulant** : 89 M. **Rétention globale** : D1 74 · D7 67 · D30 53 · D90 42.

## Ce que ça valide (cohérent + dynamique)
1. **Gradient de récompense monotone & lisible** : dropout 176 → casual 436
   → skill 609 → whale 800 → ad-max 1159. Chaque profil gagne PLUS que le
   moins engagé : la boucle récompense l'engagement sans jamais inverser
   l'ordre. Sain.
2. **Le nouveau joueur (dropout) est à ~176/j** — tout près de la cible S91
   ~200 : l'onboarding paie « juste ce qu'il faut », pas d'inflation D1.
3. **La rétention est monotone et crédible** (pas de falaise post-événement —
   le positionnement evergreen tient, contrairement au cliff Notcoin/Hamster).
4. **Les sinks absorbent 43%** : le cosmetic ladder + shields font un vrai
   travail de drain — les coins ont une pression de valeur (bon pour « les
   coins semblent précieux »).

## Risques confirmés (P1, founder-gated)
1. **Émission engagée > cible** : les profils réguliers/skill/whale tournent
   à 400-800/j, bien au-dessus du « ~200 » — le ~200 ne décrivait que le
   casual. L'émission globale est plus haute que prévu.
2. **Ad-max à ~1159/j** (mean) → confirme le [RIVALA_S102_ECON_SIM] et
   [ECON_RESIM] : les slots pub s'empilent. 8% des users seulement, mais
   ils gonflent le ledger d'airdrop.
3. **57% de l'émission n'est pas drainée** → accumulation nette. Avant
   d'activer `mining_chain_v2` prod, trancher le cap (chip founder posé).
   Piste sim-validée : un `ad_bonus_daily_coin_cap` ~600 ramènerait l'ad-max
   dans la fourchette skill-player sans toucher les autres profils.

## Audit nav / IA (au passage)
- **5 onglets** (StatefulShellRoute, app_router 252-357) : `/` Accueil ·
  `/explore` Explorer (tipsters) · centre = FAB R-Coin (mining/arcade) ·
  `/chat` Salons · `/profile` Profil. Cohérent avec le remap S97.
- 🔴→✅ **BUG TROUVÉ + CORRIGÉ** (81bcbd6) : la bottom nav rendait
  `HOME/EXPLORE/CHAT/PROFILE` en anglais MAJUSCULES hardcodés sur une app
  fr/ar — le mélange de langues interdit, sur l'élément le plus visible.
  Câblé aux clés `nav.*` existantes (Accueil/Explorer/Salons/Profil).
- **Ordre des surfaces home** (home_screen 76-182) cohérent S97, tout en
  données réelles/dynamiques : AppBar → hero match unique → prédictions
  actives → derby du jour → section LIVE → underdog → TOTW → top tipster →
  picks vedette → salons actifs. Pas de banner-soup, un seul hero au-dessus
  de la ligne de flottaison.

## Verdict
Économie **cohérente et dynamique** à travers les profils (gradient sain,
rétention crédible, sinks actifs). Un point d'attention chiffré : l'émission
engagée + ad-max dépasse la cible historique → décision de cap founder AVANT
la prod chain v2. Nav/IA cohérentes après le fix du mélange de langues.
