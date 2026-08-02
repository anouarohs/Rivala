-- ════════════════════════════════════════════════════════════════════════
-- 0169 — Le plafond quotidien des missions cesse d'être une décoration
-- ════════════════════════════════════════════════════════════════════════
-- `mission_daily_reward_cap` est semé depuis `0073` — « Mission daily reward
-- cap: 500 → 200 » — et **aucun code ne le lit**. Vérifié en remontant la
-- chaîne : `0147` lit `ad_quest_double_cap`, pas celui-ci (son commentaire
-- « the daily cap » parle du plafond de doublage par pub). Les quêtes
-- émettent donc sans aucune borne quotidienne, dans une économie qui produit
-- déjà ~967 coins/jour gratuits (cf. docs/RIVALA_S120_RAPPORT_ECONOMIE.md).
--
-- ## Pourquoi un compteur dédié, et pas une somme sur coin_transactions
--
-- La raison `mission_reward` est un PARAPLUIE : huit sites l'utilisent —
-- farming (0099), battle pass (0106), quêtes (0115/0130/0146), POWER (0117)
-- et les bonus de derby (0127/0129/0134). Sommer les transactions du jour
-- par raison plafonnerait donc aussi le farming, le POWER et le derby, qui
-- ont chacun leur propre cadence. **Ce serait une régression déguisée en
-- correction.** Le compteur ci-dessous ne compte que ce qui passe par les
-- deux points d'entrée des QUÊTES.
--
-- ## Pourquoi un helper partagé, et pas deux plafonds
--
-- Il y a DEUX points d'émission : `claim_mission_reward` (0146) et
-- `double_mission_reward_with_ad` (0147). Plafonner le premier seulement
-- laisserait fuir le second. Et écrire deux compteurs jumeaux, c'est le
-- piège « deux constantes jumelles sans lien = un mensonge en attente »,
-- déjà payé sur ce dépôt. Un seul compteur, deux appelants.
--
-- ## Pourquoi on ÉCRÊTE au lieu de refuser
--
-- Refuser la réclamation bloquerait aussi l'XP et le badge, et laisserait la
-- mission « terminée mais non réclamable » — un cul-de-sac visible. On
-- accorde donc ce qui reste du quota (éventuellement 0), la mission se
-- clôt normalement, et la réponse porte le montant RÉELLEMENT crédité.
--
-- ⚠️ Au passage : `claim_mission_reward` renvoyait `reward_coins` (la valeur
-- NOMINALE) et non le montant crédité. Tant qu'il n'y avait pas de plafond
-- les deux coïncidaient ; avec l'écrêtage, renvoyer le nominal ferait
-- afficher au client un gain qu'il n'a pas reçu. Corrigé ici.
--
-- LAW-06 : table + fonctions net-new, CREATE OR REPLACE sur les deux RPC.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Le compteur quotidien ─────────────────────────────────────────────
-- Journée UTC, comme `try_consume_ad_game_bonus` (0144:57). Un seul jour de
-- référence dans toute l'économie évite les décalages entre mécaniques.

CREATE TABLE IF NOT EXISTS mission_daily_coins (
  user_id    uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  claimed_on date NOT NULL,
  coins      int  NOT NULL DEFAULT 0 CHECK (coins >= 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, claimed_on)
);

ALTER TABLE mission_daily_coins ENABLE ROW LEVEL SECURITY;

-- Une seule politique PERMISSIVE par action : deux politiques permissives
-- sont ORées et chacune annule l'autre (le trou du chat, 0153).
DROP POLICY IF EXISTS "mission_daily_coins_select_own" ON mission_daily_coins;
CREATE POLICY "mission_daily_coins_select_own" ON mission_daily_coins
  FOR SELECT USING ((SELECT auth.uid()) = user_id);

-- Le compteur est tenu par des fonctions SECURITY DEFINER uniquement.
REVOKE INSERT, UPDATE, DELETE ON mission_daily_coins FROM authenticated, anon;

COMMENT ON TABLE mission_daily_coins IS
  '0169 - coins de QUETE credites par jour et par utilisateur. Ne compte pas '
  'le farming, le POWER ni le derby, qui partagent pourtant la meme raison '
  'mission_reward et ont leur propre cadence.';

-- ── 2. Le quota : combien peut-on encore accorder aujourd'hui ─────────────

CREATE OR REPLACE FUNCTION consume_mission_coin_allowance(
  p_user_id uuid,
  p_amount  int
)
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_today   date := (now() AT TIME ZONE 'UTC')::date;
  v_cap     int;
  v_used    int;
  v_grant   int;
