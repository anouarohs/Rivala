# RIVALA — S117-B · ADDENDUM (halving, monnaie, portée mondiale, local-first)

> Complète le plan S116/S117. **Recentrage founder acté (2026-07-20)** : la
> date de lancement glisse à **septembre**. **Aucun compte Apple/Google,
> aucun Supabase prod, aucune API branchée pour l'instant.** Tout l'effort
> va à **finir et tester l'app en local, de bout en bout, toutes fonctions
> vertes** — ensuite seulement on connecte les services au fur et à mesure.
> La fenêtre stores du plan S117 est **GELÉE** jusqu'à la DoD locale (P10).
>
> Chaque affirmation ci-dessous a été **vérifiée dans le repo** avant d'être
> retenue (règle : vérité repo > docs).

---

## 0. VÉRIFICATIONS (faites, pas supposées)

| Claim | Verdict | Preuve |
|---|---|---|
| Le halving est **vivant**, pas un placeholder | ✅ VRAI | `0115:419-421` : `v_reward = GREATEST(1, (base × mult / power(2, epoch)))` ; epoch = `height / 1 000 000` (`0115:417`, flag `0115:347`) ; `halving_epoch` stampé par bloc (`0115:318`) |
| Vues tokenomics déjà livrées | ✅ VRAI | `0143` : `v_global_mining_supply`, `v_user_mining_ledger` (= base airdrop), `v_mining_reconciliation` (drift), service_role only |
| `$RIV` = token futur, hors-app, « jamais dire crypto in-app » | ✅ VRAI | `RIVALA_v18_2_ECONOMY_WEB3_MASTER_MAP.md:30,102-120,332` |
| Gems (hard currency) | ❌ N'EXISTE PAS | à créer en P1 |
| Stands pricés en USD (→ Stripe-Maroc mort) | ✅ VRAI | `0010:10-12` `price_*_usd numeric` |
| Reset quotidien en UTC (→ casse le hors-MENA) | ✅ VRAI | `0159:60` `IF stats.last_shot_at < current_date` (UTC) |

**Conséquence n°1** : la tokenomics n'est **pas un chantier neuf**. Le
halving décote réellement, la base airdrop se mesure déjà. Reste à **finir**
(unifier le double schéma de hash `mine_block`↔trigger `0123`, tester la
continuité de chaîne, décider si la période de 1M blocs a un sens ou est
dormante) — pas à concevoir.

**Conséquence n°2** : le halving à 1M blocs est **probablement décoratif**.
À l'émission réelle (à mesurer en sim v2), atteint-on 1M blocs dans une vie
d'app ? Si non, soit on aligne l'epoch sur les **saisons** (halving = levier
de rareté saisonnier, lisible), soit on documente qu'il dort jusqu'à un
volume X. **Décision sur la sim, pas à l'intuition.**

---

## 1. MONNAIE — décision tranchée (le brainstorm demandé)

