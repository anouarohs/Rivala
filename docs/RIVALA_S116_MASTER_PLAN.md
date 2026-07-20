# S116 — MASTER PLAN : de l'app actuelle à l'app finie en local

> **CE DOC EST LE PLAN DE RÉFÉRENCE.** Toute session le lit d'abord, exécute la
> passe non terminée la plus haute, coche, committe. Il est écrit pour être
> auto-suffisant : une session fraîche doit pouvoir reprendre sans rien deviner.
>
> **OBJECTIF FINAL (mots du founder)** : une application **100 % fonctionnelle
> en local**, où il ne restera au founder qu'à brancher le domaine, le serveur,
> les API et les stores. Tout ce qui peut être fait sans lui doit être fait.

---

## 0. RÈGLES D'EXÉCUTION (non négociables)

1. **Une passe = un commit gaté.** Jamais de méga-commit. Gates avant chaque
   commit : `flutter analyze --no-fatal-infos` **0 erreur / 0 warning** ·
   `flutter test` **vert** (PowerShell + junction `C:\RivalaNoSpace` UNIQUEMENT)
   · `verify_i18n.py` · `copy_audit.py` · `audit_migrations.py` si SQL touché.
2. **Vérifier EN LIGNE avant de valider** (règle founder permanente) : build
   `LOCAL_VIEW` → `127.0.0.1:8899`. Le screenshot **time out sur le canvas
   Flutter** → vérifier par `javascript_tool` (DOM/console/perf), ou par une
   planche-contact HTML + mesure pixel sur canvas (méthode S114 badges).
   **Ne pas oublier la web companion Next.js.**
3. **Vérifier avant d'affirmer.** Citer `fichier:ligne`. Un audit peut se
   tromper (S114 : la ligne D5 citée était du code mort). Ne jamais gober un
   rapport d'agent sans re-vérifier ses P0.
4. **Serveur = source de vérité.** Aucun prix / récompense / cooldown en dur
   côté client : `feature_flags` ou catalogue serveur, avec fallback aligné
   sur la valeur semée. Un fallback ne sur-promet JAMAIS.
5. **Ne rien afficher de faux** (LAW-28) : pas de faux compteur, pas de faux
   code, pas de cote fabriquée. Rendre vide plutôt que faux.
6. **LAW-13** : lexique de jeu d'argent interdit dans l'UI, en **fr/en/ar**.
   Le mot « paris » lui-même est banni — le hub de pronostics s'appelle
   **Arène**, jamais « paris ». `copy_audit.py` a été durci (S115) : si une
   nouvelle fuite passe, **enseigner le motif au script**, pas juste corriger.
7. **i18n LAW-27** : toute chaîne visible en `.tr()`, clé présente dans
   **fr + en + ar** avec nesting identique. **EN est la langue primaire**
   (l'anglais en dur n'est pas un bug de traduction — c'est la référence).
8. **Migrations append-only** (LAW-06) : jamais éditer un fichier livré ;
   nouveau `NNNN_*.sql` au prochain numéro libre (vérifier le plus haut).
9. **Assets premium uniquement.** Ne jamais redessiner à la main ce qui existe
   dans `app/assets/` ou `ClaudeDesignv2.0/`. Pas de raster IA. Crests clubs =
   CDN runtime (marques), drapeaux = les **255 bundlés de l'app** (ne PAS
   importer les 17 du design = régression), polices = Anton/Archivo bundlées
   (pas `google_fonts`).
10. **Zéro régression.** Convertir un bouton casse les tests
    `find.byType(ElevatedButton)` et les goldens de l'écran → mettre à jour
    dans le même commit.

---

## 1. ÉTAT RÉEL (au commit `e9c7f47`)

### Solide et acquis
- **Économie honnête et server-authoritative** (campagne S114, D1→D17 clos) :
  RLS verrouillée au niveau colonne (`0156`), boutique de coins réparée, roue
  pilotée serveur, POWER avec vraie pub, parrainage/streak/scratch/avatars
  alignés sur le serveur, exploit `open_pack` fermé (`0157`), montants de
  parrainage en flags (`0158`).
- **Conformité** : purge WC2026 + lexique de jeu d'argent sur les surfaces
  cœur (S115), `copy_audit` durci qui attrape désormais le motif.
- **Lot 1 badges** intégré : 102 SVG v2, échelle 3 niveaux, 50/50 codes
  couverts × 2 états.
