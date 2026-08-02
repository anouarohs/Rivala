-- ════════════════════════════════════════════════════════════════════════
-- 0166 — submit-prediction devient server-authoritative (v18.3.59)
-- ════════════════════════════════════════════════════════════════════════
-- La doctrine dit : « prix et récompenses vivent dans `feature_flags` ou
-- des catalogues serveur, JAMAIS en dur dans le client ». `submit-prediction`
-- est la fonction Edge économiquement la plus importante — et la SEULE qui
-- ne lisait AUCUN flag. Tout y était constant :
--
--     MIN_STAKE = 10 · MAX_STAKE = 1000 · LOCK_MINUTES = 5
--     RATE_LIMIT_WINDOW_MINUTES = 60 · RATE_LIMIT_MAX_PREDICTIONS = 20
--
-- Cette migration n'ajoute que des BOUTONS. Chaque valeur semée ici est
-- exactement la constante en vigueur aujourd'hui, donc le comportement est
-- rigoureusement identique tant que personne ne touche à un flag. C'est
-- volontaire : on rend l'économie pilotable sans la modifier, pour que ce
-- lot soit vérifiable comme une non-régression pure.
--
-- ── Le cas à part : `picks_per_day_limit` ──────────────────────────────
-- Ce flag est semé depuis 0017 (`'30'`, « Max picks per user per day ») et
-- n'a JAMAIS eu de lecteur. Il ne dormait pas en doublon d'une limite codée
-- ailleurs : le plafond QUOTIDIEN n'existait tout simplement pas. Le seul
-- garde-fou en place est un anti-flood HORAIRE (20 pronos / 60 min), qui est
-- un autre bouton pour un autre problème — il arrête une rafale, il n'arrête
-- pas quelqu'un qui pose 200 pronos étalés sur la journée.
--
-- C'est le type de dette le plus coûteux : un interrupteur déclaré qui
-- n'éteint rien donne l'illusion d'un contrôle. L'audit du soir en a compté
-- 55 de cette famille sur 139 flags — celui-ci est le premier repris, parce
-- qu'il protège le cœur skill.
--
-- ── Pourquoi 'refunded' ne consommera pas de slot ──────────────────────
-- 0165 a introduit `cancel_prediction` (fenêtre d'annulation de 15 s serveur).
-- Un prono rétracté dans cette fenêtre ne doit pas brûler un slot quotidien :
-- l'annulation ne fait que rembourser, elle ne crédite rien, donc il n'y a
-- aucun farm à fermer. Punir la rétractation ne protégerait rien et
-- dissuaderait d'utiliser une fonctionnalité qu'on vient d'écrire.
-- La règle est appliquée côté Edge Function (comptage), pas ici.
--
-- LAW-06 : append-only. Rien n'est édité, on n'INSÈRE que des clés neuves,
-- et `ON CONFLICT DO NOTHING` rend la migration rejouable sans effet.
-- ════════════════════════════════════════════════════════════════════════

INSERT INTO feature_flags (key, value, description) VALUES
  ('prediction_min_stake', '10',
   'v18.3.59: mise minimale d''un prono, en coins. Ancien MIN_STAKE en dur '
   || 'dans submit-prediction. Le client reçoit la valeur dans les details '
   || 'de l''erreur INVALID_STAKE ({min}), donc la modifier suffit a changer '
   || 'le message affiche.'),

  ('prediction_max_stake', '1000',
   'v18.3.59: mise maximale d''un prono, en coins. Ancien MAX_STAKE en dur. '
   || 'Interpole dans INVALID_STAKE ({max}).'),

  ('prediction_lock_minutes', '5',
   'v18.3.59: minutes avant le coup d''envoi ou les pronos se ferment. '
   || 'Ancien LOCK_MINUTES en dur. Interpole dans MATCH_LOCKED '
   || '({lock_minutes}) — le message utilisateur suit donc le flag.'),

  ('prediction_rate_limit_window_minutes', '60',
   'v18.3.59: fenetre glissante de l''anti-flood horaire, en minutes. '
   || 'Ancien RATE_LIMIT_WINDOW_MINUTES en dur.'),

  ('prediction_rate_limit_max', '20',
   'v18.3.59: nombre max de pronos dans la fenetre anti-flood. Ancien '
   || 'RATE_LIMIT_MAX_PREDICTIONS en dur. NE PAS confondre avec '
   || 'picks_per_day_limit : celui-ci arrete une rafale, l''autre plafonne '
   || 'la journee entiere.')
ON CONFLICT (key) DO NOTHING;

-- `picks_per_day_limit` existe deja (0017). On ne le re-insere pas — on
-- documente seulement qu'il cesse d'etre orphelin a partir de v18.3.59.
COMMENT ON TABLE feature_flags IS
  'Catalogue serveur de l''economie. v18.3.59 : submit-prediction lit '
  || 'desormais prediction_min_stake / prediction_max_stake / '
  || 'prediction_lock_minutes / prediction_rate_limit_window_minutes / '
  || 'prediction_rate_limit_max / picks_per_day_limit. Avant cette version '
  || 'ces six valeurs etaient en dur dans la fonction Edge, et '
  || 'picks_per_day_limit n''avait aucun lecteur.';
