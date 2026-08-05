# S120 — Tableau de bord

> Lire CE fichier avant de rouvrir le sujet. Il remplace la relecture du plan
> S120 d'origine : il porte l'état réel, ce qui a été réfuté, et ce qui reste.
> Mis à jour à chaque commit.

**Référence design : `rivalaClaudeDesign4.0/`** (le contenu est étiqueté V3, c'est
un mislabel de Claude Design — c'est bien la v4). `rivalaClaudeDesign3.5/` est
abandonné. Sources de vérité dans ce dossier : `SPECS.md`, `COLORS.md`,
`MAPPING.md`, et surtout `Rivala App V3.dc.html` — **le proto qui tourne**.
Mesurer dedans, ne pas déduire de la doc : la doc dit « radial 9%/5% », le
fichier dit `.10` et `.06`.

---

## Règles de conduite (posées par le founder, permanentes)

| # | Règle | Où ça mord |
|---|---|---|
| 1 | **Vérifier l'app en vrai avant de valider** | Un golden de widget ne prouve que son widget. C'est comme ça qu'on a annoncé « matériau v4 intégré » alors qu'il était monté sur 3 écrans sur 52. |
| 2 | **Ne pas oublier la web compagnon** (`web/`) | ✅ À jour : visuel, i18n ×3, frontière serveur/client, Next 15. Plus aucune dette nommée. |
| 3 | **L'anglais est PRIMAIRE**, puis français, arabe (puis pt/es) | De l'anglais en dur = défaut mineur. Du **français** en dur = défaut majeur : cassé pour l'audience principale ET pour l'arabe. |
| 4 | **Garder les mockups sur toutes les pages** | Pour tester le design. |
| 5 | **Zéro régression** ; finir et finaliser, pas ouvrir des chantiers | Chaque lot passe les 5 gates avant commit. |
| 6 | **Tableau + todo cochée à chaque commit** | Ce fichier. |
| 7 | **Polices, user-friendliness, dopamine** | Ce qui fait qu'une app est élégante, pas seulement correcte. |
| 8 | Étape par étape, en mode CTO | Décider, mesurer, livrer, dire ce qui reste. |

### Les 6 gates, avant chaque commit
`flutter analyze --no-fatal-infos` **0/0** · `flutter test` (PowerShell +
jonction `C:\RivalaNoSpace`) · `verify_i18n.py` · `copy_audit.py` ·
`audit_migrations.py` · **`verify_web_i18n.py`** (nouveau — la vitrine
n'avait aucun filet).

⚠️ Deux gates ne tournent PAS dans une session cloud Linux : `analyze` et
`test` dépendent de la jonction Windows. Un lot qui ne touche pas `app/` est
donc complet sans eux — mais il faut le DIRE, pas le sous-entendre.

---

## Décisions founder en attente → `RIVALA_S120_CROISEMENT_SCOUTS.md`

Deux arbitrages **conditionnent tout le reste** et ne sont pas techniques :

1. **Vend-on des coins ?** Cinq packs actifs (100 → 10 500 coins, 0,99 $ →
   49,99 $, `0017:33-37`) créditent le solde UNIQUE et fongible : un coin
   acheté peut donc poser un prono. La doctrine S91 dit « BUY expression,
   never power » — **le catalogue contredit la doctrine écrite, en
   production**. Arrêter la vente rouvrirait l'expiration saisonnière comme
   puits et sortirait de cinq régimes réglementaires.
2. **Quelle entité facture ?** Le Maroc n'est pas une localisation marchande
   Google Play.

Tant qu'ils ne sont pas tranchés, **tout code de billing et toute décision
de puits sont du travail à risque**. Le détail, les sources et ce qui est
vérifié-vs-sourcé sont dans le doc de croisement.

---

## Ce qui est FAIT

| # | Lot | Commit | Ce que ça a réellement changé |
|---|---|---|---|
| ✅ | **P0-1** Hub Pronos | `35257ca` | L'onglet 1 s'appelait « Picks » et rendait la liste des **Experts**. Une app de pronos dont la boucle centrale n'avait pas de destination. Le hub existe : rail 7 jours, filtres 3 états, en-têtes collants, rangées 64 px en pile. |
| ✅ | **P0-2** Drapeaux « cassés » | — | **RÉFUTÉ.** 255 SVG présents (`MA.svg` inclus). L'auditeur mesurait un zip GitHub, qui ne matérialise jamais les sous-modules. Rien à corriger. Piège consigné dans `CLAUDE.md`. |
| ✅ | **P0-3** Surface de trading | `5c42972` | Cotes brutes, prix dérivé, courbe, positions — un carnet d'ordres à un tap d'un message de chat. Gelée (flag `trading_enabled`, migration 0164), pas supprimée : un gel se lève, une suppression ne se défait pas. |
| ✅ | **R1** Triage des écrans | `96627f7` | 5 fichiers morts supprimés, dont un **doublon de nom de classe** (`GlobalActivityScreen` ×2) et l'ouverture de packs en double (celle du Store est la vivante). |
| ✅ | **R4** Matériau + palette | `96627f7`, `82a4295` | 31 sites de verre ramenés aux **2 identités v4** (la couche partagée portait 9 flous et zéro saturation — la cause du « tout gris »). 44 `Colors.*` bruts sortis. 3 sources uniques instaurées : rareté, division, couleur d'événement. |
| ✅ | **Vérité des tests** | `6126a2f` | 5 bugs qu'aucun des 351 tests ne voyait, dont : le hub Pronos **ne rendait pas** (assertion sliver), `.tr()` n'a **jamais** résolu dans les tests, et le thème n'avait **pas de police par défaut** (bug de prod : police système sur les 3 plateformes). |
| ✅ | **Hub Profil** | `0e8da2a` | 3 champs FANTÔMES lus en prod (`referralCode`, `id`, `globalRank`) → ErrorWidget pour tout utilisateur ayant une ligne `tipster_profiles`. Le panneau de division affichait un critère XP que le serveur n'applique pas. |
| ✅ | **Fonds recalés** | `2b41b47` | L'aurore avait 3 masses au lieu de 2, à 16 % au lieu de 10 %, floue à 80 au lieu de 38. La bonne trame hexagonale existait depuis S116 et **n'était montée nulle part** ; celle affichée était 2× trop grande, teal, avec des lignes de terrain absentes du proto. |
| ✅ | **R2** Feuille de prono | `296568b` | La feuille existait (1360 lignes) et le hub ne l'ouvrait PAS — un tap poussait vers la fiche du match. Deux écrans pour un geste qui doit en coûter un. « Annuler 5 s » n'aurait rien pu annuler : aucun RPC, aucune politique DELETE → migration `0165`, fenêtre mesurée sur l'horloge SERVEUR. Vérifié avant d'écrire : miser/annuler en boucle ne mine aucun bloc (`pick_refund` exclu par `0123`). |
| ✅ | **5 hubs visibles** | `3a1a26a` | Accueil / Jeux / Social entrent au harnais (chaîne `QuickAccessRow → missions → currentUser → Supabase.instance` coupée à la racine + sentinelle nommante). Ce qu'ils ont montré : compte à rebours aux libellés collés (« DAYSHOURSMINS »), une puce « Tous » en français sur écran anglais, et **les polices de marque sans `▶ ✓ ✗`** — lu dans les `cmap`, pas supposé. `Inter` ouvre désormais la chaîne de repli : la classe entière du tofu se ferme, dans les 3 langues. |
| ✅ | **R6** Retour de pression | `db0c05a` | Les VALEURS existaient depuis S102 (`pressScale: 0.97`, `feedback: 140ms`) et `RivalaButton` était la SEULE surface à les appliquer. `ArenaCard` — 24 fichiers — avait un `GestureDetector` nu : le doigt appuie, rien ne bouge. Primitive `Pressable` (une maison, pas deux copies), échelle surchargeable dans la plage .92-.97, haptique réservé aux gestes qui engagent. Testé sur le COMPORTEMENT : un jeton juste ne prouve pas qu'une surface s'enfonce. |
| ✅ | **R6** Retour de pression | `db0c05a` | (voir plus bas) |
| ✅ | **Web compagnon** | `be12eec` | 17 jours de retard rattrapés. Le verre web était le MÊME défaut que l'app avant S119 : `rgba(5,14,18,.8)` + `blur(2rem)`, quasi opaque, 2× trop flou, **zéro saturation**. L'aurore copiait les valeurs de l'app **d'avant sa correction** — le commentaire le disait lui-même. La trame hexagonale (couche 3 sur 4) manquait entièrement. Palette en HSL approximé : ancre #061015 au lieu de #050E12, `loss` = rouge Tailwind au lieu du rose-rouge de marque, **or absent**. Mesuré au `getComputedStyle` sur la page qui tourne. |
| ✅ | **4ᵉ champ fantôme** | `2ef946f` | Veille : `strict-casts` (déjà activé) n'attrape PAS les appels sur `dynamic` ; `avoid_dynamic_calls` le fait et n'est dans AUCUN preset. Activé → 56 sites, dont 12 dans les fichiers exacts des bugs du hub Profil. En typant, un QUATRIÈME est tombé : `hall_of_fame` passait un `LeaderboardEntry` à la carte d'identité, qui lit `xp` — champ absent de ce type. 56 → 0. |
| ✅ | **Invariant clés brutes** | `728035b` | `.tr()` ne résolvait jamais en test : ce n'est pas notre bug, c'est easy_localization#337, ouvert depuis **février 2021**. Un défaut permanent de dépendance s'asserte, il ne se corrige pas par discipline. Et **aucun golden ne pouvait l'attraper** — en CI les harnais de golden remplacent le texte par des rectangles. Vérifié en sabotant. |
| ✅ | **Tribune du Profil** | `87ffee6` | Bannière `stadium_cyan.svg` (asset déjà présent, jamais posé là) + carte d'identité passée de 95 % d'opacité au verre v4, sinon la bannière n'aurait rien traversé. |

| ✅ | **Vitrine trilingue, pour de vrai** | `d5999db`, `a4c500f` | Deux commits antérieurs annonçaient « la vitrine parle trois langues » ; la mesure donnait 102 chaînes françaises et 49 % du dictionnaire non lu. 63 → 235 clés × 3. Le premier commit pose le FILET puis corrige (premier contact, pages légales, parrainage) ; le second finit les surfaces SEO/B2B et branche la porte. Ce que le recâblage a sorti au-delà des chaînes : trois `_fr ?? _en` qui servaient du français à un anglophone, une date `fr-FR` en dur, et les liens internes de six pages qui perdaient la langue au premier clic. |
| ✅ | **Next 14 → 15.5.22** | `21da38b` | 12 advisories propres à `next` éteintes (SSRF, 2× DoS Server Components, request smuggling, cache poisoning, XSS App Router). Ce que la migration a révélé compte autant : `params` devenu Promesse, les 3 routes d'image OpenGraph n'étaient couvertes ni par le codemod ni par le build — sans `await`, toutes les cartes partagées repartaient en anglais. Et une fois corrigées, la carte arabe rendait **0 octet** : il manquait une police, pas une capacité de Satori. Vérifié au runtime, serveur démarré : `/en` 90 Ko · `/fr` 88 Ko · `/ar` 85 Ko, trois contenus distincts. |
| ✅ | **Un gate mort remis en vie** | `a4c500f` | `audit_migrations.py` pointait sur `C:\Users\<nom>\Rivala\...` — un chemin absolu d'UNE machine, donc mort en CI et dans toute session cloud. Résolu depuis `__file__` : 167 migrations auditées, NO ISSUES. Il échouait au moins bruyamment plutôt que de verdir à vide, seule raison pour laquelle rien n'est passé dessous. |

### Outils durcis au passage
- `copy_audit.py` apprend **3 catégories** : français en dur dans la couche
  présentation (bloquant), français dans démo/seed (advisory, 42 restants),
  et **clé référencée absente des trois bundles** — celle qui met
  `badges.title` en clair à l'écran. Détecteur vérifié non-no-op.
- Harnais de goldens **plein cadre** (`hub_screens_golden_test.dart`) : c'est
  lui qui a trouvé la majorité des bugs ci-dessus. Rendu déterministe par
  injection d'horloge après avoir cassé à la bascule de minuit.
- **`verify_web_i18n.py` (nouveau, 6ᵉ gate).** Quatre contrôles : parité des
  3 dictionnaires · clé lue mais absente · français en dur · clé orpheline
  (advisory). Il a appris **quatre** pièges, chacun découvert en le faisant
  tourner, pas en théorie : accolades DANS une chaîne (`alt="{t.x}"`, qui
  rend la clé en clair) · français collé à une interpolation, invisible à
  une regex `>...<` · français dans un littéral JS (`title: "Mes picks du
  jour"`), la même classe de fuite que les labels Dart côté app · appel de
  méthode pris pour une clé fantôme. Détecteur de littéraux validé 13/13 sur
  échantillon. Son canal advisory a fait son travail : sur 12 orphelines,
  8 correspondaient à de l'UI réellement non câblée.

---

## Ce qui RESTE

> ⚠️ **Trois lignes de ce tableau étaient FAUSSES avant la re-mesure du
> 02/08.** Elles auraient envoyé la session suivante construire ce qui
> existe déjà (R9) et sous-estimer d'un facteur 3 ce qui reste (les flags).
> Re-mesurer avant de planifier, y compris ses propres notes.

| # | Lot | État | Pourquoi ça compte |
|---|---|---|---|
| ~~1~~ | ~~**Web — i18n absente**~~ | ✅ `d5999db` + `a4c500f` | **FAIT — et le premier passage était surestimé.** Deux commits avaient annoncé « la vitrine parle trois langues ». Mesure réelle : **102 chaînes françaises dans 11 fichiers** et **31 des 63 clés semées lues par personne** (49 % du dictionnaire décoratif). Cause : l'app a deux filets, la vitrine n'en avait **aucun**. Réglé : 235 clés × 3, porte `verify_web_i18n.py` verte et branchée. Trois défauts de FOND au passage (colonne `_fr` préférée quelle que soit la langue : ligue du match, catalogue de derbies, événement surge du boost) + les liens internes qui perdaient la langue au premier clic. |
| ~~2~~ | ~~**Web — Next 14 sans correctifs de sécurité**~~ | ✅ `21da38b` | **14.2.35 → 15.5.22.** Mesuré : 21 vulnérabilités dont **12 propres à `next`** (SSRF, 2× DoS Server Components, request smuggling, cache poisoning middleware, XSS App Router) → **0 propre à `next`**, 18 au total. Cible 15 et non 16 : minimum qui purge les advisories, un seul saut majeur. Next 15 ET 16 acceptent React ^18.2 → pas de migration React 19 forcée. `next-intl` retiré au passage (déclaré, importé nulle part). |
| ~~3~~ | ~~**Web — `use client` en haut d'arbre**~~ | ✅ `d5999db` + `a4c500f` | Les 4 pages racines le portaient (accueil, installation, parrainage, boost) : le fichier marqué embarque **tous ses imports** dans le bundle client. Chacune a maintenant une enveloppe serveur + un `*Client` — l'i18n l'a imposé, le dictionnaire étant `server-only`. **Mesuré, pas déduit** : `grep -l '"use client"' $(find src/app -name page.tsx)` ne rend plus que des occurrences en COMMENTAIRE, aucune directive. |
| 4 | **Verre : coût réel** | à mesurer | Veille : chaque `backdrop-filter` = un readback de texture + une passe de flou **par frame dès que le fond bouge** — et notre aurore animée fait bouger le fond en permanence, des deux côtés. Rien n'est mutualisé entre deux ÉLÉMENTS, même à recette identique. Aucun benchmark public sérieux n'existe ; les chiffres qui circulent sont du SEO. À mesurer nous-mêmes avant d'optimiser. |
| 4bis | **Anti-abus — le garde-fou de vélocité n'existe pas** | 🔴 à décider | Audit du 02/08 (`RIVALA_S120_RAPPORT_ECONOMIE.md` §9). Trois mécanismes, trois états : le chat est **implémenté** en RLS avec la bonne valeur (le flag l'annonce juste sans être lu — et le brancher est un arbitrage de PERF, une sous-requête par message) · le limiteur partagé existe mais **1 fonction Edge sur 27** l'utilise, avec des presets en dur dont un CONTREDIT la RLS du chat · et la vélocité par âge de compte (`asl_day1_actions_per_hour_cap = 10`, identifiée **P0-5 par une simulation à 1 000 utilisateurs** pour attraper un motif de bot précis) a été **configurée mais jamais construite**. ⚠️ Pas à corriger seul : ce qui arrive quand le plafond saute (ralentir / refuser / shadow-ban) est une décision produit, et se tromper punit de vrais joueurs. |
| 5 | **R3** Économie v3 + **flags zombies** | ⚙️ **en cours — le chiffre ne bouge plus** | **Le nombre a bougé QUATRE fois (13 → 55 → 41 → 37 → 35), jamais parce que le code changeait : parce que chaque session recomptait à la main.** Un chiffre qui bouge sans que rien ne bouge n'est pas une mesure, c'est une rumeur — et on a planifié dessus deux fois. C'est réglé par un compteur : **`scripts/audit_feature_flags.py`**. Il corrige deux biais : les commentaires comptaient comme des lecteurs (ma propre phrase « ce flag n'a aucun lecteur » ressuscitait le flag), et la sous-chaîne comptait comme une correspondance (`trading_enabled`, lu, faisait passer `match_trading_enabled`, mort, pour vivant). **Mesure du 05/08, reproductible : 145 semés · 14 désactivés · 27 sans aucun lecteur.** Témoins vérifiés : les 4 flags que je sais lus en sortent bien. ⚠️ Cette ligne annonçait « 29 restants » : elle soustrayait 8 de 37 alors que 6 de ces 8 n'étaient déjà plus dans les 37. **Le tri n'a que trois issues, et les confondre est ce qui a fait sous-estimer ce chantier deux fois : A à brancher** (valeur en dur ailleurs, ~1 h — `0172` l'a fait pour le classement) · **B à construire** (valeur nulle part, des jours) · **C à désactiver** (annonce une AUTRE règle que celle appliquée — seul cas dangereux, `0170`/`0171`/`0173`). Reste 27 : familles `premium` (5), puis `ad` · `asl` · `og_*` · `underdog` · `chat` (2 chacune) et 12 isolés. Le gros est du **B** — `premium_*`, `og_*_badge_limit`, `contest_entry_cost`, `tournament_enabled`, `match_trading_enabled` décrivent des fonctionnalités jamais écrites. **Deux C repérés et pas encore traités**, à faire au prochain passage : `sync_fixtures_interval_hours` (annonce 1 h, le cron tourne toutes les **6 h** — plafond volontaire, l'API-Football gratuite donne 100 requêtes/jour, donc le brancher naïvement griller le quota) et `iap_rate_limit_minutes` (annonce un garde-fou que `verify-receipt` n'implémente pas — même motif que `max_referral_rewards`). Un **A** identifié : `chat_rate_limit_msgs_per_10s`, qui dit vrai (5, exactement la RLS) mais dont le branchement est un arbitrage de PERF, une sous-requête par message inséré. |
| 6 | **R9** Plateforme | ⚠️ **EN GRANDE PARTIE RÉFUTÉ** | Cette ligne disait « ni cron, ni push, ni resets, **ni Sentry** ». **Trois des quatre sont faux.** Mesuré : `sentry_flutter: ^8.2.0` monté dans `main.dart` (garde `SENTRY_DSN` + `kReleaseMode`) et `logger.dart` · `firebase_messaging: ^15.0.0` avec `notification_service.dart` **réellement initialisé** depuis `app_router.dart:573` · au moins 5 migrations `pg_cron`, dont `0092_sync_fixtures_cron_6h` (scores) et `0113_reactivation_push_cron`. **Ce qui manque n'est pas du code, c'est de la CONFIG.** Le seul défaut de code trouvé est CORRIGÉ (`0168`) : trois crons portaient `https://YOUR_PROJECT_REF...` **et** n'envoyaient aucun `Authorization` alors que leurs 5 cibles ont `verify_jwt = true`. Reste donc, côté founder : poser `app.settings.supabase_url` + `app.settings.service_role_key`, et le DSN Sentry. |
| 7 | **R7** En-tête Profil sans carte | à faire · décision design | Le proto pose l'identité **directement sur la tribune** (avatar composite + cadre + sigil + drapeau), sans carte. Notre carte vient de v18.0.5. |
| 8 | **R5** RTL — reste | partiel | ⚠️ Le plan annonçait « 566 EdgeInsets non directionnels ». **Mesure réelle : 29** — l'audit comptait les `top:`/`bottom:`, qui sont neutres. Un golden arabe plein cadre existe désormais sur le hub Pronos. Reste : les painters (22 sur 26 ne lisent pas la direction, mais la plupart ne DOIVENT pas être miroités : logos, pièce, ballon). |
| 9 | **R8** Démo — reste | partiel | Profil, badges, avatars : fait. Reste classement, boutique, roue/scratch/tir au but. |

### Bloqué — action du founder seul
- Mesure de perf sur un **vrai Android milieu de gamme** (le gain
  `BackdropGroup` de S119.4 est **modélisé, pas mesuré**).
- Comptes Apple / Google / Supabase-prod.
- **Trois réglages à poser en base, sinon la plateforme reste inerte** —
  le code les attend désormais et échoue avec un message qui dit quoi faire
  (`0168`) :
  `ALTER DATABASE postgres SET "app.settings.supabase_url" = 'https://<ref>.supabase.co';`
  · idem `app.settings.service_role_key` · et `SENTRY_DSN` en dart-define
  sur les builds release (le code Sentry est monté et garde sur DSN vide).

---

## Dette ouverte, nommée

**~~La web compagnon n'a rien reçu.~~** ENTIÈREMENT RÉGLÉ : visuel
(`be12eec`), i18n (`d5999db`, `a4c500f`), frontière client/serveur
(4 pages racines → 0), sécurité (`21da38b`). La vitrine n'a plus de dette
nommée.

**Décision founder en attente — `posthog-js`.** Déclaré dans
`web/package.json`, importé NULLE PART, et **11 des 18 paquets vulnérables
restants en descendent** (dompurify, protobufjs, toute la chaîne
@opentelemetry). Je ne l'ai pas retiré de moi-même : c'est le SDK
d'analytics et R9 parle d'observabilité. Le retirer ferait tomber l'audit
autour de 7. Le garder suppose de le CÂBLER, pas de le laisser dormir.

**Le reste de l'audit npm, nommé :** `ws` ← `@supabase/supabase-js` ·
`js-yaml` + `brace-expansion` ← `eslint` 8 (en fin de vie, une montée en 9
est le vrai correctif) · `postcss` + `sharp` ← `next` lui-même.

**3 clés i18n web sans lecteur** (`common.backHome`, `common.soon`,
`common.verified`) — advisory. Elles décrivent de l'UI qui n'existe pas
encore ; à supprimer ou à câbler, pas à laisser dormir indéfiniment.

**25 appels sur cible `dynamic`** dans la couche données. `avoid_dynamic_calls`
est ALLUMÉE en `info` : elle signale tout nouveau code dynamique sans bloquer
le gate 0/0. À passer en `warning` puis `error` quand ils seront typés.

**42 littéraux français hors couche présentation** (démo/seed). Signalés en
advisory par `copy_audit` pour ne pas coincer le gate sur de la dette connue.
`--strict` les rend bloquants le jour où on les traite.

---

## Pièges payés — ne pas les repayer

- **Un zip GitHub ne matérialise jamais les sous-modules.** Vérifier un asset
  dans le dépôt de TRAVAIL, jamais dans une archive. (A fait conclure à tort
  que les 255 drapeaux étaient cassés.)
- **`dynamic` fait taire le compilateur.** `profileProvider` est typé
  `dynamic` : trois getters inexistants ont vécu jusqu'en production.
  `profile?.X` court-circuite sur null, donc un compte de test neuf ne voit
  rien — le bug ne frappait que les vrais tipsters.
- **Un golden qui lit `DateTime.now()` échoue le lendemain.** Injecter
  l'horloge.
- **La doc du proto arrondit.** `COLORS.md` dit 9%/5% ; le fichier dit
  `.10`/`.06`. Mesurer dans `Rivala App V3.dc.html`.
- **Le verre ne va pas partout.** SPECS §10 : nav, bulles, cartes de jeux,
  feuilles. Les rangées de liste denses sont **plates par design** — j'allais
  les vitrer, la spec m'a arrêté.
- **Deux constantes jumelles sans lien = un mensonge en attente.** Le devis
  de gain recopie `BASE_MULTIPLIERS` du serveur. C'est exact aujourd'hui, et
  par accident : le serveur prétend préférer une cote réelle
  (`match.odds_snapshot`), mais sa requête ne sélectionne que trois colonnes
  et `matches` n'a pas ce champ — la branche est inerte. Le jour où de vraies
  cotes arrivent, le devis doit VENIR du serveur, pas être deviné plus
  finement.
- **`strict-casts` ne voit PAS les appels sur `dynamic`.** Il interdit le cast
  implicite, pas l'accès à un membre. La règle qui correspond est
  `avoid_dynamic_calls`, absente de tous les presets Dart. Quatre champs
  fantômes sont partis en production sous ce trou.
- **Un golden ne peut pas prouver le LANGAGE.** Il ratifie l'état qu'on lui
  donne, et en CI les harnais remplacent le texte par des rectangles pour
  neutraliser le rendu de police. Ni clé brute, ni inversion fr/ar détectable.
  Il faut des assertions TEXTUELLES en plus des pixels.
- **Un défaut permanent d'une dépendance s'asserte.** easy_localization#337
  est ouvert depuis février 2021. « Faire attention » n'est pas une stratégie.
- **Un jeton juste ne prouve pas qu'il est appliqué.** `pressScale: 0.97`
  était testé et correct depuis S102, pendant qu'une seule surface de l'app
  s'en servait. Tester la constante rassure ; tester le comportement protège.
- **Une chaîne de repli de polices qui ne parle que d'arabe.** `_arabicFallback`
  ne contenait que de l'arabe : un signe absent des polices d'affichage
  (`▶ ✓ ✗` manquent à Archivo, SpaceGrotesk, Anton) tombait sur l'arabe — qui
  ne l'a pas non plus — puis sur le tofu, dans LES TROIS langues. Vérifier
  dans les `cmap` des `.ttf`, pas au jugé.
- **Un détecteur qui ne voit qu'une moitié rassure à tort.** Le filet français
  cherchait des accents ; « Tous » est passé sur un écran anglais.
- **Un asset livré n'est pas un asset monté.** Trois fois dans ce sprint :
  `pattern_field.svg`, `stadium_cyan.svg`, `FieldPatternBg`. Écrits, livrés,
  jamais affichés. **Quatrième fois, la pire** : 31 des 63 clés i18n de la
  vitrine étaient semées à CÔTÉ du texte français qu'elles devaient
  remplacer. Une clé qui existe ne prouve rien ; il faut mesurer qu'elle est
  LUE — c'est le contrôle « orpheline » de `verify_web_i18n.py`.
- **Un module `server-only` empoisonne ses helpers.** `localePath()` vivait
  dans `i18n.ts` : aucun composant client ne pouvait l'appeler sans casser le
  build. Résultat, le pied de page pointait sur `/privacy` sans langue et le
  choix de l'utilisateur était perdu au premier clic. Les helpers partagés
  vivent hors de la barrière (`lib/locale.ts`).
- **Découper une phrase autour d'un élément fige l'ordre des mots du
  français.** Un montant en gras au milieu d'une phrase, un `<br/>` entre
  « jours » et « de série » : l'arabe ne suit pas cet ordre. Une seule clé
  avec un jeton (`{bonus}`, `{email}`, `{username}`), et c'est le rendu qui
  scinde. Idem `pl-6` → `ps-6` : une propriété logique suit la direction.
- **Un `??` entre deux colonnes de langue est un défaut de langue, pas un
  repli.** `league_name_fr ?? league_name_en` sert du français à un
  anglophone. Trois occurrences trouvées (match, derbies, surge boost), plus
  un `toLocaleString("fr-FR")` en dur. Chercher le motif, pas l'instance.
- **Une regex lazy sur du texte neutralisé part en backtracking
  catastrophique.** La porte web ne rendait plus la main en 120 s après avoir
  élargi son extraction. Pour du texte structuré, un scanner linéaire n'a pas
  ce risque — et il est plus facile à lire.
- **`(?i)` sur une heuristique d'exclusion la retourne contre soi.**
  L'exclusion « classes Tailwind » (`^[a-z]+(\s+[a-z0-9...]+)+$`) rendue
  insensible à la casse avalait « Mes picks du jour » : le détecteur ne
  trouvait plus rien. Les classes utilitaires sont minuscules PAR
  DÉFINITION, c'est ce qui les distingue d'une phrase.
- **Un gate qui ne tourne que sur une machine n'est pas un gate.**
  `audit_migrations.py` pointait sur `C:\Users\<nom>\Rivala\...` : mort
  partout ailleurs, CI comprise. Il échouait au moins bruyamment (exit 1)
  plutôt que de verdir à vide — c'est la seule raison pour laquelle aucune
  collision de numéro n'est passée dessous. Résoudre depuis `__file__`.
- **Ne pas brancher une porte rouge.** `verify_web_i18n.py` a été livré au
  premier lot mais branché dans `gate_all.ps1` seulement au second, quand il
  est passé au vert. Une porte qui bloque tous les commits dès son arrivée
  se fait désactiver dans la semaine.
- **Un message d'erreur nomme un symptôme, pas une cause.**
  `lookupType: 5 - substFormat: 3 is not yet supported` désignait le moteur
  de rendu Satori ; j'allais l'inscrire comme « limite amont à asserter ».
  Testé d'abord : il manquait juste une police couvrant l'arabe. La carte
  OpenGraph arabe rend depuis. **Ne pas conclure à une limite de dépendance
  sans avoir essayé** — c'est l'inverse exact du piège easy_localization,
  et les deux coexistent.
- **Un codemod officiel ne couvre pas tout, et le trou est silencieux.**
  `next-async-request-api` a transformé 13 fichiers mais pas les routes
  d'image OpenGraph ni le type d'un layout non-async. Ni `tsc` ni le build ne
  signalaient les images : sans `await`, `params.lang` vaut `undefined` et la
  carte repart sur le repli — donc toujours en anglais. Après un codemod,
  vérifier au RUNTIME que chaque langue rend quelque chose de DIFFÉRENT.
- **Une idée d'optimisation se mesure avant d'être gardée.** Rendre les
  `fetch` de polices paresseux supprimait 3 `unhandledRejection`… et faisait
  passer les 3 cartes OG en HTTP 500 : `new URL(..., import.meta.url)` au
  niveau module est ce qui fait TRACER l'asset par le bundler. Essayé,
  mesuré, rejeté, écrit dans le fichier pour que personne ne le retente.
- **Une dépendance déclarée n'est pas une dépendance utilisée.** `next-intl`
  et `posthog-js` étaient dans `package.json` sans un seul import. La
  première a été ajoutée POUR l'i18n et n'a jamais servi — pendant que la
  vitrine restait monolingue. Avant d'ajouter un paquet, vérifier qu'un
  précédent ne dort pas déjà pour le même besoin.
