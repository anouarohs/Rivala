# S120 — Rapport économie : comment les coins entrent, sortent, et ce qui ne marche pas

> Écrit **avant** l'arbitrage « vend-on des coins ? », pour qu'il se prenne
> sur pièces. Tout ce qui suit est **mesuré dans le code de ce dépôt** au
> 02/08/2026, avec `fichier:ligne`. Les rares estimations sont marquées
> ⚠️ ESTIMÉ et leur méthode est donnée.
>
> Ce document ne recommande rien sur la vente de coins — il donne les
> nombres. La décision est dans `RIVALA_S120_CROISEMENT_SCOUTS.md`.

---

## 0. Le chiffre à retenir

**Le plus gros pack IAP (10 500 coins, 49,99 $) vaut environ 11 jours de jeu
gratuit.** Le plus petit (100 coins, 0,99 $) en vaut environ 2 heures — moins
qu'un simple tour de roue quotidien plus le bonus de connexion.

C'est la conséquence de §2 : l'émission gratuite est élevée (≈ 942
coins/jour mesurés, hors pronostics).

Les puits, eux, fonctionnent mieux que ne le disait la première version de
ce rapport — voir la correction en §3. Le vrai trou est ailleurs : **les
missions émettent sans plafond quotidien** (§4).

---

## 1. L'architecture, en une phrase

Un **robinet unique** (`credit_coins`), un **solde unique et fongible**
(`profiles.coins_balance` — aucune colonne `purchased_*` / `earned_*` nulle
part, sur 132 occurrences), et des puits qui débitent directement. Toute
émission positive non exclue est **hachée dans `mining_blocks`** pour un
futur airdrop.

### Ce qui n'est JAMAIS miné (`0130:70-77`)

`iap_purchase`, `iap_refund`, `admin_adjust`, `pick_refund`, `pick_stake`,
`badge_purchase`, `stand_purchase`, `booster_purchase`, `pin_purchase`,
`cosmetic_purchase`, `follow_upgrade`, `chat_bypass_refund` — plus tout
montant ≤ 0.

**C'est la meilleure décision de l'économie actuelle** : on ne peut pas
acheter sa place dans l'airdrop. À ne pas régresser.

---

## 2. Les robinets — ce qui crée des coins

### 2.1 Émission quotidienne d'un joueur gratuit assidu

⚠️ **ESTIMÉ** — somme des valeurs **mesurées** dans `feature_flags`, en
supposant un joueur qui consomme tout ce qui lui est offert et ne mise pas.

| Source | Calcul | Coins/jour |
|---|---|---|
| Bonus de connexion | `daily_login_bonus = 25` | 25 |
| Farming | `farm_base_reward = 50`, cycle `86400 s` | 50 |
| POWER mining | `power_slot_rewards = [20,40,75]`, slot `28800 s` → 3/j | 135 |
| Roue — tour gratuit | espérance **44,2** (voir §2.2) | 44,2 |
| Roue — 2 tours par pub | `ad_wheel_extra_spin_cap = 2`, **sans coût** | 88,4 |
| Pubs récompensées | `ad_reward_coins_base = 75` × `ad_reward_daily_cap = 8` | 600 |
| **Total mesuré** | | **≈ 942** |

**Non compté ici** (donc le vrai total est plus haut) : scratch, tir au but
(`shootout_free_cap_per_day = 3`), quiz, missions, et le gain net des
pronostics.

Sur un mois : **≈ 28 000 coins** sans dépenser un centime.

### 2.2 La roue : puits en théorie, robinet en pratique

> ⚠️ **CORRECTION du 02/08.** Une première version de cette section donnait
> une espérance de **52,5** et un jackpot de **2 000**. C'étaient les
> chiffres du REPLI codé en dur, pas de la table en vigueur. J'avais aussi
> écrit que les segments n'étaient « semés nulle part » : faux, le flag
> `wheel_probability_table` est semé en `0073` puis re-semé en `0112`. La
> roue EST server-authoritative. Chiffres réels ci-dessous.

