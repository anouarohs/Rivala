# RIVALA — DEPLOYMENT RUNBOOK

**Date** : 2026-05-15 · **Commit** : `45a213a` · **Cible** : déploiement prod

Ce document est le **runbook actionnable** pour faire passer Rivala du dev local à la prod. Il couvre 3 stacks : Supabase (backend + DB + EFs), Vercel (web), App stores (iOS/Android).

---

## 1. SUPABASE — Backend & Database

### 1.1 Préparation du projet Pro

**Coût** : $25/mois (région EU Frankfurt recommandée).

1. Aller sur https://supabase.com/dashboard
2. Créer projet "Rivala Production"
3. Région : **EU (Frankfurt) eu-central-1** (latence MENA + Francophone)
4. Plan : **Pro** ($25/mo, 8 GB DB, 100 GB bandwidth, 100K MAU realtime)
5. Noter les 3 keys :
   - `NEXT_PUBLIC_SUPABASE_URL` (ex: `https://xxxxx.supabase.co`)
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` (public, RLS-protected)
   - `SUPABASE_SERVICE_ROLE_KEY` (secret, full access — ne JAMAIS exposer côté client)

### 1.2 Déploiement des 78 migrations

```bash
# Depuis la racine du repo
supabase login
supabase link --project-ref <PROJECT_REF>
supabase db push
```

**Vérification** : la commande applique les 78 migrations dans l'ordre (0001 → 0078). Aucun gap dans la séquence.

Toutes les migrations sont **idempotentes** (CREATE TABLE IF NOT EXISTS, CREATE OR REPLACE FUNCTION, etc.) donc safe à re-runner.

### 1.3 Seeding production

⚠️ **Ne PAS run `supabase/seed.sql`** en prod (c'est du seed dev avec 3 matchs PSG-Real, City-Bayern, Wydad-Raja).

Pour la prod, seul le seed permanent est nécessaire :

- `0013_seed_leagues.sql` (compétitions API-Football)
- `0014_seed_clubs.sql` (clubs principaux)
- `0015_seed_badges.sql` (badges achievable)
- `0016_seed_stand_slots.sql` (slots stands)
- `0017_seed_feature_flags.sql` (flags par défaut)
- `0019_seed_chat_rooms.sql` (27 rooms permanents)
- `0026_seed_engagement.sql`

Ces fichiers sont **automatiquement appliqués** dans la séquence des migrations donc rien à faire — juste `supabase db push`.

### 1.4 Edge Functions deployment

```bash
# Une seule commande pour les 21 EFs
supabase functions deploy

# Ou par fonction si besoin
supabase functions deploy submit-prediction
supabase functions deploy settle-predictions
# ...
```

Les **21 Edge Functions** à déployer :

| EF                       | verify_jwt | Trigger       | Notes                            |
| ------------------------ | ---------- | ------------- | -------------------------------- |
| `submit-prediction`      | true       | Client        | Atomic coin debit + UNIQUE guard |
| `settle-predictions`     | true       | Cron / admin  | Settle finished matches          |
| `wheel-engine`           | true       | Client        | Server-computed prize            |
| `shootout-engine`        | true       | Client        | Server-computed outcome          |
| `scratch-card-engine`    | true       | Client        | Server-computed tier             |
| `verify-receipt`         | true       | Client        | IAP validation Apple/Google      |
| `create-match-room`      | true       | Cron          | 24h before kickoff               |
| `archive-match-room`     | true       | Cron          | After match ends                 |
| `match-goal-broadcast`   | true       | Cron / sync   | Broadcast goal events            |
| `moderate-message`       | true       | Trigger       | AI content moderation            |
| `coin-drop-broadcast`    | true       | Admin         | Coin drop announce               |
| `award-reaction-boost`   | true       | Client        | Boost reward credit              |
| `compute-rival-alerts`   | true       | Cron          | Rival activity alerts            |
| `expire-follow-tiers`    | true       | Cron          | Daily premium expiry             |
| `totw-cron`              | true       | Cron          | Sun 23:00 + Thu 00:00 UTC        |
| `sync-fixtures`          | true       | Cron daily    | API-Football fixtures sync       |
| `sync-live-scores`       | true       | Cron 1min     | Live scores during matches       |
| `send-push-notification` | true       | EF chain      | FCM/APNs delivery                |
| `ia-analyst`             | true       | Client / cron | Mistral AI commentary            |
| `stripe-webhook`         | **false**  | Stripe        | Signature-based auth             |

### 1.5 Edge Function secrets (env vars)

Configurer via le dashboard Supabase ou CLI :

```bash
supabase secrets set \
  APPLE_PRIVATE_KEY_P8="-----BEGIN PRIVATE KEY-----..." \
  APPLE_ISSUER_ID="xxxxx" \
  APPLE_KEY_ID="xxxxx" \
  APPLE_BUNDLE_ID="app.rivala.mobile" \
  APPLE_STORE_ENV="production" \
  GOOGLE_SERVICE_ACCOUNT_JSON='{"type":"service_account",...}' \
  GOOGLE_PACKAGE_NAME="app.rivala" \
  API_FOOTBALL_KEY="xxxxx" \
  FCM_SERVER_KEY="xxxxx" \
  MISTRAL_API_KEY="xxxxx" \
  STRIPE_SECRET_KEY="sk_live_xxxxx" \
  STRIPE_WEBHOOK_SECRET="whsec_xxxxx"