- **Lot 3 MiningHero** câblé sur le vrai `claim_power_slot`.
- Suite **335/335**, analyze 0/0, i18n 1154×3.

### Le vrai problème UX restant (le diagnostic qui commande la suite)
**Le home est un fourre-tout de 16 widgets empilés** — `HomeHero`,
`MyClubCard`, `DerbyOfTheDayCard`, `ActivePredictionsRail`, `FeaturedPicksRail`,
`ArenaStreakBanner`, `MiniGameBanner`, `StandHeroBanner`, `TotwBanner`,
`UnderdogBanner`, `CountryWarSection`, `ActiveRoomsRow`, `NativeAdCard`…
Résultat : **rien n'a de domicile**, tout se dispute la même colonne, et
l'utilisateur ne construit aucune carte mentale de l'app. Les pronostics — le
CŒUR du produit — n'ont même pas d'onglet à eux : ils vivent dans une feuille
modale (`prediction_sheet.dart`) ouverte depuis des rails du home.

**L'architecture en hubs demandée par le founder est exactement le remède.**

### Non fait / non branché (inventaire exhaustif, rien n'est oublié)
- **Lots visuels** : 2 (coin+branding), 4 (chrome roue), 5 (primitives/FX),
  6 (écrans), 7 (web companion).
- **Hub NEWS : n'existe pas du tout** (zéro fichier, zéro route, zéro API).
- **Données mockées** (S109) : `getMatchH2H` = hash%5 (**LAW-13**),
  badge H2H `2.1` en dur (**LAW-13**), `matchCommentaryProvider` = 4 chaînes FR,
  Oracle IA = `MockIAService` sauf flag, pings map, stade `my_club`.
- **`sync-live-scores`** : l'Edge Function existe, **aucun cron ne l'appelle**.
- **D12** shootout : le cap serveur ne mord jamais (décision founder : nerf
  5→3 ou assumer 5).
- **D13** divisions : icon 500 (client) vs 300 (serveur) + **exigence de
  win-rate 30→60 % jamais affichée** ; `profile_panels.dart:154` affiche une
  progression en XP alors que le serveur promeut sur victoires+win-rate.
- **Design system** : `RivalaButton` non adopté sur ~27 constructeurs / 11
  fichiers (tipsters 6, home 3, chat 3, stands 2, marketplace/live/leaderboard/
  inventory/ads/admin 1) ; passes radius/opacité/spacing hors-échelle jamais
  faites (~510 radius, 939 opacités, 38 % spacings hors grille).
- **Accessibilité** : aucun SVG badge n'a `<title>`/`role="img"`.
- **RTL** : glyphes directionnels (`trending-up`, `share`, `link`) non vérifiés
  en miroir arabe.
- **Deux boutiques cosmétiques** : `avatar_shop_screen` ignore le catalogue
  serveur `cosmetics` (prix cohérents depuis `0157`, mais archi dupliquée).
- **Parrainages `fraud`/`review`** : parqués pour revue founder, **aucune UI
  d'admin** pour les traiter.
- **Capacités serveur sans bouton** : premium en 5000 coins
  (`activate_premium_coins_v1`), `ad_coin_topup_amount`,
  `ad_derby_dd_discount_pct`.