Table en vigueur — `0112_wheel_rebalance_v17.sql` (la dernière écriture
gagne) :

| Probabilité | Lot |
|---|---|
| 42 % | 25 coins |
| 22 % | 50 coins |
| 15 % | boost XP (0 coin) |
| 10 % | énergie (0 coin) |
| 5 % | 100 coins |
| 2 % | 250 coins |
| 1,5 % | 500 coins |
| 0,5 % | jackpot 1 000 coins |
| 2 % | 10 coins |

**Espérance = 44,2 coins** (somme des probabilités : 100 %). Coût d'un tour
payant : `wheel_spin_cost = 100`.

- Tour **payé** → −55,8 coins nets. Bon puits.
- Tour **gratuit quotidien** → +44,2 nets. Robinet.
- Tour **par pub** → +44,2 nets. `wheel-engine/index.ts:74-76` le dit en
  toutes lettres : « No coins charged ».

### Le vrai défaut, trouvé en corrigeant le précédent

Le repli `_defaultSegments()` — utilisé si le flag est absent, désactivé ou
illisible — portait encore la table de `0073` : **espérance 52,5, jackpot
2 000**. Soit **19 % plus généreux que la configuration réelle**, jackpot
doublé.

**Le sens de la panne était le mauvais.** Supprimer le flag, le désactiver
ou casser son JSON rendait la roue plus rentable : une panne devenait un
robinet. Les deux tables avaient déjà divergé une fois (`0073` → `0112` sans
mise à jour du code).

Corrigé, et surtout **outillé** : `audit_migrations.py` vérifie désormais
que l'espérance du repli ne dépasse jamais celle de la table semée, et que
les probabilités font bien 100 %. L'invariant est asymétrique volontairement
— un repli plus AVARE est acceptable (un joueur lésé par une panne se
rembourse), un repli plus généreux ne l'est pas (une inflation silencieuse
ne se reprend pas).

⚠️ Le commentaire du moteur annonçait par ailleurs « EV: ~150 coins » —
chiffre de S80 jamais mis à jour, **3,4× faux**. Corrigé. Un commentaire
d'économie faux est pire qu'absent : on raisonne dessus.

---

## 3. Les puits

> ⚠️ **CORRECTION du 02/08, après première rédaction.** Une première version
> de ce rapport concluait « toute la grille cosmétique est morte, le puits
> d'expression n'est pas branché ». **C'était faux**, et c'est le genre
> d'erreur qui aurait orienté une décision. Détail et leçon en fin de
> section.

Croisement des valeurs **semées** dans `feature_flags` contre celles
**réellement lues par du code** :

| Puits | Valeur | État du FLAG | Le puits lui-même |
|---|---|---|---|
| `wheel_spin_cost` | 100 | ✅ LU | ✅ fonctionne |
| `streak_shield_cost` | 200 | ✅ LU | ✅ fonctionne |
| `premium_monthly_coins_cost` | 5 000 | ✅ LU | ✅ fonctionne |
| `cosmetic_price_common/rare/epic/legendary` | 1 000 / 5 000 / 15 000 / 40 000 | 🔴 MORT | ✅ **fonctionne quand même** — voir ci-dessous |
| `contest_entry_cost` | 250 | 🔴 MORT | ❓ non vérifié |

### Les cosmétiques : le flag est mort, le puits est vivant

Les prix ne viennent pas de `feature_flags` mais d'un **catalogue serveur**,
ce que la doctrine autorise explicitement (« prices/rewards live in
`feature_flags` **or server catalogs** »). `0135_cosmetics_catalog_secure_sink`
crée la table `cosmetics` avec le prix EN LIGNE, aux mêmes valeurs
(1 000 / 5 000 / 15 000 / 40 000).

Et la chaîne est complète, vérifiée maillon par maillon :
table `cosmetics` → RPC `unlock_cosmetic` (prix pris au catalogue,
`auth.uid()` vérifié) → `app/lib/features/profile/data/cosmetics_repository.dart:114,142`
→ `cosmetic_ladder_screen.dart` → **routé** (`app_router.dart:474`).