```

### 1.6 Cron jobs (Supabase Scheduler)

À configurer via le dashboard Supabase → Database → Scheduler (pg_cron) :

| Job                      | Schedule (UTC) | Function                                          |
| ------------------------ | -------------- | ------------------------------------------------- |
| `settle-predictions`     | `*/5 * * * *`  | EF `settle-predictions`                           |
| `sync-fixtures`          | `0 6 * * *`    | EF `sync-fixtures`                                |
| `sync-live-scores`       | `*/1 * * * *`  | EF `sync-live-scores` (active only on match days) |
| `create-match-rooms`     | `0 */1 * * *`  | EF `create-match-room` for matches kickoff < 24h  |
| `archive-match-rooms`    | `0 */1 * * *`  | EF `archive-match-room` for matches finished > 6h |
| `expire-follow-tiers`    | `0 0 * * *`    | Daily at midnight                                 |
| `totw-nominate`          | `0 23 * * 0`   | **Sunday 23:00** — nominate top 5                 |
| `totw-close`             | `0 0 * * 4`    | **Thursday 00:00** — announce winner              |
| `compute-rival-alerts`   | `0 */6 * * *`  | Every 6h                                          |
| `select-underdog-of-day` | `0 5 * * *`    | Daily at 5am UTC                                  |

### 1.7 Storage buckets

Créer manuellement dans Supabase Studio → Storage :

| Bucket              | Public | Use case                        |
| ------------------- | ------ | ------------------------------- |
| `avatars`           | Public | User avatars (uploaded via app) |
| `tipster-assets`    | Public | Stand creative images           |
| `match-share-cards` | Public | TipsterStatCard PNGs            |

Policies RLS pour upload :

```sql
-- avatars : user can upload own
CREATE POLICY "avatars_insert_self" ON storage.objects FOR INSERT
  TO authenticated WITH CHECK (
    bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]
  );
