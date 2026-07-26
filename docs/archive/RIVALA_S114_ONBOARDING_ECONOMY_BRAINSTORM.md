# S114 — Économie d'onboarding : payer l'IDENTITÉ, pas l'existence

> Déclencheur : D2/D6 de `RIVALA_S114_AUDIT_CONTRATS_SERVEUR_CLIENT.md`. Le
> client frappe 500 coins à l'inscription hors `credit_coins` (donc hors chaîne
> de hash), l'écran en célèbre 50, le serveur en verse 0, et 3 flags concurrents
> (500 / 100 / 500) dorment sans lecteur.
> Mandat founder : *« on peut faire gagner des coins à l'inscription, validation
> d'email, validation de follow X, validation de numéro de téléphone ou Telegram
> … ensuite il peut toujours tirer la roue et faire des tirs au but pour avoir
> ses premiers coins »*.

## 1. Le problème que personne n'avait nommé

Un bonus d'inscription paie **l'existence d'un compte**. Or créer un compte
Rivala coûte ~0 € et ~30 s. On paie donc une chose sans coût de production — la
définition d'un faucet farmable.

Pire, à cause de l'auto-minage (`0123`/`0130`), **chaque coin d'inscription
devient un bloc hash-chaîné** dans `mining_blocks`, c'est-à-dire une créance sur
le futur airdrop. Un fermier de comptes ne vole pas de la monnaie de jeu : il
vole des **parts de token**.

> **Recadrage :** les coins d'onboarding ne récompensent pas l'inscription. Ils
> achètent un **signal d'identité** — quelque chose dont la contrefaçon a un coût
> réel. Ça aligne l'accueil du joueur avec l'intégrité de la tokenomics au lieu
> de les opposer.

## 2. Le verrou anti-farm (la pièce qui fait tenir le reste)

`0130:69-77` — le trigger d'auto-minage porte déjà une **liste d'exclusion par
raison** (`iap_purchase`, `admin_adjust`, `cosmetic_purchase`…). Le pattern est
établi et éprouvé.

> **DÉCIDÉ (founder) : les coins d'onboarding sont DÉPENSABLES, NON MINÉS à
> l'octroi, puis CONVERTIS rétroactivement si le compte est encore vivant à J30.**
> On ajoute les nouvelles raisons (`verify_email`, `verify_telegram`,
> `profile_complete`, `first_prediction`) à la skip-list de `0130:69-77`.

Conséquence : un fermier récolte de la monnaie de jeu sur un compte jetable —
sans droit à l'airdrop, et sans rien à en faire (les cosmétiques d'un compte
poubelle ne valent rien). **L'incitation au farm s'effondre**, et le vrai joueur
garde son accueil intact. On n'a pas à choisir entre générosité et intégrité.

### 2.1 La conversion à J30 — pourquoi c'est le meilleur verrou disponible

Le téléphone étant écarté (§6), c'est **la conversion différée qui porte
l'anti-sybil**, et elle le fait mieux qu'un numéro : pour transformer des coins
d'onboarding en parts de token, un fermier devrait maintenir des milliers de
comptes **réellement actifs pendant 30 jours**. Le coût n'est plus un numéro
jetable à 0,20 € — c'est de l'engagement soutenu, précisément ce qu'on ne peut
pas automatiser à bas prix. Un numéro se rachète ; 30 jours de rétention, non.

Primitives déjà en place, rien à inventer :
- `profiles.last_seen_at` (`0004:68`) — le signal d'activité ;
- **pg_cron déjà activé** (`0088:13`) — le planificateur ;
- la skip-list par raison (`0130:69-77`) — le non-minage à l'octroi.

Mécanique : les crédits d'onboarding créent une ligne `coin_transactions`
normale (donc dépensable et auditable) mais aucun `mining_blocks`. Un job
quotidien repasse sur les comptes qui atteignent J30 avec une activité réelle et
mine alors les blocs correspondants.

⚠️ **La chaîne est séquentielle** (`prev_hash`) : un bloc converti s'ajoute à la
hauteur **courante**, jamais inséré rétroactivement dans l'historique. Son
`created_at` est celui de la conversion — c'est honnête et ça préserve
l'intégrité du chaînage.

⚠️ Définir « encore actif » sur `last_seen_at` seul est faible (une ouverture
suffit). À arbitrer à l'implémentation : exiger un minimum d'engagement réel
(N prédictions, ou une activité sur X jours distincts) plutôt qu'une simple
présence.

## 3. Ce qui est vraiment vérifiable (la ligne rouge)