BEGIN
  IF p_user_id IS NULL OR COALESCE(p_amount, 0) <= 0 THEN
    RETURN 0;
  END IF;

  -- Le plafond vient du serveur. Repli sur la valeur semee en 0073 si le
  -- flag disparaissait — un plafond absent ne doit pas devenir un plafond
  -- infini.
  v_cap := COALESCE(
    (SELECT (value #>> '{}')::int FROM feature_flags
      WHERE key = 'mission_daily_reward_cap' AND is_active = true),
    200
  );

  -- Increment verrouille sur la PK : deux reclamations simultanees se
  -- serialisent au lieu de lire toutes les deux le meme `used`.
  INSERT INTO mission_daily_coins (user_id, claimed_on, coins)
  VALUES (p_user_id, v_today, 0)
  ON CONFLICT (user_id, claimed_on)
    DO UPDATE SET updated_at = now()
  RETURNING coins INTO v_used;

  v_grant := GREATEST(0, LEAST(p_amount, v_cap - v_used));

  IF v_grant > 0 THEN
    UPDATE mission_daily_coins
       SET coins = coins + v_grant, updated_at = now()
     WHERE user_id = p_user_id AND claimed_on = v_today;
  END IF;

  RETURN v_grant;
END;
$$;

REVOKE EXECUTE ON FUNCTION consume_mission_coin_allowance(uuid, int) FROM PUBLIC;
GRANT  EXECUTE ON FUNCTION consume_mission_coin_allowance(uuid, int) TO service_role;

COMMENT ON FUNCTION consume_mission_coin_allowance(uuid, int) IS
  '0169 - reserve tout ou partie de p_amount sous mission_daily_reward_cap '
  'et rend le montant accorde. Un seul compteur pour les DEUX points '
  'd''emission des quetes (reclamation + doublage par pub).';

-- ── 3. La réclamation écrête ─────────────────────────────────────────────

CREATE OR REPLACE FUNCTION claim_mission_reward(
  p_mission_id uuid,
  p_period_key text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id       uuid := auth.uid();
  v_progress      record;
  v_mission       record;
  v_current_coins bigint;
  v_granted       int := 0;
BEGIN
  SELECT * INTO v_progress
    FROM user_mission_progress
   WHERE user_id = v_user_id
     AND mission_id = p_mission_id
     AND period_key = p_period_key
   FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'Mission progress not found'; END IF;
  IF NOT v_progress.is_completed THEN RAISE EXCEPTION 'Mission not completed'; END IF;
  IF v_progress.coins_claimed THEN RAISE EXCEPTION 'Reward already claimed'; END IF;

  SELECT * INTO v_mission FROM missions WHERE id = p_mission_id;

  IF v_mission.reward_coins > 0 THEN
    v_granted := consume_mission_coin_allowance(v_user_id, v_mission.reward_coins);
    IF v_granted > 0 THEN
      v_current_coins := credit_coins(
        v_user_id, v_granted, 'mission_reward', v_progress.id
      );
    END IF;
  END IF;

  IF v_mission.reward_xp > 0 THEN
    UPDATE profiles SET xp = xp + v_mission.reward_xp WHERE id = v_user_id;
  END IF;

  IF v_mission.reward_badge_id IS NOT NULL THEN
    PERFORM earn_badge(v_user_id, (SELECT code FROM badges WHERE id = v_mission.reward_badge_id));
  END IF;

  UPDATE user_mission_progress SET coins_claimed = true WHERE id = v_progress.id;

  RETURN json_build_object(
    -- Le montant REELLEMENT credite, pas le nominal : sinon l'ecretage
    -- ferait afficher au client un gain qu'il n'a pas recu.
    'coins_rewarded', v_granted,
    'coins_nominal', v_mission.reward_coins,
    'daily_cap_reached', (v_granted < v_mission.reward_coins),
    'xp_rewarded', v_mission.reward_xp
  );
END;
$$;

COMMENT ON FUNCTION claim_mission_reward(uuid, text) IS
  'v18.3.26 - paye via credit_coins (robinet unique). 0169: ecrete sous '
  'mission_daily_reward_cap et renvoie le montant REELLEMENT credite.';

-- ── 4. Le doublage par pub écrête sous le MÊME compteur ──────────────────

CREATE OR REPLACE FUNCTION double_mission_reward_with_ad(
  p_mission_id uuid,
  p_period_key text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id     uuid := auth.uid();
  v_progress    record;
  v_mission     record;
  v_cap         int;
  v_granted     boolean;
  v_amount      int := 0;
  v_new_balance bigint;
BEGIN
  SELECT * INTO v_progress
    FROM user_mission_progress
   WHERE user_id = v_user_id
     AND mission_id = p_mission_id
     AND period_key = p_period_key
   FOR UPDATE;

  IF NOT FOUND THEN RAISE EXCEPTION 'Mission progress not found'; END IF;
  IF NOT v_progress.coins_claimed THEN RAISE EXCEPTION 'Reward not claimed yet'; END IF;
  IF v_progress.reward_doubled THEN RAISE EXCEPTION 'Reward already doubled'; END IF;

  SELECT * INTO v_mission FROM missions WHERE id = p_mission_id;

  v_cap := COALESCE(
    (SELECT (value #>> '{}')::int FROM feature_flags
      WHERE key = 'ad_quest_double_cap' AND is_active = true),
    2
  );
  v_granted := try_consume_ad_game_bonus(v_user_id, 'quest_double', v_cap);
  IF v_granted IS NOT TRUE THEN
    RAISE EXCEPTION 'Daily ad-double cap reached';
  END IF;

  -- Le doublage passe par le MEME quota que la reclamation : sans ca, le
  -- plafond quotidien fuirait par cette porte.
  IF v_mission.reward_coins > 0 THEN
    v_amount := consume_mission_coin_allowance(v_user_id, v_mission.reward_coins);
    IF v_amount > 0 THEN
      v_new_balance := credit_coins(
        v_user_id, v_amount, 'mission_reward', v_progress.id
      );
    END IF;
  END IF;

  UPDATE user_mission_progress SET reward_doubled = true WHERE id = v_progress.id;

  RETURN json_build_object(
    'coins_rewarded', v_amount,
    'coins_nominal', v_mission.reward_coins,
    'daily_cap_reached', (v_amount < v_mission.reward_coins),
    'new_balance', v_new_balance
  );
END;
$$;

COMMENT ON FUNCTION double_mission_reward_with_ad(uuid, text) IS
  'v18.3.26 - double la recompense de quete apres une pub. 0169: ecrete sous '
  'le MEME compteur quotidien que la reclamation, sinon le plafond fuirait '
  'par cette porte.';
