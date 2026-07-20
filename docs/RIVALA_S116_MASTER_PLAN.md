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

### Architecture retenue (⚠️ à valider par le founder — décision structurelle)

```
Accueil  ·  Jeux  ·  [ ARÈNE ]  ·  Social  ·  Profil
                     ↑ centre, surélevée
```

| # | Onglet | Contenu | D'où ça vient |
|---|---|---|---|
| 1 | **Accueil** | Fil : actu foot + tes matchs du jour + tes pronos en cours + live | absorbe le **hub NEWS**, désencombre le home |
| 2 | **Jeux** | Mining POWER, roue, scratch, tirs au but, quiz, missions, derby | l'actuel `/missions`, assumé comme hub |
| 3 | **ARÈNE** *(centre)* | Pronostics + **tipsters + stands** + classement + divisions | **nouveau** — absorbe `/explore` |
| 4 | **Social** | Salons de chat + quêtes sociales | l'actuel `/chat`, périmètre resserré |
| 5 | **Profil** | Identité, badges, trophées, wallet, boutique, réglages | inchangé |

**Ce qui a changé après recherche** (ma première proposition mettait Jeux au
centre et fusionnait tipsters dans Social — les deux étaient inférieurs) :

1. **Arène au centre, pas Jeux — argument de conformité.** Mettre
   roue/scratch/mining au centre visuel fait lire l'app comme un **casino**
   par un reviewer App Store (5.3.4). L'Arène au centre est à la fois la
   vérité produit *et* la meilleure défense en review.
2. **Le centre survit au miroir RTL.** En arabe la barre s'inverse
   (`Profil · Social · ARÈNE · Jeux · Accueil`) : **seul l'onglet central
   reste à sa place**. La mémoire musculaire de l'action primaire est la
   seule à traverser le mirroring sans coût.
3. **Tipsters/stands vont dans l'Arène, pas dans Social.** C'est la doctrine
   maison : *prédiction + tipster + leaderboard = un seul cœur de skill*.
   Bonus opérationnel : Social ne garde que le chat → **périmètre de
   modération borné** pour un solo founder.
4. **L'actu n'est pas un onglet, c'est un segment d'Accueil.** OneFootball
   peut se payer Home = news parce que c'est un média ; Rivala est une app
   de prono. Un onglet Actu = un onglet impossible à alimenter à coût nul.
5. **5 est un plafond, pas un objectif.** Sofascore a *supprimé* son onglet
   Leagues (oct. 2025) au profit d'un bouton + personnalisation. Aucun
   leader ne donne d'onglet aux mini-jeux — sauf Sofascore dont le « jeu »
   EST le cœur de skill (fantasy), pas du farming.
6. **Règle anti-fourre-tout, appliquée dans chaque onglet** : pas de nouvel
   onglet pour une nouvelle feature — un switcher en haut + épinglage + un
   panneau de raccourcis ordonnable. Le home à 16 widgets devient **3-4
   modules fixes + un panneau « Quick Links » que l'utilisateur ordonne**.
7. **iOS 26** : activer `minimize on scroll` + une **accessory view**
   au-dessus de la tab bar pour le ticker du match suivi. Gratuit, très
   haut de gamme (FotMob a porté Liquid Glass en nov. 2025).

**Règle de nommage permanente** : aucune structure de navigation ne porte le
nom d'un événement. Sofascore a eu un onglet « FIFA2025 » qui a pourri à la
fin du tournoi ; Rivala vient précisément de purger WC2026. Un slot
« Événement » générique piloté par flag serveur, jamais un onglet nommé.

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
Le seul hub **entièrement à construire**. Source tranchée par la recherche :

