# Rivala — Next Steps

Last updated: 2026-04-21 (post S67)

---

## Current state

The repo is at S67. Two commits landed this session:

- `facf213` — CI on main, applicationId `app.rivala.mobile`, FCM real dispatch, FR predict i18n, autofill hints
- `2fe6565` — OG meta tags, Twitter cards, robots.txt, sitemap

Flutter analyzer: 623 issues (0 errors, ~66 warnings, ~555 infos). No crash-level errors.
Web build: passing. All 5 pages render.

---

## Immediate priorities (S68 — before store submission)

### P0 — Hard blockers

| #   | Item                                                                  | File / location                                            |
| --- | --------------------------------------------------------------------- | ---------------------------------------------------------- |
| 1   | Supabase Pro activated                                                | ops — no code                                              |
| 2   | API-Football Pro activated                                            | ops — no code                                              |
| 3   | FIREBASE_SERVICE_ACCOUNT + FIREBASE_PROJECT_ID set in Supabase Vault  | ops                                                        |
| 4   | STRIPE_SECRET_KEY live mode set                                       | ops                                                        |
| 5   | App Store Connect app record created                                  | ops                                                        |
| 6   | Google Play Console app record created                                | ops                                                        |
| 7   | iOS provisioning profile + distribution certificate                   | ops                                                        |
| 8   | Android signing key generated and secured                             | ops                                                        |
| 9   | IAP products created in both stores                                   | ops                                                        |
| 10  | `flutter build appbundle --release` succeeds                          | build proof                                                |
| 11  | `flutter build ios --release` succeeds                                | build proof                                                |
| 12  | Screenshots captured (6.7" + 6.5" iPhone, Android)                    | assets                                                     |
| 13  | App icon exported to all required sizes                               | `app/assets/icon/icon_1024.png` → `flutter_launcher_icons` |
| 14  | Age rating 17+ / Simulated Gambling selected in App Store Connect     | ops                                                        |
| 15  | Data safety form completed in Play Console                            | ops                                                        |
| 16  | Privacy Policy URL live at rivala.app/privacy                         | deploy web                                                 |
| 17  | Terms URL live at rivala.app/terms                                    | deploy web                                                 |
| 18  | `submit-prediction` rate limiting (anti-bot)                          | `supabase/functions/submit-prediction/index.ts`            |
| 19  | OTP rate limiting per IP                                              | Supabase Auth settings                                     |
| 20  | Apple Sign In implemented (required if any social auth exists on iOS) | `auth_repository.dart`                                     |

### P1 — High value before launch

| #   | Item                                                                 | Location                                             |
| --- | -------------------------------------------------------------------- | ---------------------------------------------------- |
| 21  | `flutter_launcher_icons` run to generate all icon sizes              | `pubspec.yaml` already configured                    |
| 22  | `profiles.recentForm` populated by `settle-predictions`              | `settle-predictions/index.ts`                        |
| 23  | `ActiveRoomsRow` online count updated after initial load             | `home_screen.dart`                                   |
| 24  | `MissionCard` claim button disabled after claim                      | `missions_screen.dart`                               |
| 25  | Notification bell badge (unread count)                               | `home_screen.dart` `_RivalaAppBar`                   |
| 26  | `TournamentBanner` strings localized (currently hardcoded FR)        | `tournament_banner.dart`                             |
| 27  | `GlobalArenaHud` 24h filter widened (shows 0 when predictions exist) | `supabase_provider.dart` `livePicksCountProvider`    |
| 28  | `send-push-notification` FIREBASE_PROJECT_ID env var documented      | `supabase/functions/send-push-notification/index.ts` |
| 29  | Sentry DSN configured                                                | `main.dart`                                          |
| 30  | TestFlight beta: 20+ testers invited                                 | ops                                                  |

---

## S69 — Post-launch week 1

- Prediction history screen (filterable by league / result / date)
- Badge equip screen (select active badge from inventory)
- Premium membership screen + IAP subscription product
- Deep links from push notifications to specific match
- Google OAuth as alternative auth
- Prediction lock indicator (countdown bar before match kickoff)
- Rivala Protect: confirm 10% cashback surfaced in UI after loss
- WC2026 feature flag rollout (June 1 → June 11 sequence)
- Uptime monitoring (UptimeRobot or similar)
- Load testing (1000 concurrent users on Supabase)
- Sentry user context (user.id + locale + device_model)

---

## S70 — Post-launch month 1

- Wallet view (coin balance + transaction history)
- Post-prediction share card (image with logos + pick + coins)
- Push notification templates (multilingual FR/AR/EN)
- Re-engagement push ("Come back for 50 free coins" after 3 days inactive)
- Coin earn daily cap (anti-inflation)
- Admin web panel (stand approvals + moderation from browser)
- Tournaments hub screen (standings + rewards)
- Press kit (screenshots, logo, description for journalists)
- A/B test coin pack pricing

---

## S71+ — Roadmap

- Head-to-head challenge system between two users
- Private leagues for friend groups
- Copy pick (1-tap to replicate a tipster's pick)
- Seasonal leaderboard reset
- Season Pass WC2026 ($19.99 for full tournament)
- Social graph ("X mutual followers also follow this tipster")
- Custom room creation (private rooms)
- Block user feature
- Two-factor auth (TOTP optional for high-balance accounts)

---

## WC2026 activation sequence

Run in Supabase SQL editor:

**June 1:**

```sql
UPDATE feature_flags SET value = 'true' WHERE key = 'pack_wc_available';
```

**June 8:**

```sql
UPDATE feature_flags SET value = '2' WHERE key = 'xp_multiplier_wc';
```

**June 11:**

```sql
UPDATE feature_flags SET value = 'true' WHERE key = 'wc2026_mode';
UPDATE feature_flags SET value = '2026-07-19T20:00:00Z' WHERE key = 'tournament_end_date';
```

---

## Delivery rule

Do not mark a pass complete unless:

- code is validated (flutter analyze / npm run build)
- docs are synchronized
- changes are committed by logical block
