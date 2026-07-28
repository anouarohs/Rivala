-- ════════════════════════════════════════════════════════════════════════
-- 0164 — S120 P0-3 : GEL de la surface de trading.
--
-- CE QUI EST GELÉ
-- ---------------
-- `app/lib/features/marketplace/` expose trois écrans qui lisent les cotes
-- brutes (`marketplace_repository.dart:18` → `.not('metadata->odds','is',null)`),
-- en dérivent un prix (`match_trade_detail_screen.dart:53`), tracent une
-- courbe (`:93`) et tiennent des positions avec un prix d'achat moyen
-- (`:219`, `:433`). Le tout atteignable en UN TAP depuis un message de chat
-- (`shared_content_bubble.dart:38`).
--
-- POURQUOI
-- --------
--   1. LAW-13 — la doctrine produit est explicite : « gains en coins, jamais
--      de cotes » (CHANGELOG_V4). Ici on affiche des cotes, un prix dérivé et
--      un carnet de positions. C'est la forme visuelle d'un carnet d'ordres.
--   2. Apple 5.3.4 — toute la défense repose sur « monnaie virtuelle, aucun
--      cashout, compétence ». Un écran qui ressemble à une bourse de paris est
--      la première chose qu'un reviewer ouvre. L'absence de cashout reste
--      l'argument fort, mais on ne veut pas le plaider contre nos propres
--      captures d'écran.
--   3. Hors design system — le prototype Claude Design v4.0 n'a AUCUN écran
--      marketplace. Ces trois écrans sont du legacy jamais redesigné.
--
-- GEL, PAS SUPPRESSION
-- --------------------
-- Le code Dart reste en place. Un gel se lève en basculant ce flag et en
-- rétablissant trois routes ; une suppression ne se défait pas. Si la surface
-- rouvre un jour, ce sera avec un vocabulaire conforme (« duel de pronos »,
-- gains en coins, zéro cote affichée).
--
-- POURQUOI UN NOUVEAU FLAG PLUTÔT QUE `marketplace_enabled`
-- ---------------------------------------------------------
-- `marketplace_enabled` (0039) est ambigu : sa description couvre « Arena
-- Marketplace ET Pack Opening », or l'ouverture de packs cosmétiques
-- (`features/profile/arena_marketplace_screen.dart`) est parfaitement
-- légitime et n'a rien à voir avec le trading. Le basculer aurait risqué
-- d'éteindre les packs au passage. `trading_enabled` ne désigne QUE la
-- surface de cotes. (Note : ni l'un ni l'autre n'a de lecteur client à ce
-- jour — `marketplace_enabled` est l'un des flags zombies relevés par
-- l'audit S120 ; le gel réel passe donc par le retrait des routes, ce flag
-- étant l'interrupteur de réouverture.)
--
-- LAW-06 : append-only, 0039 n'est pas éditée.
-- ════════════════════════════════════════════════════════════════════════

INSERT INTO feature_flags (key, value, description)
VALUES (
  'trading_enabled',
  'false',
  'S120 P0-3 — surface de trading (cotes/prix/positions). GELÉE : hors LAW-13, '
  'hors proto v4, risque Apple 5.3.4. Ne couvre PAS l''ouverture de packs.'
)
ON CONFLICT (key) DO UPDATE
  SET value = 'false',
      description = EXCLUDED.description;

COMMENT ON TABLE feature_flags IS
  'Catalogue serveur des interrupteurs produit. v18.3.57 : `trading_enabled` '
  'gèle la surface de cotes (S120 P0-3) — distinct de `marketplace_enabled`, '
  'qui couvre aussi l''ouverture de packs cosmétiques.';
