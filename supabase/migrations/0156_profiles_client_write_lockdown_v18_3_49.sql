-- ════════════════════════════════════════════════════════════════════════
-- 0156 — S114 D1 (P0) : verrou colonne sur les écritures client `profiles`
-- ════════════════════════════════════════════════════════════════════════
-- LE TROU (audit S114 §D1, `docs/RIVALA_S114_AUDIT_CONTRATS_SERVEUR_CLIENT.md`)
-- `0121:31-35` définit la policy UPDATE vivante :
--     CREATE POLICY "Users can update own profile" ON profiles
--       FOR UPDATE USING ((select auth.uid()) = id);
-- → ni `WITH CHECK`, ni privilège colonne. Tout porteur d'un JWT
-- `authenticated` pouvait donc :
--     PATCH /rest/v1/profiles?id=eq.<soi>  {"coins_balance": 1000000000,
--                                           "xp": 9e9, "division": "icon"}
-- L'économie n'était PAS server-authoritative et le ledger `mining_blocks`
-- ne prouvait rien (une balance forgée n'a aucun bloc en face).
--
-- LE TROU JUMEAU (trouvé en écrivant ce fix, non documenté dans S114)
-- La policy INSERT (`0121:37-39`) a bien un `WITH CHECK (auth.uid() = id)`
-- mais AUCUNE restriction de colonne non plus. À la première écriture de
-- son profil, un utilisateur pouvait s'auto-INSERT `coins_balance: 1e9`.
-- Fermer UPDATE sans fermer INSERT ne ferme rien : on ferme les deux.
--
-- POURQUOI LE GRANT COLONNE, PAS LA RLS
-- RLS ne peut PAS restreindre les colonnes : une policy voit la ligne
-- résultante, pas la liste SET. Le seul verrou colonne de Postgres est
-- `GRANT UPDATE (col, ...)`. La RLS reste nécessaire pour l'appartenance
-- de la LIGNE (`USING` + `WITH CHECK`) : les deux sont complémentaires.
--
-- LEÇON PAYÉE (0153, le trou permissive-OR du chat)
-- Deux policies PERMISSIVES sur la même action se combinent en OR : la plus
-- laxiste annule la plus stricte. On DROP donc dynamiquement TOUTES les
-- policies `cmd = 'UPDATE'` sur `profiles` avant de créer l'unique policy
-- canonique — y compris une policy créée hors migration (dashboard).
--
-- CE QUI N'EST PAS CASSÉ (vérifié, pas supposé)
--   * `credit_coins` (0033:43-68) est SECURITY DEFINER → s'exécute en owner
--     (`postgres`), qui possède la table : ni le REVOKE `authenticated` ni
--     la RLS ne s'y appliquent. Idem pour les ~50 autres RPC économiques
--     (`debit_coins_for_prediction` 0033:9, missions, derby, mining...).
--   * `service_role` garde UPDATE/INSERT pleins (re-GRANT explicite ci-bas).
--   * Triggers sur `profiles` : `update_profiles_updated_at` (0001:112) et
--     `trg_profiles_referral_code` (0086:83) n'écrivent que sur NEW (pas de
--     contrôle de privilège) ; `trg_profiles_grant_nation_badge` (0111:57)
--     se déclenche sur `country_code`, qui reste dans la whitelist ;
--     `trg_profiles_grant_monetary_badges` (0111:89) ne dépend que de
--     colonnes serveur. Aucun trigger ne dépend d'une colonne révoquée.
--
-- LE BONUS D'INSCRIPTION EST SUPPRIMÉ, PAS DÉPLACÉ (décision founder S114)
-- `auth_repository.dart:113` envoyait `'coins_balance': 500` — le bonus
-- d'inscription était littéralement émis par le CLIENT (et `0038:9` a mis
-- le DEFAULT de la colonne à 0, donc la valeur ne venait de nulle part
-- d'autre). Il n'est PAS remplacé par un équivalent serveur : payer
-- l'existence d'un compte est un faucet farmable, et l'auto-minage en ferait
-- une créance sur l'airdrop. L'accueil devient une échelle payée sur des
-- signaux vérifiables, non minée à l'octroi puis convertie à J30 — migration
-- dédiée à venir (voir §4 et le doc de brainstorm).
-- ⚠️ Le client DOIT cesser d'envoyer `coins_balance` au signup, sinon son
-- upsert échoue en 42501 (cf. edits Dart livrés avec cette migration).
--
-- LAW-06 : append-only. Aucune migration livrée n'est modifiée ; 0002 et
-- 0121 restent intacts, cette migration les supersede par DROP + CREATE.
-- ════════════════════════════════════════════════════════════════════════

-- ── 1. Purge de TOUTES les policies UPDATE sur profiles (anti-OR 0153) ──
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN
    SELECT policyname, cmd
      FROM pg_policies
     WHERE schemaname = 'public'
       AND tablename  = 'profiles'
       AND cmd IN ('UPDATE', 'ALL')
  LOOP
    IF r.cmd = 'ALL' THEN
      -- Une policy FOR ALL couvrirait aussi SELECT/INSERT/DELETE : la
      -- dropper à l'aveugle casserait la lecture publique des profils.
      -- On refuse plutôt que de deviner.
      RAISE EXCEPTION
        'profiles: policy FOR ALL inattendue (%) — arbitrer manuellement '
        'avant de rejouer 0156 (risque de trou permissive-OR)', r.policyname;
    END IF;
    EXECUTE format('DROP POLICY %I ON public.profiles', r.policyname);
    RAISE NOTICE '0156: dropped UPDATE policy % on profiles', r.policyname;
  END LOOP;
