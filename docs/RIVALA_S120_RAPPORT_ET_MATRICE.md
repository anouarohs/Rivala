# S120 — Rapport total, roadmap, et matrice par type d'utilisateur

> Écrit le 2026-07-31. HEAD `517d1bd`. **18 commits S120.**
> Le suivi opérationnel lot-par-lot vit dans
> [`RIVALA_S120_TABLEAU_DE_BORD.md`](RIVALA_S120_TABLEAU_DE_BORD.md) ; ce
> fichier-ci est le rapport d'ensemble et **la matrice de comportement**.
> Tout ce qui suit est mesuré dans le dépôt de travail, pas déduit.

---

## 1. L'état, en un coup d'œil

| | |
|---|---|
| Écrans Flutter | **50** |
| Migrations Supabase | **164 fichiers**, dernière `0165` (un numéro sauté historiquement — `audit_migrations.py` ne signale aucune collision) |
| Edge Functions | **29** |
| Clés i18n | **1246 × 3 locales**, parité stricte |
| Tests | **364**, verts |
| Goldens | **24 images**, dont **6 de hub plein cadre** (les 5 hubs + le miroir arabe du hub Pronos) |
| Gates | analyze 0/0 · test 364/364 · i18n OK · copy_audit clean · migrations NO ISSUES |

**Les 5 gates avant chaque commit** — `flutter analyze --no-fatal-infos` 0/0 ·
`flutter test` (PowerShell + jonction `C:\RivalaNoSpace`) · `verify_i18n.py` ·
`copy_audit.py` · `audit_migrations.py`.

---

## 2. Ce que S120 a réellement changé

Le sprint a suivi un plan d'audit externe (P0-1→3, R1→R9). **Deux de ses
points se sont révélés faux à la mesure**, et la moitié du travail réel n'y
figurait pas : ce sont des bugs que le plan ne pouvait pas voir, parce qu'ils
n'étaient visibles qu'en regardant l'app tourner.

### 2.1 Le motif dominant du sprint

Neuf fois sur dix, le problème n'était **pas** qu'il manquait du code. C'était
que du code écrit, livré et correct **n'était branché nulle part** :

| Chose | État trouvé |
|---|---|
| `pattern_field.svg` (trame du proto) | livré, jamais monté — une autre trame s'affichait |
| `FieldPatternBg` (le portage fidèle, écrit en S116) | écrit, jamais monté |
| `stadium_cyan.svg` sur le profil | asset présent, jamais posé là |
| Feuille de prono (1360 lignes, complète) | le hub Pronos ne l'ouvrait pas |
| `pressScale: 0.97` (jeton, depuis S102) | juste, testé, appliqué sur **une seule** surface |
| `LedMatrixText` | construit, monté nulle part |

> **La leçon, écrite au registre :** un asset livré n'est pas un asset monté ;
> un jeton juste ne prouve pas qu'il est appliqué. La question utile n'est
> jamais « est-ce écrit ? » mais « est-ce **à l'écran** ? ».

### 2.2 Les bugs de production trouvés

Tous invisibles aux 351 tests d'alors. Tous trouvés **en regardant** l'app.

| Bug | Qui était touché | Cause |
|---|---|---|
| Hub Pronos ne rendait pas | tout le monde | en-tête collant annonçant 36 px pour un contenu de 33 → assertion sliver puis null check |
| `profile.referralCode` | **les tipsters uniquement** | champ inexistant sur `TipsterProfile` |
| `profile.id` | les tipsters | le champ s'appelle `userId` |
| `profile.globalRank` | les tipsters | champ inexistant **partout** |
| `xp` sur `LeaderboardEntry` | Hall of Fame | deux types différents passés au même widget |
| `pick_value` casté en `String` | tout prono actif | c'est du `jsonb`, donc une `Map` |
| Thème sans police par défaut | 3 plateformes | police système au lieu de la marque |
| `▶` en tofu | 3 langues | aucune police de marque ne contient U+25B6 |

