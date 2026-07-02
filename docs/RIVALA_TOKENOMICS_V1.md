# RIVALA_TOKENOMICS_v1 — le ledger, le lexique web3, le farming (fr/en/ar)

> Source de vérité produit pour tout ce qui touche aux R-Coins, au minage et à
> une future tokenisation. **Règle d'or (LAW-13 / Apple 5.3.4)** : les R-Coins
> sont des coins **virtuels**, sans valeur monétaire, sans cashout, sans
> promesse. Un airdrop futur, s'il a lieu, récompensera l'engagement passé —
> il n'est **jamais** vendu ni garanti. Chaque formulation user-facing doit
> respecter ça.

## 1. Comment les R-Coins existent (l'architecture, honnête)
- **Un seul robinet** : `credit_coins` → chaque gain écrit `coins_balance` +
  une ligne `coin_transactions`.
- **Chaque gain d'engagement est miné** : le trigger auto-mine appose un bloc
  SHA-256 chaîné dans `mining_blocks` (achats IAP et remboursements **exclus**
  par design → l'offre « minée par l'engagement » est proprement séparable de
  l'offre « achetée »).
- **v2 (0151, flag-gated)** : writer unique sérialisé (advisory lock), payload
  canonique **déterministe** — n'importe qui peut re-vérifier la chaîne.
  Échecs loggés dans `mining_block_failures` (zéro perte silencieuse).
- **Checkpoint genesis-2** : la chaîne fait foi depuis l'activation v2 ;
  l'ère antérieure est réconciliée par `coin_transactions` + les vues drift
  (`v_mining_reconciliation`).
- **Halving** : la récompense de base diminue par époque de blocs (comme une
  émission qui se raréfie) — `mining_halving_period_blocks`.

**EN abstract:** single faucet → every engagement credit auto-mines a
SHA-256-chained block; IAP excluded; v2 = serialized canonical writer with a
failures log; genesis-2 checkpoint; halving per block epoch. Virtual coins
only — no monetary value, no cashout, no promise.

**AR ملخص:** صنبور واحد لإصدار العملات؛ كل مكافأة تفاعل تُسجَّل ككتلة مشفّرة
SHA-256 في سلسلة التعدين؛ مشتريات التطبيق مستثناة؛ النسخة الثانية كاتب واحد
متسلسل قابل للتحقق؛ عملات افتراضية فقط — بلا قيمة نقدية وبلا وعود.

## 2. Lexique web3 (à appliquer partout — sweep dédié)
| Au lieu de… | Dire (fr) | EN | AR | Note |
|---|---|---|---|---|
| gagner des coins | **miner des R-Coins** | mine R-Coins | عدّن R-Coins | farming loops uniquement |
| récompense créditée | **bloc miné · +N R** | block mined · +N R | كتلة مُعدّنة · +N | affiche la hauteur de bloc |
| solde | **wallet** | wallet | المحفظة | l'écran wallet existe |
| historique | **ledger** / journal des blocs | ledger | السجل | Match Log = explorateur |
| bonus quotidien | **mint quotidien** | daily mint | سكّ يومي | escalator 10→200 |
| série (streak) | **streak ×multiplicateur** | streak ×mult | سلسلة ×مضاعف | déjà en place |
| points d'activité | **preuve d'engagement** | proof-of-engagement | إثبات التفاعل | le concept-cœur |
| offre totale | **supply minée** | mined supply | المعروض المُعدّن | `v_global_mining_supply` |
| **INTERDIT** | ~~token / valeur / $ / investir / airdrop garanti~~ | — | — | LAW-13 : jamais de promesse monétaire |

## 3. Le moteur de farming — design « compte à rebours » (brainstorm CTO)
Inspiration assumée (Bee/TikChain-style **sans** le cheap) : la boucle
dopamine = **attendre → prêt → CLAIM → burst → re-armer**, habillée premium.
- **État armé** : anneau circulaire de progression (cycle POWER 8h), compte à
  rebours `HH:MM:SS` en JetBrains Mono, glow teal qui **respire** (cycle 4s,
  opacité 0.4→1, canon BRAND) et s'intensifie à mesure que ça approche.
- **État prêt** : l'anneau pulse + halo ; haptic léger à l'ouverture d'écran ;
  CTA « ⛏ MINER LE BLOC ».
- **CLAIM burst** : l'anneau éclate en particules-coins (confetti canon),
  haptic heavy, compteur roll-up `+N R`, puis **reçu de bloc** façon
  explorateur : `bloc #12 345 · a3f9…e21b · +50 R ×1.5` (le hash vient du
  ledger réel — pas de déco fake).
- **Re-arm** : l'anneau se referme en 600ms ease-out et le décompte repart —
  la boucle visuelle ne « meurt » jamais.
- **Daily mint** : même langage visuel, anneau sur l'escalator (10→200) avec
  le palier suivant affiché — « J7 → 60 R » (le RPC 0138 renvoie déjà
  streak+amount) ; l'offre ×2 pub s'ancre sur le burst.
- **Interdits** : pas de purple hors Ultra/roue, pas d'emoji UI, pas de
  casino-style (LAW-13), 60fps (pas de shaders lourds).

## 4. Matrice QA (profils × surfaces × états) — à dérouler à chaque release
Profils : Lambda / Parieur / Tipster / **Farmer** / Payeur(ad-free) / Abuser.
Surfaces : mining POWER · daily mint (+×2) · roue (+spin pub) · scratch
(+skip) · shootout (+tir) · quiz (+retry ½) · quests (+×2) · wallet/ledger.
États critiques par cellule (≈ **288 cas**) :
1. cap/jour atteint → CTA caché ou refus serveur propre (`cap_reached`) ;
2. premium/ad-free → **aucun** CTA pub visible ;
3. pub non complétée → aucun octroi, aucun compteur consommé ;
4. `no_gain` (quiz) → la pub ne se lance même pas ;
5. re-double/re-retry même session → bloqué (`already_*`) ;
6. offline/timeout pendant l'octroi → erreur propre, état re-fetché ;
7. RTL (ar) → anneaux, compteurs et sheets miroités correctement ;
8. drift : chaque octroi = **exactement** 1 `coin_transactions` + 1 bloc
   (v2 : `drift=0` pour tout nouveau crédit — à surveiller en staging).

## 5. Statut & suivis
- ✅ Backend complet : faucet unique, 6 slots pub, chaîne v2 flag-gated,
  vues drift, failures log.
- 🔧 Sweep lexique web3 (app + web, i18n ×3) — tâche dédiée.
- 🔧 UI compte à rebours premium (POWER + daily) — tâche dédiée.
- 👤 Activation staging/prod du flag `mining_chain_v2` (séquence S98 §4).