END $$;

-- ── 2. L'unique policy UPDATE canonique : USING *et* WITH CHECK ─────────
-- USING      = quelles lignes je peux viser (anti-IDOR en lecture-cible).
-- WITH CHECK = ce que la ligne a le droit d'être APRÈS écriture. Sans lui,
-- `UPDATE profiles SET id = <autre uuid>` passait le USING et sortait de
-- ma propre ligne. C'est aussi ce qui rend `GRANT UPDATE (id)` sûr (voir §3).
CREATE POLICY "profiles_update_canonical"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING      ((select auth.uid()) = id)
  WITH CHECK ((select auth.uid()) = id);

COMMENT ON POLICY "profiles_update_canonical" ON public.profiles IS
  'S114 D1 — policy UPDATE UNIQUE (ne jamais en ajouter une 2e : PERMISSIVE '
  '= OR, cf. 0153). Appartenance de la ligne uniquement ; la restriction '
  'COLONNE est portée par les GRANT de 0156, pas par la RLS.';

-- ── 3. Le vrai verrou : privilèges colonne ─────────────────────────────
-- REVOKE de PUBLIC d'abord : `authenticated` hérite de PUBLIC, révoquer
-- seulement le rôle laisserait le privilège passer par l'héritage.
REVOKE UPDATE, INSERT ON public.profiles FROM PUBLIC;
REVOKE UPDATE, INSERT ON public.profiles FROM anon;
REVOKE UPDATE, INSERT ON public.profiles FROM authenticated;

-- Whitelist = ce que le client écrit RÉELLEMENT (audit S114 + relecture
-- exhaustive de `from('profiles')` dans app/lib) :
--   auth_repository.dart:105-115  id, username, display_name, language_pref,
--                                 country_code, club_id, favorite_league_id,
--                                 updated_at
--   avatar_repository.dart:202-204 avatar_id
-- Notes :
--   * `id` est requis car PostgREST met la clé de conflit dans le SET de
--     `ON CONFLICT DO UPDATE`. Inoffensif : le WITH CHECK impose
--     `id = auth.uid()`, donc la seule valeur acceptée est la sienne.
--   * `updated_at` est requis par l'upsert ; inoffensif aussi : le trigger
--     `update_profiles_updated_at` (0001:112) écrase NEW.updated_at = now()
--     à chaque UPDATE, une valeur forgée ne survit pas.
--   * HORS whitelist et donc désormais serveur-only : coins_balance, xp,
--     division, role, trust_score, reputation_score, streak_days,
--     streak_shield_count, streak_freeze_used_at, wc_points, premium_until,
--     ad_free_until, referral_code, lifetime_coins_*, is_banned,
--     is_shadow_banned, is_muted/muted_until, mining_*, is_deleted.
--   * `bio`, `avatar_url`, `favorite_national_team`, `timezone` sont EXCLUS
--     faute d'écrivain client aujourd'hui — les rajouter au GRANT le jour
--     où un écran d'édition de profil les câble (ils sont sans pouvoir
--     économique, mais on ne grant pas « au cas où »).
GRANT UPDATE (
  id, username, display_name, language_pref, country_code,
  club_id, favorite_league_id, avatar_id, updated_at
) ON public.profiles TO authenticated;

GRANT INSERT (
  id, username, display_name, language_pref, country_code,
  club_id, favorite_league_id, avatar_id, updated_at
) ON public.profiles TO authenticated;

-- Le backend garde les pleins pouvoirs (Edge Functions, cron, admin).
GRANT INSERT, UPDATE ON public.profiles TO service_role;

-- ── 4. Bonus d'inscription : SUPPRIME, pas deplace ─────────────────────
-- `auth_repository.dart:113` envoyait `'coins_balance': 500` — le bonus
-- d'inscription etait litteralement emis par le CLIENT, hors `credit_coins`,
-- donc hors `coin_transactions` et hors chaine `mining_blocks`. Le DEFAULT
-- de la colonne est 0 (0038:9) : ces 500 ne venaient de nulle part ailleurs.
--
-- DECISION FOUNDER (S114, voir docs/RIVALA_S114_ONBOARDING_ECONOMY_BRAINSTORM.md) :
-- on ne remplace PAS ce robinet par un equivalent serveur. Un bonus
-- d'inscription paie l'EXISTENCE d'un compte, or creer un compte coute ~0 EUR
-- et ~30s — c'est la definition d'un faucet farmable, et l'auto-minage en
-- ferait une creance sur l'airdrop. L'accueil passe donc a une echelle payee
-- sur des signaux VERIFIABLES (email confirme, profil complete, telegram lie,
-- 1re prediction), non minee a l'octroi puis convertie a J30 si le compte est
-- encore vivant. Ce sera une migration dediee.
--
-- Le nouveau compte demarre donc a `coins_balance = 0` (le DEFAULT), et
-- gagne ses premiers coins par la boucle gratuite deja en place : roue, tirs
-- au but, scratch, escalator de connexion (0152:135-141).
--
-- ⚠️ Le client DOIT cesser d'envoyer `coins_balance` au signup (edits Dart
-- livres avec cette migration) : un upsert PostgREST est
-- `INSERT ... ON CONFLICT DO UPDATE SET <toutes les cles du payload>`, et
-- Postgres verifie le privilege STATIQUEMENT au plan — sans
-- `UPDATE(coins_balance)`, l'upsert leve 42501 meme sans conflit.