Tu m'as demandé d'arbitrer entre 1 coin et 2 coins, et de proposer des noms
($RIVS, $RIVALA, autre). Voici mon verdict de CTO, aligné sur ta propre
intuition (« un pour le farming, un pour l'achat via les stores ») et sur la
règle d'or F2P.

### Le modèle retenu : **3 couches, une seule à construire maintenant**

| Couche | Nom | Nature | Gagnée | Dépensée | Statut |
|---|---|---|---|---|---|
| **Soft** | **R-Coins** | jeu, off-chain, non-échangeable | farming/mining, jeux, missions, streak | cosmétiques échelle-coins, boucliers, respins | ✅ existe (199 refs) |
| **Hard** | **Gems 💎** | premium, **achetée en IAP uniquement** | **jamais farmée** | cosmétiques premium-only, packs, **stands**, battle pass | 🔨 P1 |
| **Token** | **$RIV** | on-chain, **hors-app**, dormant | airdrop = `lifetime_blocks / total × pool` | wallet externe | 📅 v2, rien in-app |

### Pourquoi ce modèle, et pas les alternatives

**Pourquoi PAS un seul coin.** Un coin unique farmable qui sert AUSSI à
acheter le premium force un dilemme : soit le premium est atteignable
gratuitement (alors personne ne paie), soit on rend le grind atroce (alors
on punit les gratuits). Le hard-currency non-farmable brise ce dilemme —
c'est la règle d'or F2P (V-Bucks, Brawl Stars Gems) et la seule compatible
avec la doctrine maison **« on GAGNE le rang par le skill, on ACHÈTE
l'expression »**.

**Pourquoi PAS `$RIVS` pour le hard.** Réserver le `$` au seul actif
**on-chain** ($RIV). Un hard-currency nommé `$RIVS` ferait croire au joueur
— et au reviewer Apple — que Gems est un crypto-actif échangeable (piège
3.1.1). Gems est un nom générique, universel, traduisible, sans connotation
crypto. Zéro ambiguïté.

**Le bénéfice décisif que je n'aurais pas vu sans l'audit** : Gems
**ressuscite les stands sans Stripe**. Aujourd'hui les stands sont en USD
via Stripe, or Stripe ne fait pas marchand au Maroc → checkout mort. Payer
les stands **en Gems** (créditées par l'IAP Apple/Google, qui gèrent le
Maroc et 175 pays) contourne entièrement le problème. Stripe Atlas devient
un chantier v1.1 optionnel, plus un bloquant.

**Ce qui protège l'airdrop, légalement** : Gems (argent réel dépensé)
n'entre **jamais** dans la base airdrop. Seul l'engagement miné (farming)
compte. On n'a donc **pas vendu de token** — on a récompensé de
l'engagement. C'est exactement ce qui rend un airdrop défendable.

### La porte de sortie (réversibilité)
- Noms 100 % pilotés par i18n : `currency.soft.name` / `currency.hard.name`.
  Renommer Gems → « RIVA Gems » ou « Pitch Gems » = 3 lignes, jamais un
  refactor. **Aucun nom de monnaie en dur.**
- **Flag `gems_enabled`** : on construit les rails Gems maintenant (schéma,
  `credit/debit_gems`, `premium_only`), mais lançables OFF. Si les données
  locales/beta disent « reste en 1 coin », on lance mono-monnaie sans casser
  le build. La porte des 2 monnaies est **ouverte, pas forcée**.

### Ce que P1 construit (rails Gems)
- `profiles.gems_balance` server-only (ajoutée à la liste **server-only** du
  verrou `0156` — jamais écrite par le client).
- `credit_gems` / `debit_gems` SECURITY DEFINER, ledger `gem_transactions`
  séparé, **exclu de l'auto-mine** (Gems ne se minent pas).
- `verify-receipt` crédite des Gems après validation store.
- `cosmetics.premium_only BOOLEAN` (formalise le split DA-2) → payable en
  Gems ; stands re-pricés en Gems.
- UI : 2 soldes distincts (odomètre R-Coins teal · Gems 💎 or).

---

## 2. PORTÉE MONDIALE (le web3 est mondial — nouvelle exigence)

Le socle reste MENA + FR. Le global est un **accélérateur d'acquisition**
via la narrative airdrop (communautés GameFi : SEA, LatAm, Turquie,
Nigéria, Inde). On n'écrit pas un produit mondial — on **retire les
hypothèses qui bloquent le monde** :

- **Fuseaux** : resets quotidiens (roue/scratch/POWER/shootout) et
  countdowns en **heure locale de l'user**, pas UTC (`0159:60` est UTC — un
  joueur à Manille n'a pas minuit à minuit UTC). → P2/P9.
- **Ligues** : auditer `sync-fixtures` — quelles ligues sont whitelistées ?
  Ajouter Brasileirão, Liga MX, Süper Lig, ligues asiatiques (les géos
  web3). → P9.
- **i18n** : EN (primaire) + AR + FR pour v1 ; **préparer les slots** ES /
  PT-BR / TR / ID (structure, pas traduction forcée v1).
- **eCPM** : la sim v2 modélise un **mix géo** (tier-1 rewarded $15-40 vs
  SEA/LatAm $2-5), pas MENA+FR seul.
- **Devise** : les packs IAP s'affichent dans la devise locale via le store
  — vérifier zéro `$` en dur.

---

## 3. GEL DES STORES + PASSE P10 « LOCAL 100 % »

**§3 du plan S117 (fenêtre stores, closed testing, comptes) est GELÉ.** Rien
n'est poussé vers Apple/Google/Supabase-prod tant que l'app n'est pas
complète et testée en local.

### Nouvelle passe P10 — la seule porte vers les stores
Objectif : **l'app entière tourne en local, toutes fonctions vertes**, sur
Supabase local + Flutter (web LOCAL_VIEW / émulateur).
- `supabase start` local : 0001→dernière migration + RLS + EF servies
  (`supabase functions serve`).
- **Seed riche** : un vrai matchday (mock API-Football réaliste), 4 comptes
  (casual/skill/whale/tipster), soldes, picks ouverts+réglés, salons de chat
  peuplés, badges débloqués — pour que **chaque écran ait des données** (le
  « cheap = vide » meurt ici).
- Parcours end-to-end jouables + chronométrés : signup→onboarding→1ᵉʳ
  prono→settle→push(émulé) · POWER→claim→ledger · les 5 jeux→gains→wallet ·
  chat→modération · achat cosmétique R-Coins ET Gems (IAP sandbox).
- `scripts/run_local_full.ps1` : **une commande** lève tout et ouvre l'app.
- **DoD P10 = la DoD complète, entièrement verte en local.** C'est le seul
  feu vert pour rouvrir les démarches stores.

---

## 4. MÉTHODE FABLE 5 (exploiter la puissance max)

- **Research → Plan → Execute → Review → Ship** à chaque passe. Jamais de
  vibe-coding.
- **Subagents spécialisés, consigne d'ATTAQUER** (le pattern S116 a démoli 2
  arguments faux et trouvé 2 P0 réels comme ça) : `econ-tokenomics`,
  `mobile-perf`, `rtl-i18n`, `prediction-market`, `football-data`,
  `design-critic`, `security`. 3-5 en parallèle, contexte propre, tool
  allowlist serré, skills préchargés.
