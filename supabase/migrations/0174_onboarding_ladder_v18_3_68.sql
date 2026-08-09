-- ════════════════════════════════════════════════════════════════════════
-- 0174 — L'échelle d'accueil promise par 0156 (v18.3.68)
-- ════════════════════════════════════════════════════════════════════════
-- `0156` (S114) documente une décision founder : supprimer le bonus
-- d'inscription, parce qu'« un bonus d'inscription paie l'EXISTENCE d'un
-- compte, or créer un compte coûte ~0 EUR et ~30s — c'est la définition d'un
-- faucet farmable, et l'auto-minage en ferait une créance sur l'airdrop ».
--
-- La décision est juste. Mais la même migration promet un remplacement :
--
--   « L'accueil passe donc à une échelle payée sur des signaux VÉRIFIABLES
--     (email confirmé, profil complété, telegram lié, 1re prédiction), non
--     minée à l'octroi puis convertie à J30 si le compte est encore vivant.
--     Ce sera une migration dédiée. »
--
-- Elle n'a jamais été écrite. Voici cette migration.
--
-- ── Pourquoi ça compte, chiffré ────────────────────────────────────────
-- PLoS One 2017, essai randomisé sur n≈575 000 joueurs de TOP ELEVEN — un jeu
-- de manager de football, la cible la plus proche de Rivala jamais testée en
-- essai contrôlé. Trois bras : dotation de 40 / 80 / 120 jetons à
-- l'inscription.
--   · Rétention J1 : 100 / 104,5 / 105,3   (p <= 0,015)
--   · Rétention J7 : 100 / 106,9 / 107,7   (p <= 0,015)
--   · Dépense en ARGENT RÉEL : 100 / 113,9 / 134,8   (p = 0,005)
-- Donner n'a pas cannibalisé la demande : ça l'a amorcée. Le solde à zéro
-- coûte donc environ 5 % de J1 et 7 % de J7.
--
-- Les deux raisonnements ne s'opposent pas. L'argument anti-farm de 0156 vise
-- le MULTI-COMPTE ; l'essai parle du SOLDE INITIAL. On les découple : ici,
-- rien n'est payé pour l'existence d'un compte. Chaque palier est payé pour
-- un SIGNAL dont la production coûte plus cher que la création d'un compte.
--
-- ── Deux écarts assumés par rapport à la formulation de 0156 ───────────
-- MESURÉ avant d'écrire, plutôt que de suivre la formule à la lettre :
--
--   · « telegram lié » est ABANDONNÉ. `telegram_url` vit sur
--     `tipster_profiles` (0009), pas sur `profiles`. Ce signal n'existe que
--     pour les tipsters — une minorité, et surtout pas un utilisateur du
--     jour 0. Le câbler tel quel aurait produit un palier inatteignable.
--
--   · « email confirmé » est DIFFÉRÉ. Aucune fonction SQL du dépôt ne lit
--     `auth.users` sur 173 migrations : c'est un chantier (accès au schéma
--     `auth`, robustesse aux montées de version Supabase), pas un
--     branchement. À traiter séparément et mesuré, pas glissé dans ce lot.
--
-- Remplacés par quatre signaux qui existent VRAIMENT dans le schéma actuel et
-- qu'une ferme de comptes ne produit pas à bas coût :
--
--   +------------------+-------------------------------------+--------+
--   | Palier           | Signal vérifiable                   | Coins  |
--   +------------------+-------------------------------------+--------+
--   | profile_complete | display_name + avatar + pays        |  100   |
--   | first_prediction | >= 1 ligne dans `predictions`       |   50   |
--   | first_win        | >= 1 prédiction `won`               |  150   |
--   | streak_3         | `profiles.streak_days >= 3`         |  200   |
--   +------------------+-------------------------------------+--------+
--
-- Le total fait 500 — le montant exact qu'annonçait `signup_bonus_coins`,
-- tué par 0156. La différence est entière : celui-là payait l'EXISTENCE,
-- celui-ci paie la PREUVE. Un bot qui veut 500 coins doit compléter un
-- profil, poser un prono, en gagner un, et revenir trois jours.
--
-- `profile_complete` est délibérément le premier et le plus gros : il
-- débloque la boucle. `MIN_STAKE = 10`, donc 100 coins = 10 pronos. Sans lui,
-- le compte neuf est à 0 et ne PEUT pas prédire avant d'avoir farmé.
--
-- ── Non miné à l'octroi ────────────────────────────────────────────────
-- La raison `onboarding_grant` rejoint la liste d'exclusion du déclencheur
-- d'auto-minage. Ces coins ne créent donc AUCUNE créance sur l'airdrop tant
-- qu'ils ne sont pas convertis — c'est exactement la crainte de 0156.
--
-- Le corps du déclencheur ci-dessous a été EXTRAIT PROGRAMMATIQUEMENT de
-- `0151_mining_chain_v2_serialized` (la définition EN VIGUEUR — pas 0130, qui
-- lui est antérieure : la recopier aurait annulé la chaîne sérialisée v2).
-- Une seule ligne y est ajoutée. La fidélité est garantie par la machine,
-- pas par mon attention.
--
-- ── Ce que ce lot NE fait PAS, et pourquoi c'est dit ───────────────────
-- La conversion à J30 promise par 0156 n'est PAS ici. Elle suppose d'insérer
-- rétroactivement des `mining_blocks` dans une chaîne hachée sérialisée — un
-- lot à part entière, qui mérite sa propre migration et sa propre relecture.
-- `onboarding_grants.granted_at` est stocké précisément pour la rendre
-- possible : la donnée est là, le mécanisme viendra.
--
-- LAW-06 : append-only. Valeur d'enum purement additive (`ADD VALUE IF NOT
-- EXISTS`, patron de 0137), `CREATE OR REPLACE` sur les fonctions, aucune
-- migration existante éditée.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. La raison de transaction ──────────────────────────────────────────
-- `credit_coins` caste `p_reason::coin_tx_reason` (0033) : une raison absente
-- de l'enum LÈVE à l'exécution. La valeur doit donc exister avant tout appel.
-- Elle n'est UTILISÉE nulle part dans cette migration — Postgres interdit
-- d'employer une valeur d'enum dans la transaction qui l'ajoute, et la
-- comparaison du déclencheur se fait sur `NEW.reason::text`, donc en texte.
ALTER TYPE coin_tx_reason ADD VALUE IF NOT EXISTS 'onboarding_grant';

-- ── 2. Le registre des paliers déjà payés ────────────────────────────────
-- La clé primaire composite EST l'anti-rejeu : un palier ne peut être crédité
-- deux fois, quelle que soit la fréquence d'appel du client.
CREATE TABLE IF NOT EXISTS onboarding_grants (
  user_id    uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  step       text NOT NULL,
  coins      int  NOT NULL CHECK (coins >= 0),
  granted_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, step)
);

ALTER TABLE onboarding_grants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "onboarding_grants_select_own" ON onboarding_grants;
CREATE POLICY "onboarding_grants_select_own" ON onboarding_grants
  FOR SELECT USING ((SELECT auth.uid()) = user_id);

-- Aucune écriture cliente : seul le chemin SECURITY DEFINER crédite.
REVOKE INSERT, UPDATE, DELETE ON onboarding_grants FROM authenticated, anon;

COMMENT ON TABLE onboarding_grants IS
  '0174 - paliers d''accueil deja payes, un par (user_id, step). granted_at '
  'est conserve pour rendre possible la conversion a J30 promise par 0156, '
  'qui fera l''objet d''une migration dediee.';

-- ── 3. Les montants vivent côté serveur ──────────────────────────────────
-- Doctrine : prix et récompenses dans `feature_flags`, jamais en dur. Mêmes
-- conventions que 0166/0167 : lecture filtrée sur `is_active`, extraction par
-- `#>> '{}'` pour accepter le nombre JSON comme la chaîne JSON.
INSERT INTO feature_flags (key, value, description) VALUES
  ('onboarding_profile_complete_coins', '100',
   'v18.3.68: palier d''accueil - profil complete (nom + avatar + pays). Le '
   'plus gros et le premier : il debloque la boucle, MIN_STAKE valant 10.'),
  ('onboarding_first_prediction_coins', '50',
   'v18.3.68: palier d''accueil - premiere prediction posee.'),
  ('onboarding_first_win_coins', '150',
   'v18.3.68: palier d''accueil - premiere prediction gagnee. Signal de SKILL, '
   'le plus cher a falsifier pour une ferme de comptes.'),
  ('onboarding_streak_3_coins', '200',
   'v18.3.68: palier d''accueil - serie de connexion de 3 jours. Signal de '
   'DUREE : un sybil paie l''infrastructure, pas le temps.'),
  ('onboarding_ladder_enabled', 'true',
   'v18.3.68: coupe-circuit de l''echelle d''accueil. false = plus aucun '
   'palier credite ; les paliers deja payes restent acquis.')
