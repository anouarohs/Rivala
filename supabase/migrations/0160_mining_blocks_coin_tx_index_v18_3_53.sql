-- ════════════════════════════════════════════════════════════════════════
-- 0160 — S116 : index unique sur mining_blocks.coin_tx_id
-- ════════════════════════════════════════════════════════════════════════
-- DEUX BUGS FERMÉS PAR UNE LIGNE. Trouvés par une revue backend externe,
-- vérifiés dans le code avant correction.
--
-- 1. BALAYAGE COMPLET À CHAQUE CRÉDIT DE COINS.
--    Le trigger d'auto-minage teste l'idempotence par
--    `IF EXISTS (SELECT 1 FROM mining_blocks WHERE coin_tx_id = NEW.id)`
--    (0130:80-82). Or `mining_blocks` n'avait d'index que sur `user_id`,
--    `action_type` et `halving_epoch` (0115:324-328) — jamais sur
--    `coin_tx_id`. La contrainte de clé étrangère (0115:320) n'en crée PAS
--    non plus : Postgres indexe la colonne RÉFÉRENCÉE, pas la référençante.
--    Ce EXISTS est donc un Seq Scan sur une table append-only qui ne fait
--    que croître, exécuté DANS la transaction du faucet. Le coût augmente
--    linéairement avec l'historique et finit par bloquer `credit_coins`,
--    donc l'économie entière. C'est un incident différé, pas hypothétique :
--    il est déterministe.
--
-- 2. DOUBLE-MINAGE POSSIBLE (TOCTOU).
--    Le `EXISTS` est une vérification, pas une garantie. Deux crédits
--    concurrents portant le même `coin_tx_id` le franchissent tous les deux
--    et insèrent deux blocs pour une seule transaction de coins. L'index
--    UNIQUE transforme la vérification en invariant tenu par la base.
--
-- Partiel (`WHERE coin_tx_id IS NOT NULL`) : les blocs légitimes sans
-- transaction de coins associée (seed, réparation) restent possibles et
-- n'entrent pas en collision entre eux sur un NULL.
--
-- PAS de CONCURRENTLY : impossible dans un bloc transactionnel, et inutile
-- ici — la table est vide (aucune base de production n'existe encore).
-- C'est précisément le bon moment pour poser cet index : après le premier
-- utilisateur, il faudrait CONCURRENTLY hors transaction.
--
-- LAW-06 append-only : net-new index. 0115 et 0130 restent intactes.
-- ════════════════════════════════════════════════════════════════════════

CREATE UNIQUE INDEX IF NOT EXISTS idx_mining_blocks_coin_tx
  ON mining_blocks (coin_tx_id)
  WHERE coin_tx_id IS NOT NULL;

COMMENT ON INDEX idx_mining_blocks_coin_tx IS
  'S116 — serves the auto-mine idempotency check (0130:80) which was a full '
  'seq scan on an ever-growing append-only table, inside the faucet '
  'transaction. UNIQUE also turns that check into a real invariant: two '
  'concurrent credits sharing a coin_tx_id can no longer both mine a block.';
