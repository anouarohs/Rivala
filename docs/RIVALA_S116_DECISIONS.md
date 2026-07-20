# S116 — Décisions tranchées (architecture + D12)

> Le founder a demandé de choisir le meilleur, en m'appuyant si besoin sur un
> brainstorm CTO, une matrice de profils et de la recherche. Voici les deux
> arbitrages, avec leur raisonnement. **Ils sont pris — l'exécution suit.**

---

## DÉCISION 1 — Architecture des onglets

### Les trois options réellement sur la table

| | Barre |
|---|---|
| **A** *(ma proposition, corrigée par la recherche)* | Accueil · Jeux · **[ARÈNE]** · Social · Profil |
| **B** *(Claude Design, vue dans leur prototype)* | Home · Matchs · **[FAB mining]** · Arena · Profil |
| **C** | Accueil · Arène · **[JEUX]** · Social · Profil |

### Élimination de B — un fait, pas une opinion
La barre de Claude Design **n'a aucun onglet social**. Le chat n'est pas une
idée à arbitrer : c'est une feature **livrée** (salons par match/ligue/pays,
RLS canonique corrigée en `0153`, modération, shadow-ban). La supprimer de la
navigation, c'est enterrer du code en production. **B est hors jeu.**

### A contre C — la matrice de profils (poids réels, sim S102 5 000×90j)

| Persona | Poids | D30 | Ce dont il a besoin en 1 geste | A (Arène centre) | C (Jeux centre) |
|---|---|---|---|---|---|
| Casual-dropout | **40 %** | 12 % | une raison de rester à la 1ʳᵉ session | **1ᵉʳ prono** ✅ | dopamine sans sens ⚠️ |
| Casual-regular | 28 % | 72 % | sa boucle quotidienne | pronos + jeux à 1 tap | idem |
| Skill-player | 15 % | 87 % | pronos, classement, tipsters | **idéal** ✅ | 1 tap de trop |
| Ad-max-farmer | 8 % | **96 %** | mining + mini-jeux | 1 tap de plus — **indolore** | idéal |
| Whale-premium | 5 % | 89 % | statut, cosmétiques | Profil (inchangé) | Profil |
| Social-referrer | 4 % | 81 % | chat, invitations | Social présent ✅ | Social présent ✅ |

**Le calcul décisif** : le profil qui pèse **40 %** est celui qui décroche
(D30 = 12 %). C'est lui qu'il faut convaincre à la première session — et la
recherche est nette : ce qui retient, c'est **un premier prono en moins de
60 s**, pas un tap sur une roue. À l'inverse, le profil que la position
« Jeux » servirait le mieux (ad-max-farmer, 8 %) est **celui qui reste de
toute façon** — 96 % de rétention à J30. Lui coûter un tap ne coûte rien ;
perdre le dropout coûte 40 % de la base.

### Les trois arguments qui verrouillent A

1. **Conformité (le plus grave).** Mettre roue / scratch / mining au centre
   visuel fait lire l'app comme un **casino** par un reviewer Apple (5.3.4).
   Notre défense entière tient à ce que le cœur soit le **skill**. La barre
   doit le dire au premier coup d'œil.
2. **RTL.** En arabe la barre s'inverse
   (`Profil · Social · ARÈNE · Jeux · Accueil`) : **seul l'onglet central
   reste à sa place**. L'action primaire est donc la seule dont la mémoire
   musculaire traverse le miroir sans coût. C'est un cadeau qu'on ne fait
   qu'une fois — il doit aller au cœur du produit.
3. **Doctrine maison.** *Prédiction + tipster + leaderboard = un seul cœur.*
   L'Arène absorbe donc `/explore` ; Social ne garde que le chat, ce qui
   **borne le périmètre de modération** pour un founder seul.

### ❌ RÉVISÉ — mes deux arguments principaux étaient faux

Une critique externe commandée après coup a démonté le raisonnement
ci-dessus. Je consigne l'erreur plutôt que de la réécrire.

**1. L'argument Apple 5.3.4 ne s'applique pas.** Texte verbatim de la
guideline : *« Apps that offer **real money gaming** … must have necessary
licensing »*. Rivala n'a **aucun cash-out** → 5.3.4 et 5.3.3 sont **hors
champ**. J'ai bâti une décision d'architecture sur une règle qui ne nous
concerne pas. Et la position d'un onglet n'est de toute façon **pas un
input de review** (les inputs sont le binaire, les métadonnées, les
captures, la catégorie, le questionnaire d'âge). Aucun rejet documenté pour
ordre d'onglets n'existe.

**2. L'argument RTL était une tautologie.** « Seul l'onglet central garde sa
place » est vrai de *n'importe quelle* barre à 5 items, et l'immobilité
n'est pas un bénéfice. Pire, ça se retourne : en lecture arabe la position
forte est le **bord droit**, pas le centre — je plaçais donc la destination
reine dans la position la plus faible. Le bon argument existait et je ne
l'ai pas utilisé : le centre est la seule zone neutre pouce-gauche /
pouce-droit **et** LTR / RTL.

**3. L'élévation de l'onglet est un mensonge d'affordance.** HIG : *« tabs
are for navigation, not actions »*. Un onglet surélevé au centre promet
« crée quelque chose » (Instagram `+`) et livre une liste. Le composant
Material qui portait cet idiome — la bottom app bar — est **déprécié en
M3**. Sur iOS 26, une barre custom sacrifie le `minimize-on-scroll` et le
Liquid Glass natifs.

**4. L'Arène à 3 segments est bien un fourre-tout** — 4 objets à
architectures d'information incompatibles (flux temporel / annuaire de
personnes / marketplace B2B / table de classement) compressés en 3 slots.
La compression *est* l'aveu. Plus troncature arabe et inversion d'ordre en
RTL.