**Le fil commun des quatre premiers** : `profileProvider` était typé
`dynamic`. Et le piège dans le piège — `profile?.X` court-circuite sur `null`,
donc **un compte de test neuf ne voyait rien**. Le bug ne frappait que les
utilisateurs qui comptent le plus.

### 2.3 Ce que le plan d'origine avait faux

| Annoncé | Mesuré |
|---|---|
| « Tous les drapeaux cassés au runtime » | **255 SVG présents.** L'auditeur mesurait un zip GitHub, qui ne matérialise jamais les sous-modules. |
| « 566 `EdgeInsets` non directionnels » | **29.** Le compte incluait les `top:`/`bottom:`, neutres en RTL. |

---

## 3. LA MATRICE — comportement de l'app par type d'utilisateur

C'est la vue à consulter pour savoir **ce que chaque profil voit réellement**,
et donc où porter l'effort ensuite.

Légende : ✅ opérationnel · 🟡 partiel ou dégradé honnêtement · ⬜ vide (pas
de donnée, pas de faux) · ❌ cassé ou absent · 🔒 volontairement fermé

### 3.1 Vue d'ensemble

| # | Profil | Comment on y arrive | Verdict global |
|---|---|---|---|
| **U1** | Visiteur web | `web/`, jamais installé l'app | 🟡 visuel à niveau, **monolingue français** |
| **U2** | Nouvel arrivant | premier lancement → age gate → onboarding | ✅ chemin complet |
| **U3** | Mineur refusé | répond « non » à l'age gate | ✅ sortie franche |
| **U4** | Joueur sans backend | build local `LOCAL_VIEW=true` | ✅ 5 hubs peuplés |
| **U5** | Joueur régulier | session, division `captain` | ✅ boucle centrale complète |
| **U6** | **Tipster vérifié** | `role = verified_tipster` | ✅ **réparé en S120** — était en ErrorWidget |
| **U7** | Joueur premium | `premium_until` dans le futur | ✅ sans pub, ×1.5 |
| **U8** | Joueur arabophone | locale `ar` | 🟡 rend et miroite, **1 golden sur 24** |
| **U9** | Modérateur / admin | route `/admin` | 🟡 fonctionnel, non couvert en démo |

### 3.2 Par hub — ce qui s'affiche

|  | Accueil | Pronos | Jeux | Social | Profil |
|---|---|---|---|---|---|
| **U1** visiteur web | — | — | — | — | — |
| **U2** nouvel arrivant | 🟡 rails vides, hero présent | ✅ liste + feuille | ✅ missions à 0 | ✅ salons | 🟡 division `rookie`, badges vides |
| **U4** sans backend | ✅ fixtures riches | ✅ 4 matchs, 2 live | ✅ missions démo | ✅ salons démo | ✅ profil `captain` complet |
| **U5** joueur régulier | ✅ | ✅ | ✅ | ✅ | ✅ |
| **U6** tipster | ✅ | ✅ | ✅ | ✅ | ✅ (⚠️ **était ❌ avant S120**) |
| **U7** premium | ✅ sans pub | ✅ | ✅ pas de `×2 (AD)` | ✅ | ✅ badge premium |
| **U8** arabophone | ✅ miroité | ✅ miroité, chiffres LTR | ✅ | ✅ | ✅ |
| **U9** admin | ✅ | ✅ | ✅ | ✅ + actions modo | ✅ |

### 3.3 Par geste central

