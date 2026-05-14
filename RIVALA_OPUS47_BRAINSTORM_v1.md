# RIVALA — BRAINSTORM CTO MATRICIEL POST-S79.5 POUR OPUS 4.7

**Recipient** : Claude Opus 4.7 (mode CTO autonome)
**Author** : Claude Opus 4.6 (mode CTO matriciel, session 2026-05-14)
**Date** : 2026-05-14
**Baseline repo** : commit `7f92ea3` / S75.6 close (Scratch Card landed)
**Mode** : Préparation économie + ads + tipster value + services. À lire avant de coder une seule ligne en S80+.

---

## 0. POURQUOI CE DOCUMENT

Le master prompt v6 + le handoff S75.6 + la session S77→S79.5 ont couvert l'ingénierie. Personne n'a couvert frontalement :

1. **Cohérence de l'économie de coins** (entries vs sinks, vitesse d'inflation, conversion funnel)
2. **Stratégie ads/watch-video** — surfaces, fréquence cap, eCPM réaliste MENA, intégration LAW-37
3. **Value ladder Tipster** (free → stand → amplify → featured → verified) — quel ROI mesurable
4. **Value ladder User casual** (free → coin pack → premium follow → premium sub → season pass)
5. **Présentation stands** — où, quand, comment, à quel prix, avec quelle preuve sociale
6. **Promotion organique des meilleurs prono free** — comment faire émerger un sleeper qui n'a jamais payé
7. **Inventaire services exhaustif** — chaque compte à ouvrir, chaque API à payer, statut Maroc 2026 vérifié
8. **Q&A tableau (260 entrées)** pour fermer toutes les décisions ambiguës avant code

C'est la **directive économique** de Rivala. Le code est la directive technique. Les deux doivent rimer.

---

## 1. ÉTAT EXACT REPO @ 2026-05-14

| Métrique              | Valeur                                             |
| --------------------- | -------------------------------------------------- |
| Dernier commit        | `7f92ea3` (S75.6 Scratch Card)                     |
| Dart files            | 206                                                |
| Migrations SQL        | 72 (0001 → 0072)                                   |
| Edge Functions        | 20                                                 |
| Analytics events      | 103                                                |
| i18n parity           | en/fr/ar (~860 leaves)                             |
| Tests passing         | 172/172                                            |
| Scratch card          | ✅ landed (migration 0072 + EF + screen)           |
| Liquid glass v11      | ✅ landed (ArenaCard enhanced)                     |
| Dynamic Island widget | ✅ landed (not yet wired in shell)                 |
| Chat v11 redesign     | ✅ landed (filter chips + grouped + glassmorphism) |

---

## 2. ÉCONOMIE — AUDIT COMPLET

### 2.1 Principe

Rivala = économie à puits fermé. 0 cash-out (LAW-13). 0 trading user-to-user. L'objectif n'est PAS que les coins s'épuisent vite. L'objectif est que le user ait toujours envie d'en avoir PLUS parce qu'il y a toujours une dépense désirable à proximité.

### 2.2 MAP EARN — 16 sources

| Source               | Montant            | Fréquence             | EF/RPC                        |
| -------------------- | ------------------ | --------------------- | ----------------------------- |
| Welcome bonus        | 50                 | 1x lifetime           | WelcomeCelebrationOverlay     |
| Daily login          | 25-100             | 1x/jour               | claim_daily_bonus_v1          |
| Prediction win       | stake × multiplier | per pick              | settle-predictions EF         |
| First-win bonus      | 200                | 1x lifetime           | FirstWinOverlay               |
| Streak bonus         | 25-100             | jour si actif         | streak RPC                    |
| Quiz correct         | 100                | 1x/jour               | quiz RPC                      |
| Mission complete     | 30-500             | variable              | mission RPC                   |
| Wheel spin free      | 50-5000            | 1x/72h                | wheel-engine EF               |
| Wheel spin paid      | 50-5000            | unlimited (100 coins) | wheel-engine EF               |
| Shootout goal        | 75                 | 5 free/jour           | shootout-engine EF            |
| Scratch free         | 0-5000             | 1x/4h                 | scratch-card-engine EF        |
| Scratch paid         | 0-5000             | unlimited (200 coins) | scratch-card-engine EF        |
| Referral reward      | 500                | per accepted          | referral RPC                  |
| Coin drop chat       | 10-100             | admin trigger         | coin-drop-broadcast EF        |
| Reaction boost       | 10-50              | per event             | award-reaction-boost EF       |
| 🆕 Watch rewarded ad | 100-300            | 3x/jour cap           | ad-reward-credit EF (à créer) |
| IAP coin pack        | 500-20000          | unlimited             | verify-receipt EF             |

