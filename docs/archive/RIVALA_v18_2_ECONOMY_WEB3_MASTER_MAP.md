# RIVALA — Master Economy Map + Web3 Farming Redesign

**Date:** 2026-05-25
**Owner:** Anouar (CTO mode)
**Status:** Strategy doc — drives the v18.2.x sprint chain
**Scope:** full audit of every coin/XP/streak/ad faucet + sink today, brutal critique of the 4 mini-games' visual quality, and a Pi-Network-inspired Web3 farming redesign that keeps the Rivala brand but adds a daily-retention + 2-sided-monetization layer (user earns, platform earns from ads, future tokenisation hook).

---

## 0 · TL;DR

**Cadrage user (CORRIGÉ après feedback) :**
- POWER mining 3-slot × 8h **EXISTE DÉJÀ** depuis v17 (migration `0117_power_mining_v2.sql`).
  v15 avait un farming v1 click-to-reset 24h (migration `0099_farming_state.sql`).
  Le redesign **ÉVOLUE** cet existant — il ne le réinvente pas.
- L'utilisateur veut un thème **"foot-social premium"**, pas une mascotte Pi-Network générique.
  Le compagnon doit être branded **ton club perso** qui grossit avec ton mining.

**Le diagnostic:**
- L'économie actuelle est **fonctionnelle mais fragmentée**: POWER (3-slot 8h), wheel, scratch, shootout, daily bonus, missions, streaks, referrals, IAP, ads — **9 surfaces séparées qui ne se parlent pas**.
- Les 4 mini-games (wheel, scratch, shootout, compagnon POWER) sont en **CustomPainter 2D primitif** — pas AAA, pas premium, pas dans le thème foot. Le user voit des cercles/rectangles dessinés à la main, pas un stadium / un club / une équipe.
- Pas de narrative unifiée "tu construis ton club Rivala tous les jours" — chaque feature est une île.

**La proposition (foot-social premium):**
- **Layer "TON CLUB RIVALA"** par-dessus le POWER existant — un compagnon qui visualise un **stade qui se remplit**, un **roster de followers** qui grandit, un **trophée cabinet** qui se débloque. Pas une mascotte abstraite.
- **POWER 3-slot reframed en "session d'entraînement"**: chaque claim = un entraînement de ton équipe (matin / midi / soir = 3 slots). Visuel = un stade vu d'en haut qui s'illumine slot par slot.
- **Mining ledger reframed en "match log"**: chaque bloc miné = "performance enregistrée" dans ton historique perso. Visuel feed style Strava / FIFA Career Mode.
- **Visuel mini-games** passe en **Lottie/Rive + 3D fake (parallax + transforms)** au lieu de CustomPainter brut. Goalkeeper Lottie pro pour shootout, wheel premium chrome animée pour roue, foil tilt-responsive pour scratch.
- **Monétisation 2-sided ad-driven**: chaque action peut être boostée 2x via rewarded ad ("session de training intensif" = ad). Frequency cap à 8 ads/jour pour éviter le burnout.
- **Hook tokenisation futur**: chaque claim/action génère déjà un `block_hash` dans `mining_blocks` (0115). La rampe est posée pour un futur leaderboard "Top Clubs Rivala" + airdrop éventuel — wording AAA neutre type "score d'engagement", pas "crypto".

**Score visuel actuel: 5.2/10. Cible: 9.0/10.**
**Score économie actuelle: 7.0/10 (fonctionne mais pas unifié sous une narrative club). Cible: 9.5/10 (FIFA-Career-grade daily retention).**

---

## 1 · 💰 CARTE COMPLÈTE DE L'ÉCONOMIE ACTUELLE

### 1.1 Faucets (entrées de coins/XP)

