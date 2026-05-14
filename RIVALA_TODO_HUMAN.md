# RIVALA — TODO HUMAIN (Anouar)

## Actions à faire TOI-MÊME — l'agent ne peut pas les faire

---

## 🔴 URGENT — WEEK -4 (faire MAINTENANT, 17 mai)

### [HUMAN-A] Apple Developer Program

- **Quoi** : S'inscrire sur developer.apple.com ($99/an)
- **Pourquoi** : Sans ça, 0 TestFlight, 0 App Store submission
- **Comment** :
  1. Aller sur https://developer.apple.com/programs/enroll/
  2. Utiliser ton Apple ID personnel
  3. Payer avec carte Wise/Revolut (carte marocaine peut être refusée)
  4. Attendre 24-48h d'approbation
- **Pièces** : Passeport ou CIN marocaine
- **Coût** : $99/an
- **Délai** : 3-5 jours review

### [HUMAN-B] Google Play Console

- **Quoi** : Créer un compte développeur Google Play ($25 one-time)
- **Pourquoi** : Sans ça, 0 APK publié
- **Comment** :
  1. Aller sur https://play.google.com/console/signup
  2. Payer $25 (carte Wise/Revolut)
  3. Remplir le profil développeur
- **Coût** : $25 one-time
- **Délai** : Immédiat

### [HUMAN-E] Domain rivala.app

- **Quoi** : Enregistrer le domaine rivala.app
- **Pourquoi** : URL de l'app, deep links, OG images, privacy policy
- **Comment** :
  1. Aller sur https://dash.cloudflare.com/
  2. Registrar → Register domain → rivala.app
  3. Configurer DNS (A record vers Vercel, ou CNAME)
- **Coût** : ~$12/an
- **Délai** : Immédiat

### [HUMAN-O] Telegram Bot (@RivalaVerifyBot)

- **Quoi** : Créer le bot Telegram pour la vérification tipster
- **Pourquoi** : Flow de vérification Telegram (S81)
- **Comment** :
  1. Ouvrir Telegram → chercher @BotFather
  2. Envoyer `/newbot`
  3. Nom : `Rivala Verify Bot`
  4. Username : `RivalaVerifyBot`
  5. Copier le token (format `123456:ABC-DEF...`)
  6. Envoyer `/setprivacy` → sélectionner le bot → `Disable`
  7. Envoyer `/setdescription` → "Verify your Tipster channel on Rivala"
  8. **Garder le token** → à mettre dans Supabase secrets
- **Coût** : $0
- **Délai** : 10 minutes

### [HUMAN-CARD] Carte virtuelle Wise/Revolut

- **Quoi** : Avoir une carte virtuelle pour payer Apple/Google/Stripe
- **Pourquoi** : Les cartes marocaines sont souvent refusées sur ces plateformes
- **Comment** :
  1. Créer un compte Wise (wise.com) ou Revolut
  2. Commander une carte virtuelle
  3. Alimenter en EUR/USD
- **Coût** : $0 (Wise free tier)
- **Délai** : 1-2 jours

---

## 🔴 URGENT — WEEK -3 (24 mai)

### [HUMAN-C] Supabase Pro EU

- **Quoi** : Upgrader le projet Supabase en Pro (région EU Frankfurt)
- **Pourquoi** : Prod-ready (8 GB DB, 100K MAU, 500 realtime connections)
- **Comment** :
  1. Aller sur https://supabase.com/dashboard
  2. Settings → Billing → Upgrade to Pro
  3. Choisir région EU (Frankfurt)
  4. Seeder les secrets (SUPABASE_URL, ANON_KEY, SERVICE_ROLE_KEY)
- **Coût** : $25/mois
- **Délai** : Immédiat

### [HUMAN-D] API-Football Pro

- **Quoi** : Souscrire à API-Football v3 Pro ($19/mo)
- **Pourquoi** : Matchs réels, scores live, lineups, stats
- **Comment** :
  1. Aller sur https://www.api-football.com/pricing
  2. Choisir Pro ($19/mo, 7500 req/jour)
  3. Copier la clé API
  4. Ajouter dans Supabase secrets : `API_FOOTBALL_KEY`
