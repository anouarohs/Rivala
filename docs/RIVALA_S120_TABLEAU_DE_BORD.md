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

### Les 5 gates, avant chaque commit
`flutter analyze --no-fatal-infos` **0/0** · `flutter test` (PowerShell +
jonction `C:\RivalaNoSpace`) · `verify_i18n.py` · `copy_audit.py` ·
`audit_migrations.py`.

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
| ✅ | **Tribune du Profil** | `87ffee6` | Bannière `stadium_cyan.svg` (asset déjà présent, jamais posé là) + carte d'identité passée de 95 % d'opacité au verre v4, sinon la bannière n'aurait rien traversé. |

### Outils durcis au passage
- `copy_audit.py` apprend **3 catégories** : français en dur dans la couche
  présentation (bloquant), français dans démo/seed (advisory, 42 restants),
  et **clé référencée absente des trois bundles** — celle qui met
  `badges.title` en clair à l'écran. Détecteur vérifié non-no-op.
- Harnais de goldens **plein cadre** (`hub_screens_golden_test.dart`) : c'est
  lui qui a trouvé la majorité des bugs ci-dessus. Rendu déterministe par
  injection d'horloge après avoir cassé à la bascule de minuit.

---

## Ce qui RESTE

| # | Lot | État | Pourquoi ça compte |
|---|---|---|---|
| 1 | **Web compagnon** | à faire | Aucun changement S119/S120 appliqué. Voir « Dette ouverte ». |
| 2 | **R3** Économie v3 + 13 flags zombies | à faire | Des `feature_flags` sans lecteur client : l'illusion d'un interrupteur qui n'éteint rien. |
| 3 | **R7** En-tête Profil sans carte | à faire | Le proto pose l'identité **directement sur la tribune** (avatar composite + cadre + sigil + drapeau), sans carte. Notre carte vient de v18.0.5. |
| 4 | **R9** Plateforme | à faire | Ni cron scores live, ni push, ni resets conscients du fuseau, **ni Sentry**. Sans reporting on n'apprend jamais qu'un écran est tombé en prod — exactement la classe de bug trouvée sur le Profil. |
| 5 | **R5** RTL — reste | partiel | ⚠️ Le plan annonçait « 566 EdgeInsets non directionnels ». **Mesure réelle : 29** — l'audit comptait les `top:`/`bottom:`, qui sont neutres. Un golden arabe plein cadre existe désormais sur le hub Pronos. Reste : les painters (22 sur 26 ne lisent pas la direction, mais la plupart ne DOIVENT pas être miroités : logos, pièce, ballon). |
| 6 | **R8** Démo — reste | partiel | Profil, badges, avatars : fait. Reste classement, boutique, roue/scratch/tir au but. |

### Bloqué — action du founder seul
- Mesure de perf sur un **vrai Android milieu de gamme** (le gain
  `BackdropGroup` de S119.4 est **modélisé, pas mesuré**).
- Comptes Apple / Google / Supabase-prod.

---

## Dette ouverte, nommée

**La web compagnon n'a rien reçu.** Dernier commit `web/` : 12/07/2026. Elle
n'a ni le matériau v4, ni la palette unifiée, ni les fonds recalés. Le founder
a demandé explicitement de ne pas l'oublier ; ça n'a pas été fait pendant tout
S119-S120. À traiter comme un lot à part entière, pas comme un appendice.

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
  jamais affichés.