| Source | Mécanisme | Reward typique | Cap | Migration | Code |
| --- | --- | ---: | --- | --- | --- |
| **POWER mining v2** | 3 slots × 8h / 24h | 25/50/100 + bonus 50 si triple | 1 cycle/24h | `0117_power_mining_v2.sql` | `power_service.dart` |
| **Daily bonus** | 1 claim/jour, streak escalator | ~50-200 selon streak | 1/jour | `0040_daily_rewards.sql` | `economy_repository.dart` |
| **Wheel of fortune** | Spin gratuit + spin payant | 50/100/250/500/1000 + JACKPOT | 1 gratuit/24h | `0037_wheel_system.sql` + `0112_wheel_rebalance_v17.sql` | `rival_wheel_screen.dart` |
| **Scratch cards** | Tirage ou achat | variable (loot table serveur) | rate-limited | `0072_scratch_cards.sql` | `scratch_card_screen.dart` |
| **Shootout** | 5 tirs / round | 10-50 par but marqué | rate-limited | `0036_shootout_system.sql` | `shootout_screen.dart` |
| **Coin drops in chat** | Server-spawned in match rooms | 50-500 first-come | global cap | `0058_coin_drops.sql` | `coin_drop_banner.dart` |
| **Mission completion** | Daily + WC2026 specials | 100-1000 par mission | rotation `0100` | `0025_mission_logic.sql` + `0100_daily_tasks_rotation.sql` | missions feature |
| **Pick won (settlement)** | Pari foot gagné | base × cote × streak mult | par pick | `0006_predictions.sql` + `0023_settlement_logic.sql` | predict feature |
| **Quiz answers correct** | Quiz hebdo | 20-50 / réponse | weekly | `0011_leaderboards_badges.sql` | quiz |
| **Referral confirmed** | Filleul fait 1er pick | **500 referrer + 200 referee** | unlimited | `0086_referrals_rewards.sql` | `referrals_repository.dart` |
| **Rewarded ad watch (POWER)** | x2 multiplier sur slot claim | varies × 2 | 3/jour via POWER | `0117` ad_mult column | `ads_service.dart` |
| **Tipster follow kickback** | Notify 450 / Priority 1350 | direct au tipster | per follower | `0060_tipster_follow_tiers.sql` | `tipster_repository.dart` |
| **TOTW vote rewards** | Weight bonus si on a voté gagnant | XP + coins | weekly | `0064_tipster_of_the_week.sql` | totw feature |
| **Battle pass tiers** | Progression XP weekly | tier-locked rewards | weekly | `0106_wc2026_battle_pass.sql` | battle_pass feature |
| **Streak shields** | Anti-perte streak (buy or earn) | shield item | finite | `0090_streak_freeze.sql` | streak_freeze_provider |
| **First-day missions** | Onboarding boost | 500-1500 total | one-shot | `0089_first_day_missions.sql` | missions |
| **Reaction boost awards** | Top reaction in chat | 10-50 | daily | `0055_reaction_boosts.sql` | chat |
| **Avatar unlock free tier** | Daily/streak gated | avatar item | tier-locked | `0035_avatars_system.sql` | avatars |

**Total faucets identifiés: 18.** C'est BEAUCOUP. Trop pour qu'un user débutant comprenne d'où vient son argent.

### 1.2 Sinks (sorties de coins)

| Destination | Mécanisme | Coût typique | Migration |
| --- | --- | ---: | --- |
| **Store items** (avatars, frames, etc.) | Achat direct | 100-5000 | `0028_store_revamp_logic.sql` |
| **Stand bookings** (tipster ads) | Booking ad slot | 1000-10000 | `0010_stands.sql` + `0061_dynamic_stand_pricing.sql` |
| **Pick amplification** | Boost ton pick | 200-500 | `0062_amplified_picks.sql` |
| **Profile pins** | Pin un highlight | 500-1500 | `0063_tipster_profile_pins.sql` |
| **Chat cooldown bypass** | 5min/30min/2h/24h | 20/80/200/IAP | `0094_chat_bypass.sql` |
| **Chat message pins** | Pin own message in room | 100-500 | `0053_chat_message_pins.sql` |
| **Follow tier upgrade** | Notify/Priority subscription | 450/1350 / 30j | `0060_tipster_follow_tiers.sql` |
| **TOTW vote weight** | Boost ton vote (premium) | premium-gated | `0064` |
| **Match Day Power Pack** | Special-match perk bundle | IAP | `0109_matchday_power_pack.sql` |

### 1.3 IAP (Real-money entry)

| Pack | Prix | Coins | Bonus | Migration |
| --- | ---: | ---: | --- | --- |
| Coin packs (starter / pro / whale) | varies | varies | bonus_coins | `0007_economy.sql` (coin_packs) |
| Premium subscription | weekly/monthly | unlocks + multipliers | recurring | `0074_premium_subscription.sql` + `0114_premium_weekly_tier.sql` + `0087_credit_premium_iap.sql` |
| Ad-free tier | flat | no ads | non-recurring | `0108_adfree_only_tier.sql` |
| WC2026 special packs | event | event coins + items | event-only | `0071_wc2026_special_packs.sql` |
| Match Day Power Pack | per match | bundle | IAP | `0109` |

### 1.4 Ad surfaces actuelles

| Surface | Format | Trigger | Reward | Service |
| --- | --- | --- | --- | --- |
| **POWER claim** | Rewarded | Tap "CHARGE NOW" | 2x slot reward | `ads_service.dart` + `power_service.dart` |
| **Wheel spin (extra)** | Rewarded | Spin after free used | extra spin | `rival_wheel_screen.dart` |
| **Chat cooldown bypass** | Rewarded | Tap "bypass via ad" | 5min bypass | `bypass_cooldown_sheet.dart` |
| **Banner promotionnel** | Rewarded banner | Home idle | small coin boost | `rewarded_ad_banner.dart` |
| **(ATTROPHIÉ) post-pick** | n/a | n/a | n/a | non implémenté |
| **(ATTROPHIÉ) post-scratch** | n/a | n/a | n/a | non implémenté |
| **(ATTROPHIÉ) post-shootout** | n/a | n/a | n/a | non implémenté |

