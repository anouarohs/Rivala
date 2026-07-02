# RIVALA S98 — Plan B9 : chaîne de minage airdrop-grade (HUMAN-GATED)

> **Statut : PLAN — aucune ligne du hot-path ne sera modifiée sans feu vert
> explicite du founder.** Ce document est le livrable de l'étape 1 du sprint.

## 1. Le problème exact (constaté au code, pas supposé)
1. **Deux schémas de hash écrivent la même table** : `mine_block` (0115:~430)
   et le trigger auto-mine (0123:140-146) construisent des payloads différents
   → un vérificateur unique ne peut PAS recalculer la chaîne.
2. **Le prev-link n'est pas sérialisé** : `SELECT MAX(block_height)` puis
   `INSERT` sans verrou (0123:124-137 le documente lui-même) → deux crédits
   concurrents partagent le même `prev_block_hash` → **une forêt, pas une
   chaîne**.
3. **Les échecs de mint sont avalés** (`WHEN OTHERS → RAISE NOTICE`,
   0123:171-173) → l'émission (`coins_balance`) et le ledger divergent sans
   alerte. Les vues drift (`0143`) MESURENT cette divergence mais rien ne
   l'empêche.
4. Le payload inclut `now()` → même sans race, la chaîne n'est pas
   re-vérifiable de façon déterministe.

## 2. La solution proposée (une écriture, un schéma, un verrou)
**Un writer unique** `append_mining_block(...)` (nouvelle migration `0151+`) :
- `pg_advisory_xact_lock(hashtext('mining_chain'))` — sérialise le lien de
  chaîne dans la transaction (relâché automatiquement au commit/rollback).
- Payload **canonique et déterministe** (un seul schéma, SANS timestamp) :
  `sha256(height || user_id || amount || coin_tx_id || prev_hash || epoch)`
  → n'importe quel vérificateur peut recalculer toute la chaîne v2.
- **Zéro silent-drop** : on garde « ne jamais bloquer le crédit », mais tout
  échec insère une ligne dans `mining_block_failures` (coin_tx_id, erreur,
  horodatage) → réparable + alertable, plus jamais invisible.
- Le trigger 0123 (v2) et `mine_block` **délèguent tous deux** à ce writer →
  un seul chemin d'écriture pour toujours.

**Rollback instantané** : flag `mining_chain_v2` (défaut **OFF**). Le trigger
teste le flag : OFF → ancien chemin inchangé. Toute régression (latence,
deadlock) = flip du flag, zéro déploiement.

**Contention (analysée)** : le verrou global n'est tenu que le temps d'un
INSERT (~ms). Une chaîne est **par nature** sérielle — c'est le but. Débit
borné à quelques centaines de blocks/s : très au-dessus du besoin au launch.

## 3. L'historique (décision produit incluse dans le GO)
On ne réécrit PAS l'historique (LAW-23). La chaîne devient **autoritaire à
partir de la hauteur d'activation v2** (« checkpoint genesis-2 »). Pour tout
ce qui précède : la **source de vérité airdrop = `coin_transactions`**,
réconciliée par les vues drift `0143` (qui quantifient déjà l'inflation B5 et
les drops historiques). C'est exactement ce que les L2 font avec leurs
upgrades de séquenceur.

## 4. Séquence d'exécution (après ton GO)
1. `0151` : table `mining_block_failures` + writer + flag OFF + trigger v2.
2. Gates (audit_migrations / analyze n/a / i18n n/a) + commit atomique.
3. Activation staging → observer `v_mining_reconciliation.drift` (doit rester
   à 0 pour tout nouveau crédit) + latence des crédits.
4. Activation prod (flag ON) — réversible à tout instant.
5. `RIVALA_TOKENOMICS_v1` trilingue (fr/en/ar) : explication honnête du
   ledger, du checkpoint v2, du earned-vs-purchased, et de ce que l'airdrop
   promet / ne promet PAS (pas de valeur monétaire garantie — LAW-13).

## 5. Ce que je demande
**Un GO explicite sur : (a) le design §2, (b) la décision checkpoint §3.**
Sans GO, rien du hot-path ne bouge. Effort estimé après GO : L (1 migration +
1 doc trilingue + observation staged).
