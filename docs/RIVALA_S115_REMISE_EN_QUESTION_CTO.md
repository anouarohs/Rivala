# S115 — REMISE EN QUESTION TOTALE (mode CTO, sans anesthésie)

> Demande founder : *« remets en question tout le projet »*. Voici l'exercice,
> fait en red-team contre les FAITS du repo et — première fois en 115 sessions —
> contre la **réalité extérieure au repo**. Chaque claim est cité. Ce doc ne
> flatte pas ; il est écrit pour éviter le seul échec qui compte.

---

## 0. LE FAIT QUI DOMINE TOUS LES AUTRES

**Rivala n'a jamais touché la réalité.**

Vérifié ce jour, par observation directe (pas par déclaration) :

| Fait | Preuve |
|---|---|
| Le compte Supabase connecté ne contient **aucun projet Rivala** — un seul projet existe : `moneybotos`, statut **INACTIVE**, autre venture | API Supabase management, 2026-07-19 |
| **Aucune URL Supabase réelle** nulle part dans le repo — l'app ne connaît que le fallback local `127.0.0.1:54321` avec la clé anon de démo | grep `supabase.co` : 0 hit hors node_modules ; `main.dart:19-23` |
| Un build **release** lève une exception sans dart-defines → **aucun build release n'a jamais tourné** | `main.dart:119-123` |
| Les **158 migrations** — RLS, tokenomics hash-chaînée, anti-farm, mes 0156-0158 — n'ont jamais été appliquées sur **aucune base** | conséquence des deux lignes ci-dessus ; la GO-list S103 §5.1 le disait déjà |
| Zéro présence store, zéro user, zéro mesure | GO-list S103 §5.5 ; aucune console configurée |