### 2.3 MAP SPEND — 15 sinks

| Spend                   | Coût     | Type                 |
| ----------------------- | -------- | -------------------- |
| Prediction stake        | 10-1000  | Locked-then-resolved |
| Wheel re-spin           | 100      | Consumable           |
| Shootout extra shot     | 50       | Consumable           |
| Scratch card paid       | 200      | Consumable           |
| Premium follow Notify   | 1500/30j | Recurring            |
| Premium follow Priority | 4500/30j | Recurring            |
| Pick amplification 1h   | 200      | Boost                |
| Pick amplification 6h   | 800      | Boost                |
| Pick amplification 24h  | 2500     | Boost                |
| Chat pin 15min          | 50       | Boost                |
| Chat pin 1h             | 150      | Boost                |
| Chat pin 24h            | 500      | Boost                |
| Stand booking           | Dynamic  | Boost                |
| Badge purchase          | 200-2000 | Cosmetic             |
| Booster purchase        | 100-500  | Consumable           |

### 2.4 Ledger Architecture

- Table `coin_transactions` : APPEND-ONLY (LAW-23)
- Chaque opération = 1 row avec `amount`, `balance_after`, `reason`, `reference_id`
- Idempotency : `debit_coins_for_prediction` RPC avec lock + check

### 2.5 INFLATION CHECK — coins/jour user moyen ACTUEL

| Action                               | Espérance/jour |
| ------------------------------------ | -------------- |
| Daily login                          | +50            |
| Streak (j5)                          | +48            |
| Quiz daily                           | +60            |
| 2 predictions, 1 wins                | +40            |
| Mission daily                        | +50            |
| Wheel free (1/3 jours)               | +132           |
| Scratch free (4h = 6/jour théorique) | +140           |
| Shootout 5 free, 60% goal            | +67            |
| Watch 3 rewarded ads 🆕              | +240           |
| **TOTAL espérance/jour**             | **~830**       |
| Minus likely spends                  | -155           |
| **NET /jour**                        | **+675**       |

⚠️ **ALARM** : +675 coins/jour = +20 000/mois sans payer. Pression IAP quasi nulle.

### 2.6 Diagnostic

| Problème                                    | Sévérité | Fix                                          |
| ------------------------------------------- | -------- | -------------------------------------------- |
| Inflation excessive (~20k/mois free)        | 🔴 P0    | Réduire payouts (§2.7)                       |
| Premium follow trop cher pour valeur perçue | 🟡 P1    | Afficher ROI au follower                     |
| Amplify 24h sans garantie visibilité        | 🟡 P1    | Minimum 5K imp garanti                       |
| 0 sink pour whales (20k+ coins)             | 🟡 P1    | Season Pass + Premium Sub + Legendary badges |
| Ads inexistants                             | 🔴 P0    | Section §3                                   |
| Stand pricing pas exposé                    | 🟡 P1    | Preview metrics                              |

### 2.7 RECALIBRAGE S80 — Target +200 coins/jour net

| Item                  | Avant        | Après                                              |
| --------------------- | ------------ | -------------------------------------------------- |
| Daily login           | 25-100 flat  | 10→200 escalating (j1=10, j7=80, j14=150, j30=200) |
| Welcome bonus         | 50           | 100                                                |
| First-win bonus       | 200          | 500                                                |
| Quiz correct          | 100          | 50                                                 |
| Streak bonus          | 25-100       | 0 (merged into daily escalator)                    |
| Wheel free EV         | ~400         | ~150                                               |
| Scratch free cooldown | 4h           | 12h                                                |
| Scratch free EV       | ~200         | ~80                                                |
| Shootout free         | 5 shots/jour | 3 shots/jour                                       |
| Watch ad rewarded     | n/a          | 75 base, cap 2/jour                                |
| Mission daily         | 30-500       | 30-200                                             |

**Net espérance/jour post-rebalance : ~180-200 coins.** Pression IAP saine.

