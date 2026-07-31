# RIVALA — Atlas de l'app : tous les écrans, tous les profils

> Écrit le 2026-07-31 · HEAD `ce7c5bb` · mesuré dans le dépôt de travail.
>
> **À quoi sert ce fichier.** Il répond à une seule question, écran par
> écran : *qui y va, et qu'est-ce qu'il y voit vraiment ?* C'est le document
> à ouvrir avant de conclure qu'un écran est vide ou cassé — beaucoup de
> « vides » sont des états honnêtes, et certains bugs ne touchent **qu'un
> seul profil**.
>
> Compléments : [`RIVALA_S120_RAPPORT_ET_MATRICE.md`](RIVALA_S120_RAPPORT_ET_MATRICE.md)
> (rapport de sprint + roadmap) · [`RIVALA_S120_TABLEAU_DE_BORD.md`](RIVALA_S120_TABLEAU_DE_BORD.md)
> (suivi lot par lot).

---

## 1. Ce qu'est Rivala

Une **super-app sociale de pronostics football**, gamifiée, pour le grand
public MENA et francophone. Ni bookmaker, ni casino : **monnaie virtuelle
uniquement, aucun retrait, aucun hasard contre de l'argent réel** — la
défense Apple 5.3.4 est propre par construction.

### Les quatre piliers

| Pilier | Ce que c'est | Ce qui le protège |
|---|---|---|
| **Compétence** | prédire · vendre ses pronos (stands) · classement | **Sans publicité, jamais.** Le rang ne s'achète pas et n'est jamais conditionné à une pub. |
| **Farming** | POWER mining · roue · scratch · tir au but · quiz · quotidien · derby | C'est ici, et seulement ici, que les pubs récompensées vivent. |
| **Social** | salons par match / ligue / pays / continent · quêtes | Modération outillée (`/admin`). |
| **Monétisation** | pubs récompensées (le moteur) · achats intégrés (premium ×1.5, cosmétiques) · stands (B2B) | On achète **l'expression**, jamais le pouvoir ni le rang. |

### La doctrine, en trois phrases

- **Gagner par la compétence** (gratuit), **acheter l'expression**
  (cosmétiques, premium), **regarder une pub** pour accélérer *le farming*
  uniquement.
- **L'économie est autoritaire côté serveur.** Prix et récompenses vivent
  dans `feature_flags` ou des catalogues serveur ; jamais dans le client.
  `credit_coins` est le guichet unique.
- **Tokenomics.** Chaque coin gagné (hors achat) est chaîné par hachage
  SHA-256 dans `mining_blocks`, pour une tokenisation future. Les
  remboursements et achats sont **exclus** du minage.

### Le socle technique

Flutter 3.41 · Riverpod 2 · go_router (`StatefulShellRoute`, 5 onglets) ·
easy_localization **en / fr / ar (RTL)** · fpdart `Either<Failure,T>`.
Supabase : **164 migrations**, **29 Edge Functions**, RLS partout, Realtime.
Plus une **web compagnon** Next.js (`web/`).

**Volume actuel :** 50 écrans · 54 routes · 1246 clés × 3 locales · 364
tests · 24 goldens dont 6 de hub plein cadre.

---

## 2. Les neuf profils

| | Profil | Comment on devient ce profil |
|---|---|---|
| **U1** | Visiteur web | arrive sur `web/`, n'a pas installé l'app |
| **U2** | Nouvel arrivant | premier lancement : age gate → onboarding |
| **U3** | Mineur refusé | répond « non » à l'age gate |
| **U4** | Joueur sans backend | build local `LOCAL_VIEW=true` — **c'est le mode dans lequel le founder juge l'app** |
| **U5** | Joueur régulier | session active, division `captain` |
| **U6** | **Tipster vérifié** | `role = verified_tipster` + ligne `tipster_profiles` |
| **U7** | Joueur premium | `premium_until` dans le futur → sans pub, ×1.5 |
| **U8** | Joueur arabophone | locale `ar`, tout le layout miroité |
| **U9** | Modérateur / admin | accès `/admin` |