| Geste | U2 nouveau | U4 démo | U5 régulier | U6 tipster | U7 premium |
|---|---|---|---|---|---|
| Voir les matchs du jour | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Engager un prono** | ✅ | 🟡 UI seule | ✅ | ✅ | ✅ |
| **Annuler dans les 5 s** | ✅ | ⬜ pas de serveur | ✅ | ✅ | ✅ |
| Voir le gain estimé | ✅ | ✅ | ✅ | ✅ | ✅ |
| Miner du POWER | ✅ | 🟡 UI seule | ✅ | ✅ | ✅ |
| Roue / scratch / tir au but | ✅ | ❌ **aucune démo** | ✅ | ✅ | ✅ |
| Regarder une pub ×2 | ✅ | 🟡 | ✅ | ✅ | 🔒 masqué (ad-free) |
| Parler dans un salon | ✅ | 🟡 lecture seule | ✅ | ✅ | ✅ |
| Vendre un stand | 🔒 non tipster | 🟡 | 🔒 | ✅ | 🔒 |
| **Trader des cotes** | 🔒 | 🔒 | 🔒 | 🔒 | 🔒 **gelé (0164)** |

### 3.4 Ce que chaque profil rencontre encore

| Profil | Ce qui reste à traiter |
|---|---|
| **U1** visiteur web | `lang="fr"` en dur, **55 chaînes françaises**, aucune i18n — alors que l'anglais est la langue primaire. C'est le **premier contact** d'un utilisateur. |
| **U2** nouvel arrivant | Écran d'accueil très vide au jour 0 (rails « mes pronos », « ma forme » sans données). L'échelle d'onboarding de R3 vise exactement ça. |
| **U4** sans backend | Roue, scratch et tir au but n'ont **aucune couverture démo** : trois jeux sur cinq restent inertes dans le build local. |
| **U6** tipster | Le rang affiche `—` : `TipsterProfile` ne porte pas de rang, et il dépend d'une portée (mondial / pays / semaine) non tranchée. Honnête, mais incomplet. |
| **U8** arabophone | **1 golden arabe sur 24.** Le miroir RTL du hub Pronos est fixé ; les 4 autres hubs ne sont pas couverts en arabe. 22 painters sur 26 ne lisent pas la direction du texte — la plupart ne doivent pas être miroités (logos, pièce, ballon), mais ça n'a pas été tranché un par un. |
| **U9** admin | Aucune couverture démo : la console est invisible en local. Sans importance produit, à savoir avant de la juger vide. |

---

## 4. Roadmap

### Immédiat — ce qui bloque un lancement crédible

| # | Lot | Pourquoi maintenant |
|---|---|---|
| 1 | **Web : i18n** | Le visiteur web est le premier contact, et il est monolingue français sur un produit dont l'anglais est la langue primaire. |
| 2 | **Web : Next 14 → 15.5.18+** | Majeure **explicitement exclue des correctifs de sécurité** depuis mai 2026 (13 advisories ; Vercel indique que le WAF ne peut pas les bloquer). Pas d'urgence à l'heure, mais une dette qui ne se rembourse plus. |
| 3 | **R8 : démo roue / scratch / tir au but** | Trois jeux sur cinq inertes dans le seul environnement où le founder peut juger l'app. |
| 4 | **R9 : Sentry** | Sans reporting, on n'apprend **jamais** qu'un écran est tombé en prod. C'est exactement la classe de bug du hub Profil : silencieuse, ciblée sur les meilleurs utilisateurs. |

### Court terme — finir le produit

| # | Lot |
|---|---|
| 5 | **R3** — économie v3, Gems, échelle d'onboarding, et les 13 `feature_flags` sans lecteur client |
| 6 | **R7** — en-tête Profil sans carte, comme le proto (avatar composite + cadre + sigil + drapeau posés sur la tribune) |
| 7 | **R5** — couverture RTL des 4 hubs restants, et arbitrage painter par painter |
| 8 | **R9** — cron scores live, push, resets conscients du fuseau |

### À mesurer avant d'optimiser

| # | Sujet |
|---|---|
| 9 | **Coût réel du verre.** Chaque `backdrop-filter` = un readback de texture + une passe de flou **par frame dès que le fond bouge** — et notre aurore animée fait bouger le fond en permanence, des deux côtés. Rien n'est mutualisé entre deux *éléments*, même à recette identique. Aucun benchmark public sérieux n'existe : à mesurer nous-mêmes. |
| 10 | **Le gain `BackdropGroup` de S119.4 est MODÉLISÉ, pas mesuré.** Il attend un vrai Android milieu de gamme. |