- **≥ 3 sources dont ≥ 1 officielle** avant toute décision d'archi/design.
- **Hooks = loi** (gates exit-2, jamais contournés). **Vérité repo >
  docs**, chaque claim `fichier:ligne`.
- Vérif visuelle EN LIGNE obligatoire (LOCAL_VIEW) ; screenshot canvas
  Flutter → contourner par contact-sheet HTML + mesure pixel (méthode S114).

---

## 5. ROADMAP ENRICHIE — aucune passe ouverte abandonnée

Les passes P1→P13 du master plan S116 restent, réordonnées par le gel
stores. Ajouts (tous cités ci-dessus) :

**P1 (économie) +=** Gems (rails, flag OFF-able) · halving cohérent + testé +
double-hash réconcilié + `verify_mining_chain` · `RIVALA_TOKENOMICS_v1.md`
trilingue + narrative engagement sans mot « token » · périmètre légal token
(US exclu, claim hors-app) · SSV D5 serveur.

**P2 (RTL) +=** timezone-aware (resets/countdowns en heure locale).

**P9 (plateforme) +=** `sync-fixtures` ligues élargies aux géos web3 · sim v2
mix géo eCPM.

**Nouvelle P10** = LOCAL 100 % (§3). **Dernière passe avant tout store.**

---

## CHANGELOG
- 2026-07-20 · v1 — recentrage septembre + local-first ; claims halving/
  tokenomics **vérifiés repo** ; monnaie tranchée (R-Coins/Gems/$RIV, Gems
  flag-gated, résout Stripe-Maroc) ; portée mondiale (timezone, ligues,
  slots i18n, eCPM mix) ; gel stores + passe P10.
