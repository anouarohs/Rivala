-- ════════════════════════════════════════════════════════════════════════
-- 0173 — Cinq flags de plus qui annoncent une règle que personne n'applique
-- ════════════════════════════════════════════════════════════════════════
-- Recensement reproductible (`scripts/audit_feature_flags.py`, écrit pour
-- que ce nombre cesse de bouger) : **144 flags semés, 8 déjà désactivés,
-- 35 sans aucun lecteur.**
--
-- Le tri manuel n'a que trois issues, et les confondre est ce qui a fait
-- sous-estimer ce chantier deux fois :
--   A — à brancher    : la valeur vit en dur ailleurs (~1 h) → `0172`
--   B — à construire  : la valeur n'existe nulle part (des jours)
--   C — à désactiver  : le flag annonce une AUTRE règle que celle appliquée
--
-- Ce lot traite les **C**. C'est le seul cas dangereux : le flag ne dort pas,
-- il ment. Un opérateur qui lit le catalogue en tire une conclusion fausse ;
-- pire, il change la valeur en attendant un effet et n'en obtient aucun.
--
-- ┌───────────────────────────────┬──────────┬──────────────────────────────┐
-- │ Flag                          │ Annonce  │ Ce qui s'applique vraiment   │
-- ├───────────────────────────────┼──────────┼──────────────────────────────┤
-- │ first_win_bonus_coins         │ 500      │ 250 — referral_reward_       │
-- │                               │          │ referrer_coins (0158)        │
-- │ streak_daily_bonus            │ 50 fixe  │ 10 → 200 selon la série      │
-- │                               │          │ (daily_login_escalator,0152) │
-- │ quiz_daily_reward_coins       │ 50       │ catalogue `quizzes` par quiz │
-- │                               │          │ (0011 : 30/20/10/5)          │
-- │ max_referral_rewards          │ 100      │ AUCUN plafond à vie          │
-- │ chat_flood_threshold_msgs_    │ 500/min  │ 20/min (premium), 5/min      │
-- │   per_min                     │          │ (nouveau compte) — 0098      │
-- └───────────────────────────────┴──────────┴──────────────────────────────┘
--
-- ## Les deux qui méritent plus qu'une ligne
--
-- **`max_referral_rewards` (100).** Ce n'est pas seulement un flag mort :
-- l'en-tête de `0132` RAISONNE dessus — « a farmer ... up to
-- max_referral_rewards=100 ». La borne servait d'hypothèse au calibrage de
-- l'anti-farm, et elle n'existe pas. Il n'y a aucun plafond à vie sur le
-- nombre de parrainages payés.
--
-- Ce qui freine réellement, et qui est bien implémenté (`0132`) :
-- `referral_velocity_cap_24h` (5 confirmés / parrain / 24 h) et
-- `referral_ip_cluster_cap_24h` (10). Au-delà, le parrainage part en
-- `review` et n'est PAS payé. Le frein est donc un débit, pas un total —
-- la ferme est ralentie, pas bornée. C'est peut-être le bon choix ; ce
-- n'est pas celui que le flag laissait croire.
--
-- **`chat_flood_threshold_msgs_per_min` (500).** Sécurité-adjacent, et faux
-- de deux ordres de grandeur. `enforce_chat_rate_limit` (0098:17-20) plafonne
-- à 20 messages/min pour un compte premium et 5 pour un compte neuf ; la
-- politique RLS ajoute une rafale de 5 / 10 s (0153:44-53). Un opérateur qui
-- descendrait ce seuil à 100 « pour endiguer le flood » ne changerait rien,
-- et croirait le flood autorisé jusqu'à 500.
--
-- ## Ce que ce lot ne touche PAS, et pourquoi
--
-- `wc2026_pack_active` est mort lui aussi, mais le désactiver trancherait
-- une question de POSITIONNEMENT (le remap S97 rend la ligne éditoriale
-- evergreen, alors que CLAUDE.md liste toujours un « WC pass » dans la
-- monétisation et que `0106` porte un battle pass). Décrire, pas décider.
--
-- `chat_rate_limit_msgs_per_10s` (5) est mort mais dit VRAI : la RLS applique
-- exactement 5 (16 avec bypass). C'est un **A**, pas un **C** — et son
-- branchement est un arbitrage de perf (une sous-requête par message inséré),
-- pas un correctif.
--
-- `mission_reward_multiplier` (1.0) est mort mais neutre : branché tel quel,
-- il ne changerait rien. Il ne ment pas, il ne sert pas.
--
-- ## Désactiver, pas supprimer
--
-- Un DELETE efface la trace et la session suivante recrée le flag de bonne
-- foi — on repart pour un tour. `is_active = false` + une description qui
-- NOMME la source vivante laisse un panneau à l'endroit exact où quelqu'un
-- ira chercher. La RLS de lecture publique filtre déjà sur `is_active = true`
-- (0012:225) : un client ne les verra plus du tout.
--
-- LAW-06 : aucun fichier existant modifié, UPDATE idempotent.
-- ════════════════════════════════════════════════════════════════════════

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0173 — la recompense de parrainage en vigueur est '
                '`referral_reward_referrer_coins` (250), lue par le trigger '
                'de premier gain depuis 0158. Ce flag annonce 500, soit le '
                'double, et n''a aucun lecteur. Ne pas reactiver : modifier '
                'referral_reward_referrer_coins.',
  updated_at  = now()
WHERE key = 'first_win_bonus_coins';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0173 — le bonus de connexion quotidien n''est pas '
                'fixe : il monte avec la serie via `daily_login_escalator` '
                '(0152 : jour 1 = 10, jour 30 = 200). Ce flag annonce 50, '
                'soit x5 le jour 1. La banniere client l''affichait jusqu''a '
                'S114 (D8) et a ete corrigee pour montrer le palier reel '
                '(arena_streak_banner.dart). Ne pas reactiver : modifier '
                'daily_login_escalator.',
  updated_at  = now()
WHERE key = 'streak_daily_bonus';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0173 — la recompense de quiz vit dans le '
                'CATALOGUE `quizzes`, colonnes reward_perfect/partial/'
                'minimal/zero_coins (0011, defauts 30/20/10/5), lues par '
                'submit_quiz_answers (0024). Le prix est PAR QUIZ, pas '
                'global : un flag unique ne peut pas l''exprimer. Ne pas '
                'reactiver : modifier la ligne du catalogue.',
  updated_at  = now()
WHERE key = 'quiz_daily_reward_coins';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0173 — ce plafond a vie N''EXISTE PAS dans le '
                'code, alors que l''en-tete de 0132 raisonne dessus. Les '
                'freins reels sont des DEBITS, pas des totaux : '
                'referral_velocity_cap_24h (5 confirmes/parrain/24h) et '
                'referral_ip_cluster_cap_24h (10) — au-dela, le parrainage '
                'passe en review et n''est pas paye. Ne pas reactiver sans '
                'ecrire le plafond : le flag seul ne borne rien.',
  updated_at  = now()
WHERE key = 'max_referral_rewards';

UPDATE feature_flags SET
  is_active   = false,
  description = 'DEPRECIE 0173 — le debit reellement applique est de 20 '
                'messages/min (premium) et 5/min (compte neuf) dans '
                'enforce_chat_rate_limit (0098), plus une rafale de 5 / 10 s '
                'en RLS (0153). Ce flag annonce 500/min, soit 25x a 100x '
                'trop, et n''a aucun lecteur. Ne pas reactiver : modifier '
                '0098 ou la politique msg_insert_canonical.',
  updated_at  = now()
WHERE key = 'chat_flood_threshold_msgs_per_min';
