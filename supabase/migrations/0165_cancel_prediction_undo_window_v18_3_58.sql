-- ════════════════════════════════════════════════════════════════════════
-- 0165 — S120 R2 : « Annuler 5 s » après un prono.
--
-- SPECS.md §6 (prototype v4) : « ENGAGER → check popIn + **Annuler 5 s** →
-- toast ». L'app n'avait AUCUN chemin d'annulation : ni RPC, ni fonction
-- Edge, ni politique DELETE sur `predictions`. Le bouton n'aurait donc rien
-- pu faire — et un bouton « Annuler » qui n'annule pas est pire que pas de
-- bouton.
--
-- POURQUOI CÔTÉ SERVEUR, ET PAS UN SIMPLE « ne pas envoyer avant 5 s »
-- --------------------------------------------------------------------
-- Retarder l'envoi de 5 s aurait été plus simple. Mais alors le prono
-- n'existe pas pendant ces 5 s : si l'app est tuée, si le réseau tombe, si
-- le match se verrouille dans l'intervalle, le joueur croit avoir engagé et
-- n'a rien. On préfère engager tout de suite — l'état affiché est vrai
-- immédiatement — et offrir une fenêtre de rétractation authentique.
--
-- CE QUE LA FONCTION GARANTIT
-- ---------------------------
--   1. Propriétaire uniquement. `auth.uid()` seul fait foi ; le client ne
--      passe jamais d'identifiant d'utilisateur.
--   2. Uniquement `pending`. Un prono déjà réglé (`won`/`lost`/`void`) ou
--      déjà remboursé ne peut pas être défait — et un second appel est donc
--      inoffensif (idempotence par l'état, pas par un verrou).
--   3. Fenêtre courte, mesurée SUR LE SERVEUR (`created_at`), jamais sur
--      l'horloge du téléphone : une horloge locale se change dans les
--      réglages. L'UI affiche 5 s, le serveur en tolère 15 — la marge
--      absorbe la latence d'aller-retour, elle n'ouvre pas une porte.
--   4. Match non commencé. Au-delà du coup d'envoi, l'information a changé :
--      se rétracter à la 30e minute serait un retour en arrière informé.
--   5. Remboursement EXACT de `stake_coins`, via `credit_coins` — le
--      guichet unique. Raison `pick_refund`, qui existe déjà dans
--      `coin_tx_reason` (0003) et qui est dans la liste d'exclusion du
--      minage (`0123` : « IAP / admin / refund / sink … NEVER mined »).
--      Miser puis annuler en boucle ne fabrique donc aucun bloc.
--   6. Le prono passe à `refunded`, il n'est PAS supprimé. Une ligne
--      effacée ne se relit pas : on garde la trace, l'anti-abus aussi.
--
-- CE QU'ELLE NE FAIT PAS
-- ----------------------
-- Elle ne défait pas les effets de bord d'un booster consommé. Un booster
-- engagé reste engagé : le rendre
-- ouvrirait un cycle miser/annuler pour ré-obtenir un objet consommé. Le
-- client doit donc désactiver l'annulation quand un booster a été utilisé —
-- et la fonction le refuse aussi, par sécurité (on ne fait jamais confiance
-- au client sur une règle d'économie).
--
-- LAW-06 : append-only.
-- ════════════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION cancel_prediction(p_prediction_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id      uuid := auth.uid();
  v_pred         predictions%ROWTYPE;
  v_kickoff      timestamptz;
  v_balance      bigint;
BEGIN
  IF v_user_id IS NULL THEN
    RETURN jsonb_build_object('error', 'NOT_AUTHENTICATED');
  END IF;

  -- `FOR UPDATE` : deux taps rapides sur « Annuler » sont un cas réel.
  -- Sans le verrou, les deux transactions liraient `pending` et
  -- rembourseraient chacune leur tour.
  SELECT * INTO v_pred
    FROM predictions
   WHERE id = p_prediction_id
     FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', 'PREDICTION_NOT_FOUND');
  END IF;

  IF v_pred.user_id <> v_user_id THEN
    -- Même réponse que « introuvable » : ne pas confirmer à un tiers
    -- l'existence d'un prono qui ne lui appartient pas.
    RETURN jsonb_build_object('error', 'PREDICTION_NOT_FOUND');
  END IF;

  IF v_pred.status <> 'pending' THEN
    RETURN jsonb_build_object('error', 'ALREADY_SETTLED');
  END IF;

  -- La prédiction ne garde PAS l'identifiant de l'objet consommé (vérifié :
  -- `submit-prediction` n'insère que `booster_multiplier`). Le signal
  -- disponible est donc le multiplicateur : différent de 1, un booster a été
  -- dépensé. On refuse alors — le rendre ouvrirait un cycle miser/annuler
  -- pour récupérer un consommable.
  IF COALESCE(v_pred.booster_multiplier, 1.0) <> 1.0 THEN
    RETURN jsonb_build_object('error', 'BOOSTER_CONSUMED');
  END IF;

  IF v_pred.created_at < now() - interval '15 seconds' THEN
    RETURN jsonb_build_object('error', 'UNDO_WINDOW_CLOSED');
  END IF;

  SELECT kickoff_at INTO v_kickoff FROM matches WHERE id = v_pred.match_id;
  IF v_kickoff IS NOT NULL AND v_kickoff <= now() THEN
    RETURN jsonb_build_object('error', 'MATCH_STARTED');
  END IF;

  -- L'état d'abord, le remboursement ensuite : si `credit_coins` échoue, la
  -- transaction entière revient en arrière et le prono reste `pending`.
  -- L'ordre inverse laisserait une fenêtre où l'on a rendu les coins sans
  -- avoir fermé le prono.
  UPDATE predictions
     SET status = 'refunded',
         settled_at = now()
   WHERE id = p_prediction_id;

  v_balance := credit_coins(
    v_user_id,
    v_pred.stake_coins,
    'pick_refund',
    p_prediction_id
  );

  RETURN jsonb_build_object(
    'ok', true,
    'refunded', v_pred.stake_coins,
    'balance_after', v_balance
  );
END;
$$;

REVOKE ALL ON FUNCTION cancel_prediction(uuid) FROM public;
GRANT EXECUTE ON FUNCTION cancel_prediction(uuid) TO authenticated;

COMMENT ON FUNCTION cancel_prediction(uuid) IS
  'S120 R2 — rétractation d''un prono dans les 15 s suivant son envoi '
  '(l''UI en affiche 5). Propriétaire seul, `pending` seul, match non '
  'commencé, aucun booster consommé. Rembourse la mise exacte via '
  'credit_coins/pick_refund — raison exclue du minage (0123), donc '
  'miser-annuler ne fabrique aucun bloc. Le prono passe à `refunded`, '
  'jamais supprimé.';