Cette migration a même corrigé une faille au passage : l'ancien
`unlock_avatar(u_id, a_id, a_price)` faisait confiance à un **prix fourni
par le client** — on pouvait acheter n'importe quel cosmétique pour 1 coin,
et débiter le compte d'un AUTRE utilisateur.

**Ce qui reste vrai** : les quatre flags `cosmetic_price_*` sont des
doublons morts du catalogue. Inoffensifs aujourd'hui, mais c'est un
catalogue qui ment — quelqu'un changera un jour `cosmetic_price_epic` en
s'attendant à ce que le prix bouge. À supprimer (P2).

### La leçon, qui vaut plus que la correction

**Un flag mort ne signifie pas « fonctionnalité manquante ». Il peut
signifier « remplacé par un meilleur mécanisme ».** C'est l'image en miroir
du piège que ce sprint traque depuis le début (« un asset livré n'est pas
un asset monté ») : ici l'indice pointait vers un manque, et la réalité
était un progrès.

La méthode qui départage n'est pas l'intuition, c'est de **remonter la
chaîne complète** — table, RPC, dépôt client, écran, route. Je l'ai fait
pour les cosmétiques après coup ; je l'ai fait AVANT de conclure pour
`mission_daily_reward_cap` et `signup_bonus_coins`, qui sont bien morts
(§4).

---

## 4. Les autres valeurs d'économie mortes

| Flag | Valeur semée | Pourquoi ça compte |
|---|---|---|
| `signup_bonus_coins` | **500** | ⚠️ **CORRECTION du 02/08 — j'avais présenté ce flag comme « le bouton qui corrigerait le départ à zéro, prêt à câbler ». C'est FAUX et c'était trompeur.** La dotation de départ a été **supprimée par décision founder** (S114 D2), et elle n'a jamais existé côté serveur : c'était une fiction CLIENT — l'écran d'accueil fêtait un « +50 » que personne ne créditait (`welcome_celebration_overlay.dart:157-162`). S115 a supprimé la constante Dart en la nommant « **a booby trap waiting for the next person to wire it up** » (`app_constants.dart:16-20`). Le flag est le dernier morceau de ce piège → désactivé en `0171`. Le RCT du croisement des scouts est une raison de **redécider**, pas de recâbler. |
| `welcome_bonus_coins` | 100 | Doublon du précédent, même histoire, même piège → désactivé en `0171`. |
| `first_win_bonus_coins` | 500 | Le moment le plus fort du parcours (première victoire) n'a pas sa récompense. |
| `mission_daily_reward_cap` | 200 | **8 sites appellent `credit_coins` avec `mission_reward`** et aucun plafond quotidien ne s'applique. ✅ Vérifié en remontant la chaîne : `0147` lit `ad_quest_double_cap`, PAS celui-ci — son commentaire « the daily cap » parle du plafond de doublage par pub. Aucun autre lecteur. |
| `mission_reward_multiplier` | 1.0 | Le levier global sur les missions n'a pas de lecteur : impossible de calibrer sans redéployer. |
| `quiz_daily_reward_coins` | 50 | Le quiz émet, mais pas depuis ce réglage. |
| `ad_coin_topup_amount` | 50 | Doublon inerte de `ad_reward_coins_base` (75, lu). |

### Le piège des jumelles, encore

`shootout_free_limit = 5` (🔴 MORT) contre `shootout_free_cap_per_day = 3`
(✅ LU). **Deux valeurs contradictoires pour la même règle** ; c'est la
vivante qui gagne, mais un lecteur du catalogue croira que la limite est 5.
C'est le piège « deux constantes jumelles sans lien » déjà au registre.

---

## 5. Ce qui marche bien, et mérite d'être protégé

- **Le robinet unique.** `credit_coins` est le seul point d'émission
  positive ; il n'est jamais appelé avec un montant négatif (les puits
  débitent directement). Ça rend le coupe-circuit `coin_economy_paused`
  possible — et il est branché depuis `0167`.