ON CONFLICT (key) DO NOTHING;

-- ── 4. Le déclencheur d'auto-minage exclut la nouvelle raison ────────────
CREATE OR REPLACE FUNCTION trg_auto_mine_after_coin_credit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_action_type     text;
  v_use_v2          boolean;
  -- legacy-path locals (0123 body kept verbatim for instant rollback)
  v_halving_period  int;
  v_height          bigint;
  v_prev_hash       text;
  v_block_hash      text;
  v_payload         text;
  v_current_epoch   int;
BEGIN
  -- ── Skip conditions (identical to 0123) ────────────────────────────────
  IF NEW.amount <= 0 THEN
    RETURN NEW;
  END IF;

  IF NEW.reason::text IN (
    'iap_purchase', 'iap_refund', 'admin_adjust', 'pick_refund',
    'pick_stake', 'badge_purchase', 'stand_purchase', 'booster_purchase',
    'pin_purchase', 'cosmetic_purchase', 'follow_upgrade',
    'chat_bypass_refund',  -- v18.3.4: a refund, not engagement — skip.
    'onboarding_grant'     -- 0174 : avance d'accueil, convertie a J30.
  ) THEN
    RETURN NEW;
  END IF;

  IF EXISTS (SELECT 1 FROM mining_blocks WHERE coin_tx_id = NEW.id) THEN
    RETURN NEW;
  END IF;

  IF NOT COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'mining_enabled'),
    true
  ) THEN
    RETURN NEW;
  END IF;

  v_action_type := _reason_to_action_type(NEW.reason::text);

  v_use_v2 := COALESCE(
    (SELECT (value::text)::boolean FROM feature_flags WHERE key = 'mining_chain_v2'),
    false
  );

  IF v_use_v2 THEN
    -- ── V2: serialized canonical writer; failures LOGGED, never silent ────
    BEGIN
      PERFORM append_mining_block_v2(
        NEW.user_id, v_action_type, NEW.reference_id::text, NEW.amount, NEW.id
      );
    EXCEPTION WHEN OTHERS THEN
      BEGIN
        INSERT INTO mining_block_failures (coin_tx_id, user_id, amount, error_text)
        VALUES (NEW.id, NEW.user_id, NEW.amount, SQLERRM);
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'auto_mine v2: failure-log failed for coin_tx %: %', NEW.id, SQLERRM;
      END;
    END;
    RETURN NEW;
  END IF;

  -- ── LEGACY path (0123 body verbatim) — active while the flag is OFF ─────
  v_halving_period := COALESCE(
    (SELECT (value::text)::int FROM feature_flags WHERE key = 'mining_halving_period_blocks'),
    1000000
  );

  SELECT block_hash INTO v_prev_hash
    FROM mining_blocks
    ORDER BY block_height DESC
    LIMIT 1;
  v_prev_hash := COALESCE(v_prev_hash, 'genesis');

  SELECT COALESCE(MAX(block_height), 0) + 1 INTO v_height FROM mining_blocks;
  v_current_epoch := (v_height / v_halving_period)::int;

  v_payload := v_height::text
            || ':' || NEW.user_id::text
            || ':' || NEW.amount::text
            || ':' || NEW.id::text
            || ':' || v_prev_hash
            || ':' || extract(epoch from now())::text;
  v_block_hash := encode(extensions.digest(v_payload, 'sha256'), 'hex');

  BEGIN
    INSERT INTO mining_blocks (
      block_hash, prev_block_hash, user_id, action_type, action_ref,
      reward_coins, multiplier, halving_epoch, nonce, coin_tx_id
    ) VALUES (
      v_block_hash,
      v_prev_hash,
      NEW.user_id,
      v_action_type,
      NEW.reference_id::text,
      NEW.amount,
      1.0,
      v_current_epoch,
      gen_random_uuid()::text,
      NEW.id
    );
  EXCEPTION
    WHEN unique_violation THEN
      RAISE NOTICE 'auto_mine: hash collision on coin_tx %, skipping', NEW.id;
    WHEN OTHERS THEN
      RAISE NOTICE 'auto_mine: unexpected error % on coin_tx %, skipping',
        SQLERRM, NEW.id;
  END;

  RETURN NEW;