**RSS ingéré côté serveur (Edge Function + pg_cron) — coût 0 €/mois**, avec
Newsdata.io en bouche-trou arabe (gratuit 200 req/j, **usage commercial
autorisé**, délai 12 h — acceptable pour de l'actu ; 25 €/mois si besoin).

*Pourquoi pas les autres* : **NewsAPI.org et GNews interdisent l'usage
commercial** en gratuit, et NewsAPI saute directement à **449 $/mois** ;
Sportmonks News = 69 €/mois minimum, **top-6 européennes seulement, zéro
arabe**, post-match généré par IA ; **API-Football n'a aucun endpoint news**.

**Contraintes de licence — à traiter comme des règles produit, pas des
détails** : republier un article entier exige une licence ; le régime le
moins risqué est **titre + extrait court + lien**. Donc schéma minimal
imposé : `title`, `deck` (≤ 200 car.), `source_name`, `source_url`,
`image_url` **hotlinké — jamais réhébergé**, `published_at`. Jamais de corps
complet, jamais de réécriture IA du titre. Tap = ouverture chez l'éditeur en
in-app browser. Table `news_sources` avec `license_note` + **kill switch par
source**. Les flux embarquent des métadonnées personnelles (auteurs, emails)
→ surface RGPD à ne pas stocker.

⚠️ **Le seul vrai risque du plan** : aucun RSS public documenté chez Kooora /
Yallakora / FilGoal. **Vérifier à la main** `/rss`, `/feed`, `/rss.xml` sur
ces domaines + Goal.com Arabic + beIN Arabic. Si l'arabe n'a pas de flux
exploitable, Newsdata.io payant devient obligatoire.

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

## 2bis. CE QUE LE PROTOTYPE MONTRE VRAIMENT (regardé, pas lu)

Le prototype **ne se rend pas tel quel** : il charge `./support.js` +
`_ds/…/_ds_bundle.js` et centre son artboard dans un canvas de 7 700 px.
Sans ces deux scripts la page est vide, et les captures ratent l'artboard.
**Recette qui marche** (les captures de la pane preview time-out
systématiquement dans cette session) :

```bash
# servir le proto AVEC support.js + _ds/ à côté de app.html et assets/
chrome.exe --headless=new --disable-gpu --hide-scrollbars \
  --virtual-time-budget=12000 --window-size=820,7900 \
  --screenshot=out.png http://127.0.0.1:8899/_proto/app.html
# puis découper la bande utile avec PIL (l'artboard est centré)
```

**Contenu réel du livrable** : **un seul écran** (le home) + une
bibliothèque d'assets. Il n'y a PAS de prototype des autres pages — la
refonte des hubs ne pourra pas s'appuyer dessus, seulement sur son langage.

### Ce qu'il fait mieux que nous — à reprendre
- **Un header dense et calme** : logo · icône stats · chip streak 🔥12 ·
  chip solde 12 480 avec bouton `+`. Trois chips, pas quinze widgets.
- **Rangées de match live exemplaires** : drapeau + compétition + **tag de
  rivalité** (« LE CLASSIQUE », « DERBY DE CASA ») + 🔥 + minute en rouge,
  crests réels, score en gros mono teal, fine ligne de progression du match.
  Ancrage MENA assumé (Botola, Raja/Wydad) — à garder.
- **Sections courtes avec `TOUT VOIR →`** : un motif unique, répété.
- **Respiration.** C'est LA leçon : notre home empile 16 widgets, le sien en
  montre 4 et se lit d'un coup d'œil.

### Ce qu'il fait moins bien — à ne pas reprendre
- **Mining = « TAPE POUR MINER », +135/500, énergie 86/100** → tap-to-earn,
  alors que notre mécanique réelle est POWER 3 slots × 8 h ad-gated
  (blocage n°1 de l'audit S114). Reprendre la **carte**, pas la mécanique.
- **Le coin porte le mark « clash »** → confirmé à l'écran : un gros nœud
  papillon doré qui ne dit pas « R-Coin » (cf. Passe 1, rejeté).
- **Sa barre d'onglets** : `HOME · MATCHS · [FAB mining] · ARENA · PROFIL`
  — elle **supprime purement le chat**, qui est une feature livrée (salons,
  RLS, modération). Et elle met le mining au centre : exactement le
  read-casino que la recherche identifie comme risque de review 5.3.4.
  → On garde notre barre : `Accueil · Jeux · [ARÈNE] · Social · Profil`.
- **Sa roue** grave 8 segments et des valeurs fausses (`+50 +100 +250 +500
  ×2 REJOUE BADGE MEGA +1000`) — le serveur en a 9 avec d'autres montants.

### Spécifications d'animation livrées (chiffrées — à implémenter tel quel)
```
COIN  tap      scale .93 · 120ms · cubic-bezier(.3,1.6,.5,1)
               → shockwave .3→2.2 · 600ms
               → « +N » floatUp -72px · 900ms · #F5C518
      idle     breathe 3.4s + halo glowPulse 2.6s rgba(245,197,24,.22)
ODOMETER       colonne 0-9 · translateY(-d×20px) · .55s cubic-bezier(.2,.8,.2,1)
WHEEL spin     rotation 360×5 + (360 − seg×45) · 4.2s cubic-bezier(.12,.8,.14,1)
      pointer  tick ±9° · .22s infinite pendant le spin · ancre 50%/22%
      résultat modal popIn + confettis or + crédit via odometer
```
⚠️ `seg×45` est à recalculer en `360/N` (9 segments côté serveur, cf. Passe 3).

## 3bis. ONBOARDING CIBLE (chiffré, à appliquer en Passe 9)

**4 écrans maximum, ~35 s.** Au-delà de 5 écrans : **−15 % de complétion par
écran supplémentaire**. Complétion saine = 60-80 % ; **< 40 % = friction
pathologique**. Et **77 % des utilisateurs churnent dans les 3 jours** —
mais la catégorie sport/finance/santé a **la meilleure rétention J1 (26 %)** :
avantage catégoriel à ne pas gaspiller.

Séquence : **langue (fr/en/ar) → 3 équipes/compétitions favorites → 1ᵉʳ
prono offert immédiatement → compte APRÈS le premier prono.**

Le choix des favoris fait d'une pierre deux coups : c'est l'onboarding *et*
le remplissage du fil — **c'est le remède documenté à l'écran vide** (le
pattern de Sofascore et OneFootball). Permissions en **priming différé, au
moment de l'intention** : la notification se demande à la validation du
prono (« on te prévient au coup d'envoi »), **jamais au lancement**.

## 4. RÉFÉRENCES D'INSPIRATION (à consulter à chaque passe visuelle)
- **Data/sport** : SofaScore, FotMob, OneFootball, StatMuse.
- **Fantasy/social** : Sorare, Dream11, Kickbase, FUT Companion.
- **Web3/mining grand public — l'avertissement chiffré** : Hamster Kombat
  **300 M MAU → 41 M en 3 mois (−85 %)**, DAU **31 M → < 1 M**, capitalisation
  **560 M$ → 30 M$** ; TapSwap 60 M users → valorisation 220 k$ ; Notcoin
  **−80 %**, Catizen **−93 %** ; rétention des jeux Telegram **5-20 %**.
  Cause établie : **les utilisateurs optimisaient la liquidation, pas
  l'engagement** — le « to-earn » n'a jamais produit de raison de rouvrir
  l'app une fois la récompense encaissée. Ce qui a marché chez eux :
  la boucle **sociale/virale** (squads, parrainage) et la promesse de statut.
  → **Règle Rivala : le mining reste une MÉMOIRE d'accomplissement, jamais le
  motif d'ouverture.** Le rang inachetable par le skill est déjà la bonne
  intuition — ne pas la diluer.
- **Material 3 Expressive** (46 études, 18 000+ participants, 3 ans) :
  éléments clés repérés jusqu'à **4× plus vite**, **87 % de préférence chez
  les 18-24 ans**, et les seniors repèrent aussi vite que les jeunes quand le
  design est expressif. Leviers : couleur, forme, taille, mouvement,
  containment + motion à ressort.
- **Apple Sports** : métaphore **spatiale plutôt que tabulaire** (le terrain
  avec les positions réelles, pas une liste), iconographie > texte, onglets
  par phase pour les brackets, et **omission délibérée** — chaque élément doit
  mériter sa place. Live Activities : l'app gagne sans être ouverte.
- **Principe live non négociable** : les données live doivent *se sentir*
  live — divulgation progressive (score + statut + dernier événement en
  surface, le reste à un tap), changement de valeur signalé par
  **micro-animation + couleur**, jamais par un refresh muet.
- **iOS premium** : Linear, Apple Sports, Robinhood (profondeur, chiffres,
  motion sobre).
- **Interne** : `claude_design_v11` (le prototype que le founder préfère),
  `RIVALA_Final_Design_v18`, `docs/rivala_master_blueprint.md`.

## 4bis. LES 5 ERREURS À NE PAS REPRODUIRE (vues chez les concurrents)

1. **Un onglet par feature.** Sofascore a dû *supprimer* son onglet Leagues
   (oct. 2025). Chaque onglet ajouté dilue les autres.
2. **Enterrer une boucle qui compte.** OneFootball range ses quiz/jeux dans
   *Profile*. Règle : si une boucle mérite d'exister, elle mérite une entrée
   de premier niveau ; sinon on la supprime. Pas de troisième voie.
3. **La récompense comme seule raison d'ouvrir** → la courbe Hamster Kombat.
4. **La parité de surfaces cassée** (écarts mobile/web, filtres morts).
   Solo founder : moins de surfaces, toutes correctes.
5. **La navigation nommée d'après un événement** — elle pourrit à la fin de
   la compétition.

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