**Légende des cases** — ✅ opérationnel · 🟡 partiel ou dégradé honnêtement ·
⬜ vide par absence de donnée (jamais de faux) · ❌ cassé ou absent ·
🔒 volontairement fermé · — sans objet pour ce profil

---

## 3. LES ÉCRANS, UN PAR UN

### 3.1 Portes d'entrée — avant tout le reste

| Écran | Route | Qui y passe | Ce qui s'y joue |
|---|---|---|---|
| **Splash** | `/splash` | tous | Wordmark + hologrid. Décide de la suite : age gate, onboarding, ou accueil. |
| **Age gate** | `/age-gate` | U2, U3 | Auto-déclaration 18+, stockée **sur l'appareil** (`age_confirmed`). Jamais redemandée sauf effacement des données. **Sauté en `LOCAL_VIEW`** — c'est pourquoi U4 ne la voit pas. |
| **Login / OTP** | `/login`, `/login/otp` | U2 | Entrée par téléphone. U4 la contourne (aucune session). |

| Écran | U2 | U3 | U4 | U5–U7 |
|---|---|---|---|---|
| Splash | ✅ | ✅ | ✅ | ✅ |
| Age gate | ✅ | ✅ **sortie franche** — écran « à plus tard », fermeture de l'app | 🔒 sautée | — déjà passée |
| Login / OTP | ✅ | — | 🔒 contournée | — |

