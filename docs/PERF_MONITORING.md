# Rivala — Perf Monitoring Runbook

Generated 2026-05-16 — D5.044 / D5.043 / D5.046 / D5.025.

This runbook documents the dashboards, queries, and alerts needed to
maintain the v15 performance budgets in production. Pair it with
`DEPLOYMENT_RUNBOOK.md` (which covers the launch-day deploy path) and
`RIVALA_V15_MASTER_AUDIT.md` D5 column (which lists targets).

## Targets at a glance

| Metric                 | Budget  | Source                               |
| ---------------------- | ------- | ------------------------------------ |
| Cold start (iPhone 12) | <2 s    | Firebase Performance / Sentry        |
| Warm start             | <500 ms | Firebase Performance                 |
| TTI                    | <3 s    | Sentry transactions                  |
| Frames idle scroll     | <8.3 ms | Flutter DevTools / Sentry            |
| UI thread avg          | <4 ms   | Flutter DevTools                     |
| Raster thread avg      | <4 ms   | Flutter DevTools                     |
| Memory baseline        | <150 MB | Xcode Instruments / Android Profiler |
| Memory peak (games)    | <350 MB | Xcode Instruments / Android Profiler |
| Network bytes / 5min   | <5 MB   | Network proxy capture                |
| EF cold start p95      | <100 ms | Supabase Edge logs                   |
| DB query p95           | <100 ms | Supabase Postgres logs               |
| Battery 10min          | <5%/h   | iOS Energy Log                       |

## Sentry (D5.025)

Init in `app/lib/main.dart` is gated by `--dart-define=SENTRY_DSN=...`.
Production builds wire `tracesSampleRate: 0.2` (20% sampled). Add
custom transactions for hot paths:

```dart
final tx = Sentry.startTransaction('predict.lock', 'op', bindToScope: true);
try {
  await _submit();
} finally {
  await tx.finish();
}
```

Dashboards to maintain in Sentry:

- **Releases** — gate any deploy with crash-free rate ≥ 99.5%.
- **Performance** — track p95 TTI per route on `home`, `match`, `predict`.
- **Issues** — auto-assign Andouar for `*ProfileScreen*` and `*StoreScreen*`.

## Supabase Postgres slow queries (D5.044)

Run weekly to find p95 outliers above the 100ms budget:

```sql
SELECT
  substring(query, 1, 80)              AS query_head,
  round(mean_exec_time::numeric, 2)    AS mean_ms,
  round(percentile_cont(0.95) within group (order by total_exec_time/calls)::numeric, 2)
                                        AS p95_ms,
  calls,
  rows
FROM pg_stat_statements
WHERE mean_exec_time > 50
ORDER BY mean_exec_time DESC
LIMIT 25;
```

Reset `pg_stat_statements` after each release with
`SELECT pg_stat_statements_reset();` to avoid pre-launch noise.

## Edge Functions cold start (D5.043)

Supabase Edge Functions cold start when the runtime hasn't seen
traffic for ~30 seconds. Three mitigations:

1. **Keep-warm cron** — schedule a 1-minute pinger for hot EFs:
   - `submit-prediction` (every 90 s in match windows)
   - `coin-drop-broadcast` (every 60 s during live matches)
   - `match-goal-broadcast` (every 60 s during live matches)

   Run via `pg_cron`:

   ```sql
   SELECT cron.schedule(
     'keep-warm-submit-prediction',
     '*/2 * * * *',
     $$ SELECT net.http_post(
          url := 'https://YOUR_REF.functions.supabase.co/_keep-warm',
          headers := jsonb_build_object('x-warm-target', 'submit-prediction')
        ); $$
   );
   ```

2. **Edge logs filter** — Supabase dashboard → Edge Functions →
   Filter by `boot_time > 100ms`. Investigate any sustained
   regressions over a 7-day window.

3. **Bundle size** — every 5 KB on the EF bundle adds ~1 ms to
   cold start. Avoid pulling heavy libs (lodash, axios) — use
   the runtime built-in fetch and Deno std.

## Battery profile (D5.027)

iOS profiling:

1. Xcode → Window → Devices and Simulators → connect iPhone.
2. Open **Instruments** → **Energy Log**.
3. Run a 10-min scripted session: cold start → home scroll 2 min →
   match detail with live ticker 3 min → wheel mission 1 min →
   chat room 4 min.
4. Total energy impact must stay <5%/hour. Hot paths to inspect:
   - GPS unused (we don't request location).
   - Display always-on shouldn't exceed 30% slice.
   - Network 4G/5G activity should drop to background when idle >30s.

Android profiling:

1. Android Studio → Profiler → Energy timeline.
2. Same scripted session.
3. Watch for `WakeLock` held >30 s outside live-match windows.

## Frame timing alerts

Sentry transactions tagged `frame.slow_count` >5 in a 10-min window
fire a warning to `#rivala-perf` Discord. Set the alert from the
Sentry **Issues** UI → New Alert → Conditions → `frame.slow_count` →
threshold 5 / 10 minutes.

## Image cache pressure

`PaintingBinding.instance.imageCache.maximumSizeBytes = 100 MB`
configured in `main.dart` (S77.1). If we ever observe `liveImageCount

> 200`in DevTools Memory view, drop the cap to 50 MB and audit the
hottest screens with`cached_network_image`+`memCacheWidth/Height`
> already shipped (D1.045+046).