Payer une action non vérifiable côté serveur, c'est ouvrir un faucet sur
déclaration du client — exactement le bug D5 (« j'ai regardé une pub, promis »).

| Action | Vérifiable ? | Comment | Verdict |
|---|---|---|---|
| **Email confirmé** | ✅ | `auth.users.email_confirmed_at` — natif Supabase, **zéro infra à écrire** | coins |
| **Téléphone vérifié** | ✅ | `auth.users.phone_confirmed_at` (OTP déjà câblé : `signInWithOtp` + `verifyOTP`) | coins — le signal le plus fort |
| **Telegram lié** | ✅ | Login Widget → `telegram_id` signé HMAC ; un bot confirme l'adhésion au canal | coins |
| **Profil complété** | ✅ | `username` + `avatar_id` + `club_id` + `country_code` non nuls | coins (engagement, valeur de farm nulle) |
| **Follow X / Twitter** | ❌ | l'API X est payante et restreinte ; sans elle c'est une case à cocher déclarative | **PAS de coins** |

**Contre-proposition pour X** : un **badge cosmétique** au lieu de coins. On vient
de câbler 51 badges vectoriels × 2 états (`68d919e`) — le rail existe. Un badge
n'est pas farmable (il ne vaut rien hors du compte qui le porte), il ne touche ni
l'émission ni le ledger, et il sert mieux le follow qu'un paiement : le joueur
l'affiche. Si le follow doit vraiment payer des coins un jour, il faudra
l'OAuth X, pas une case à cocher.

## 4. L'échelle proposée

Ancrages : **1c ≈ $0,0071** (S91 §2.1, $9.99 = 1 400c) · le nouveau joueur gagne
**~176 c/jour** (S102, persona Casual-dropout).

**DÉCIDÉ (founder) : pas de vérification téléphone** — le coût SMS et la friction
MENA (prépayé) ne valent pas le signal, d'autant que la conversion J30 (§2.1)
porte désormais l'anti-farm.

| Palier | Coins | ≈ USD | Pourquoi ce montant |
|---|---|---|---|
| Compte créé | **0** | — | l'existence est gratuite — c'est le correctif de D2/D6 |
| Email confirmé | **50** | $0,36 | signal faible, prix faible ; débloque la 1ʳᵉ dopamine |
| Profil complété | **50** | $0,36 | pousse à l'investissement identitaire (pseudo, club, avatar) |
| Telegram lié | **100** | $0,71 | vérifiable (widget signé + bot), alimente le canal communautaire |
| 1ʳᵉ prédiction posée | **50** | $0,36 | entrée dans la boucle de skill, le vrai produit |
| **Identité complète** | **250** | **$1,78** | ≈ 1,5 jour de jeu casual |
| ~~Téléphone vérifié~~ | ~~250~~ | — | **écarté** (décision founder) |

L'accueil est donc **deux fois plus sobre que le 500 historique** — mais chaque
coin achète un signal vérifiable, aucun n'entre dans la chaîne d'airdrop avant
J30, et le joueur enchaîne immédiatement sur la boucle gratuite (roue, tirs au
but, scratch, escalator) qui lui donne bien plus que ça dès la première semaine.

**Conséquence à surveiller** : à 250, le premier cosmétique (1 000c, `0135`)
reste à ~4 jours de jeu. C'est volontaire — l'aspiration est le moteur — mais si
la sim montre un décrochage D1/D3, le levier de correction est le palier
`first_prediction`, pas un bonus d'existence.

Puis la boucle prend le relais, comme demandé : roue gratuite, tirs au but
gratuits (5/jour réels — cf. D12), scratch gratuit, escalator de connexion
(10 → 200). Le joueur ne reste jamais à sec.

## 5. Le tableau de bord à surveiller (pas des chiffres gravés)

Ces montants sont des **flags serveur**, pas des constantes. À instrumenter dès
J1 :
- part des comptes qui atteignent « identité complète » (cible > 60 % — sinon
  l'échelle est trop dure ou le téléphone bloque) ;
- coût par installation vérifiée vs coût SMS réel ;
- taux de `fraud`/`review` sur les nouveaux comptes (`0132` fournit déjà
  device_fingerprint + signup_ip_hash + vélocité) ;
- D1/D7 des comptes vérifiés vs non vérifiés — c'est ça qui dit si l'échelle
  achète de la rétention ou juste de l'émission.

## 6. Arbitrages founder — TRANCHÉS

1. **Téléphone : NON.** Coût SMS + friction MENA écartés. L'échelle plafonne à
   250 et l'anti-sybil bascule sur la conversion J30 (§2.1), qui est plus chère
   à contourner qu'un numéro jetable.
2. **Non-minés, puis convertis après rétention : OUI.** Les coins d'onboarding
   n'entrent dans `mining_blocks` que si le compte est encore vivant à J30.

Reste à arbitrer **à l'implémentation** (technique, pas produit) : le critère
exact de « encore actif » à J30 — `last_seen_at` seul est trop faible, il faut
un vrai seuil d'engagement (§2.1).

## 7. Ce que ça n'est pas

Ce doc **ne remplace pas** la sim. Une fois (1) et (2) tranchés, la validation
utile est une Monte-Carlo sur la cohorte d'entrée : émission d'onboarding × volume
d'acquisition, part non minée vs minée, et le profit d'un fermier sous les
plafonds `0132`. La sim S102 (5 000 users × 90 j, 6 personas) est le socle à
étendre — son script vivait dans `scratchpad/`, il est à réécrire.

---
*Sources : `0130:69-77` (skip-list auto-minage) · `0132` (anti-farm) · S91 §2.1
(standard monétaire) · S102 (personas + 176 c/j) · `auth_repository.dart:105-113`
(le mint client à supprimer).*
