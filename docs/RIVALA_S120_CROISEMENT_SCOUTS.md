# S120 — Croisement des scouts : ce que la recherche a établi, et ce que le code dit

> Quatre scouts partis sur des sujets différents (marchés de prédiction,
> économie web3, dopamine/réglementation, classement tipster). Ce document
> existe parce que leurs conclusions ne vivaient QUE dans une conversation —
> ce qui viole la règle maison « un audit rendu = un doc condensé committé ;
> la session suivante lit le doc, ne refait pas l'audit ».
>
> **Statut des sources.** Tout ce qui est marqué ✅ VÉRIFIÉ a été relu dans le
> code de ce dépôt, avec `fichier:ligne`. Tout ce qui est marqué 📄 SOURCÉ
> vient de la veille web des scouts et n'a PAS été revérifié ici : à traiter
> comme une piste solide, pas comme un fait établi. Ne pas confondre les
> deux — c'est la différence entre décider et parier.
>
> Dernière re-mesure : **02/08/2026**.

---

## 1. Le fait qui réorganise la roadmap : les coins sont achetables

Trois scouts convergent sur une même décision structurelle — garder les coins
NON achetables fait sortir de plusieurs régimes réglementaires d'un coup.
Ce n'est pas notre état.

### ✅ VÉRIFIÉ dans le code

| Constat | Où |
|---|---|
| **5 packs de coins actifs**, de 100 coins / 0,99 $ à 10 500 coins / 49,99 $ | `0017_seed_feature_flags.sql:33-37` |
| `verify-receipt` **crédite `profiles.coins_balance`** de `coins + bonus_coins` | `supabase/functions/verify-receipt/index.ts:19`, `:177` |
| **Un seul solde, fongible.** Aucune colonne `purchased_*` / `earned_*` nulle part — 132 occurrences de `coins_balance`, zéro séparation | migrations, mesuré |
| Donc **un coin acheté peut faire tourner la roue** : `wheel_spin_cost` débite ce même solde | `0037_wheel_system.sql`, `functions/wheel-engine/` |

> ⚠️ **Correction de citation.** La session du 01/08 situait les packs en
> `0007_economy.sql:32-38`. Faux : `0007` définit la TABLE (`sku`,
> `price_usd`…), les produits sont semés en `0017`. Le fait tient, la
> référence était mauvaise.

### ✅ Le point qui sauve le dossier, et il était déjà codé

Les coins achetés **n'entrent pas dans la chaîne de minage** :
`iap_purchase`, `iap_refund`, `admin_adjust` et les remboursements sont
exclus (`0130:72`, intention documentée en tête de `0123`). On ne peut pas
**acheter sa place dans l'airdrop**. Bonne décision, déjà prise, à ne pas
régresser.

### 📄 SOURCÉ — ce que le mot « purchase » réveille

| Règle | Conséquence si on vend des coins |
|---|---|
| Apple 3.1.1 — odds des objets aléatoires *for purchase* | Afficher les probabilités de la roue et du scratch devient **obligatoire**, pas optionnel |
| Apple 3.1.1 — « currencies purchased via IAP may not expire » | L'expiration saisonnière des coins devient illégale **sur la part achetée**. C'est le puits le plus efficace du catalogue, et il nous serait fermé |
| PEGI (juin 2026) — *paid random items*, « prize wheels » nommées | PEGI 16 minimum. Non bloquant à 18+, mais ferme la porte au mainstream |
| ASA (UK), surveillance depuis le 26/05/2026 | Mention « contains loot boxes » en tête de fiche store ; « offers in-app purchases » jugé insuffisant |
| CPC Key Principles (UE) | Prix en argent réel, montant exact, rétractation 14 j |

### La tension interne, à trancher par le founder

La doctrine S91 dit **« BUY expression, never power »**. Or vendre des coins
qui servent à poser un prono, **c'est vendre du pouvoir**. Le catalogue
contredit donc la doctrine écrite, aujourd'hui, en production.

- **Option A — garder la vente de coins.** Il faut alors afficher les
  probabilités (roue, scratch), renoncer à l'expiration saisonnière sur la
  part achetée, et assumer PEGI 16 + la mention loot box.
- **Option B — cesser de vendre des coins.** L'IAP ne vend plus que premium
  et cosmétiques. Recolle la doctrine au code, **rouvre l'expiration
  saisonnière comme puits**, et sort des cinq régimes d'un coup. Coûte une
  ligne de revenu.

C'est un arbitrage **économique**, pas technique. Rien de ce qui touche au
billing ne devrait être écrit avant qu'il soit tranché.

---

## 2. Airdrop : pondérer l'ÉVÉNEMENT, jamais le STOCK

📄 Un airdrop pondéré par le SOLDE rend le hoarding rationnel : tous les
puits meurent, et l'IAP avec eux (pourquoi dépenser ce qui sera compté ?).

