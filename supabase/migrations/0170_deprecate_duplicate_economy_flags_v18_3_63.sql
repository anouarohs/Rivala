-- ════════════════════════════════════════════════════════════════════════
-- 0170 — Six flags d'économie qui CONTREDISENT la valeur en vigueur
-- ════════════════════════════════════════════════════════════════════════
-- Mesuré le 02/08 (cf. docs/RIVALA_S120_RAPPORT_ECONOMIE.md) : sur les
-- 144 flags semés, 41 n'ont aucun lecteur. La plupart décrivent des
-- fonctionnalités non écrites — c'est de la dette, pas un danger.
--
-- Six sont différents : ils ne sont pas seulement morts, ils **annoncent une
-- règle différente de celle qui s'applique vraiment**. Un opérateur qui lit
-- le catalogue en tire une conclusion fausse ; pire, quelqu'un finira par
-- changer leur valeur en s'attendant à un effet, et n'en aura aucun.
--
--   `shootout_free_limit`   = 5     ← MORT
--   `shootout_free_cap_per_day` = 3 ← LU. Deux règles pour la même limite,
--                                     et c'est la plus stricte qui gagne.
--
--   `ad_coin_topup_amount`  = 50    ← MORT
--   `ad_reward_coins_base`  = 75    ← LU. Un opérateur baissant le premier
--                                     croirait réduire l'émission publicité
--                                     de 33 % ; il ne se passerait rien.
--
--   `cosmetic_price_common/rare/epic/legendary` (1000/5000/15000/40000)
--     ← MORTS, remplacés par le CATALOGUE SERVEUR `cosmetics` (0135), qui
--       porte le prix EN LIGNE aux mêmes valeurs. La doctrine autorise
--       explicitement les deux formes (« prices/rewards live in
--       feature_flags **or server catalogs** ») — mais pas les deux à la
--       fois pour la même chose.
--
-- ## Pourquoi désactiver plutôt que supprimer
--
-- Un DELETE efface la trace : la prochaine session recréerait le flag en
-- toute bonne foi, et on repartirait pour un tour. `is_active = false` +
-- une description qui NOMME la source vivante laisse un panneau à
-- l'endroit exact où quelqu'un ira chercher. La politique RLS de lecture
-- publique filtre déjà sur `is_active = true` (0012:225), donc un client ne
-- les verra plus du tout.
--
-- ## Ce que ce lot ne touche PAS, volontairement
--
-- `welcome_bonus_coins` (100) et `signup_bonus_coins` (500) sont eux aussi
-- morts tous les deux — mais ils ne contredisent AUCUNE valeur vivante : il
-- n'y a simplement pas de dotation de départ. Les désactiver effacerait
-- l'intention. Ils restent actifs, comme rappel d'une décision produit à
-- prendre (le solde de départ à zéro est le seul point du produit contredit
-- par un RCT — cf. RIVALA_S120_CROISEMENT_SCOUTS.md §3).
--
-- LAW-06 : aucun fichier existant modifié, UPDATE idempotent.
-- ════════════════════════════════════════════════════════════════════════

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0170 — la limite en vigueur est '
                '`shootout_free_cap_per_day` (3). Ce flag n''a aucun '
                'lecteur et annonce 5. Ne pas reactiver : modifier '
                'shootout_free_cap_per_day.',
  updated_at  = now()
WHERE key = 'shootout_free_limit';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0170 — la recompense publicite en vigueur est '
                '`ad_reward_coins_base` (75). Ce flag n''a aucun lecteur et '
                'annonce 50. Ne pas reactiver : modifier '
                'ad_reward_coins_base.',
  updated_at  = now()
WHERE key = 'ad_coin_topup_amount';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0170 — les prix cosmetiques vivent dans le '
                'CATALOGUE `cosmetics` (0135), colonne `price`, lue par '
                'unlock_cosmetic(). Ces flags n''ont aucun lecteur. Ne pas '
                'reactiver : modifier la ligne du catalogue.',
  updated_at  = now()
WHERE key IN (
  'cosmetic_price_common',
  'cosmetic_price_rare',
  'cosmetic_price_epic',
  'cosmetic_price_legendary'
);

-- Trace lisible côté base : à quoi sert ce lot, sans avoir à ouvrir le
-- fichier de migration.
COMMENT ON TABLE feature_flags IS
  'Interrupteurs et valeurs d''economie, server-authoritative. 0170 : six '
  'flags passes en is_active = false parce qu''ils CONTREDISAIENT la valeur '
  'reellement appliquee (shootout, recompense pub, prix cosmetiques). Leur '
  'description nomme la source vivante. Avant d''ajouter un flag, verifier '
  'qu''un precedent ne dort pas deja pour le meme besoin.';