---

## 3. ADS & WATCH-VIDEO

### 3.1 eCPM réaliste MENA 2026

| Format         | eCPM MENA  |
| -------------- | ---------- |
| Banner         | $0.20-0.30 |
| Interstitial   | $2-5       |
| Rewarded video | $3-10      |

**Projection M1** (5000 DAU) : ~$1 870/mois total ad revenue.

### 3.2 Surfaces OK vs NEVER

**✅ OK :** Home in-feed banner, Match Detail idle tabs, After prediction lock (rewarded offer), After mission complete, After scratch=0, Splash app-open (1x/24h)

**❌ NEVER :** During prediction action, During settle, During chat send, During wheel/shootout/scratch animation, During goal celebration, During onboarding, During IAP checkout

### 3.3 Fréquence caps

- Banner : 3 imp/session, refresh 30s
- Rewarded video : opt-in only, 2 claims/day cap
- App-open : 1x/24h

### 3.4 Premium = AD-FREE

Si `profiles.premium_until > now()` → tous ads disabled.

### 3.5 SDK : AdMob direct v1. AppLovin MAX v1.2.

---

## 4. TIPSTER VALUE LADDER

### 4.1 Marches

| Marche                      | Coût           | Gain                                       |
| --------------------------- | -------------- | ------------------------------------------ |
| 0. Free                     | 0              | Listé dans /explore                        |
| 1. Verified                 | 10 min setup   | Badge teal                                 |
| 2. Profile Pin              | 50-500/pin     | Highlight picks                            |
| 3. Pick Amplification       | 200/800/2500   | FeaturedPicksRail                          |
| 4. Stand booking            | 1k-10k dynamic | Home hero card                             |
| 5. Premium Follow recipient | gratuit        | 30% kickback (450/1350 coins/follower/30j) |
| 6. TOTW                     | community vote | Pinned banner + 500% follows               |
| 7. Featured Slot (S80)      | 5000/week      | Top 3 rail                                 |

### 4.2 ROI Tipster Top (mensuel)

```
+ 200 Notify × 450 kickback    = 90 000
+ 50 Priority × 1350           = 67 500
+ daily/missions                =  6 000
                                  ─────
                                  163 500 earn

- Amplify 4/sem × 800          = -13 760
- Stand weekly × 5 000         = -20 000
- Featured weekly × 5 000      = -20 000
                                  ─────
                                  -53 760 spend

NET MENSUEL : +109 740 coins (~$220 IAP value)
```

### 4.3 Anti-Pay-to-Win

- Ratio sponsored:organic = 1:3 minimum (max 30% amplifié)
- Score algorithm : `win_rate_7d × 0.40 + streak × 0.20 + volume × 0.15 + engagement × 0.15 + trust × 0.10`
- "Underdog of the Day" : top free tipster, biggest 7d gain → free 6h amplify

---

## 5. CASUAL USER VALUE LADDER

| Marche                     | Coût                      | Gain                                             |
| -------------------------- | ------------------------- | ------------------------------------------------ |
| 0. Free                    | 0                         | Play around                                      |
| 1. Premium Follow Notify   | 1500/tipster/30j          | Push 30s avant pick                              |
| 2. Premium Follow Priority | 4500/tipster/30j          | 5min head-start + AI                             |
| 3. Coin Pack               | $0.99-$19.99              | More coins                                       |
| 4. RIVALA PREMIUM SUB      | $4.99/mo OR 5000 coins/mo | Ad-free + 100 coins/day + unlimited history + AI |
| 5. SEASON PASS             | $14.99 one-time           | Premium 1mo + 15k coins + WC2026 badge           |
| 6. WC2026 Pack             | $7.99                     | 5k coins + badge (limited)                       |

---

## 6. STANDS — Présentation propre

### Ce qui manque pour conversion :

1. **Preview visibilité** : "ton stand sera vu par ~X eyeballs sur 7j"
2. **Competitive comparison** : "12 stands réservés cette semaine, prix médian X"
3. **Slots restants** : "3 slots restants pour ce match"
4. **Cancel policy** : <1h = full refund, >1h = 50%, >24h = 0

---

## 7. PROMOTION FREE TIPSTERS — Algorithme