✅ Le bon socle existe déjà : la chaîne enregistre **l'événement de gain**
(`mining_blocks`), pas le stock. Reste à écrire la règle noir sur blanc :
**pondérer `mining_blocks`, jamais `coins_balance`.** Tant que ce n'est pas
écrit, rien n'empêche une future session de faire le contraire « parce que
c'est plus simple ».

---

## 3. Le solde de départ à zéro

📄 Un solde de départ à zéro coûte ~5 % de D1 et ~7 % de D7 — RCT, n≈575 000,
sur Top Eleven (un jeu de manager de foot, donc population comparable).

✅ Notre compte neuf est à 0 par décision anti-farm (`0156`).

⚠️ **Les deux raisonnements ne s'opposent pas** : l'anti-farm vise le
multi-compte, pas le solde. Une **dotation verrouillée en dépense**, non
minée à l'octroi, récupère l'activation sans créer de faucet ni polluer la
chaîne. C'est le seul point du produit contredit par un RCT de cette taille.

---

## 4. Push — ⚠️ RÉFUTÉ à la mesure du 02/08

📄 Le scout concluait : « Zéro push = zéro canal de reprise. Contextuel vs
générique : 14,4 % vs 4,19 % d'ouverture. » Il classait ça 🔴 comme le plus
gros levier absent.

✅ **Mesuré : le push EXISTE et est monté.**

- `firebase_messaging: ^15.0.0` dans `app/pubspec.yaml:57`
- `app/lib/core/services/notification_service.dart` — écrit ET appelé, depuis
  `app/lib/core/router/app_router.dart:573`
- `0113_reactivation_push_cron.sql` — le cron de reprise existe

Ce qui reste vrai du constat : rien ne prouve que les push envoyés soient
**contextuels** plutôt que génériques, ni qu'un plafond de cadence existe.
C'est une question de CONTENU et de règles d'envoi, pas d'infrastructure —
un chantier bien plus petit que ce que la fiche annonçait.

**Leçon** : un scout qui ne trouve pas une fonctionnalité conclut à son
absence. Vérifier dans le dépôt avant de planifier sa construction.

---

## 5. Fragmentation des salles de chat

📄 Loi du 1-9-90 : il faut ~100 présents pour 1 auteur. Nos salles sont
découpées par match × ligue × pays × continent. Une salle de match à
12 présents produit **statistiquement zéro message** — ce n'est pas la
modération qui tue une communauté à ce stade, c'est la fragmentation.

Piste : fusion **adaptative** des salles sous un seuil de présence, avec
éclatement quand l'affluence le justifie.

---

## 6. 🔴 Blocage founder — entité de facturation

📄 Le Maroc n'est pas une localisation marchande Google Play. Une entité
marocaine **ne peut pas encaisser d'IAP** sur ~90 % du parc cible.

Conditionne tout le billing. À trancher avant d'écrire une ligne de code de
paiement — c'est la phase 0 avec l'arbitrage §1.

---

## 7. Classement tipster : le substitut au CLV

📄 ROI, hit-rate et unités sont **manipulables** (choisir des cotes extrêmes
suffit à décorréler le score de la compétence). Le **score de Brier relatif
à la foule** ne l'est pas.

Substitut au CLV sans cotes de bookmaker : **la probabilité implicite de la
foule Rivala au coup d'envoi**. Zéro dépendance externe, zéro risque LAW-13
(aucune cote de bookmaker n'entre dans le produit).

---

## Roadmap qui en découle

**Phase 0 — les deux arbitrages qui conditionnent le reste.** §1 (vendre ou
non des coins) et §6 (entité de facturation). Tant qu'ils ne sont pas
tranchés, **tout code de billing et toute décision de puits sont du travail
à risque**.

**Phase 1 — activation et reprise de contact.**
§3 dotation J0 verrouillée en dépense · §5 fusion adaptative des salles ·
règles de cadence et de contexte sur le push (l'infra existe déjà, cf. §4) ·
affichage des probabilités roue/scratch — **obligatoire en option A, et
avantage de confiance gratuit en option B**.

**Phase 2 — hygiène mesurée.**
Tri des **41 flags zombies** (chiffre re-mesuré le 02/08 ; le tableau disait
13, la session du 01/08 disait 55) · codes serveur stables au lieu du
français · §2 règle d'airdrop écrite.

**Phase 3 — ce qui reste.**
~~Next 15~~ ✅ `21da38b` · ~~pages légales EN/AR~~ ✅ `d5999db` ·
~~Sentry~~ ⚠️ le CODE existe (`main.dart`, garde `SENTRY_DSN`) — il manque
le DSN, donc une action founder · couverture démo des 3 jeux inertes ·
les 3 crons qui portent encore `YOUR_PROJECT_REF`.