### ✅ RETENU (révisé) — barre PLATE

```
Accueil · Pronos · Jeux · Social · Profil
```

- **Aucune élévation, aucun FAB.** L'accent sur Pronos passe par la couleur
  teal et une **pastille de compteur** (« 3 ouverts »). On récupère le
  comportement natif iOS 26 et on cesse de mentir sur l'affordance.
- **L'Arène est démantelée.** *Pronos* devient un onglet plat : date rail +
  sections par compétition + cluster « Ferme bientôt ». Le **classement**
  n'est pas une destination mais une conséquence → bandeau persistant en
  tête de Pronos, écran plein au tap. **Tipsters + Stands** fusionnent en un
  objet « Experts », atteint depuis Pronos et le profil — jamais depuis la
  racine (les stands sont du B2B à faible volume).
- **Le premier prono se fait sur Accueil**, pas dans Pronos : carte hero du
  match du jour avec 1/X/2 en cibles directes. Ce qui achève de démolir mon
  argument initial : si l'action primaire vit sur Accueil, Pronos est une
  destination de parcours, pas un bouton à mettre au centre.

**Structure interne de l'Arène** (3 segments, pas un empilement) :
`Matchs à pronostiquer | Mes picks | Tipsters & Stands`, le classement
accessible depuis l'en-tête. C'est ce qui évite de recréer un fourre-tout
dans le nouvel onglet.

**Ce qu'on garde de B** : leur idée d'un onglet « Matchs » distinct est
séduisante, mais elle coûte le Social. On la satisfait autrement — le live et
les matchs du jour vivent dans **Accueil**, les matchs *pronostiquables* dans
l'**Arène**. Même besoin, un onglet de moins.

---

## DÉCISION 2 — D12, le cap du shootout

### Le fait
`shootout-engine:72` calcule `min(free_shots_today, cap)` sur un compteur qui
**part de 5** (`0036:6`) et décrémente, alors que le flag
`shootout_free_cap_per_day` vaut **3** (`0073:16`). Résultat : `min(5,3)=3>0`
puis `min(4,3)=3>0`… — le cap **ne mord jamais** et 5 tirs gratuits sont
réellement distribués. Le client, lui, affiche 5.

### L'arbitrage
Corriger le moteur est un **nerf** (5 → 3). Deux choses le rendent pourtant
évident :

1. **Il n'y a aucun joueur.** On est en développement. Un nerf ne coûte que
   s'il retire quelque chose à quelqu'un qui l'a déjà eu — ici, personne.
   L'argument « ne pas décevoir » n'existe pas encore ; il existera après le
   lancement, et c'est précisément pourquoi il faut trancher **maintenant**.
2. **3 est la valeur voulue.** `0073` est la migration de rééquilibrage
   économique : elle a délibérément posé 3. Le 5 est l'**ancienne** valeur
   (`0036`), survivante d'un bug de comparaison. Honorer le flag, ce n'est pas
   nerfer — c'est appliquer la calibration qu'on a décidée.
3. **L'émission est déjà au-dessus de la cible** (S102, risque n°1 : les
   profils engagés tournent à 400-800 c/j contre ~200 visés). Une fuite de
   +2 tirs × 75 c/jour va dans le mauvais sens.

### ✅ RETENU — corriger le moteur, honorer le flag
Le serveur doit comparer les tirs **utilisés** au cap, pas le compteur
restant. Et le client affichera le cap serveur, pas un 5 en dur.

⚠️ **Réversibilité** : la correction fait mordre le flag ; si le founder veut
finalement 5, c'est **un `UPDATE feature_flags`**, sans release. C'est
exactement l'intérêt d'avoir remis les valeurs dans les flags en S114.

---

*Sources : sim multipersona `docs/RIVALA_S102_ECON_SIM_MULTIPERSONA.md`
(poids + rétention) · recherche navigation 2026 (Sofascore, FotMob,
OneFootball, Apple HIG) consignée dans `RIVALA_S116_MASTER_PLAN.md` §2 ·
`shootout-engine:72` · `0036:6` · `0073:16` · `0153` (RLS chat).*
