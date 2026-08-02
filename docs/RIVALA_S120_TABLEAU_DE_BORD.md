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
| 2 | **Ne pas oublier la web compagnon** (`web/`) | ⚠️ Non touchée depuis le 12/07 — voir « Dette ouverte ». |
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

## Ce qui est FAIT (8 commits)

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

| # | Lot | État | Pourquoi ça compte |
|---|---|---|---|
| ~~1~~ | ~~**Web — i18n absente**~~ | ✅ `d5999db` + `a4c500f` | **FAIT — et le premier passage était surestimé.** Deux commits avaient annoncé « la vitrine parle trois langues ». Mesure réelle : **102 chaînes françaises dans 11 fichiers** et **31 des 63 clés semées lues par personne** (49 % du dictionnaire décoratif). Cause : l'app a deux filets, la vitrine n'en avait **aucun**. Réglé : 235 clés × 3, porte `verify_web_i18n.py` verte et branchée. Trois défauts de FOND au passage (colonne `_fr` préférée quelle que soit la langue : ligue du match, catalogue de derbies, événement surge du boost) + les liens internes qui perdaient la langue au premier clic. |
| 2 | **Web — Next 14 sans correctifs de sécurité** | à faire | Veille : release de mai 2026, **13 advisories** (bypass middleware, DoS RSC, SSRF, cache poisoning), corrigés uniquement en 15.5.18 / 16.2.6. « For Next.js 13.x and 14.x users: patches are not planned. » Vercel précise que le WAF ne peut pas les bloquer. Nous sommes en `^14.2.3`. Pas d'urgence à l'heure (la CVSS 10.0 de déc. 2025 n'affecte pas 14.x stable) mais une dette qui ne se rembourse plus. |
| ~~3~~ | ~~**Web — `use client` en haut d'arbre**~~ | ✅ `d5999db` + `a4c500f` | Les 4 pages racines le portaient (accueil, installation, parrainage, boost) : le fichier marqué embarque **tous ses imports** dans le bundle client. Chacune a maintenant une enveloppe serveur + un `*Client` — l'i18n l'a imposé, le dictionnaire étant `server-only`. **Mesuré, pas déduit** : `grep -l '"use client"' $(find src/app -name page.tsx)` ne rend plus que des occurrences en COMMENTAIRE, aucune directive. |
| 4 | **Verre : coût réel** | à mesurer | Veille : chaque `backdrop-filter` = un readback de texture + une passe de flou **par frame dès que le fond bouge** — et notre aurore animée fait bouger le fond en permanence, des deux côtés. Rien n'est mutualisé entre deux ÉLÉMENTS, même à recette identique. Aucun benchmark public sérieux n'existe ; les chiffres qui circulent sont du SEO. À mesurer nous-mêmes avant d'optimiser. |
| 5 | **R3** Économie v3 + 13 flags zombies | à faire | Des `feature_flags` sans lecteur client : l'illusion d'un interrupteur qui n'éteint rien. |
| 6 | **R7** En-tête Profil sans carte | à faire | Le proto pose l'identité **directement sur la tribune** (avatar composite + cadre + sigil + drapeau), sans carte. Notre carte vient de v18.0.5. |
| 7 | **R9** Plateforme | à faire | Ni cron scores live, ni push, ni resets conscients du fuseau, **ni Sentry**. Sans reporting on n'apprend jamais qu'un écran est tombé en prod — exactement la classe de bug trouvée sur le Profil. |
| 8 | **R5** RTL — reste | partiel | ⚠️ Le plan annonçait « 566 EdgeInsets non directionnels ». **Mesure réelle : 29** — l'audit comptait les `top:`/`bottom:`, qui sont neutres. Un golden arabe plein cadre existe désormais sur le hub Pronos. Reste : les painters (22 sur 26 ne lisent pas la direction, mais la plupart ne DOIVENT pas être miroités : logos, pièce, ballon). |
| 7 | **R8** Démo — reste | partiel | Profil, badges, avatars : fait. Reste classement, boutique, roue/scratch/tir au but. |

### Bloqué — action du founder seul
- Mesure de perf sur un **vrai Android milieu de gamme** (le gain
  `BackdropGroup` de S119.4 est **modélisé, pas mesuré**).
- Comptes Apple / Google / Supabase-prod.

---

## Dette ouverte, nommée

**~~La web compagnon n'a rien reçu.~~** RÉGLÉ pour le visuel (`be12eec`),
pour l'i18n (`d5999db`, `a4c500f`) et pour la frontière client/serveur
(4 pages racines → 0, vérifié au grep). **Reste UNE dette web : Next 14 hors
correctifs de sécurité** — release de mai 2026, 13 advisories, corrigés
uniquement en 15.5.18 / 16.2.6, « patches are not planned » pour 14.x. C'est
désormais le seul point ouvert de la vitrine, et le seul qui ne se corrige
pas en écrivant du code : c'est une montée de version à faire et à tester.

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
