-- ════════════════════════════════════════════════════════════════════════
-- 0171 — Les deux flags de dotation de départ sont un PIÈGE, pas une option
-- ════════════════════════════════════════════════════════════════════════
-- `0170` avait laissé `signup_bonus_coins` (500) et `welcome_bonus_coins`
-- (100) actifs, au motif qu'ils ne contredisaient aucune valeur vivante et
-- rappelaient « une décision produit à prendre ». **C'était une erreur de
-- ma part** : la décision a DÉJÀ été prise, et dans l'autre sens.
--
-- ## Ce que le code raconte, et que je n'avais pas lu
--
-- `app/lib/core/constants/app_constants.dart:16-20` :
--   « S115 — the dead coin constants are GONE, not commented out.
--     `signupBonusCoins = 500` had zero readers but contradicted the founder
--     decision that killed the signup bonus (S114 D2, migration 0156): a
--     booby trap waiting for the next person to "wire it up". »
--
-- `welcome_celebration_overlay.dart:157-162` dit POURQUOI :
--   « It used to celebrate a hard-coded "+50" while the server granted
--     nothing at all (D6): the signup bonus was minted client-side and is
--     now removed entirely, so a fixed amount here would be a plain lie to
--     the player. »
--
-- Autrement dit : la dotation de départ n'a JAMAIS existé côté serveur.
-- C'était une fiction client — l'écran d'accueil fêtait des coins que
-- personne ne créditait. S114 l'a retirée par honnêteté, et S115 a supprimé
-- la constante Dart en la nommant explicitement « a booby trap waiting for
-- the next person to wire it up ».
--
-- Les deux flags sont le dernier morceau de ce piège. Les laisser actifs,
-- c'est laisser croire qu'il suffit de les brancher — alors que ce serait
-- réintroduire, en silence, une décision produit inversée.
--
-- ## Ce que ça n'interdit PAS
--
-- La veille S120 (RIVALA_S120_CROISEMENT_SCOUTS.md §3) apporte un argument
-- SÉRIEUX pour rouvrir le sujet : un solde de départ à zéro coûte ~5 % de
-- D1 et ~7 % de D7 (RCT, n≈575 000). C'est une raison de **redécider**, pas
-- de recâbler. Et la forme importerait : une dotation VERROUILLÉE EN
-- DÉPENSE et non minée à l'octroi récupère l'activation sans créer de
-- faucet ni polluer la chaîne d'airdrop.
--
-- La différence tient en une phrase : rouvrir la question est un travail de
-- produit ; brancher le flag est un accident.
--
-- LAW-06 : aucun fichier existant modifié, UPDATE idempotent.
-- ════════════════════════════════════════════════════════════════════════

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0171 — la dotation de depart a ete SUPPRIMEE par '
                'decision founder (S114 D2). Elle n''a jamais existe cote '
                'serveur : c''etait une fiction client, l''ecran d''accueil '
                'fetait des coins que personne ne creditait. Ne pas '
                'rebrancher ce flag : ce serait inverser une decision '
                'produit en silence. Pour rouvrir le sujet, voir '
                'RIVALA_S120_CROISEMENT_SCOUTS.md §3 (le RCT sur le D1/D7) '
                'et prevoir une dotation VERROUILLEE EN DEPENSE, non minee '
                'a l''octroi.',
  updated_at  = now()
WHERE key IN ('signup_bonus_coins', 'welcome_bonus_coins');