### Bloqué — action du founder seul

- Un **vrai téléphone Android milieu de gamme** pour toute mesure de perf.
- Comptes **Apple / Google / Supabase-prod**.

---

## 5. Ce qui est volontairement fermé

| Surface | Décision |
|---|---|
| **Trading de cotes** | 🔒 **Gelée** (`trading_enabled = false`, migration 0164). Trois écrans lisaient les cotes brutes, en dérivaient un prix, traçaient une courbe et tenaient des positions — à un tap d'un message de chat. Hors LAW-13, hors proto v4, risque Apple 5.3.4. **Gel et non suppression** : un gel se lève, une suppression ne se défait pas. |
| **Cotes décimales affichées** | 🔒 Interdit (LAW-13). Le gain est toujours en coins. |
| **Trois gains différents sur 1 / X / 2** | 🔒 Volontaire. Inventer trois montants serait une cote déguisée. Le serveur peut les différencier via `payout_home/draw/away` ; tant qu'il ne le fait pas, ils sont identiques et c'est honnête. |
| **Rang du profil** | 🔒 Affiche `—`. Le rang existe dans `LeaderboardEntry` et dépend d'une portée non tranchée. Afficher un chiffre dont personne ne sait ce qu'il mesure serait pire que rien. |

> **La ligne rouge économique, à écrire noir sur blanc :** aujourd'hui aucun
> coin n'est achetable en IAP. Le jour où ils le deviennent, la roue devient
> une *loot box* réglementée — Apple 3.1.1 impose alors d'afficher les
> probabilités, le monitoring CAP/ASA s'applique (depuis le 26 mai 2026) et
> le Digital Fairness Act européen exigera le prix réel à côté du prix en
> monnaie virtuelle. C'est un actif de conformité à protéger, pas un hasard.

---

## 6. Les pièges déjà payés

Ne pas les repayer. Le registre complet est dans le tableau de bord ; voici
ceux qui ont coûté le plus cher.

1. **Un zip GitHub ne matérialise jamais les sous-modules.** Vérifier un asset
   dans le dépôt de TRAVAIL, jamais dans une archive.
2. **`dynamic` fait taire le compilateur.** Quatre champs fantômes sont partis
   en production. `strict-casts` ne les voyait pas : il interdit le cast
   implicite, pas l'accès à un membre sur une cible `dynamic`. La règle qui
   correspond, `avoid_dynamic_calls`, n'est dans **aucun preset Dart**.
3. **Un golden ne peut pas prouver le LANGAGE.** Il ratifie l'état qu'on lui
   donne, et en CI les harnais remplacent le texte par des rectangles. Ni clé
   brute, ni inversion fr/ar détectable — il faut des assertions textuelles.
4. **Un défaut permanent d'une dépendance s'asserte.** `easy_localization#337`
   est ouvert depuis février 2021. « Faire attention » n'est pas une stratégie.
5. **La doc du proto arrondit.** `COLORS.md` dit 9 %/5 % ; le fichier qui
   tourne dit `.10`/`.06`. Mesurer dans `Rivala App V3.dc.html`.
6. **Un golden qui lit `DateTime.now()` échoue le lendemain.** Le premier a
   cassé à la bascule de minuit, en pleine session.
7. **Le verre ne va pas partout.** SPECS §10 : nav, bulles, cartes de jeux,
   feuilles. Les listes denses sont **plates par design** — j'allais les
   vitrer, la spec m'a arrêté.
8. **Ma propre sensation de vitesse n'est pas un capteur.** Une étude METR sur
   16 développeurs expérimentés mesure **+19 % de temps** avec assistance IA
   là où ils estimaient **−20 %**. Seule une preuve mesurée compte.
