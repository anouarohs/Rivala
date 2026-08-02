-- ════════════════════════════════════════════════════════════════════════
-- 0167 — `coin_economy_paused` cesse d'être une décoration (v18.3.60)
-- ════════════════════════════════════════════════════════════════════════
-- Le flag est semé depuis 0017 :
--
--     ('coin_economy_paused', 'false', 'Pause all coin transactions (emergency)')
--
-- Mesuré le 2026-08-01 : ZÉRO lecteur. Ni client, ni fonction Edge, ni SQL.
-- Le coupe-circuit d'urgence de l'économie ne coupait rien. C'est la pire
-- espèce de dette : le jour d'un incident — un exploit de farm, une boucle
-- de crédit qui s'emballe — on croit avoir un bouton, on l'actionne, et
-- l'émission continue. On perd le temps qu'on croyait avoir acheté.
--
-- ── Où le poser ────────────────────────────────────────────────────────
-- Au robinet unique. La doctrine dit : « `credit_coins` est le seul faucet ;
-- les puits débitent `coins_balance` et insèrent un `coin_transactions`
-- négatif ». Vérifié avant d'écrire : `credit_coins` n'est JAMAIS appelé avec
-- un montant négatif, les puits ne passent pas par lui. Le garder positif
-- rend la règle simple — mettre en pause, c'est arrêter d'ÉMETTRE.
--
-- ── Ce qui passe quand même, et pourquoi ───────────────────────────────
-- Un coupe-circuit ne doit jamais piéger l'argent d'un joueur. Quatre
-- familles restent donc autorisées, même en pause :
--
--   · pick_refund, chat_bypass_refund, iap_refund — ce sont des RETOURS.
--     Les bloquer laisserait des coins bloqués dans un état intermédiaire :
--     débités au joueur, jamais rendus. On casserait des soldes en croyant
--     les protéger. `pick_refund` est en plus le chemin de `cancel_prediction`
--     (0165), c'est-à-dire une fonctionnalité qu'on vient d'écrire.
--
--   · iap_purchase — le joueur a payé en ARGENT RÉEL. Refuser le crédit
--     reviendrait à encaisser sans livrer. Ce n'est pas une question
--     d'économie de jeu, c'est une question de ne pas prendre l'argent de
--     quelqu'un sans contrepartie.
--
--   · admin_adjust — c'est l'outil de l'opérateur. Pendant un incident,
--     c'est précisément le moment où il faut pouvoir corriger un solde à la
--     main. Un coupe-circuit qui désarme aussi les secours est un piège.
--
-- Tout le reste — gains de prono, roue, tir au but, gratter, quiz, missions,
-- connexion quotidienne, parrainage, pubs récompensées — est arrêté. C'est
-- exactement la surface qui alimente `mining_blocks`, donc l'airdrop : mettre
-- en pause gèle aussi l'inscription de nouvelles créances dans la chaîne.
--
-- ── Sécurité de conception ─────────────────────────────────────────────
-- `is_active` est filtré, comme dans submit-prediction (0166) : la RLS ne
-- montre aux clients que les flags actifs, mais cette fonction est SECURITY
-- DEFINER et verrait un flag désactivé. Un flag désactivé = économie NON en
-- pause : le défaut penche du côté qui laisse le jeu tourner, jamais du côté
-- qui le gèle par accident de configuration.
--
-- LAW-06 : append-only. `CREATE OR REPLACE` sur une fonction est le chemin
-- autorisé ; aucune migration existante n'est éditée. Le corps repris est
-- celui de 0033 (définition en vigueur), à l'identique, plus la garde.
--
-- NON TESTÉ AUTOMATIQUEMENT : ce dépôt n'a pas de harnais de test SQL (les
-- tests sont Flutter). La valeur par défaut du flag reste 'false', donc le
-- comportement est inchangé tant que personne ne l'actionne — mais la garde
-- elle-même n'a pas été exercée par un test. À vérifier à la main sur une
-- branche Supabase avant de compter dessus en incident.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION credit_coins(
  p_user_id   uuid,
  p_amount    int,
  p_reason    text,
  p_reference_id uuid
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_balance_after bigint;
  v_paused boolean;
BEGIN
  -- ── Coupe-circuit d'urgence ──
  -- Lu à chaque crédit : c'est une lecture par clé primaire sur une table
  -- minuscule, et un coupe-circuit mis en cache serait un coupe-circuit qui
  -- met du temps à couper.
  -- Les deux écritures sont acceptées : `true` (booléen JSON, la forme semée)
  -- et `"true"` (chaîne JSON), parce qu'un opérateur qui tape la valeur à la
  -- main en pleine urgence n'a pas à connaître la différence. Un coupe-circuit
  -- qui rate sur une subtilité de guillemets est exactement la panne qu'on
  -- corrige ici. Toute autre valeur = pas en pause.
  SELECT COALESCE(
           value = 'true'::jsonb OR lower(value #>> '{}') = 'true',
           false
         )
    INTO v_paused
    FROM feature_flags
   WHERE key = 'coin_economy_paused'
     AND is_active = true;

  IF COALESCE(v_paused, false)
     AND p_reason NOT IN (
       'pick_refund',          -- retour d'une mise annulée (0165)
       'chat_bypass_refund',   -- retour d'un contournement de chat
       'iap_refund',           -- retour d'un achat
       'iap_purchase',         -- payé en argent réel : on doit livrer
       'admin_adjust'          -- outil de l'opérateur pendant l'incident
     )
  THEN
    RAISE EXCEPTION
      'COIN_ECONOMY_PAUSED: emission halted by feature flag (reason=%)',
      p_reason
      USING HINT = 'Set feature_flags.coin_economy_paused to false to resume.';
  END IF;

  UPDATE profiles
     SET coins_balance = coins_balance + p_amount,
         updated_at    = now()
   WHERE id = p_user_id
  RETURNING coins_balance INTO v_balance_after;

  INSERT INTO coin_transactions(user_id, amount, balance_after, reason, reference_id)
  VALUES (p_user_id, p_amount, v_balance_after, p_reason::coin_tx_reason, p_reference_id);

  RETURN v_balance_after;
END;
$$;

COMMENT ON FUNCTION credit_coins(uuid, int, text, uuid) IS
  'Robinet unique de l''economie. v18.3.60 : honore coin_economy_paused '
  '(0017), qui n''avait aucun lecteur depuis sa creation. En pause, seuls '
  'les retours (pick_refund / chat_bypass_refund / iap_refund), les achats '
  'reels (iap_purchase) et l''outil operateur (admin_adjust) passent — un '
  'coupe-circuit ne doit jamais pieger l''argent d''un joueur.';

-- Les GRANT de 0033 restent en vigueur (CREATE OR REPLACE ne les touche pas) :
-- REVOKE ALL FROM PUBLIC/authenticated/anon, GRANT EXECUTE TO service_role.
-- On les re-affirme pour que cette migration soit lisible seule.
REVOKE ALL ON FUNCTION credit_coins(uuid, int, text, uuid)
  FROM PUBLIC, authenticated, anon;
GRANT EXECUTE ON FUNCTION credit_coins(uuid, int, text, uuid) TO service_role;
