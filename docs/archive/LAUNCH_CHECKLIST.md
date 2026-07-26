# Launch Checklist

Last audit: 2026-04-23
Current status: not launch-ready. Local Android debug build, Flutter analyze, and Flutter tests pass; production IAP, release signing, secrets, Edge deploy, and cron proof remain blockers.

## Pre-Launch (Hard Blockers)

### Legal & Compliance

- [x] Privacy Policy published (rivala.app/privacy)
- [x] Terms of Service published (rivala.app/terms)
- [x] Age gate 18+ implemented
- [ ] GDPR compliance verified (EU users)
- [ ] No gambling vocabulary in UI
- [ ] Zero cash-out policy enforced
- [ ] IAP products approved (Apple + Google)

### Domains & Infrastructure

- [ ] rivala.app registered and configured
- [ ] rivala.co registered (redirect to .app)
- [ ] rivala.ma registered (MENA market)
- [ ] rivala.fr registered (France market)
- [ ] SSL certificates active
- [ ] DNS configured (Vercel + Supabase)
- [ ] CDN configured for assets

### Accounts & Services

- [ ] Apple Developer enrolled ($99/year)
- [ ] Google Play Console enrolled ($25 one-time)
- [ ] Supabase Pro activated ($25/mo)
- [ ] API-Football Pro activated ($19/mo)
- [ ] Stripe live keys configured
- [ ] Stripe Connect Express setup
- [ ] FCM project created (production)
- [ ] Sentry project created
- [ ] PostHog project created

### App Store Preparation

#### iOS

- [ ] App Store Connect app created
- [ ] Bundle ID registered (app.rivala.mobile)
- [ ] Provisioning profiles generated
- [ ] Push notification certificate
- [ ] IAP products created and approved
- [x] App icon (1024x1024)
- [ ] Screenshots (all required sizes)
- [ ] App preview video (optional)
- [ ] App Store description (FR/AR/EN)
- [ ] Keywords optimized
- [ ] Age rating: 17+ (gambling themes)
- [ ] Privacy nutrition label filled

#### Android

- [ ] Google Play Console app created
- [ ] Package name: app.rivala.mobile
- [ ] Signing key generated and secured
- [ ] IAP products created and approved
- [x] App icon (512x512)
- [ ] Feature graphic (1024x500)
- [ ] Screenshots (all required sizes)
- [ ] Store listing (FR/AR/EN)
- [ ] Content rating: PEGI 18
- [ ] Privacy policy URL
- [ ] Data safety form completed

### Database & Backend

- [ ] All migrations applied to prod
- [ ] RLS policies verified on all tables
- [ ] Seed data loaded (leagues, badges)
- [ ] Edge Functions deployed
- [ ] Cron jobs configured
- [ ] Backups enabled (PITR 7 days)
- [ ] Database indexes optimized
- [ ] Connection pooling configured

### Security

- [ ] All secrets in Supabase Vault
- [ ] No secrets in repo (verified)
- [ ] Stripe webhook signature verified
- [ ] IAP receipt validation server-side
- [ ] Rate limiting configured
- [ ] CORS configured correctly
- [ ] API keys rotated from dev
- [ ] Service role key secured

Audit note 2026-04-23: sensitive Edge Functions now require JWT plus founder/admin or service-role authorization in code/config. This is a local repo hardening pass, not proof that production secrets, cron callers, or deployed function settings are correct.

### Monitoring & Observability

- [ ] Sentry error tracking active
- [ ] PostHog analytics active
- [ ] Edge Function healthcheck cron
- [ ] Uptime monitoring (UptimeRobot or similar)
- [ ] Slack/Discord alerts configured
- [ ] Admin dashboard accessible

### Content & Community

- [ ] 30 tipsters seed contacted
- [ ] 10+ tipsters onboarded
- [ ] Moderation guidelines published
- [ ] First moderators recruited
- [ ] FAQ page published
- [x] Support page published (rivala.app/support)
- [ ] Support email configured (support@rivala.app)
- [ ] Social media accounts created (Twitter, Instagram, TikTok)

### Testing

- [ ] End-to-end tests passed
- [x] Local Flutter analyze passed
- [x] Local Flutter widget tests passed
- [x] Local Android debug APK build passed
- [ ] Load testing completed (1K concurrent users)
- [ ] Payment flow tested (Stripe + IAP)
- [ ] Push notifications tested
- [ ] Deep links tested
- [ ] Realtime chat tested (100+ concurrent)
- [ ] API-Football sync tested
- [ ] Prediction settlement tested
- [ ] All 3 languages tested (FR/AR/EN)
- [ ] RTL layout tested (Arabic)
- [ ] iOS TestFlight beta completed
- [ ] Android internal testing completed

### Performance

- [ ] Lighthouse score > 90 (web)
- [ ] App size < 50MB (mobile)
- [ ] Cold start < 3s (mobile)
- [ ] API response time < 200ms (p95)
- [ ] Database queries optimized
- [ ] Images optimized and cached
- [ ] Lazy loading implemented

## Launch Day

- [ ] Final smoke test on production
- [ ] Submit iOS app for review
- [ ] Submit Android app for review
- [ ] Deploy web to production (Vercel)
- [ ] Enable Supabase Pro features
- [ ] Activate API-Football Pro
- [ ] Enable Stripe live mode
- [ ] Send push notification to beta users
- [ ] Post on social media
- [ ] Email waitlist
- [ ] Monitor error rates
- [ ] Monitor server load
- [ ] Be ready for hotfixes

## Post-Launch (First 48h)

- [ ] Monitor crash rate (target < 1%)
- [ ] Monitor API-Football quota
- [ ] Monitor Supabase usage
- [ ] Monitor Stripe transactions
- [ ] Respond to user feedback
- [ ] Fix critical bugs immediately
- [ ] Deploy OTA updates if needed (Shorebird)
- [ ] Update docs with learnings

## Week 1

- [ ] Analyze retention (D1, D3, D7)
- [ ] Analyze conversion (free → premium)
- [ ] Analyze tipster marketplace usage
- [ ] Optimize based on data
- [ ] Plan S12 features
- [ ] Recruit more moderators if needed

## Success Metrics (Week 1)

- 1000+ installs
- D1 retention > 40%
- D7 retention > 20%
- 0 critical bugs
- < 1% crash rate
- 10+ active tipsters
- 100+ predictions placed
- 50+ stand bookings

---

**Last Updated**: 2026-04-21  
**Owner**: Solo Founder  
**Status**: RC1 Delivery In Progress