> **U3, le mineur refusé.** Le refus n'est pas un cul-de-sac silencieux :
> écran dédié, message clair, et sur iOS une consigne de fermeture (le
> guide Apple interdit de quitter l'app par programme). C'est un chemin
> assumé, pas un oubli.

### 3.2 Onboarding — cinq écrans, une seule fois

| Écran | Route | Ce qu'on y choisit |
|---|---|---|
| Langue | `/onboarding` | en / fr / ar — **détermine tout le reste, y compris le sens de lecture** |
| Pays | `/onboarding/country` | drapeau réel (255 SVG), alimente la « guerre des pays » |
| Club | `/onboarding/club` | jusqu'à 3 clubs favoris |
| Pseudo | `/onboarding/username` | + code de parrainage optionnel |
| Premier prono | `/onboarding/tutorial` | le geste central, appris tout de suite |

Vu par : **U2 seulement.** U4 ne le traverse pas (pas de session), U5–U8 l'ont
derrière eux.

### 3.3 Onglet 1 — ACCUEIL (`/`)

Le tableau de bord. Ce qu'il monte : barre d'app + solde, **rangée de 5
bulles d'accès rapide** (Experts · Classement · Quêtes · Roue · Jeux),
carte hero du match vedette avec compte à rebours et boutons 1/X/2, rail
« mes pronos », derby du jour, outsider, guerre des pays, salons actifs,
fil d'activité, bannière de stand.

| Élément | U2 nouveau | U4 démo | U5 régulier | U6 tipster | U7 premium | U8 arabe |
|---|---|---|---|---|---|---|
| Bulles d'accès rapide | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ miroité |
| Carte hero + 1/X/2 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ chiffres LTR |
| Compte à rebours | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Rail « mes pronos » | ⬜ aucun prono | ✅ | ✅ | ✅ | ✅ | ✅ |
| Derby du jour | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Fil d'activité | 🟡 peu peuplé | ✅ | ✅ | ✅ | ✅ | ✅ |
| Bannière de pub | ✅ | 🟡 | ✅ | ✅ | 🔒 masquée | ✅ |

> **Le vide de U2 est le vrai sujet produit.** Au jour 0, trois rails
> honnêtement vides. C'est exactement ce que l'échelle d'onboarding de R3
> doit combler — pas en inventant des données, mais en donnant des choses à
> faire.

### 3.4 Onglet 2 — PRONOS (`/pronos`) · le cœur du produit

**Créé en S120.** Avant, l'onglet s'appelait « Picks » et rendait la liste
des Experts : une app de pronostics dont la boucle centrale n'avait aucune
destination.

| Écran | Route | Contenu |
|---|---|---|
| **Hub Pronos** | `/pronos` | rail de 7 jours · filtres `Suivis \| Tout \| Live` · en-têtes de compétition collants · rangées de 64 px en pile verticale |
| Fiche de match | `/match/:id` | stats, compo, timeline, H2H, analyse. **Imbriquée sous l'onglet Accueil**, pas sous Pronos : la rangée du hub y pousse, l'onglet actif reste donc l'Accueil. |
| **Experts** | `/pronos/experts` | annuaire des tipsters (ex-`/explore`, redirigé) |
| Profil tipster | `/pronos/experts/tipster/:id` | ROI, série, pronos épinglés, stand |
| Tableau de bord tipster | `/pronos/experts/dashboard` | **U6 seulement** — revenus, abonnés, dépenses |

**La rangée de match** (l'élément le plus vu de l'app) : rail gauche
(heure · minute live pulsée · FT), équipes **empilées**, et à droite une
puce à quatre états — *rien* / `Ferme 20:45` ambre / `Toi 2-1` teal /
`2-1 ✓` graphite. Liseré teal de 3 px si le match est pronostiqué.
**Jamais de cote décimale.**

| Élément | U2 | U4 démo | U5 | U6 | U7 | U8 arabe |
|---|---|---|---|---|---|---|
| Liste + groupes | ✅ | ✅ 4 matchs, 2 live | ✅ | ✅ | ✅ | ✅ miroité |
| Rail de 7 jours | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Filtre `Suivis` | 🟡 proxy « derbies » | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 |
| **Ouvrir la feuille** | ✅ | ✅ UI | ✅ | ✅ | ✅ | ✅ |
| Tableau de bord tipster | 🔒 | 🟡 | 🔒 | ✅ | 🔒 | ✅ |

> Le filtre `Suivis` montre les **derbies** en attendant la table de suivi.
> C'est un proxy assumé et documenté : une liste vide ferait croire à un bug,
> et remplir avec du faux violerait LAW-28.

### 3.5 La feuille de prono — le geste qui définit le produit

Ouverte depuis le hub Pronos, la fiche de match ou la carte Derby.

| Étape | Ce qui se passe |
|---|---|
| Choix | onglets **1X2** / **SCORE EXACT** (12 puces) |
| Mise | pré-remplie `50 R ▾`, cycle 50 / 100 / 250 / 500 |
| Gain estimé | **en coins, jamais une cote**, recalculé en direct |
| Engager | envoi immédiat au serveur, talon « bloc scellé » |
| **Annuler 5 s** | fenêtre de rétractation réelle (`cancel_prediction`, migration 0165) |
| Disclaimer | « Coins virtuels uniquement · Aucun argent réel · 18+ » sous chaque CTA |

**Pourquoi l'annulation est côté serveur.** Retarder l'envoi de 5 s aurait
été plus simple, mais pendant ces 5 s le prono n'existe pas : app tuée,
réseau coupé, match verrouillé — le joueur croit avoir engagé et n'a rien.
On engage tout de suite, et on offre une rétractation authentique : la
fenêtre est mesurée sur **l'horloge serveur**, jamais celle du téléphone.

Refusée si : le prono est réglé, le match a commencé, ou **un booster a été
consommé** (le rendre ouvrirait un cycle miser/annuler pour récupérer un
consommable). Le remboursement passe par `credit_coins` avec la raison
`pick_refund`, **exclue du minage** — miser puis annuler en boucle ne
fabrique aucun bloc.

### 3.6 Onglet 3 — JEUX (`/missions`) · le farming

| Écran | Route | Boucle | Pub ? |
|---|---|---|---|
| **Hub Jeux** | `/missions` | onglets Missions / Quiz, bannière de série, cartes à progression | `×2 (AD)` après réclamation |
| Roue | `/missions/wheel` | 9 segments **serveur**, probabilités affichées | tour gratuit contre pub |
| Scratch | `/missions/scratch` | carte holographique | oui |
| Tir au but | `/missions/shootout` | viser → armer → tirer → résultat, 3×3 | oui |
| Quiz | `/missions/quiz/:id` | questions chronométrées | ×2 |

**POWER mining** (sur l'accueil) : 3 créneaux par jour, un toutes les 8 h.
Créneau mûr → **CHARGER** : pub récompensée = +120 R, « passer la pub » =
+60 R. 3/3 = POWER TRIPLE. **Le tap de la pièce ne crédite rien** — c'est du
juice, pas une source. Ce n'est pas du tap-to-earn.

| | U2 | U4 démo | U5 | U7 premium |
|---|---|---|---|---|
| Missions | ✅ à 0 | ✅ | ✅ | ✅ |
| Roue / scratch / tir au but | ✅ | ❌ **aucune démo** | ✅ | ✅ |
| Bouton `×2 (AD)` | ✅ | 🟡 | ✅ | 🔒 masqué |

> **Le trou de U4.** Trois jeux sur cinq sont inertes dans le build local —
> le seul environnement où le founder peut juger l'app. C'est la priorité 3
> de la roadmap.

### 3.7 Onglet 4 — SOCIAL (`/chat`)

| Écran | Route | Contenu |
|---|---|---|
| **Salons** | `/chat` | recherche, filtres `Tous \| Live \| National \| Ligues`, sections Matchs live / Pays / Ligues / Communauté |
| Salon | `/chat/room/:id` | messages, réactions, partage de prono, indicateurs de frappe |
| Salon vocal | `/chat/room/:id/voice` | 🟡 « disponible très bientôt » |

| | U2 | U4 démo | U5 | U6 | U9 admin |
|---|---|---|---|---|---|
| Liste des salons | ✅ | ✅ | ✅ | ✅ | ✅ |
| Écrire | ✅ | 🟡 lecture seule | ✅ | ✅ | ✅ |
| Partager un prono | ⬜ aucun | 🟡 | ✅ | ✅ | ✅ |
| Salon tipsters | 🔒 | 🟡 | 🔒 | ✅ | ✅ |
| Supprimer / muter | — | — | — | — | ✅ |

### 3.8 Onglet 5 — PROFIL (`/profile`) · l'identité

**C'est ici que les quatre champs fantômes vivaient.** Avant S120, tout
utilisateur ayant une ligne `tipster_profiles` voyait un ErrorWidget à la
place de son profil.

| Écran | Route | Contenu |
|---|---|---|
| **Profil** | `/profile` | bannière de stade · carte d'identité en verre (avatar, pseudo, division, coins/XP/rang) · progression de division · forme récente · parrainage · actions |
| Badges | `/profile/badges` | grille obtenus / à débloquer, partage |
| Divisions | `/profile/divisions` | échelle des 7 divisions, blasons v4 |
| Trophées | `/profile/trophies` | vitrine |
| Historique | `/profile/picks` | pronos passés |
| Journal | `/profile/match-log` | matchs suivis |
| Portefeuille | `/profile/wallet` | solde, transactions, blocs minés |
| Boutique | `/profile/store` | packs de coins, cosmétiques |
| Avatars | `/profile/avatar-shop` | catalogue, déblocage |
| Cosmétiques | `/profile/cosmetics` | échelle de récompenses |
| Inventaire | `/profile/inventory` | boosters, objets |
| Réglages | `/profile/settings` | langue, notifications, compte |
| **Jeu responsable** | `/profile/responsible-play` | plafonds de session et de dépense, auto-exclusion |

| Élément | U2 | U4 démo | U5 | U6 tipster | U7 premium |
|---|---|---|---|---|---|
| Bannière de stade | ✅ | ✅ | ✅ | ✅ | ✅ |
| Carte d'identité | ✅ `rookie` | ✅ `captain` | ✅ | ✅ **était ❌** | ✅ + badge |
| Rang | ⬜ `—` | ⬜ `—` | ⬜ `—` | ⬜ `—` | ⬜ `—` |
| Progression de division | ✅ | ✅ 9 victoires → ULTRA | ✅ | ✅ | ✅ |
| Rail de badges | ⬜ aucun | ✅ | ✅ | ✅ **était ❌** | ✅ |
| Parrainage | ✅ | ✅ | ✅ | ✅ **était ❌** | ✅ |

> **Le rang à l'em-dash est un choix, pas un oubli.** `TipsterProfile` ne
> porte pas de rang ; celui-ci vit dans `LeaderboardEntry` et dépend d'une
> portée — mondial, pays, semaine — que cette carte ne choisit pas. Afficher
> un chiffre dont personne ne saurait dire ce qu'il mesure serait pire que
> l'em-dash.
>
> **La progression de division dit maintenant la vraie règle serveur.** Elle
> annonçait « 0 XP jusqu'à ULTRA » sous « 9 victoires jusqu'à ULTRA » : deux
> critères contradictoires, dont un que le serveur ignore. Le serveur promeut
> sur **victoires + taux de réussite** (`recompute_division`, migration 0032).
> Les deux conditions sont affichées.

### 3.9 Écrans hors onglets

| Écran | Route | Qui | Note |
|---|---|---|---|
| Classement | `/leaderboard` | tous | hebdo / mondial, podium, barre « mon rang » collante |
| Hall of Fame | `/hall-of-fame` | tous | champions passés — **la carte du champion levait un `NoSuchMethodError` avant S120** |
| Tournoi | `/tournament-hub` | tous | Arena Cup |
| TOTW | `/totw` | tous | vote équipe de la semaine |
| Activité globale | `/global-activity` | tous | fil live |
| Recherche | `/search` | tous | joueurs, tipsters, matchs, ligues |
| Notifications | `/notifications` | tous | + réglages fins |
| Paywall premium | `/paywall` | tous | ×1.5, sans pub |
| Battle Pass | `/battle-pass` | tous | 60 paliers |
| **Console admin** | `/admin` | **U9** | modération, signalements — aucune couverture démo |

---

## 4. Ce qui est fermé, et pourquoi

| Surface | Décision |
|---|---|
| **Trading de cotes** | 🔒 **Gelé** (`trading_enabled = false`, migration 0164). Trois écrans lisaient les cotes brutes, en dérivaient un prix, traçaient une courbe et tenaient des positions — à un tap d'un message de chat. Hors LAW-13, hors proto, risque Apple 5.3.4. **Gel et non suppression : un gel se lève, une suppression ne se défait pas.** |
| **Cote décimale visible** | 🔒 Interdit. Le gain est toujours exprimé en coins. |
| **Trois gains différents sur 1 / X / 2** | 🔒 Volontaire. Inventer trois montants serait une cote déguisée. Le serveur peut les différencier (`payout_home/draw/away`) ; tant qu'il ne le fait pas, ils sont identiques — et c'est honnête. |
| **Ouverture de packs en double** | 🔒 Supprimée. Deux implémentations coexistaient ; celle du Store est la vivante. |

> **La ligne rouge économique.** Aujourd'hui **aucun coin n'est achetable en
> IAP**. Le jour où ils le deviennent, la roue devient une *loot box*
> réglementée : Apple 3.1.1 impose d'afficher les probabilités, le monitoring
> CAP/ASA s'applique depuis le 26 mai 2026, et le Digital Fairness Act
> européen exigera le prix réel à côté du prix en monnaie virtuelle. C'est un
> actif de conformité à protéger, pas un hasard.

---

## 5. Lire cette matrice sans se tromper

Trois réflexes, chacun payé au moins une fois :

1. **Un écran vide n'est pas un écran cassé.** ⬜ veut dire « pas de donnée,
   donc rien d'affiché » — c'est LAW-28 qui travaille. Avant de « réparer »,
   vérifier ici ce que ce profil est censé voir.

2. **Un bug peut ne toucher qu'un profil.** Les quatre champs fantômes
   n'atteignaient **que les tipsters** : `profile?.X` court-circuite sur
   `null`, donc un compte de test neuf ne voyait rien. Tester avec un compte
   vierge ne prouve rien sur U6.

3. **U4 n'est pas U5.** Le build local sert des fixtures ; trois jeux y sont
   inertes et aucune écriture ne part au serveur. Ce que le founder voit en
   local est un **sous-ensemble** de ce que voit un joueur réel — jamais
   l'inverse.
