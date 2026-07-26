# Rivala — War-Room Playbook (Hard Launch — 10 June 2026)

WC2026 kickoff: **14 June 2026 — Maroc vs Brésil**.
Target launch window: **10 June 2026, 11:00 Maroc time**.
Solo founder on point: Anouar.

This document is the minute-by-minute kickoff plan. Print it, pin it
to the wall, check items off in real time.

---

## T-72h — 7 June 2026 (preparation freeze)

- [ ] `flutter test` passes — 172/172 + new test suites.
- [ ] `flutter analyze lib` returns 0 errors.
- [ ] Latest `main` Supabase migrations all applied to staging.
- [ ] Load test 1000 concurrent users via `k6` against staging:
      `scripts/loadtest/k6_realtime.js` (target: 99th p99 < 1s).
- [ ] Stripe webhook smoke test (sandbox real-payment + verify event
      shows up in stripe-webhook EF log).
- [ ] Apple TestFlight phased rollout configured: 1% → 10% → 50% → 100%
      over 7 days.
- [ ] Sentry alerts armed (4 alerts per `SENTRY_RUNBOOK.md`).
- [ ] StatusGator status page operational at status.rivala.app.
- [ ] Push deferred queue cleared (no leftover scheduled pushes).

## T-24h — 9 June 2026

- [ ] `totw-cron` Edge Function executed without error in last 24h.
- [ ] WC2026 first-week match batch synced (verified via
      `select count(*) from matches where kickoff_at between '2026-06-14' and '2026-06-21'`
      ≥ 16).
- [ ] All 23 EFs pinged via health-check curl (cold start < 100ms).
- [ ] Database backup verified (Supabase Pro daily backup → download +
      sanity check restore on local).
- [ ] On-call schedule: Anouar 24/7 + backup contact informed of pager rotation.

## T-1h — Morning of 10 June 2026

- [ ] App Store Connect: confirm release "Available now" (version
      `1.0.0+10` or higher).
- [ ] Apple Search Ads campaign live (keywords: WC2026, pronostic foot,
      etc. per `ASO_LISTINGS.md`).
- [ ] Social media coordinated post (Twitter, Instagram, TikTok)
      scheduled for **11:00 Maroc time**.
- [ ] Press release email blast queued (template in
      `marketing/press_release_2026-06-10.md`).
- [ ] Discord + Telegram channels pinned welcome message live.

## T-Hour to T+72h — Launch day + 3 days

### Every 15 minutes

- [ ] Sentry crash rate (target < 0.5%).
- [ ] Trigger immediate Slack alert if > 1%.

### Every 30 minutes

- [ ] Supabase connection count vs pool size (target < 80%).
- [ ] Edge Function error rate (target < 1%).

### Every hour

- [ ] DAU running counter (Mixpanel / Amplitude live dashboard).
- [ ] Install rate (App Store Connect / Google Play live stats).
- [ ] IAP revenue running counter.
- [ ] Top 5 errors (Sentry).

### Promo push schedule

15 minutes before kickoff of each WC2026 match the user follows:

```
Push title : "Le coup d'envoi est dans 15 minutes !"
Push body  : "{home_team} vs {away_team} démarre dans 15 min.
              Verrouille ton pick maintenant !"
Deeplink   : https://rivala.app/match/{match_id}
```

Send via the existing `send-push-notification` Edge Function.

---

## Rollback triggers

| Trigger                                   | Action                                    |
| ----------------------------------------- | ----------------------------------------- |
| Crash rate > 2% sustained 15 min          | Halt App Store Phased Release.            |
| IAP success rate < 90%                    | Investigate verify-receipt EF logs.       |
| Supabase pool utilization > 95%           | Upgrade plan immediately + raise pool.    |
| DB query p95 > 500ms sustained 5 min      | Suspect missing index, run EXPLAIN.       |
| Auth refresh failure rate > 5%            | Cycle JWT secret + force re-auth.         |
| > 10 negative reviews in App Store / hour | Pause Apple Search Ads, review in social. |

## Live monitoring spreadsheet

Live Google Sheet linked from Notion `launch-day` page:

- Tab 1 — Crash rate (Sentry embedded widget)
- Tab 2 — Supabase metrics (connections, query times, EF errors)
- Tab 3 — IAP revenue (Stripe + Apple SSV stats)
- Tab 4 — DAU + retention (Mixpanel)
- Tab 5 — Issues triage list (top 10 Sentry + GitHub)

URL: <to be filled by Anouar before T-72h>

## Communications cadence

| Time  | Channel             | Audience                |
| ----- | ------------------- | ----------------------- |
| T+0   | Twitter / Instagram | Public                  |
| T+1h  | Email blast         | Mailing list (waitlist) |
| T+6h  | Discord summary     | Community               |
| T+24h | Press release       | Media                   |
| T+72h | Retro post (Notion) | Stakeholders            |

## Post-launch (T+1 week)

- [ ] War-room debrief document: what went well / what broke.
- [ ] Sentry top 20 issues triaged + assigned to v1.0.1 milestone.
- [ ] DAU / retention / revenue snapshot vs target (target: 5000 DAU,
      D1 > 40%, ARPDAU > $0.05).
- [ ] Update RIVALA_V15_MASTER_AUDIT.md with launch outcomes.