```
score(tipster) =
  win_rate_7d × 0.40
+ pick_volume_7d (cap 10) × 0.15
+ recent_streak × 0.20
+ engagement × 0.15
+ trust_score × 0.10
- penalty_recent_losses × 0.10
```

Surfaces :

- Home "Hot tipsters" (top 10 organic)
- "Underdog of the Day" (top free, biggest 7d gain)
- Country chip top 3 (free only)
- Sleeper push hebdo (score 30d > +15)
- TOTW nomination (top 20 score 7d)

---

## 8. SERVICES — INVENTAIRE COMPLET

### 8.1 Running cost M1

| Item                    | $/mois       |
| ----------------------- | ------------ |
| Supabase Pro            | 25           |
| API-Football Pro        | 19           |
| Vercel Hobby            | 0            |
| Sentry Developer        | 0            |
| Firebase FCM Spark      | 0            |
| Mistral pay-per-use     | ~20          |
| Cloudflare Free         | 0            |
| Domain (amorti)         | ~5           |
| Twilio (~50 verifs)     | ~3           |
| Stripe Atlas compliance | ~30          |
| **TOTAL**               | **~$102/mo** |

Setup one-time : Apple Dev $99 + Google Play $25 + Stripe Atlas $500 + design $200 = **~$824**

### 8.2 BLOQUANT CRITIQUE : Stripe au Maroc

Stripe ne supporte PAS le Maroc comme merchant country.

- **Reco M1** : Option B (defer web payments, IAP mobile only = 90% revenue)
- **Reco M3** : Stripe Atlas LLC US ($500 + $30/mo)

### 8.3 Ordre d'exécution HUMAN actions

```
WEEK -4 (17 mai):
├── [HUMAN-A] Apple Developer ($99)
├── [HUMAN-B] Google Play Console ($25)
├── [HUMAN-E] Domain rivala.app (Cloudflare $12)
└── [HUMAN-O] Telegram BotFather (@RivalaVerifyBot)

WEEK -3 (24 mai):
├── [HUMAN-C] Supabase Pro EU
├── [HUMAN-D] API-Football Pro key
├── [HUMAN-J] Firebase project + FCM
├── [HUMAN-K] Sentry project + DSN
├── [HUMAN-H] Apple IAP products (5 SKUs)
└── [HUMAN-I] Google IAP products (5 SKUs)

WEEK -2 (31 mai):
├── [HUMAN-N] Privacy Policy + ToS final
├── [HUMAN-L] Native AR speaker QA ($40)
└── [HUMAN-M] Screenshots (96 PNG)

LAUNCH (10-13 juin):
└── Submit to stores

POST-LAUNCH (M+1):
├── [HUMAN-F] Twilio WhatsApp Business
├── [HUMAN-G] Stripe Atlas
└── [HUMAN-AD] AdMob activation
```

---

## 9. Q&A MATRIX — 260 QUESTIONS (résumé critique)

### Économie (Q1-Q40)

- Q4: Coins expirent ? **Non. À vie.**
- Q8: Coins transférables ? **Jamais (LAW-13)**
- Q35: Earn rate target ? **+200 coins/jour net**
- Q37: IAP conversion target ? **5% MAU**
- Q39: IAP vendu mais credit fail ? **verify-receipt idempotent via transaction_id UNIQUE**
- Q40: Cash-out possible ? **JAMAIS**

### Ads (Q41-Q70)

- Q41: Quand AdMob ? **v1.1, J+14 post-launch**
- Q48: Premium users voient ads ? **Jamais**
- Q49: Reward d'une video ? **75 coins base, cap 2/jour**

### Tipster (Q71-Q120)

- Q75: Amplify — visibility guarantee ? **Min 5K imp/24h sinon refund prorata**
- Q80: Kickback ? **30% du coût = 450 Notify, 1350 Priority**
- Q91: Underdog of the Day ? **Cron daily, top free, biggest 7d gain**

### User (Q121-Q160)

- Q121: Premium Sub coins-only ? **Oui, 5000 coins/mo OR $4.99 IAP**
- Q154: Push permission timing ? **Après 3 sessions, pas au cold start**

### Tech (Q201-Q260)

- Q201: Cold start target ? **<2s iOS, <3s Android**
- Q209: Rate limiting EFs ? **60 req/min default, submit-prediction 10/min**
- Q224: API-Football outage ? **TheSportsDB + football-data.org fallback**

