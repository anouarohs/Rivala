-- ════════════════════════════════════════════════════════════════════════
-- 0177 — On encaissait un pass qu'on ne pouvait plus livrer (v18.3.72)
-- ════════════════════════════════════════════════════════════════════════
-- MESURÉ le 2026-08-09. Le Battle Pass WC2026 (`0106`) est semé avec :
--
--     starts_at = '2026-06-10'       ends_at = '2026-07-19 23:59:59+00'
--     is_active = true               iap_price_usd = 9.99
--     iap_sku   = 'rivala.pass.wc2026'
--
-- Il est terminé depuis 21 jours. Il est toujours `is_active = true`, et
-- aucune migration ne l'a désactivé.
--
-- ── L'asymétrie, et pourquoi elle coûte de l'argent réel ───────────────
-- Les deux extrémités de la transaction ne posent PAS la même question :
--
--   ACHAT      `unlock_battle_pass_premium` (0106:334-338)
--              WHERE code = 'wc2026' AND is_active = true
--              → aucune borne de date. Réussit.
--
--   LIVRAISON  `claim_battle_pass_tier` (0106:242-247)
--              WHERE is_active = true AND now() BETWEEN starts_at AND ends_at
--              → borne de date. Lève NO_ACTIVE_PASS.
--
-- Conséquence exacte : un joueur paie 9,99 $, `verify-receipt` (l.344-360)
-- reçoit un succès, `user_battle_pass.is_premium` passe à `true` — puis
-- CHAQUE réclamation de palier échoue. On encaisse et on ne livre rien.
--
-- Ce n'est pas une hypothèse : `verify-receipt` sait déjà répondre
-- `PASS_NOT_ACTIVE` (410) quand l'achat est refusé. Le chemin propre existe,
-- il n'est simplement jamais emprunté, parce que le pass est resté actif.
--
-- ── Le correctif est structurel AVANT d'être ponctuel ──────────────────
-- 1. La borne de date entre dans l'ACHAT, en miroir exact de la livraison.
--    Désactiver le pass seul aurait réglé aujourd'hui et laissé l'asymétrie
--    en place pour le prochain pass saisonnier — c'est-à-dire reprogrammé la
--    même perte d'argent à la saison suivante.
--
-- 2. Le pass WC2026 est désactivé. Il est terminé, et le positionnement est
--    passé EVERGREEN après le glissement post-Mondial (S97).
--
-- L'ordre compte : avec la borne de date en place, même un rejeu de `0106`
-- — dont le `ON CONFLICT DO UPDATE SET is_active = true` (0106:104) le
-- réactiverait — ne peut plus rouvrir la caisse. La date, elle, ne se
-- réactive pas.
--
-- ── Ce que ça ne casse pas ─────────────────────────────────────────────
-- Les joueurs ayant déjà `is_premium = true` gardent leur ligne dans
-- `user_battle_pass` : on ne retire rien à personne. Aucun palier n'était
-- réclamable de toute façon depuis le 19 juillet.
--
-- LAW-06 : append-only. `CREATE OR REPLACE` sur la fonction, `UPDATE` de
-- donnée semée — aucune migration éditée, aucun schéma retiré.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. La borne de date entre dans l'achat ───────────────────────────────
-- Corps repris de 0106:326-356, avec la seule condition de fenêtre ajoutée.
-- Le paramètre `code` reste figé sur 'wc2026' comme dans l'original : le
-- généraliser serait un autre lot, et changer deux choses à la fois dans une
-- fonction qui manipule un paiement est précisément ce qu'il ne faut pas
-- faire.
CREATE OR REPLACE FUNCTION unlock_battle_pass_premium(
  p_user_id uuid,
  p_iap_tx_id text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_pass_id uuid;
BEGIN
  SELECT id INTO v_pass_id
    FROM battle_passes
   WHERE code = 'wc2026'
     AND is_active = true
     -- v18.3.72 : miroir exact de `claim_battle_pass_tier`. Sans cette
     -- ligne, on vend hors saison ce que la livraison refuse de servir.
     AND now() BETWEEN starts_at AND ends_at
   LIMIT 1;
  IF v_pass_id IS NULL THEN RAISE EXCEPTION 'NO_ACTIVE_PASS'; END IF;

  INSERT INTO user_battle_pass (user_id, pass_id, is_premium,
                                premium_purchased_at, premium_iap_tx_id)
  VALUES (p_user_id, v_pass_id, true, now(), p_iap_tx_id)
  ON CONFLICT (user_id, pass_id) DO UPDATE SET
    is_premium = true,
    premium_purchased_at = COALESCE(user_battle_pass.premium_purchased_at, now()),
    premium_iap_tx_id = COALESCE(user_battle_pass.premium_iap_tx_id, p_iap_tx_id),
    updated_at = now();

  RETURN json_build_object('success', true, 'pass_id', v_pass_id);
END;
$$;

COMMENT ON FUNCTION unlock_battle_pass_premium(uuid, text) IS
  'v18.3.72 - deblocage premium du battle pass. La fenetre [starts_at, '
  'ends_at] est desormais verifiee A L''ACHAT, en miroir de '
  'claim_battle_pass_tier qui la verifiait deja a la LIVRAISON. '
  'L''asymetrie precedente permettait d''encaisser 9,99 $ pour un pass dont '
  'aucun palier n''etait reclamable. verify-receipt traduit deja '
  'NO_ACTIVE_PASS en PASS_NOT_ACTIVE (410) : le chemin de refus propre '
  'existait, il n''etait jamais emprunte.';

-- ── 2. Le pass WC2026 est terminé ────────────────────────────────────────
-- Depuis le 2026-07-19. Le positionnement est EVERGREEN depuis le glissement
-- post-Mondial (S97), donc il n'a pas vocation à revenir.
-- (`battle_passes` n'a pas de colonne `updated_at` — vérifié : id, code,
--  name_*, description_fr, starts_at, ends_at, total_tiers, iap_sku,
--  iap_price_usd, is_active, created_at. J'avais d'abord écrit un
--  `SET updated_at = now()` qui aurait échoué au déploiement.)
UPDATE battle_passes
   SET is_active = false
 WHERE code = 'wc2026'
   AND is_active = true;
