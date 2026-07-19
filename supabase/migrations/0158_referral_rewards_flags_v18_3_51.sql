-- ════════════════════════════════════════════════════════════════════════
-- 0158 — S114 (D7) : les récompenses de parrainage deviennent des flags
-- ════════════════════════════════════════════════════════════════════════
-- Le moteur viral mentait des deux côtés :
--   • le client promettait « Tu gagnes 500 Coins, ton ami reçoit 200 Coins
--     dès son premier pick gagné » (referral_card.dart:72, FR en dur) ;
--   • le serveur verse 250 au parrain (littéral, 0132:139) et 100 au
--     filleul (littéral, 0049:241) — et le filleul est payé À L'APPLICATION
--     du code, pas au premier pick gagné ;
--   • les colonnes `referrals.reward_referrer/reward_referred`
--     (0086, DEFAULT 500/200) ne sont lues par PERSONNE — elles restent
--     mortes, ce n'est pas le plan de config du projet (feature_flags l'est).
--
-- Choix : la vérité = CE QUE LE SERVEUR VERSE AUJOURD'HUI (250/100), semée
-- en flags → zéro changement de comportement, et le founder retune par
-- UPDATE feature_flags sans release. Le client lit les mêmes flags pour
-- l'affichage (fallbacks alignés sur ces seeds).
--
-- LAW-06 append-only : seeds + 2 CREATE OR REPLACE. Les corps sont repris
-- VERBATIM des définitions vivantes (0049:228+ pour apply_referral_code,
-- 0132:134+ pour le trigger — gate anti-farm intacte) ; seule la source du
-- montant change.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Seeds (valeurs vivantes actuelles — pas de changement d'émission) ─
INSERT INTO feature_flags (key, value, description) VALUES
  ('referral_reward_referrer_coins', '250',
   'Coins au parrain quand le filleul gagne son premier pick (gate anti-farm 0132)'),
  ('referral_reward_referee_coins', '100',
   'Coins au filleul a l''application du code de parrainage')
ON CONFLICT (key) DO NOTHING;

-- ── 2. apply_referral_code : le bonus filleul descend du flag ────────────
CREATE OR REPLACE FUNCTION apply_referral_code(p_code text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_referrer record;
  v_referee_id uuid := auth.uid();
  v_reward_referee int;
  v_new_balance bigint;
BEGIN
  IF v_referee_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF EXISTS (SELECT 1 FROM referrals WHERE referee_id = v_referee_id) THEN
    RAISE EXCEPTION 'You have already used a referral code';
  END IF;

  -- S114 (D7) — server-authoritative, retunable sans release.
  v_reward_referee := COALESCE(
    (SELECT (value::text)::int FROM feature_flags
      WHERE key = 'referral_reward_referee_coins'),
    100
  );

  SELECT id, username INTO v_referrer
  FROM profiles
  WHERE referral_code = upper(p_code);

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid referral code';
  END IF;

  IF v_referrer.id = v_referee_id THEN
    RAISE EXCEPTION 'You cannot refer yourself';
  END IF;

  INSERT INTO referrals (referrer_id, referee_id, referral_code, status)
  VALUES (v_referrer.id, v_referee_id, upper(p_code), 'pending');

  UPDATE profiles
  SET coins_balance = coins_balance + v_reward_referee,
      updated_at = now()
  WHERE id = v_referee_id
  RETURNING coins_balance INTO v_new_balance;

  INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
  VALUES (v_referee_id, v_reward_referee, v_new_balance, 'referral_signup_bonus', v_referee_id);

  RETURN json_build_object(
    'success', true,
    'referrer_username', v_referrer.username,
    'bonus_received', v_reward_referee
  );
END;
$$;

-- ── 3. Trigger parrain : le montant descend du flag (gate 0132 intacte) ──
CREATE OR REPLACE FUNCTION trg_reward_referrer_on_first_win()
RETURNS TRIGGER AS $$
DECLARE
  v_referral record;
  v_referee_win_count int;
  v_reward_referrer_coins int;
  v_reward_referrer_xp int := 50;
  v_new_balance bigint;
  v_signal text;
BEGIN
  IF NEW.status != 'won' OR (OLD.status IS NOT NULL AND OLD.status = 'won') THEN
    RETURN NEW;
  END IF;

  SELECT * INTO v_referral
  FROM referrals
  WHERE referee_id = NEW.user_id
    AND status = 'pending';

  IF NOT FOUND THEN
    RETURN NEW;
  END IF;

  SELECT COUNT(*)
  INTO v_referee_win_count
  FROM predictions
  WHERE user_id = NEW.user_id
    AND status = 'won';

  IF v_referee_win_count = 1 THEN
    -- v18.3.6 anti-farm gate. Evaluate BEFORE paying the referrer.
    v_signal := referral_abuse_signal(v_referral.referrer_id, v_referral.referee_id);

    IF v_signal <> 'ok' THEN
      -- Suspicious: do NOT pay, do NOT confirm (completed_at stays NULL →
      -- no network boost). Park for founder review. same_device = hard
      -- 'fraud'; velocity / ip_cluster = soft 'review'. Referee keeps the
      -- apply-time bonus.
      UPDATE referrals
         SET status = CASE WHEN v_signal = 'same_device' THEN 'fraud' ELSE 'review' END,
             rewarded_at = now()
       WHERE id = v_referral.id;
      RETURN NEW;
    END IF;

    -- S114 (D7) — server-authoritative, retunable sans release.
    v_reward_referrer_coins := COALESCE(
      (SELECT (value::text)::int FROM feature_flags
        WHERE key = 'referral_reward_referrer_coins'),
      250
    );

    UPDATE profiles
    SET coins_balance = coins_balance + v_reward_referrer_coins,
        xp = xp + v_reward_referrer_xp,
        updated_at = now()
    WHERE id = v_referral.referrer_id
    RETURNING coins_balance INTO v_new_balance;

    INSERT INTO coin_transactions (user_id, amount, balance_after, reason, reference_id)
    VALUES (
      v_referral.referrer_id,
      v_reward_referrer_coins,
      v_new_balance,
      'referral_success_bonus',
      v_referral.id
    );

    UPDATE referrals
    SET status = 'rewarded',
        rewarded_at = now()
    WHERE id = v_referral.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION trg_reward_referrer_on_first_win() IS
  'v18.3.6 anti-farm gate + S114 D7: reward amount read from '
  'feature_flags.referral_reward_referrer_coins (fallback 250). Rewards '
  'referrer on referee first win; same_device->fraud, '
  'velocity/ip_cluster->review are parked unpaid.';

COMMENT ON FUNCTION apply_referral_code(text) IS
  'S114 D7: referee bonus read from '
  'feature_flags.referral_reward_referee_coins (fallback 100), paid at '
  'code application (NOT at first win — the client copy used to claim '
  'otherwise).';