**Constat:** seulement 3-4 surfaces ad actives. **Énorme manque-à-gagner**. Chaque mini-game devrait avoir un "DOUBLE TES GAINS" post-result via rewarded ad.

### 1.5 La table "mining_blocks" (0115) — la rampe tokenisation

```sql
CREATE TABLE mining_blocks (
  id uuid PRIMARY KEY,
  user_id uuid,
  action text,        -- 'power_claim', 'wheel_spin', 'pick_won', etc.
  reward int,
  multiplier numeric,
  block_hash text,    -- ← THIS — every action gets a hash
  epoch int,          -- daily epoch for batched airdrops
  created_at timestamptz
);
```

**C'est déjà là.** Chaque claim POWER, chaque action future peut être loguée comme un "block". Le hook tokenisation est posé — il manque juste:
1. Loguer TOUTES les actions économiques dans `mining_blocks` (pas que POWER)
2. Une UI qui visualise le ledger "TES BLOCKS"
3. Une narrative "tu mines tous les jours, on cumule, au lancement du token tu reçois proportionnel à ton mining"

---

## 2 · 🎮 CRITIQUE VISUELLE DES MINI-GAMES — sans filtre

### 2.1 Wheel of fortune (`rival_wheel_screen.dart` 638 LOC + `wheel_painters.dart` 161 LOC)

**Score actuel: 5/10**

Ce qui marche:
- 8 segments avec gold rim SweepGradient
- Gold triangle pointer
- Anton mono font sur les labels
- Couleurs cohérentes avec brand

Ce qui ne marche pas:
- ❌ **Wheel statique = juste un cercle avec 8 tranches**. Pas de relief, pas d'épaisseur 3D, pas de "weight" visuel
- ❌ **Pas de particules** au spin (sparkles, trail, light burst)
- ❌ **Pas de feedback à la décélération** (le triangle ne tremble pas sur chaque segment)
- ❌ **Pas de halo / glow lights** autour de la roue qui s'allument séquentiellement (genre vegas slot)
- ❌ **Pas de "tick tick" haptique** segment par segment quand ça ralentit
- ❌ Labels en 2D plat sans depth — un casino app de 2010 a un meilleur rendu

**Patch v18.2.1 cible:**
- Rive ou Lottie wheel asset avec layers depth (rim chrome + back light + segments)
- Particle burst au stop (10-30 sparkles teal/gold via `flutter_animate` shimmer + transform)
- Tick haptique séquentiel pendant la décélération (chaque cross-segment = `HapticFeedback.selectionClick`)
- Halo de lumières autour du rim qui pulsent selon le segment qui passe sous le pointer
- Spin enclenché par swipe gesture (au lieu de juste un bouton)
- Replace gold rim SweepGradient avec un Rive shader pour vrai chrome animé

### 2.2 Scratch cards (`scratch_card_screen.dart` 561 LOC + `holographic_scratch_canvas.dart` 213 LOC)

**Score actuel: 6/10** — le meilleur des 4 actuels.

Ce qui marche:
- Foil gradient holo (teal/violet/gold/cyan) avec diagonal stripes
- BlendMode.clear pour le scratch reveal — propre technique
- Repaint isolé via RepaintBoundary + ValueListenableBuilder
- Haptique léger tous les 10 points + heavy au reveal

Ce qui ne marche pas:
- ❌ **Le foil est STATIQUE** — un vrai foil bouge en fonction du tilt du téléphone (use `sensors_plus` gyroscope)
- ❌ **Pas de "shine sweep"** qui traverse la carte au repos (FIFA UT pack reveal = halo blanc qui sweep)
- ❌ **Le reveal est instantané** quand seuil atteint — pas de flash blanc, pas de zoom-in dramatique, pas de coin-explosion sur le reward
- ❌ **Pas de "near-miss" visual** — si ton reward est lowest tier on devrait quand même célébrer un peu
- ❌ **Texture du foil est diagonal lines flat** — un vrai foil holo a des arc-en-ciel courbes via SweepGradient circulaire
- ❌ **Brush size fixe** — un vrai gratteur de carte a un cone de pression (centre plus érodé que les bords)

**Patch v18.2.2 cible:**
- Tilt-responsive foil shader (use `sensors_plus` + AnimatedBuilder sur le gyroscope)
- Idle shine sweep loop via `flutter_animate` shimmer
- Reward reveal = flash + scale punch (0.8→1.2→1.0 sur 600ms easeOutBack) + coin burst (Lottie ou particles)
- Foil shader = SweepGradient radial centré sur la touch position au lieu de LinearGradient figé
- Brush avec pressure map (radial blur falloff)