END;
$$;

-- ── 5. Deux aides, extraites pour que l'octroi reste lisible ─────────────
CREATE OR REPLACE FUNCTION _onboarding_step_coins(p_flag text, p_default int)
RETURNS int
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $h1$
  SELECT COALESCE(
    (SELECT (value #>> '{}')::int FROM feature_flags
      WHERE key = p_flag AND is_active = true),
    p_default
  );
$h1$;

-- Crédite un palier s'il est dû et pas déjà payé. Rend le montant crédité,
-- ou 0. Le `ON CONFLICT DO NOTHING` est le garde-fou réel : même si deux
-- appels concurrents passent le test d'existence, un seul insère — et c'est
-- ROW_COUNT, pas une relecture, qui décide s'il faut créditer.
CREATE OR REPLACE FUNCTION _grant_onboarding_step(
  p_user_id uuid,
  p_step    text,
  p_due     boolean,
  p_flag    text,
  p_default int
)
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $h2$
DECLARE
  v_amount   int;
  v_inserted int;
BEGIN
  IF NOT COALESCE(p_due, false) THEN
    RETURN 0;
  END IF;

  v_amount := _onboarding_step_coins(p_flag, p_default);
  IF v_amount <= 0 THEN
    RETURN 0;
  END IF;

  INSERT INTO onboarding_grants (user_id, step, coins)
  VALUES (p_user_id, p_step, v_amount)
  ON CONFLICT (user_id, step) DO NOTHING;

  GET DIAGNOSTICS v_inserted = ROW_COUNT;
  IF v_inserted = 0 THEN
    RETURN 0;   -- deja paye
  END IF;

  -- Non miné à l'octroi : la raison est dans la liste d'exclusion ci-dessus.
  PERFORM credit_coins(p_user_id, v_amount, 'onboarding_grant', NULL);
  RETURN v_amount;
END;
$h2$;

REVOKE ALL ON FUNCTION _onboarding_step_coins(text, int)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION _grant_onboarding_step(uuid, text, boolean, text, int)
  FROM PUBLIC, anon, authenticated;

-- ── 6. L'octroi ──────────────────────────────────────────────────────────
-- Un seul point d'entrée, idempotent : le client l'appelle à l'ouverture de
-- l'app, la fonction évalue les quatre signaux, crédite ce qui est dû et rend
-- l'état complet de l'échelle. Appeler deux fois ne crédite pas deux fois —
-- la clé primaire s'en charge, pas une vérification côté client.
--
-- Les signaux sont évalués CÔTÉ SERVEUR sur les tables de vérité. Une règle
-- d'économie vérifiée par le client n'est pas une règle.
CREATE OR REPLACE FUNCTION claim_onboarding_steps()
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $fn$
DECLARE
  v_uid     uuid := auth.uid();
  v_profile record;
  v_enabled boolean;
  v_steps   json;
  v_total   int := 0;
  v_due     boolean;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  SELECT display_name, avatar_url, avatar_id, country_code, streak_days
    INTO v_profile
    FROM profiles
   WHERE id = v_uid;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'PROFILE_NOT_FOUND';
  END IF;

  -- Coupe-circuit. Les paliers deja payes restent acquis : on arrete d'en
  -- payer de nouveaux, on ne reprend rien a personne.
  SELECT COALESCE(value = 'true'::jsonb OR lower(value #>> '{}') = 'true', true)
    INTO v_enabled
    FROM feature_flags
   WHERE key = 'onboarding_ladder_enabled' AND is_active = true;
  v_enabled := COALESCE(v_enabled, true);

  -- Palier 1 : profil complete.
  v_due := v_profile.display_name IS NOT NULL
       AND btrim(v_profile.display_name) <> ''
       AND (v_profile.avatar_id IS NOT NULL OR v_profile.avatar_url IS NOT NULL)
       AND v_profile.country_code IS NOT NULL;
  v_total := v_total + _grant_onboarding_step(
    v_uid, 'profile_complete', v_due AND v_enabled,
    'onboarding_profile_complete_coins', 100);

  -- Palier 2 : premiere prediction posee.
  v_due := EXISTS (SELECT 1 FROM predictions WHERE user_id = v_uid);
  v_total := v_total + _grant_onboarding_step(
    v_uid, 'first_prediction', v_due AND v_enabled,
    'onboarding_first_prediction_coins', 50);

  -- Palier 3 : premiere victoire.
  v_due := EXISTS (
    SELECT 1 FROM predictions WHERE user_id = v_uid AND status = 'won'
  );
  v_total := v_total + _grant_onboarding_step(
    v_uid, 'first_win', v_due AND v_enabled,
    'onboarding_first_win_coins', 150);

  -- Palier 4 : serie de connexion de 3 jours.
  v_due := COALESCE(v_profile.streak_days, 0) >= 3;
  v_total := v_total + _grant_onboarding_step(
    v_uid, 'streak_3', v_due AND v_enabled,
    'onboarding_streak_3_coins', 200);

  -- Etat complet, pour que l'ecran sache quoi afficher sans re-interroger.
  SELECT json_agg(row_to_json(s) ORDER BY s.ord) INTO v_steps FROM (
    SELECT 1 AS ord,
           'profile_complete'::text AS step,
           _onboarding_step_coins('onboarding_profile_complete_coins', 100) AS coins,
           EXISTS (SELECT 1 FROM onboarding_grants g
                    WHERE g.user_id = v_uid AND g.step = 'profile_complete') AS granted
    UNION ALL
    SELECT 2, 'first_prediction',
           _onboarding_step_coins('onboarding_first_prediction_coins', 50),
           EXISTS (SELECT 1 FROM onboarding_grants g
                    WHERE g.user_id = v_uid AND g.step = 'first_prediction')
    UNION ALL
    SELECT 3, 'first_win',
           _onboarding_step_coins('onboarding_first_win_coins', 150),
           EXISTS (SELECT 1 FROM onboarding_grants g
                    WHERE g.user_id = v_uid AND g.step = 'first_win')
    UNION ALL
    SELECT 4, 'streak_3',
           _onboarding_step_coins('onboarding_streak_3_coins', 200),
           EXISTS (SELECT 1 FROM onboarding_grants g
                    WHERE g.user_id = v_uid AND g.step = 'streak_3')
  ) s;

  RETURN json_build_object(
    'granted_now', v_total,
    'balance',     (SELECT coins_balance FROM profiles WHERE id = v_uid),
    'enabled',     v_enabled,
    'steps',       COALESCE(v_steps, '[]'::json)
  );
END;
$fn$;

REVOKE ALL ON FUNCTION claim_onboarding_steps() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION claim_onboarding_steps() TO authenticated;

COMMENT ON FUNCTION claim_onboarding_steps() IS
  '0174 - evalue les 4 signaux d''accueil, credite les paliers dus et rend '
  'l''etat complet de l''echelle. Idempotent : la cle primaire de '
  'onboarding_grants empeche tout double credit. Repond a la promesse de '
  '0156, dont deux signaux (telegram, email confirme) ont ete remplaces apres '
  'mesure - voir l''en-tete de la migration.';