```

---

## 2. WEB COMPANION — Vercel deployment

### 2.1 Préparation

**Coût** : $0 (Hobby plan suffit pour M1, ~100GB bandwidth/mois).

1. Aller sur https://vercel.com → Import Git Repository
2. Sélectionner `rivala-main` repo
3. **Root Directory** : `web/`
4. Framework : Next.js (auto-détecté)
5. Build command : `npm run build`
6. Output directory : `.next`

### 2.2 Env vars Vercel

Aller dans le projet Vercel → Settings → Environment Variables :

```
NEXT_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJxxxxx
NEXT_PUBLIC_APP_URL=https://rivala.app
STRIPE_SECRET_KEY=sk_live_xxxxx (pour /boost si live)
STRIPE_WEBHOOK_SECRET=whsec_xxxxx
NEXT_PUBLIC_POSTHOG_KEY=phc_xxxxx (optionnel)
```

### 2.3 Domaine custom rivala.app

1. Vercel → Domains → Add `rivala.app` + `www.rivala.app`
2. Cloudflare DNS :
   - `A` record `@` → 76.76.21.21 (Vercel IP)
   - `CNAME` `www` → `cname.vercel-dns.com`
3. SSL auto (Let's Encrypt via Vercel)

### 2.4 Build verification

```bash
cd web
npm install
npm run build
# Doit produire 11 routes avec 0 errors
```

Routes attendues à build :

- `/` (landing)
- `/boost`, `/privacy`, `/terms`, `/support`
- `/tipsters/[username]`
- `/match/[id]` (NEW)
- `/leaderboard` (NEW)
- `/u/[username]` (NEW)
- `/install` (NEW)
- `/totw/[year]/[week]` (NEW)
- `/derby/[slug]` (NEW)
- `/sitemap.xml` (auto)

---

## 3. APP STORES — iOS & Android

### 3.1 Apple App Store

**Pré-requis** : HUMAN-A (Apple Developer Program $99/an enrolled).

1. **App Store Connect** → Apps → New App
   - Bundle ID : `app.rivala.mobile`
   - Primary language : French
   - SKU : `rivala-mobile-001`

2. **IAP Products** (créer 7 SKUs) :
   - `rivala_starter` (Consumable, $0.99)
   - `rivala_explorer` (Consumable, $2.99)
   - `rivala_rival` (Consumable, $5.99)
   - `rivala_elite` (Consumable, $9.99)
   - `rivala_icon` (Consumable, $19.99)
   - `rivala_premium_monthly` (Auto-renewable, $4.99/mo)
   - `rivala_premium_yearly` (Auto-renewable, $39.99/an)

3. **Submission build** :

   ```bash
   cd app
   flutter build ipa --release \
     --dart-define=SUPABASE_URL=https://xxxxx.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=eyJxxxxx \
     --dart-define=APP_ENV=production \
     --dart-define=SENTRY_DSN=https://xxxxx@sentry.io/xxxxx
   # IPA dans build/ios/ipa/
   ```

4. **Upload** via Transporter app (Apple) ou `xcrun altool`.

5. **TestFlight** : 30 testeurs internes recommandés (1 semaine soak avant submission publique).

### 3.2 Google Play

**Pré-requis** : HUMAN-B (Google Play Console $25 enrolled).

1. **Play Console** → All apps → Create app
   - App name : Rivala
   - Default language : French
   - App or game : App
   - Free or paid : Free
   - Package name : `app.rivala`

2. **IAP Products** (mêmes 7 SKUs que Apple)

3. **Signing key** :
   - Generate keystore : `keytool -genkey -v -keystore ~/rivala-release.keystore -alias rivala -keyalg RSA -keysize 2048 -validity 10000`
   - **SAUVEGARDER** ce keystore dans 3 endroits différents (perte = perte d'app)
   - Configurer `app/android/keystore.properties` :
     ```
     storePassword=xxxxx
     keyPassword=xxxxx
     keyAlias=rivala
     storeFile=/path/to/rivala-release.keystore
     ```

4. **Submission build** :

   ```bash
   cd app
   flutter build appbundle --release \
     --dart-define=SUPABASE_URL=https://xxxxx.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=eyJxxxxx \
     --dart-define=APP_ENV=production
   # AAB dans build/app/outputs/bundle/release/app-release.aab
   ```

5. **Internal Testing track** : 30 testeurs (~1 semaine).

### 3.3 Firebase / FCM (push notifications prod)

1. https://console.firebase.google.com → Add project "Rivala"
2. Add iOS app : bundle ID `app.rivala.mobile`
   - Télécharger `GoogleService-Info.plist` → `app/ios/Runner/`
3. Add Android app : package `app.rivala`
   - Télécharger `google-services.json` → `app/android/app/`
4. Server Key (Cloud Messaging legacy) → ajouter dans Supabase secrets :
   ```bash
   supabase secrets set FCM_SERVER_KEY="xxxxx"
   ```

---

## 4. MONITORING & OBSERVABILITY

### 4.1 Sentry (crash reporting)

1. https://sentry.io/signup → créer org "Rivala"
2. Créer 2 projets : `rivala-flutter` + `rivala-web`
3. Copier les DSN
4. Configurer dans Flutter (dart-define `SENTRY_DSN`) et Next.js (env var `SENTRY_DSN`)

### 4.2 Analytics

- **PostHog** (déjà intégré côté web via `posthog-js`) : créer projet, ajouter `NEXT_PUBLIC_POSTHOG_KEY`
- **Supabase Analytics** : intégré, déjà fonctionnel via la table `analytics_events` (103 events typed)

### 4.3 Health checks

À monitorer post-launch :

- Supabase DB : Studio → Database → Query Performance
- Edge Functions : Studio → Edge Functions → Logs (failures, latency)
- Vercel : Web Analytics + Speed Insights
- Sentry : crash rate < 1% target

---

## 5. CHECKLIST PRÉ-LAUNCH (à cocher dans l'ordre)

### Semaine -4

- [ ] HUMAN-A Apple Developer enrollment ($99)
- [ ] HUMAN-B Google Play Console enrollment ($25)
- [ ] HUMAN-E Domain rivala.app sur Cloudflare
- [ ] HUMAN-CARD Carte Wise/Revolut alimentée
- [ ] HUMAN-O Telegram @RivalaVerifyBot créé

### Semaine -3

- [ ] HUMAN-C Supabase Pro EU activé
- [ ] HUMAN-D API-Football Pro key
- [ ] HUMAN-J Firebase project + FCM
- [ ] HUMAN-K Sentry projets créés (Flutter + Web)
- [ ] `supabase db push` exécuté en prod
- [ ] `supabase functions deploy` exécuté
- [ ] Cron jobs configurés (10 schedules)
- [ ] Storage buckets créés

### Semaine -2

- [ ] HUMAN-H Apple IAP products (7 SKUs)
- [ ] HUMAN-I Google IAP products (7 SKUs)
- [ ] HUMAN-N Privacy Policy + Terms publiés sur rivala.app
- [ ] HUMAN-L QA Arabic native speaker (Fiverr ~$40)
- [ ] HUMAN-M Screenshots produites (4 devices × 3 langues × 8 surfaces = 96 PNG)
- [ ] Vercel deploy production avec env vars
- [ ] Domain rivala.app DNS pointed à Vercel

### Semaine -1

- [ ] Android keystore généré + 3 backups
- [ ] iOS provisioning profiles
- [ ] Build IPA production + upload TestFlight
- [ ] Build AAB production + upload Play Internal Track
- [ ] 30 testeurs invited
- [ ] Smoke test 5 min sur device réel iPhone + Android

### Launch (13 juin 2026)

- [ ] Submit pour review Apple (24-48h)
- [ ] Submit pour review Google (1-3 jours)
- [ ] Publier officiellement
- [ ] Annoncer sur X / Telegram / WhatsApp

### Post-launch J+14

- [ ] HUMAN-AD AdMob compte + ad units (v1.1)
- [ ] HUMAN-F Twilio WhatsApp Business (verification tipster)
- [ ] HUMAN-G Stripe Atlas LLC (web payments)

---

## 6. SECRETS À GÉNÉRER / RÉCUPÉRER

| Service                   | Secret                           | Où le mettre              |
| ------------------------- | -------------------------------- | ------------------------- |
| Apple ASS API             | P8 private key + issuer + key id | Supabase secrets          |
| Google Play Developer API | Service account JSON             | Supabase secrets          |
| API-Football              | API key                          | Supabase secrets          |
| Firebase                  | Server key (FCM legacy)          | Supabase secrets          |
| Mistral                   | API key                          | Supabase secrets          |
| Stripe                    | Live secret + webhook secret     | Vercel + Supabase         |
| Sentry                    | DSN Flutter + DSN Web            | dart-defines + Vercel env |
| PostHog                   | Project key                      | Vercel env                |
| Supabase                  | URL + anon key + service role    | Vercel env + dart-defines |

**Stockage recommandé** : 1Password ou Bitwarden vault avec accès partagé équipe.

---

## 7. ROLLBACK PLAN

### Si une migration échoue en prod

```bash
# Reverse migration manuel via SQL
# JAMAIS DROP TABLE en prod sans backup
```

### Si une EF a un bug

```bash
# Re-deploy version précédente
git checkout <previous-commit> -- supabase/functions/<name>/
supabase functions deploy <name>
git checkout HEAD -- supabase/functions/<name>/  # restore
```

### Si l'app crash en prod

- Sentry alerts → identifier le commit fautif
- Push hotfix branche → review → deploy via stores (24-48h)
- Feature flag pour disable la feature défaillante :
  ```sql
  UPDATE feature_flags SET value = 'false' WHERE key = 'feature_name';
  ```

---

## 8. COMMANDES DE VÉRIFICATION POST-DEPLOY

```bash
# Vérif DB migrations
supabase db lint
supabase db diff  # doit être vide si tout est sync

# Vérif EFs déployées
supabase functions list

# Vérif Vercel deploy
curl https://rivala.app  # doit retourner HTML
curl https://rivala.app/sitemap.xml  # doit retourner XML
curl https://rivala.app/api/health  # si endpoint health créé

# Vérif Flutter app version
flutter --version  # 3.41.0 pinned in CI
```

---

## 9. CONTACTS D'URGENCE

- **Apple Developer support** : https://developer.apple.com/contact
- **Google Play support** : https://support.google.com/googleplay/android-developer
- **Supabase support** : support@supabase.io (24h SLA Pro)
- **Vercel support** : help@vercel.com (Hobby = community ; Pro = 24h SLA)

---

_Document généré 2026-05-15 · Commit `45a213a` · Pour Anouar uniquement._
_"Le code est prêt. Suis ce runbook ligne par ligne."_