- **13 feature_flags** financés puis jamais branchés (§c de l'audit S114).
- **Migrations `0156`/`0157`/`0158`** jamais appliquées sur une base (staging
  quand le founder provisionnera Supabase — **pas bloquant pour la refonte**).

---

## 2. ARCHITECTURE CIBLE — LES HUBS

### Le principe
Chaque hub **possède** son domaine. Le home cesse d'être un dépotoir et
devient un **fil** : ce qui te concerne maintenant. Tout le reste a un
domicile permanent, atteignable en un geste.

### La contrainte
iOS recommande **5 onglets maximum**. Le founder décrit **6 hubs**. Il faut
donc en fusionner deux — proprement, pas arbitrairement.

### Proposition (⚠️ à valider par le founder avant exécution — décision structurelle)

| # | Onglet | Contenu | D'où ça vient |
|---|---|---|---|
| 1 | **Accueil** | Fil : actu foot (API) + tes matchs du jour + tes pronos en cours + résultats live | absorbe le **hub NEWS** + désencombre le home actuel |
| 2 | **Arène** | LE hub pronostics : matchs à pronostiquer, tes picks, classement, divisions | **nouveau** — les pronos n'avaient pas d'onglet |
| 3 | **Jeux** (centre) | Mining POWER, roue, scratch, tirs au but, quiz, missions, derby | l'actuel `/missions`, renommé et assumé comme hub |
| 4 | **Social** | Salons de chat + tipsters + stands (2 segments) | fusionne `/chat` et `/explore` |
| 5 | **Profil** | Identité, badges, trophées, wallet, boutique, réglages | l'actuel `/profile` |

**Pourquoi cette fusion et pas une autre** : chat et tipsters sont tous deux
du **social** (des humains qu'on suit / à qui on parle) — les réunir crée un
hub cohérent au lieu de deux onglets à moitié vides. À l'inverse, l'actu et
les pronos ne peuvent PAS fusionner : l'un est passif (on lit), l'autre est
actif (on engage des coins) — les mélanger recrée le fourre-tout actuel.

**Alternative si le founder préfère 6 onglets** : possible techniquement
(`StatefulShellRoute` n'impose rien), mais casse la convention iOS et réduit
les libellés à ~5 caractères. À trancher par lui.

### Nommage (LAW-13)
« Paris » est un mot **interdit** dans l'UI. Le hub 2 s'appelle **Arène**
(déjà le lexique maison : *« Enter the Arena »*, `ArenaScaffold`,
`ArenaCard`). Jamais « paris », « bet », « رهان ».

---

## 3. LE PLAN — PASSES ORDONNÉES, UNE PAR UNE

> Ordre choisi pour que **chaque passe rende la suivante plus facile** :
> d'abord les fondations visuelles réutilisables (coin, primitives), puis
> l'architecture (hubs), puis le contenu de chaque hub, puis le web.
> Les correctifs de vérité (D12/D13) sont insérés là où ils touchent la même
> surface, pour ne pas ouvrir deux fois le même fichier.

### PASSE 1 — Lot 2 : coin + branding
Le coin R est l'objet le plus vu de l'app (FAB, MiningHero, wallet, chips).
- Intégrer `ClaudeDesignv2.0/assets/coin/` (2 fichiers) + `branding/` (7).
- Arbitrer : mark du design vs `wordmark_v18.png` (asset pro déjà validé).
  **Le coin et le logo doivent être cohérents** (exigence founder répétée).
- Propager : FAB central, MiningHero, `RivalaIcons.coin`, odometer wallet.
- Golden sur les 3 tailles + vérif en ligne.

### PASSE 2 — Lot 5 : primitives & FX
Fondations réutilisées par TOUS les écrans ensuite — donc avant les écrans.
- `ClaudeDesignv2.0/assets/fx/` (2), `textures/` (2), `glyphs/` (22).
- Glass edge-light (existe : `liquid_glass_tile.dart` — le diffuser),
  confetti, odometer, sweep live, flame.
- **Accessibilité** : ajouter `<title>`/`role="img"` aux SVG badges (passe
  scriptable, 102 fichiers).
- **RTL** : vérifier/miroiter les glyphes directionnels en arabe.

### PASSE 3 — Lot 4 : chrome de la roue
Le fonctionnel est fait (`5274fa1`, piloté serveur). Reste le visuel.
- Découper `ClaudeDesignv2.0/assets/wheel/` en **chrome statique** + labels
  rendus par-dessus (les valeurs viennent du serveur — ne JAMAIS les graver).
- Vérifier que le chrome supporte **9 segments** (le design en montrait 8).

### PASSE 4 — Architecture des hubs (⚠️ founder-gated)
La passe structurelle. À faire après les fondations, avant le contenu.
- Valider la proposition §2 avec le founder.
- Refondre `StatefulShellRoute` : 5 branches, nouvelles icônes/libellés ×3
  langues, migration des routes existantes (redirections pour ne rien casser).
- Vider le home de ce qui appartient à un autre hub.
- Tests de navigation + goldens de la barre d'onglets.

### PASSE 5 — Hub Arène (pronos)
Le cœur produit, qui n'avait pas d'écran à lui.
- Écran dédié : matchs pronostiquables, filtres ligue/jour, mes picks en
  cours, historique.
- **D13 ici** : afficher la vraie règle de promotion (victoires **+ win-rate**
  30→60 %), corriger `profile_panels.dart:154` (XP → victoires/win-rate) et
  le seuil icon 500→300.
- `prediction_sheet` : requalifier les multiplicateurs en « gain estimé »
  (approximation client, S109).

### PASSE 6 — Hub Jeux
- Appliquer le langage visuel aux 5 mini-jeux (`assets/game/`).
- **D12 ici** (décision founder) : soit corriger le moteur shootout (cap 3
  effectif = nerf), soit aligner le flag sur 5 et l'affichage reste juste.
- Brancher les capacités serveur orphelines : `ad_coin_topup_amount`,
  `ad_derby_dd_discount_pct`.

### PASSE 7 — Hub Social (chat + tipsters/stands)
- Fusion en 2 segments, langage visuel, badges de rôle.
- Stands : le hero existe (`StandHeroBanner`) — lui donner son domicile.

### PASSE 8 — Hub Profil
- Unifier les **deux boutiques cosmétiques** (`avatar_shop_screen` doit lire
  le catalogue serveur `cosmetics`).
- Brancher le premium en 5000 coins (RPC existante, aucun bouton).
- Trophées/badges : niveau `seasonal` animé + rendus 3D en détail plein écran.

### PASSE 9 — Hub Accueil / Fil d'actu (le hub NEWS)
Le seul hub **entièrement à construire**.
- Choisir la source (recherche en cours : NewsAPI / GNews / RSS / API-Football).
- Edge Function d'agrégation + cache + table `news_items` + RLS.
- Fil : actu + tes matchs + tes pronos en cours + live.
- ⚠️ Licences : republier titres/images a des règles — vérifier avant.
- **Créer aussi le cron `sync-live-scores` manquant** (même chantier data).

### PASSE 10 — Purge des données mockées (S109)
- `getMatchH2H` (hash déguisé, **LAW-13**), badge H2H `2.1`,
  `matchCommentaryProvider`, pings map, stade `my_club`.
- Doctrine LAW-28 : rendre vide/honnête plutôt que faux, tant que l'API n'est
  pas branchée.

### PASSE 11 — Lot 7 : web companion (13 pages Next.js)
Même palette, même langage, mêmes primitives. Le founder juge beaucoup sur le
web (c'est sa surface de démo).

### PASSE 12 — Design system : dette de cohérence
- Adoption `RivalaButton` sur les ~27 constructeurs restants (par feature,
  jamais en sweep massif — casserait 40+ goldens).
- Passes radius / opacité / spacing vers les échelles `AppSpacing`/`AppRadius`.

### PASSE 13 — Outillage founder (avant mise en ligne)
- **UI d'admin pour les parrainages `fraud`/`review`** (aujourd'hui parqués
  sans moyen de les traiter — dette d'exploitation).
- Écran de santé : quels flags sont lus, quels crons tournent.

---

## 4. RÉFÉRENCES D'INSPIRATION (à consulter à chaque passe visuelle)
- **Data/sport** : SofaScore, FotMob, OneFootball, StatMuse.
- **Fantasy/social** : Sorare, Dream11, Kickbase, FUT Companion.
- **Web3/mining grand public** : Notcoin, Hamster Kombat, Pi (juice + rétention
  — mais étudier AUSSI leurs effondrements de DAU).
- **iOS premium** : Linear, Apple Sports, Robinhood (profondeur, chiffres,
  motion sobre).
- **Interne** : `claude_design_v11` (le prototype que le founder préfère),
  `RIVALA_Final_Design_v18`, `docs/rivala_master_blueprint.md`.

## 5. CE QUI RESTERA AU FOUNDER (et à lui seul)
Domaine · projet Supabase prod + application des migrations · clé API-Football
(+ source d'actu) · comptes AdMob réels · SKUs IAP dans les consoles ·
saison de battle-pass · device-check final · publication stores.
**Tout le reste doit être fini et fonctionnel en local avant.**

---
*Sources : `app_router.dart:255-360` (5 branches actuelles) ·
`home_screen.dart` (16 widgets) · `docs/RIVALA_S114_AUDIT_CLAUDE_DESIGN_V2.md`
(plan 7 lots) · `docs/RIVALA_S114_AUDIT_CONTRATS_SERVEUR_CLIENT.md` (D12/D13
restants) · `docs/RIVALA_S109_DATA_TRUTH_MATRIX.md` (mocks) ·
`docs/RIVALA_S110_DESIGN_TOKEN_DOCTRINE.md` (dette tokens).*