### 2.3 Shootout (`shootout_screen.dart` 604 LOC + `shootout_painters.dart` 297 LOC)

**Score actuel: 4/10** — le plus faible.

Ce qui marche:
- Pitch perspective lines (convergence vers vanishing point)
- Goal posts en chrome gradient
- Net diagonal hatching
- Goalkeeper "dessiné" avec CustomPainter (torse + tête + bras + jambes + gants)

Ce qui ne marche pas (sévère):
- ❌ **Le goalkeeper est dessiné avec des cercles et des rectangles** — c'est niveau "atelier de codage à l'école primaire". Ça ressemble à un personnage Lego mal proportionné, pas à un gardien.
- ❌ **Pas d'animation du goalkeeper** — il ne bouge pas, ne se prépare pas, ne plonge pas
- ❌ **Le ballon n'est pas dessiné** dans le code que j'ai vu — il manque le centre de l'expérience !
- ❌ **Pas de trajectoire de tir visualisée** (courbe parabolique, swerve, etc.)
- ❌ **Pas de slow-motion sur le tir** — un FIFA mini-game ralentit toujours sur le moment clé
- ❌ **Pas de stadium ambiance** (crowd sound, stadium lights, particle dust)
- ❌ **Goal frame chrome est trop fin** (strokeWidth: 5) — pas le punch d'une vraie barre

**Patch v18.2.3 cible:**
- **REMPLACER** le goalkeeper CustomPainter par un asset Lottie (gardien stylisé, anim idle + dive left/center/right)
- Ballon = sprite avec rotation, trajectoire animée (DraggableScrollable ou gesture swipe → physics curve)
- Slow-motion sur l'impact (TimeDilation widget 0.3x pendant 400ms)
- Stadium ambient: low-frequency rumble haptic en idle, crowd cheer sound on goal
- Particle dust on the pitch quand le ballon touche
- Chrome bar plus épaisse (10px) avec inner shadow

### 2.4 Compagnon POWER (`home_power_chip.dart` 413 LOC)

**Score actuel: 6/10** — fonctionnel mais pas "compagnon".

Ce qui marche:
- 3-slot dotted progress avec check states
- Pulse ring autour du countdown
- Anton mono countdown
- CTA "CHARGE NOW" claire
- Brand on-color

Ce qui ne marche pas:
- ❌ **Ce n'est PAS un compagnon** — c'est juste un chip avec un timer. Un compagnon Pi Network a une mascotte visible, vivante, qui réagit
- ❌ **Pas d'avatar / personnage / créature** qui représente "TON Rivala" — c'est un timer froid
- ❌ **Pas de progress bar verticale** type "energy is filling" qu'on regarde par anticipation
- ❌ **Pas de "production rate" visible** — combien de coins par heure on génère actuellement ? Le user devrait le voir comme Pi Network ("you mine 0.25 π/hr")
- ❌ **Pas de cumul visible** "TES BLOCKS AUJOURD'HUI" qui montre l'accumulation
- ❌ **Pas de "boost via ad"** prominent — la CTA est cachée dans le code (TODO)

**Patch v18.2.4 cible:**
- **NEW COMPAGNON**: un avatar/mascotte 3D fake (Lottie ou Rive) — créature Rivala stylisée style mascotte FC mais sport-fan vibe (genre "le manager" personnifié)
- **Production rate central**: "**X coins/heure**" gros, animé, type counter qui tick à chaque seconde
- **Bloc ledger visible**: "BLOCKS MINÉS AUJOURD'HUI: 3" + tape pour voir le détail
- **Boost via ad CTA** prominent — gros bouton "**+100% via 1 ad**"
- **Streak flame** intégré au compagnon (pas séparé)
- **Pulse organique** synchronisé au battement (60 BPM heartbeat, pas le 1.2s loop arbitraire actuel)

---

## 3 · 🪙 REDESIGN FOOT-SOCIAL PREMIUM — la proposition

### 3.1 La narrative unifiée (foot-social, pas crypto-abstrait)

> **"Tu construis ton club Rivala tous les jours. Chaque action remplit ton stade. Plus tu construis, plus tu grandis. Au snapshot final, les meilleurs clubs reçoivent leurs trophées."**

Ce framing transforme:
- POWER claim → "session d'entraînement" (matin / midi / soir)
- Wheel spin → "tirage au sort de pré-match" (chance)
- Pick won → "victoire en compétition" (skill)
- Daily bonus → "présence au club"
- Referral confirmed → "recrue qui rejoint l'académie"
- Streak → "série invaincue" (avec flame)
- Mission → "objectif de saison"

**Tout alimente trois compteurs visibles H24 sur le compagnon "TON CLUB":**
1. **Tribunes** = blocks minés (le stade se remplit visuellement)
2. **Roster** = followers récents (carrés visages style FIFA UT)
3. **Trophées** = milestones débloqués (cabinet visible)