- **L'exclusion IAP de la chaîne de minage** (`0130:70-77`).
- **Le plafond de pubs** `ad_reward_daily_cap = 8`, lu et appliqué : c'est
  la seule borne réelle sur le plus gros robinet.
- **L'économie des pronostics est server-authoritative depuis `0166`** :
  mise min/max, verrouillage, plafond quotidien (`picks_per_day_limit = 30`)
  et anti-flood viennent tous du serveur.
- **Anti-farm du parrainage** : `referral_velocity_cap_24h = 5`,
  `referral_ip_cluster_cap_24h = 10`, `max_referral_rewards = 100` — tous
  lus.

---

## 6. Ce que ce rapport n'a PAS mesuré

À ne pas confondre avec « ça va bien » :

- Le gain **net** de la boucle de pronostics (dépend du taux de réussite
  réel ; multiplicateurs de base 1x2 = 2.0, score exact = 8.0,
  over/under = 1.8, BTTS = 1.75 — `submit-prediction:89-94`).
- Les économies du scratch, du tir au but et du quiz en détail.
- Le comportement réel en production — **aucune donnée d'usage n'existe**,
  le produit n'est pas lancé. Tout ci-dessus est de l'arithmétique sur des
  paramètres, pas de l'observation.

---

## 7. Ce que ça change pour l'arbitrage « vendre des coins »

Trois faits, sans recommandation :

1. **Un coin acheté est indistinguable d'un coin gagné** (solde unique). Il
   peut donc poser un prono — c'est-à-dire acheter du pouvoir, ce que la
   doctrine S91 interdit explicitement.
2. **Le plus gros pack vaut ~11 jours de jeu gratuit.** À ce prix relatif,
   la proposition de valeur de l'achat est faible pour le joueur assidu et
   n'attire que le joueur pressé.
3. **Le puits d'expression fonctionne** (échelle cosmétique, 1 000 →
   40 000 coins, câblée de la table à la route). Ce qui ne fonctionne pas,
   c'est le **plafonnement de l'émission** : 8 robinets de missions sans
   borne quotidienne, alors que le flag pour les borner est semé à 200.

Le point 3 est vrai **quelle que soit** la décision : brancher le plafond
des missions est utile en option A comme en option B. C'est le seul P0
d'économie qui n'attend aucun arbitrage.

---

## 8. Travail dérivé, prêt à être planifié

| Priorité | Lot | Pourquoi |
|---|---|---|
| ~~**P0**~~ ✅ `0169` | Plafond quotidien des missions (`mission_daily_reward_cap`) | **FAIT.** Compteur dédié `mission_daily_coins` — surtout PAS une somme sur `coin_transactions`, la raison `mission_reward` étant partagée par le farming, le POWER et le derby : plafonner par raison aurait bridé trois boucles qui ont leur propre cadence. Un seul compteur pour les DEUX portes (réclamation + doublage par pub), sinon le plafond fuyait. Écrête au lieu de refuser, et renvoie enfin le montant RÉELLEMENT crédité — la RPC renvoyait le nominal, ce qui aurait affiché un gain non reçu. |
| **P1** · ⚠️ **décision founder, PAS un câblage** | Rouvrir (ou non) la dotation de départ | La dotation a été **tuée volontairement** (S114 D2) après avoir été une fiction client. Le RCT (n≈575 000 : ~5 % de D1, ~7 % de D7) justifie de **redécider**, pas de rebrancher un flag. Si c'est rouvert : dotation **verrouillée en dépense**, non minée à l'octroi — sinon on crée un faucet et on pollue la chaîne d'airdrop. |
| ~~**P1**~~ ✅ | ~~Sortir les segments de roue vers `feature_flags`~~ | **SANS OBJET** — ils y étaient déjà (`0112`). Le vrai défaut était le REPLI, 19 % plus généreux que la table semée : corrigé et outillé (§2.2). |
| ~~**P2**~~ ✅ `0170` | Jumelles mortes qui CONTREDISENT la valeur en vigueur | **FAIT — 6 flags désactivés**, pas supprimés : un DELETE efface la trace et la prochaine session les recrée de bonne foi. `is_active = false` + une description qui NOMME la source vivante laisse un panneau là où quelqu'un ira chercher. ⚠️ `welcome_bonus_coins` et `signup_bonus_coins` sont exclus du lot : morts tous les deux, mais ils ne contredisent aucune valeur vivante — il n'y a simplement pas de dotation de départ. Les désactiver effacerait l'intention. |

