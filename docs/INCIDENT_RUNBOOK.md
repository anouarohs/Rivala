# Rivala — Incident Response Runbook (D10.020 / D10.037)

Generated 2026-05-16. Solo-founder runbook — Anouar is on-call 24/7
for the launch window. Backup contact field is to be defined.

## Severity matrix

| Sev | Definition                                         | Response time |
| --- | -------------------------------------------------- | ------------- |
| P0  | App down, > 50% users affected, or revenue blocked | Immediate     |
| P1  | Key feature broken (login, IAP, push)              | < 1 hour      |
| P2  | Minor feature broken                               | < 24 hours    |
| P3  | Cosmetic / minor regression                        | Next sprint   |

## P0 playbook

### 1. Acknowledge

- Open Sentry dashboard, assign top issue to self.
- Update https://status.rivala.app (StatusGator integration).
- Time-stamp the start of the incident in Notion `incidents` DB.

### 2. Investigate

| Source                           | Question                   |
| -------------------------------- | -------------------------- |
| Sentry → top issues last hour    | What's spiking?            |
| Supabase logs → Errors filter    | Which EF / RPC is failing? |
| Supabase dashboard → Connections | Pool exhausted?            |
| Supabase dashboard → Query times | Slow queries?              |
| Apple Server-to-Server logs      | IAP webhooks healthy?      |

### 3. Mitigate

| Symptom                       | Mitigation                                                                                           |
| ----------------------------- | ---------------------------------------------------------------------------------------------------- |
| Catastrophic widespread bug   | `UPDATE app_config SET value='true' WHERE key='maintenance_mode'`                                    |
| Bad release just shipped      | App Store: phased release abort; Google Play: halt staged rollout; Web: revert                       |
| DB write corruption suspected | Pause writes via RLS deny-all on the offending table                                                 |
| EF runaway loop               | `supabase functions deploy <name> --import-map none` (force redeploy with empty handler temporarily) |
| Auth pile-up                  | `DELETE FROM auth.refresh_tokens` (forces re-auth all sessions)                                      |
| Pool exhausted                | Upgrade Supabase plan immediately + raise pool size                                                  |

### 4. Communicate

- Status page update (banner: "We're investigating an issue with X").
- Tweet from @rivala_app account (template in `social_media_templates.md`).
- Email premium subscribers via SendGrid template `incident_alert`.
- Discord #announcements pinned message.

### 5. Resolve + post-mortem

- Status page → resolved + brief root-cause summary.
- Notion incident DB row → close with timeline + root cause + 3 action items.
- Post-mortem document within 48h published to all stakeholders.

## P1 playbook (condensed)

1. Acknowledge within 1h.
2. Triage like P0 (Sentry + Supabase logs).
3. Mitigation usually = revert + redeploy.
4. Notify via Discord #announcements only (no status page banner needed
   unless > 10% of users affected).
5. Post-mortem within 1 week.

## Useful commands cheat-sheet

```bash
# Sentry: list unresolved last hour
sentry-cli issues list --status unresolved --age=1h --org rivala

# Supabase: tail Edge Function logs
supabase functions logs <name> --project-ref <ref>

# Supabase: pause an EF (deploy empty handler then redeploy real one)
supabase functions deploy <name> --no-verify-jwt --import-map none

# Postgres: kill long-running queries
SELECT pg_terminate_backend(pid)
  FROM pg_stat_activity
  WHERE state = 'active'
    AND query_start < now() - interval '30 seconds'
    AND query NOT LIKE 'autovacuum%';

# Force sign-out all users (rare, use with caution)
UPDATE auth.users SET banned_until = now() + interval '1 hour';

# Clear all sessions (forces re-auth)
DELETE FROM auth.refresh_tokens;
```

## Rollback decision tree

```
   ┌──────────────────────┐
   │ Bad release symptom  │
   └──────────┬───────────┘
              │
              ▼
   ┌──────────────────────┐
   │ Crash rate > 2% ?    │── Yes ──► Halt phased release immediately
   └──────────┬───────────┘
              │ No
              ▼
   ┌──────────────────────┐
   │ IAP success < 90% ?  │── Yes ──► Investigate verify-receipt EF
   └──────────┬───────────┘
              │ No
              ▼
   ┌──────────────────────┐
   │ DB query p95 > 500ms │── Yes ──► Suspect missing index, run EXPLAIN
   └──────────┬───────────┘
              │ No
              ▼
   ┌──────────────────────┐
   │ Continue rollout     │
   └──────────────────────┘
```

## Contacts

| Role             | Name            | Channel                      |
| ---------------- | --------------- | ---------------------------- |
| Primary on-call  | Anouar Ohsain   | +212 ... / anouar@rivala.app |
| Backup           | _to be defined_ | _to be defined_              |
| Supabase support |                 | support@supabase.io          |
| Apple Developer  |                 | developer.apple.com/contact  |
| Stripe support   |                 | dashboard.stripe.com/help    |
| Sentry support   |                 | sentry.io/support            |

## Chaos drill

Run quarterly:

1. Deploy an empty handler to `submit-prediction` (simulating EF outage).
2. Time how long until Sentry alert fires + status page is updated.
3. Time how long until mitigation completes.
4. Document gap → improve runbook.

Last drill: <YYYY-MM-DD> — TBD.