*(Caveat honnête : si un projet Supabase existe sur un AUTRE compte, ce
paragraphe tombe — mais rien dans le repo ne pointe vers lui, et l'app ne
saurait pas s'y connecter.)*

**Conséquence brutale : depuis ~20 sessions, on polit une simulation.** La
suite verte (335 tests), les goldens, l'audit serveur↔client de S114 — tout
cela vérifie la **cohérence interne** d'un système qui n'a jamais rencontré un
seul utilisateur, un seul octet de prod, une seule impression publicitaire.
L'ironie de S114 : on a fermé un exploit (`open_pack` à 0 coin) qui n'a jamais
été exploitable, puisque la fonction n'a jamais existé en base. C'était juste
— mais le rendement marginal de ce travail tend vers zéro tant que le contact
réalité n'a pas eu lieu. **Le risque n°1 du projet n'est pas dans le code. Il
est dans le fait qu'il n'y a pas de projet — au sens opérationnel du terme.**

Auto-critique incluse : mes propres sessions ont obéi à « refonte visuelle »
pendant que l'item existentiel (§5.1 de la GO-list) dormait. Un CTO doit
remonter ça au founder à chaque session, pas l'exécuter en silence.

---

## 1. Ce qui est RÉELLEMENT solide (pour être juste)

- **L'économie est honnête et server-authoritative — dans le code.** S114 a
  fermé D1→D17 : plus une seule promesse fausse à l'écran, prix/récompenses
  en flags, RLS verrouillée au niveau colonne. C'est un vrai actif.
- **La discipline d'ingénierie est au-dessus du niveau du marché** : suite
  335/335, i18n 1157×3 stricte, migrations append-only auditées, doctrine
  visuelle écrite, sim économique 5000×90j.
- **Le positionnement est défendable sur le papier** : halal-friendly, pas de
  cash-out (Apple 5.3.4 clean), evergreen post-WC2026, MENA+francophone mal
  servi par les incumbents.
- **Le corpus de docs** (~90) est un capital de transmission rare.

C'est un **excellent blueprint**. Le problème est qu'un blueprint ne se
rétentionne pas.

## 2. Les 6 hypothèses NON TESTÉES qui portent tout le projet

Chacune avec sa condition de mort. Aucune ne se teste dans le repo.

**H1 — « Les joueurs MENA veulent une app de pronos gamifiée SANS cash-out. »**
Zéro donnée. Le marché 2026 des prediction markets est dopé au real-money
(Polymarket/Kalshi) ; Rivala parie sur l'inverse (ego > argent, blueprint).
C'est peut-être génial (marché halal massif, jeunes sans carte bancaire) —
personne n'en sait rien. *Test : beta fermée 20-50 joueurs, D7 > 25 %.
Mort si : D1 < 20 % malgré itérations.*

**H2 — « Les rewarded ads sont le moteur de revenus scalable. »**
Tout le modèle repose sur des eCPM rewarded MENA jamais mesurés (pas même un
compte AdMob configuré — les IDs sont des IDs de test, `ads_service.dart:86-99`).
La sim S102 dit ~0.5 pub/joueur/jour hors farmers. *Test : eCPM réel × pubs/DAU
réelles sur la beta. Mort si : ARPDAU pub < coût infra/DAU.*

**H3 — « La promesse pré-token retient sans être un passif. »**
La chaîne n'est « pas airdrop-grade » (S94 B9), le flag `mining_chain_v2` est
OFF, et la promesse d'un futur airdrop est exactement le genre de chose
qu'Apple 5.3.4 et un régulateur peuvent requalifier. Le lexicon S101 la
contient (« preuve, archive, jamais argent ») — c'est bien géré, mais c'est un
**passif conditionnel** qu'on alourdit à chaque session tokenomics. *Test :
la beta retient-elle PAREIL avec le framing « archive » seul ? Mort si : la
rétention dépend d'une promesse qu'on ne peut légalement pas tenir.*

**H4 — « Un solo founder sans device peut OPÉRER 15 systèmes vivants. »**
La plus sous-estimée. Chaque système shippé est un coût d'exploitation
permanent : quiz à alimenter, missions à tourner, saisons de battle-pass,
modération de chatrooms en 3 langues dont RTL, et la file anti-fraude de 0132
qui parque les parrainages en `review`/`fraud` **pour revue founder — sans
aucune UI d'admin** (constat S114 §b). Le jour où il y a des users, cette
dette d'exploitation explose en même temps que la joie. *Test : lister ce que
UNE semaine de liveops coûte en heures. Mort si : > ce que le founder peut
tenir 52 semaines.*

**H5 — « Le skill-core est un produit. »**
Sans données vivantes, non. Clé API-Football absente, `sync-live-scores`
existe mais **aucun cron ne l'appelle** (S109), l'analyste IA est mocké
(`ia_service.dart`), le H2H est un hash déguisé (LAW-13 flaggé S109). Le cœur
« sacré » est une coquille tant que la data ne coule pas. *C'est un problème
d'OPS, pas de code — et il est sur le chemin critique de la beta.*

**H6 — « L'evergreen remplace le catalyseur WC2026. »**
Le hook d'acquisition d'origine est mort (lancement glissé). Ce qui reste :
le moteur viral (réparé hier, `4608a1e`) et la vivacité du contenu (= H5).
Des reliques WC2026 traînent encore sur des surfaces user (`missions_views.dart:160-172`,
« QUEST TO 2026 » + une règle « double coins » qui n'existe même pas côté
serveur — D14). *Test : d'où viennent les 100 premiers users ? Si la réponse
est « on verra », H6 est morte.*

## 3. Le verdict

**Le projet ne meurt pas d'un défaut de qualité. Il meurt, si rien ne change,
de n'avoir jamais existé.** L'app est virtuellement AAA+ — au sens littéral de
« virtuellement ». Chaque session supplémentaire de polish sur une app sans
backend réel a un coût d'opportunité maximal : elle repousse le seul
événement qui produit de l'information — le contact avec des joueurs.

**Inversion d'ordre d'exécution, effective immédiatement :**

### P0 — CONTACT RÉALITÉ (la seule priorité)
1. 👤 **Founder, ~10 minutes** : créer le projet Supabase Rivala
   (supabase.com → New project, région `eu-west-1` ou proche MENA). C'est le
   déverrouillage de TOUT le reste.
2. 🤖 Moi, dès que le projet existe (j'ai l'accès MCP management) :
   appliquer les 158 migrations dans l'ordre, déployer les 27 Edge Functions,
   vérifier les advisors sécurité, seed, smoke-tests E2E réels — **la
   première exécution vraie de 115 sessions de SQL.** J'y découvrirai des
   bugs ; c'est le but.
3. 🤖 Build release web avec les vrais dart-defines → première app réelle,
   partageable par URL à des testeurs (pas besoin des stores pour la beta).
4. 👤 Clé API-Football (le plan gratuit suffit pour la beta) + 🤖 cron
   `sync-live-scores` → le skill-core devient vrai.

### P1 — BETA FERMÉE (20-50 joueurs, la communauté du founder)
Mesurer, pas deviner : D1/D7, pubs/DAU, taux de complétion onboarding,
funnel parrainage. C'est là que H1/H2/H6 vivent ou meurent.

### P2 — GEL DE PÉRIMÈTRE (pendant la beta)
**PARK** (pas de nouveaux investissements) : stands B2B (a besoin de trafic),
contests (`contest_entry_cost` flag mort), voice rooms (flag), saisons
battle-pass (liveops), premium-en-coins (RPC sans bouton), toute nouvelle
surface. **KEEP** : pronos + leaderboard + mining + wheel/scratch/shootout +
missions + parrainage + chat basique. **Les lots visuels 2/4/5/6/7 (assets
ClaudeDesignv2.0) continuent** — ils servent la beta — mais ils passent
DERRIÈRE tout item P0.

### La phrase qui résume
> **AAA+ se juge par des joueurs, pas par des goldens.** Tout ce qui
> n'approche pas un joueur réel de l'app est désormais secondaire.

## 4. Ce qui reste exécutable AUJOURD'HUI sans le founder

1. ~~D14 — purger les reliques WC2026~~ (fait dans la foulée de ce doc).
2. ~~Constantes piégées~~ — `app_constants.dart:17` porte encore
   `signupBonusCoins = 500` (0 lecteur, mais contredit la décision D2 et
   attend de piéger quelqu'un) (fait).
3. Runbook « contact réalité » prêt à dérouler dès que le projet existe
   (`docs/RIVALA_S115_REALITY_BOOTSTRAP_RUNBOOK.md`).

---
*Sources : API Supabase management (2026-07-19) · `main.dart:19-123` ·
GO-list `RIVALA_S103_PRODUCT_READINESS.md` §5 · S109 data-truth matrix ·
S114 audit contrats (`docs/RIVALA_S114_AUDIT_CONTRATS_SERVEUR_CLIENT.md`) ·
S102 sim multipersona · S94 B9.*