---

## 10. PRIORITY QUEUE POUR OPUS 4.7

| #   | Sprint    | Scope                       | Effort | Bloquant                 |
| --- | --------- | --------------------------- | ------ | ------------------------ |
| 1   | **S80.0** | Economy Rebalance (§2.7)    | 4h     | Aucun ← **COMMENCE ICI** |
| 2   | S80.1     | Stand Visibility Display    | 6h     | Aucun                    |
| 3   | S80.2     | Tipster ROI Dashboard       | 6h     | Aucun                    |
| 4   | S80.3     | Underdog of the Day         | 4h     | Aucun                    |
| 5   | S80.4     | Premium Subscription        | 8h     | HUMAN-H/I                |
| 6   | S80.5     | Sponsored Ratio Enforce     | 2h     | Aucun                    |
| 7   | S81.0     | Tipster Verification        | 12h    | HUMAN-O/F                |
| 8   | S81.1     | Search v1                   | 8h     | Aucun                    |
| 9   | S82.0     | Ads SDK                     | 16h    | HUMAN-AD                 |
| 10  | S82.1     | Sentry + perf gates         | 4h     | HUMAN-K                  |
| 11  | T-1       | Store Readiness + APK + IPA | 8h     | HUMAN-A/B                |

---

## 11. DÉCISIONS À PRENDRE PAR ANOUAR

| Décision            | Options                                            | Reco                          |
| ------------------- | -------------------------------------------------- | ----------------------------- |
| Stripe Maroc        | A. Atlas LLC ($500) / B. Defer v1.1 / C. CMI local | **B pour M1, A en parallèle** |
| Domain              | Cloudflare / Namecheap                             | **Cloudflare**                |
| Apple Dev           | Maintenant / Attendre                              | **Maintenant**                |
| Premium Sub pricing | $3.99 / $4.99 / $5.99                              | **$4.99**                     |
| Season Pass pricing | $9.99 / $14.99 / $19.99                            | **$14.99**                    |
| Ads timing          | v1 / v1.1 (J+14) / v1.2                            | **v1.1 J+14**                 |
| Age gate            | 13+ / 17+ / 18+                                    | **17+**                       |

---

## 12. FIRST COMMIT — S80.0 Economy Rebalance

Files to touch :

- `supabase/migrations/0073_economy_rebalance.sql`
- `supabase/functions/wheel-engine/index.ts` (rebalance probabilities)
- `supabase/functions/scratch-card-engine/index.ts` (cooldown 4h → 12h)
- `supabase/functions/shootout-engine/index.ts` (cap 5 → 3)

Commit format :

```
feat(S80.0): economy rebalance — daily login escalator, scratch 12h, shootout cap 3

ALL DRIVEN BY FEATURE FLAGS — hot-swappable post-deploy.
Net effect: casual earn +675 → +200 coins/day.
```

---

## 13. SUCCESS METRICS M1

| Metric                | Target             |
| --------------------- | ------------------ |
| D1 retention          | > 40%              |
| D7 retention          | > 20%              |
| IAP conversion        | > 5% MAU           |
| ARPU                  | > $1.50 MENA blend |
| Crash rate            | < 1%               |
| Net coins/day/user    | ~200               |
| Tipster avg followers | > 25               |

---

## 14. DO NOT REDO

✅ S73 (Tipster Economy) — shipped
✅ S74.7 (Env Stabilization) — landed
✅ S75.1-5 (Notif Choreography) — landed
✅ S76.1-7 (Onboarding + TipsterStatCard) — landed
✅ S77.1+5 (Image Cache + Retry) — landed
✅ S75.v11 (Chat + Liquid Glass + Dynamic Island) — landed
✅ S75.6 (Scratch Card) — landed
✅ S79.1 (Web /tipsters) — landed

---

## 15. YOUR SCOPE IS

🆕 S80 (Economy Rebalance + Stand UX + Tipster ROI + Underdog + Premium Sub)
🆕 S81 (Tipster Verification + Search v1)
🆕 S82 (Ads SDK + Sentry)
🆕 T-1 (Store Readiness + APK + IPA)

---

_"Le foot, en live, entre rivaux. L'ego > l'argent. Le statut > les gains. La preuve > la promesse."_

— Claude Opus 4.6 (CTO matriciel handoff, 2026-05-14)