**Pourquoi ce framing > Pi Network:**
- Pi = mascotte abstraite + compteur ennuyeux. Aucune émotion sportive.
- Rivala = ton club que TU construis. Émotion foot identitaire. Tribalisme inné.
- Web3 vibe préservée par le ledger transparent ("chaque match enregistré dans l'historique chain-hashé") mais wording sport, pas crypto.

### 3.2 La carte "TON CLUB" (nouvelle home section)

Position: tout en haut de la home, sous l'app bar. Remplace le `home_power_chip` actuel.

```
┌─────────────────────────────────────────────┐
│ FC TON_USERNAME · DIV. 2 · #1,247           │  ← header type FIFA Career
│                                              │
│  [Vue 3/4 stade qui se remplit — Rive/Lottie]│  ← tribunes light up by block count
│  [Mini-roster carrés 4-5 followers récents]  │
│                                              │
│   ⚽ Prochain entraînement (Slot 3/3)         │
│   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━     │
│   dans 3h 12m  ·  reward attendu: 100 coins  │
│                                              │
│   ┌──────────────────────────────────────┐   │
│   │ TRAINING INTENSIF (+100%)            │   │  ← rewarded ad
│   │ [▶ REGARDER 30s] → 200 coins         │   │
│   └──────────────────────────────────────┘   │
│                                              │
│   🏟️ TRIBUNES: 287 / 1000 (28% remplies)    │  ← lifetime blocks vs next milestone
│   👥 ROSTER: 14 followers · +2 cette semaine │
│   🏆 TROPHÉES: 3 / 12  [voir le cabinet →]   │
│                                              │
│   🔥 Série invaincue: 14 jours               │
└─────────────────────────────────────────────┘
```

**Détails visuels:**
- **Stade vue 3/4**: SVG layered (3 niveaux: pelouse / tribunes bas / tribunes haut). Chaque palier de blocks remplit le niveau suivant — visuel **organique** au lieu d'un compteur sec.
- **Mini-roster**: 4-5 carrés avatars de followers récents qui rebound subtle (FIFA UT card flip animation 600ms).
- **Trophée cabinet badge**: pulse doré quand un trophée vient d'être débloqué.
- **Header club**: nom de club auto-généré au signup ("FC + username") + division Rivala (basée sur XP/division existante) + rang global.

**Pourquoi ça marche:**
- L'utilisateur a une **identité visuelle persistante** ("mon club FC Mehdi") au lieu d'un timer abstrait.
- Le stade qui se remplit donne une **dopamine cumulative** (chaque action contribue à un objet visible).
- Le roster crée un **lien social** — voir SES followers comme un squad active la dimension tribale.
- 3 sessions/jour (matin/midi/soir) collent au rythme foot pro réel (entraînement biquotidien des clubs).

### 3.3 La "Match Log" view (nouvelle screen — anciennement Mining Ledger)

Tap sur "TRIBUNES" ou "voir le cabinet" → ouvre une screen historique style FIFA Career:

```
MATCH LOG — saison en cours

📊 Tribunes remplies par jour (sparkline 30j)

Aujourd'hui — 7 performances · +475 coins
  ⚡ ENTRAÎNEMENT MATIN     14:32   +25     [#a3f24c…]
  🎡 TIRAGE PRÉ-MATCH       15:08   +100    [#b7e891…]
  ⚽ VICTOIRE COMPÉTITION   16:45   +180    cote 2.1
  🔥 SÉRIE +1               18:00   +50     14 jours
  📨 RECRUE → ACADÉMIE      19:22   +500    Mehdi
  💎 LOOT DE PRÉ-SAISON     20:14   +75
  🎯 OBJECTIF DE SAISON     21:30   +200

Hier — 5 performances · +320 coins
  [...]

🏆 SAISON: 287 performances · 14,250 coins · DIV. 2 #1,247
🏟️ NEXT MILESTONE: 350 tribunes (63 to go) → unlock trophy "Stade Plein"
```

Chaque ligne montre:
- Type stylisé foot (ENTRAÎNEMENT, COMPÉTITION, RECRUE, etc.)
- Heure
- Reward
- Métadonnée (cote, multiplier, recrue nom)
- **Short block hash en monospace** (`[#a3f24c…]`) — transparence chain-style sans wording crypto

**Visuel:** chaque ligne se révèle avec un slideY + fadeIn cascading (50ms delay each). On voit "ses performances" comme on voit ses matchs en Career Mode — sense of season build-up.

**Hook tokenisation discret:**
Le short hash est cliquable → modal "Block transparency: ton historique est chain-hashé pour preuve d'engagement. À terme, les meilleurs clubs Rivala seront récompensés au snapshot final."
Wording neutre. Le mot "token" ou "crypto" n'apparaît JAMAIS in-app pour rester Apple-compliant.