- **Coût** : $19/mois (considérer Ultra $79/mo pour WC2026)
- **Délai** : Immédiat

### [HUMAN-J] Firebase Project + FCM

- **Quoi** : Créer un projet Firebase pour les push notifications
- **Pourquoi** : Push notifications en production
- **Comment** :
  1. Aller sur https://console.firebase.google.com/
  2. Créer projet "Rivala"
  3. Ajouter app iOS (bundle ID : app.rivala)
  4. Ajouter app Android (package : app.rivala)
  5. Télécharger `google-services.json` → `app/android/app/`
  6. Télécharger `GoogleService-Info.plist` → `app/ios/Runner/`
  7. Copier Server Key → Supabase secret `FCM_SERVER_KEY`
- **Coût** : $0 (Spark plan)
- **Délai** : 30 minutes

### [HUMAN-K] Sentry Project

- **Quoi** : Créer un projet Sentry pour le crash reporting
- **Pourquoi** : Voir les crashes en prod
- **Comment** :
  1. Aller sur https://sentry.io/signup/
  2. Créer organisation "Rivala"
  3. Créer projet Flutter
  4. Copier le DSN
  5. Ajouter dans les dart-defines : `SENTRY_DSN=...`
- **Coût** : $0 (Developer free tier, 5K errors/mo)
- **Délai** : 10 minutes

### [HUMAN-H] Apple IAP Products

- **Quoi** : Créer les 5 produits IAP dans App Store Connect
- **Pourquoi** : Vente de coin packs in-app
- **Prérequis** : [HUMAN-A] Apple Developer doit être approuvé
- **Products à créer** :
  1. `rivala_starter` — Consumable — $0.99
  2. `rivala_explorer` — Consumable — $2.99
  3. `rivala_rival` — Consumable — $5.99
  4. `rivala_elite` — Consumable — $9.99
  5. `rivala_icon` — Consumable — $19.99
  6. `rivala_premium_monthly` — Auto-renewable — $4.99/mo
  7. `rivala_premium_yearly` — Auto-renewable — $39.99/an
- **Coût** : 30% commission Apple (15% si Small Business Program)
- **Délai** : 1-2 jours après Apple Dev approval

### [HUMAN-I] Google Play IAP Products

- **Quoi** : Créer les mêmes produits dans Google Play Console
- **Prérequis** : [HUMAN-B] Google Play Console
- **Products** : Mêmes SKUs que Apple
- **Coût** : 30% commission Google (15% si <$1M/an)
- **Délai** : Immédiat après upload APK

---

## 🟡 IMPORTANT — WEEK -2 (31 mai)

### [HUMAN-N] Privacy Policy + Terms of Service

- **Quoi** : Finaliser et publier les pages légales
- **Pourquoi** : Requis par Apple/Google pour submission
- **Où** : rivala.app/privacy et rivala.app/terms (déjà drafté dans web/)
- **Action** : Relire, vérifier conformité RGPD + loi marocaine 09-08
- **Coût** : $0 (self-hosted) ou $100-200 si review avocat
- **Délai** : 1 jour

### [HUMAN-L] QA Arabic par native speaker

- **Quoi** : Faire relire les push templates + UI copy en arabe par un natif
- **Pourquoi** : Éviter les erreurs de traduction embarrassantes
- **Comment** : Fiverr → "Arabic proofreading" → envoyer le fichier ar.json
- **Coût** : ~$40
- **Délai** : 2-3 jours

### [HUMAN-M] Screenshots App Store (96 PNG)

- **Quoi** : Produire les screenshots pour les stores
- **Format** : 4 devices × 3 langues × 8 surfaces = 96 images
- **Devices** : iPhone 6.7", iPhone 6.1", iPad 12.9", Android phone
- **Surfaces** : Home, Match, Prediction, Leaderboard, Tipster, Wheel, Chat, Onboarding
- **Comment** : Flutter screenshot tool ou Figma frameit
- **Coût** : $0 (DIY) ou $50-200 (Fiverr designer)
- **Délai** : 3-4 heures

