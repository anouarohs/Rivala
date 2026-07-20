# S117 — Classification d'âge : 18+ assumé (DA-1)

> Décision rendue. Ce doc sert deux usages : répondre au questionnaire des
> stores sans hésiter, et **argumenter face à un reviewer** si la note est
> contestée. À garder à jour — c'est une pièce de conformité, pas une note.

## Le problème corrigé

L'app se contredisait elle-même :

| Surface | Ce qu'elle disait |
|---|---|
| `docs/ASO_METADATA.md:24` (avant) | iOS **12+**, Play **Teen** |
| `en.json` → `age_gate_hint` | *« You must be 18+ to access Rivala »* — **gate dur** |
| `en.json` → `trust`, `no_spam` | « Virtual coins only · No real money · **18+** » |
| `store.virtual_disclaimer` (fr) | « … ne peuvent pas être échangés contre de l'argent réel · **18+** » |

Un reviewer qui installe l'app rencontre un mur 18+ que la fiche annonce à
12+. Les deux ne peuvent pas être vrais, et c'est **l'ASO qui mentait**.

## La décision : 18+ partout

### Pourquoi, dans l'ordre de force

1. **« Infrequent » est intenable.** Le cadre Apple classe le *simulated
   gambling* en 13+ s'il est **infrequent/mild**, en **18+** s'il est
   **frequent/intense**. Roue + scratch + tirs au but sont des boucles
   **quotidiennes et centrales** de Rivala. Plaider l'occasionnel devant un
   reviewer qui ouvre l'app est indéfendable.
2. **L'asymétrie du risque.** Sur-déclarer se corrige tranquillement (18 → 13
   plus tard = une mise à jour de fiche). Sous-déclarer se paie par un
   **retrait ou un re-rating en pleine saison** — le pire moment possible.
3. **Le chat UGC.** Salons par match/ligue/pays, en trois langues dont
   l'arabe, modérés par **une seule personne**. Un public mineur sur cette
   surface est un risque de child-safety qu'un founder solo ne peut pas
   tenir. 18+ réduit drastiquement cette exposition.
4. **La trajectoire tokenomics.** Le ledger hash-chaîné existe. Le jour où
   une conversion en token à valeur de marché apparaît, la définition Apple
   bascule de *Simulated Gambling* vers **Gambling** (« in-game currency
   **that may be exchanged for real money** ») → 18+ **plus** licence. Partir
   à 18+ évite d'avoir à re-classifier à ce moment-là.
5. **Publicité.** 18+ sort l'app des contraintes *child-directed* d'AdMob et
   autorise la personnalisation → **eCPM meilleurs**, ce qui compte d'autant
   plus que le MENA est déjà en bas de fourchette.

### Ce que ça coûte, assumé
Perte du marché adolescent. Accepté : la culture du pronostic au MENA et en
francophonie est adulte, et l'app impose déjà ce gate. On ne perd pas un
public — on cesse de prétendre l'accueillir.

## Réponses au questionnaire (à recopier tel quel)

| Item | Réponse | Justification |
|---|---|---|
| Simulated Gambling | **Frequent/Intense** | Roue, scratch, tirs au but : boucles quotidiennes |
| Gambling (real money) | **Non** | Aucun cash-out, aucune conversion — coins strictement virtuels |
| Contests | Frequent | Classements, divisions, derby |
| UGC / interaction entre utilisateurs | **Oui** | Salons de chat par match/ligue/pays |
| Achats intégrés | Oui | Premium, cosmétiques, recharges |
| Violence / sexualité / substances | Non | — |
| **Developer-assigned minimum age** | **18** | Politique de l'app : gate dur déjà en place |

⚠️ **Répondre honnêtement à chaque item d'abord**, PUIS poser le plancher
développeur à 18. L'inverse (minorer les réponses pour compenser) est
exactement ce qui déclenche un re-rating.

## Notes pour la review (à joindre à la soumission)

- Les R-Coins sont **virtuels et non échangeables** : aucun cash-out, aucun
  transfert entre comptes, aucune conversion en valeur réelle. Le disclaimer
  est visible dans la boutique et à l'inscription.
- Les mini-jeux à hasard **n'émettent pas de valeur monétisable** et ne sont
  jamais requis pour progresser au classement : **le rang se gagne
  exclusivement par la justesse des pronostics** et ne peut être acheté.
- L'app impose un **age gate 18+** au premier lancement, avant tout contenu.
- Aucune cote de bookmaker, aucune mise en argent, aucun lien vers un
  opérateur de paris. Le lexique de jeu d'argent est **interdit par un gate
  automatisé** (`scripts/copy_audit.py`) sur les trois langues.

## À faire quand les comptes stores existent

- [ ] Remplir le questionnaire Apple avec le tableau ci-dessus, poser le
      plancher développeur à 18, archiver une capture des réponses.
- [ ] IARC / Google Play : déclarer le simulated gambling **fréquent**.
- [ ] Vérifier que la note obtenue est bien 18+ des deux côtés **avant** de
      préparer les captures d'écran (la note conditionne la fiche).