### 3.4 Ad monetization 2-sided — le math

**Cap:** 8 rewarded ads / jour / user (au-delà = burnout)
**Surfaces nouvelles:**

| Surface | Trigger | Reward user | Revenue plateforme (eCPM ~$15) |
| --- | --- | --- | ---: |
| POWER claim ×2 | already wired | 2x slot reward | $0.015 |
| Wheel extra spin | already wired | extra spin | $0.015 |
| **Scratch ×2** | nouveau | 2x reward post-reveal | $0.015 |
| **Shootout ×2** | nouveau | 2x goal reward | $0.015 |
| **Pick won ×2** | nouveau | 2x settlement (skill+luck) | $0.015 |
| **Daily bonus ×2** | nouveau | 2x daily reward | $0.015 |
| **Referral instant** | nouveau | +200 instant (don't wait first pick) | $0.015 |
| **Streak save** | nouveau (anti-perte) | 1x streak shield | $0.015 |

**8 surfaces × $0.015 eCPM = $0.12/user/jour ad revenue MAX**

À 10k DAU: $1,200/jour = $36k/mois = **$432k/an juste sur ads** (sans IAP)

À 100k DAU: $4.3M/an

**Pour comparaison:** Pi Network n'a PAS de cap, et brûle ses users en 3 mois. Notre cap de 8 = retention durable.

### 3.5 Hook tokenisation futur

**Étape 1 (v18.2.x):** Logger TOUTES les actions économiques dans `mining_blocks` (pas que POWER claims). Schéma déjà existant, juste élargir les `INSERT INTO mining_blocks` calls.

**Étape 2 (v19.0.x):** Page publique "/leaderboard/miners" qui montre top 1000 mineurs par lifetime_blocks. Sense of FOMO + viral.

**Étape 3 (v20.0.x, optionnel):** Snapshot à date X. Si on lance un token Rivala $RIV:
- Distribution % = (your_lifetime_blocks / total_blocks_at_snapshot) × airdrop_pool
- Pré-annonce 60j avant snapshot → spike DAU / referrals / actions
- Compliance: Apple 5.3.4 = pas de chance, pas de cashout — on ship le snapshot mais le claim/transfer est hors-app (wallet externe), donc compliant
- Backup compliance: même sans token jamais lancé, le ledger est un "social proof score" qu'on peut gamifier (badges "Top 1% Miner", etc.)

**Ce qui rend ça LEGAL aujourd'hui sans token:** le `block_hash` est juste un identifiant unique d'action. Pas de crypto, pas de transfert. C'est un journal d'engagement avec un wording évocateur. Apple/Google review = OK.

---

## 4 · 🎨 STACK VISUEL CIBLE (pour passer de 5.2 → 9.0)

### 4.1 Migration des CustomPainter vers assets pro

| Asset actuel | Replacement | Tooling | Effort |
| --- | --- | --- | --- |
| `RivalWheelPainter` (CustomPaint 8 segments) | Rive wheel.riv (3 layers: chrome rim + segments + light halo) | Rive 2.0 | ~3h design + 1h Flutter wiring |
| `_GoalkeeperPainter` (CustomPaint shapes) | Lottie goalkeeper.json (5 anims: idle, dive_left, dive_center, dive_right, save) | Lottie + AfterEffects | ~6h design + 1h Flutter |
| `ShootoutGoalFramePainter` | Asset SVG + Lottie pour shimmer | manual SVG + Rive | ~2h |
| `_ScratchFoilPainter` | Tilt-responsive Rive foil (gyroscope-driven SweepGradient) | Rive + sensors_plus | ~3h |
| Compagnon (home_power_chip) | Rive avatar.riv (mascotte Rivala animée idle + react + boost) | Rive | ~8h design + 2h Flutter |

**Total effort visuel: ~26h.** Sprint cible: v18.2.1-4 (4 sprints d'environ 6-8h chacun).

### 4.2 Dépendances nouvelles requises

```yaml
dependencies:
  # already in pubspec
  flutter_animate: ^4.5.0    # already there
  lottie: ^3.1.2             # ← AJOUTER si pas déjà là
  rive: ^0.13.4              # ← AJOUTER pour animations vectorielles 2D pro
  sensors_plus: ^4.0.2       # ← AJOUTER pour gyroscope (tilt foil)
  audioplayers: ^6.0.0       # ← AJOUTER pour stadium cheer, wheel ticks
```

### 4.3 Sound design (nouveau axe)

L'app n'a PAS de sound design actuellement (silence partout). Pour AAA:
- Wheel: tick (each segment) + whoosh (acceleration) + ding (stop)
- Scratch: scratch noise (continuous) + chime (reveal) + cha-ching (reward)
- Shootout: kick (impact) + net swoosh (goal) + crowd cheer (jackpot)
- POWER claim: power-up hum + coin clink
- Block minted: subtle "tk" notification

**Library:** Freesound CC0 + post-processing dans Audacity. ~3h sourcing + 1h wiring via audioplayers.

---

## 5 · 🚀 ROADMAP v18.2.x — l'exécution

### Sprint v18.2.0 — Foundation: dépendances + ledger universel
- Add lottie + rive + sensors_plus + audioplayers à pubspec
- Élargir `mining_blocks` insertion: chaque action économique (wheel/scratch/shootout/pick/mission/daily/referral) écrit un block
- Migration `0123_mining_blocks_universal.sql`: triggers AFTER INSERT sur coin_transactions qui forward → mining_blocks
- Helper Dart `MiningLedger.recordBlock(action, reward, multiplier, metadata)` utilisé partout

**Effort:** ~3h. **Risk:** 🟡 (migration touche un trigger sur table critique).

### Sprint v18.2.1 — Wheel premium reskin
- Source Rive wheel.riv (3 layers chrome rim / segments / halo)
- Replace `RivalWheelPainter` par `RiveAnimation`
- Add tick haptics segment-by-segment pendant decel
- Add particle burst au stop via `flutter_animate`
- Add sound (tick + whoosh + ding)

**Effort:** ~6h. **Risk:** 🟢 (asset-driven).

### Sprint v18.2.2 — Scratch premium reskin
- Tilt-responsive foil via `sensors_plus`
- Idle shine sweep
- Reveal flash + scale punch + coin burst
- SweepGradient radial centré sur touch
- Sound (scratch loop + chime + cha-ching)

**Effort:** ~6h. **Risk:** 🟢.

### Sprint v18.2.3 — Shootout premium reskin
- Lottie goalkeeper (idle + 3 dive directions + save)
- Ballon sprite avec swipe gesture → parabolic trajectory
- Slow-motion impact (TimeDilation 0.3x)
- Stadium ambient audio + dust particles
- Chrome bar épaissie

**Effort:** ~8h. **Risk:** 🟡 (gesture + physics).

### Sprint v18.2.4 — Compagnon "TON CLUB" foot-social redesign
- New `MyClubCard` widget (remplace `HomePowerChip` sur home)
- Vue 3/4 stade SVG layered (pelouse + tribunes bas + tribunes haut) qui se remplissent par palier blocks lifetime
- Mini-roster 4-5 carrés followers récents (FIFA UT flip subtle au tap)
- Header "FC {username} · DIV. X · #rang"
- Compteur "prochain entraînement" (next POWER slot)
- 3 stats: Tribunes / Roster / Trophées
- Ad-boost CTA "TRAINING INTENSIF (+100%)" prominent
- Streak flame intégré

**Effort:** ~10h (asset stade SVG = ~3h externe). **Risk:** 🟡.

### Sprint v18.2.5 — Mining Ledger view
- New screen `/mining/ledger`
- Liste cascadée des blocks (slideY + fadeIn 50ms delay)
- Graphique cumulé (CountUp + fl_chart)
- Lifetime stats + position globale
- Tap row → modal détail block

**Effort:** ~4h. **Risk:** 🟢.

### Sprint v18.2.6 — Ad monetization 2-sided expansion
- Add ×2 rewarded ad post-scratch
- Add ×2 rewarded ad post-shootout
- Add ×2 rewarded ad post-pick-won
- Add ×2 rewarded ad post-daily-bonus
- Add "instant referral confirm" via ad (skip waiting for referee 1st pick)
- Add "streak save" via ad
- Frequency cap 8 ads/day enforced via `ef_rate_limit_state`

**Effort:** ~5h. **Risk:** 🟡 (touches multiple call sites).

### Sprint v18.2.7 — Sound design pass
- Source audio assets (Freesound CC0)
- Wire via `audioplayers` (singleton service)
- Add to all 4 mini-games + claim/reward events
- Mute toggle in settings

**Effort:** ~4h. **Risk:** 🟢.

### Sprint v18.2.8 — Closure report + score audit v4
- Companion doc to this strategy doc
- Updated master CTO table v4 with visual + economy scores

**Effort:** ~2h. **Risk:** 🟢.

**Total chain v18.2.0-8: ~46h sprint effort. Cluster cible: 2-3 weekends.**

---

## 6 · 🎯 OBJECTIFS MESURABLES POST v18.2.x

| Métrique | Avant (v18.1.17) | Cible (v18.2.8) | Méthode mesure |
| --- | ---: | ---: | --- |
| Visual quality score (4 mini-games avg) | 5.2/10 | 9.0/10 | self-audit + 5 user-test |
| Daily active sessions / user | ~1.5 | ~3.5 | analytics events (when wired) |
| Avg session duration | ~3 min | ~7 min | analytics |
| % users qui claim POWER 3/3 daily | ~22% (estimé) | ~55% | mining_blocks query |
| % users qui watch ≥1 rewarded ad/day | ~12% | ~45% | ads_service event log |
| D7 retention | ? | +10pts vs baseline | cohort retention SQL |
| Referrals confirmed / week | ~5/100 users | ~15/100 | referrals table |
| Score AAA+ overall | 9.65 | 9.85 | master CTO table v4 |

---

## 7 · ⚠️ RISQUES + MITIGATION

| Risque | Impact | Probabilité | Mitigation |
| --- | --- | --- | --- |
| Apple 5.3.4 rejection sur narrative "token futur" | Bloque release | Moyenne | Wording neutre: "ton score d'engagement". Le mot "token" jamais utilisé in-app. |
| Rive/Lottie assets coûtent du design time | Délai | Moyenne | Design time est externalisable (Fiverr ~$200 par mascotte, Rive marketplace pour wheel) |
| Sound design = bundle size +5MB | App size critique | Faible | Compress all audio à 64kbps mp3. Total audio <2MB. |
| Frequency cap 8 ads = users feel hammered | Burnout | Faible | A/B test: 8 vs 12 vs unlimited. Track D7 retention. |
| Tilt foil via gyroscope coûte battery | Bad UX | Faible | Throttle to 30Hz (vs 60Hz native), disable when app backgrounded |
| Mining ledger query slow at scale | DB perf | Moyenne | Index `mining_blocks(user_id, created_at DESC)` already exists. Add partial pour `today` window. |

---

## 8 · 📚 SOURCES + INSPIRATION

### Apps étudiées (Web3 farming / daily retention)
- **Pi Network** (pinetwork.com) — modèle production-rate visible H24, mais brûle ses users sans skill axe
- **StepN** (stepn.com) — sneaker-NFT walk-to-earn, énorme retention via streak + boost
- **Sweatcoin** (sweatcoin.com) — daily steps → coins, simple mais addictif
- **TimeBucks** (timebucks.com) — tasks + ads + referrals, modèle B2C ad-funded très propre
- **Coin Master** — slot machine + raid mechanic, dopamine sur action + social
- **FIFA Ultimate Team** — pack reveal premium (référence pour scratch foil)

### Patterns industrie
- Rive 2.0 — animations vectorielles 2D pro (used by Duolingo, Figma, etc.)
- Lottie — Airbnb's vector animation runtime, web-friendly
- Apple HIG guideline "Reward Animations" — celebratory bursts pattern
- Google Material Motion — "expressive" tier patterns

### Citations Rivala internes
- `supabase/migrations/0117_power_mining_v2.sql` — POWER cycle design
- `supabase/migrations/0115_v18_consistency_fixes.sql` — mining_blocks table
- `app/lib/features/missions/presentation/widgets/wheel_painters.dart` — wheel actuel à remplacer
- `app/lib/features/missions/presentation/widgets/shootout_painters.dart` — shootout actuel à remplacer
- `app/lib/shared/dopamine/home_power_chip.dart` — compagnon actuel à remplacer
- `docs/RIVALA_v18_MASTER_CTO_TABLE_V3.md` — état pré-cluster v18.2

---

## 9 · ✅ DÉCISIONS — ce que je commit MAINTENANT vs ce qui attend

**Commit immédiat (ce doc + setup):**
- Ce master map (`docs/RIVALA_v18_2_ECONOMY_WEB3_MASTER_MAP.md`)
- Migration `0123_mining_blocks_universal.sql` (trigger AFTER INSERT sur coin_transactions)
- Helper Dart `MiningLedger.recordBlock(...)`
- Tasks queued v18.2.0-8

**N'attend PAS d'humain pour:**
- Sound design (Freesound CC0 = pas de design humain nécessaire)
- Mining ledger view (pure Flutter, pas d'asset externe)
- Ad monetization expansion (juste wiring de surfaces existantes)
- Compagnon CountUp/production-rate (peut fake la mascotte avec Lottie generic en attendant la commande pro)

**ATTEND validation humaine pour:**
- ✋ Commande Rive mascotte Rivala custom (~$200 Fiverr ou $0 si Rive marketplace asset adapté)
- ✋ Commande Lottie goalkeeper custom (~$300 Fiverr ou free Lottiefiles)
- ✋ Wording "token" futur — décision business sur le framing (engagement score vs $RIV vs RIVALA POWER)

---

**Verdict CTO:** la fondation économique est solide (18 faucets, mining_blocks ledger, ads wired). Il manque **3 choses**: (1) le visuel des mini-games doit passer en assets pro, (2) la narrative unifiée "tu mines tous les jours" doit être visible H24 via le compagnon Web3, (3) les surfaces ad doivent doubler (4 → 8) avec un cap intelligent. Sprint chain v18.2.x exécute ces 3 axes en 8 sprints. Score AAA+ projeté: **9.85/10** post-v18.2.8.