---

## 9. La couche anti-abus — trois mécanismes, trois états différents

Audit du 02/08, en triant les flags zombies. Les plafonds de vélocité
protègent les robinets : un bot qui enchaîne les actions vide l'économie
plus vite qu'un joueur. Trois mécanismes coexistent, dans trois états.

### ✅ Le chat : implémenté, valeur cohérente, flag non branché

La limite vit dans une **politique RLS** (`0153`, dernière version) :

```sql
(SELECT count(*) FROM chat_messages
  WHERE user_id = auth.uid() AND created_at > now() - interval '10 seconds')
  < CASE WHEN <bypass payant actif> THEN 16 ELSE 5 END
```

Le flag `chat_rate_limit_msgs_per_10s = 5` **annonce exactement la même
valeur** — il n'est simplement pas lu. Ce n'est donc pas un défaut de
comportement.

⚠️ Et ce n'est **pas** un câblage d'une heure : mettre une sous-requête
`feature_flags` dans un `WITH CHECK` la fait s'exécuter **à chaque insertion
de message**. C'est un arbitrage de performance, pas une corvée.

### ⚠️ Le limiteur partagé : écrit, presque pas adopté

`supabase/functions/_shared/rate_limit.ts` expose `checkRateLimit` /
`guardRateLimit` et quatre presets **codés en dur** (`chatSend` 20/min,
`miniGame` 5/min, `mutation` 30/min, `rewardClaim` 10/min).

**Une seule fonction Edge sur 27 l'utilise** : `submit-prediction`. Les 26
autres — dont la roue, le scratch, le tir au but, les réclamations de pub —
n'ont aucun garde-fou de cadence côté fonction.

À noter : le preset `chatSend` (20/min) **contredit** la règle réellement
appliquée par la RLS (5 par 10 s = 30/min). Deux chiffres pour la même
limite, dont un inerte — le piège des jumelles, encore.

### 🔴 La vélocité par âge de compte : jamais implémentée

`0112` a semé, sous le titre « ASL-011 velocity check tightening (P0-5 from
sim2) » :

- `asl_day1_actions_per_hour_cap` = **10** — « drop threshold 50 → 10
  actions/h to catch the Zakaria bot pattern that slipped 1.5d on the
  1000-user run »
- `asl_default_actions_per_hour_cap` = **50**

**Aucun code ne lit ces flags, et aucun mécanisme de vélocité par âge de
compte n'existe.** Le durcissement identifié comme P0 par une simulation à
1 000 utilisateurs a été *configuré* mais jamais *construit*. Le motif de bot
que la simulation avait attrapé passerait aujourd'hui.

> ⚠️ Ce n'est **pas** une correction à faire seul : décider ce qui arrive
> quand le plafond saute — ralentir, refuser, shadow-ban, alerter — est une
> décision produit, et se tromper punit de vrais joueurs. Ce qui est établi
> ici, c'est que le garde-fou n'existe pas, pas ce qu'il devrait faire.

### Ce que ça change pour l'économie

Les ~942 coins/jour de §2.1 supposent un joueur qui respecte les cadences.
Les cadences des JEUX (roue, scratch, tir au but) sont bornées par leurs
propres compteurs quotidiens, qui eux fonctionnent — c'est ce qui limite
réellement l'émission. Mais rien ne borne la **fréquence d'appel** des 26
fonctions Edge non couvertes, ni la vélocité d'un compte de moins de 24 h.