---

## 🟢 POST-LAUNCH (Juillet 2026)

### [HUMAN-F] Twilio WhatsApp Business

- **Quoi** : Activer Twilio Verify pour WhatsApp OTP
- **Pourquoi** : Vérification tipster via WhatsApp
- **Comment** :
  1. Créer compte Twilio (twilio.com)
  2. Activer Verify service
  3. Demander WhatsApp Business approval (1-2 semaines)
  4. Copier TWILIO_ACCOUNT_SID, AUTH_TOKEN, VERIFY_SERVICE_SID
- **Coût** : ~$0.05/vérification (~$5/mois M1)
- **Délai** : 1-2 semaines (WhatsApp approval)

### [HUMAN-G] Stripe Atlas (LLC US)

- **Quoi** : Créer une LLC US via Stripe Atlas pour accepter les paiements web
- **Pourquoi** : Stripe ne supporte pas le Maroc directement
- **Comment** :
  1. Aller sur https://stripe.com/atlas
  2. Créer LLC Delaware
  3. Attendre 4-6 semaines
  4. Activer Stripe Connect pour /boost web payments
- **Coût** : $500 setup + ~$30/mois compliance
- **Délai** : 4-6 semaines
- **Note** : PAS BLOQUANT pour M1 (IAP mobile suffit)

### [HUMAN-AD] Google AdMob

- **Quoi** : Créer un compte AdMob pour les publicités in-app
- **Pourquoi** : Revenue stream ads (~$1 870/mois à 5K DAU)
- **Quand** : J+14 post-launch (après stabilité confirmée)
- **Comment** :
  1. Aller sur https://admob.google.com/
  2. Créer app iOS + Android
  3. Créer ad units (banner + rewarded)
  4. Ajouter app-ads.txt sur rivala.app
- **Coût** : $0 (revenue share)
- **Délai** : 24-48h review

### [HUMAN-P] Designer Logo R polish

- **Quoi** : Faire polir le logo R + icône 3D par un designer
- **Pourquoi** : Cosmétique, pas bloquant
- **Coût** : $60-120 Fiverr
- **Délai** : 3-5 jours

---

## 📋 CHECKLIST RAPIDE

```
SEMAINE 1 (maintenant) :
[ ] Carte Wise/Revolut créée et alimentée
[ ] Apple Developer inscrit ($99)
[ ] Google Play Console inscrit ($25)
[ ] Domain rivala.app enregistré
[ ] Telegram @RivalaVerifyBot créé (token sauvegardé)

SEMAINE 2 :
[ ] Supabase Pro activé (EU Frankfurt)
[ ] API-Football Pro key obtenue
[ ] Firebase projet créé + google-services.json
[ ] Sentry projet créé + DSN noté
[ ] Apple IAP products créés (7 SKUs)
[ ] Google IAP products créés (7 SKUs)

SEMAINE 3 :
[ ] Privacy Policy publiée
[ ] Terms of Service publiés
[ ] QA Arabic envoyé sur Fiverr
[ ] Screenshots produites (96 PNG)

LAUNCH :
[ ] TestFlight beta envoyée (30 testeurs)
[ ] Play Internal Track (30 testeurs)
[ ] Smoke test 5 min sur device réel
[ ] Submit aux stores

POST-LAUNCH :
[ ] Twilio WhatsApp Business
[ ] Stripe Atlas LLC
[ ] AdMob activation
```

---

## 💰 BUDGET TOTAL ESTIMÉ

| Catégorie            | Montant         |
| -------------------- | --------------- |
| Apple Developer      | $99/an          |
| Google Play          | $25 one-time    |
| Domain               | $12/an          |
| Supabase Pro         | $25/mois        |
| API-Football         | $19/mois        |
| Stripe Atlas (M3)    | $500 + $30/mois |
| Design Fiverr        | $120            |
| QA Arabic            | $40             |
| **TOTAL setup**      | **~$840**       |
| **TOTAL running M1** | **~$102/mois**  |

---

_Généré le 14 Mai 2026 — À jour avec commit `7f92ea3`_
