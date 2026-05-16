# Rivala — Sentry Runbook (D10.006 / D10.007 / D10.008 / D10.020)

Generated 2026-05-16 — pre-launch June 10 2026.

## Access

- Project URL: https://sentry.io/organizations/rivala/projects/
- Primary maintainer: Anouar Ohsain (anouar@rivala.app)
- Backup contact: <to be defined>
- Auth tokens for sentry-cli: managed in 1Password vault `rivala-ops`

## Releases

Every CI build sets:

```bash
SENTRY_RELEASE=rivala@${VERSION}+${BUILD}
SENTRY_DIST=${BUILD_NUMBER}
```

Where `${VERSION}` = pubspec semver and `${BUILD}` = pubspec build number
(e.g. `1.0.0-beta.2+10`). The `appRunner` in `app/lib/main.dart` reads
these from `--dart-define` so client traces / breadcrumbs are tagged.

## iOS — dSYM upload (D10.007)

Symbols upload via Sentry Fastlane plugin (file under `app/ios/fastlane/`):

```ruby
lane :upload_dsyms do
  sentry_upload_dsym(
    auth_token: ENV['SENTRY_AUTH_TOKEN'],
    org_slug: 'rivala',
    project_slug: 'rivala-ios',
    dsym_path: 'build/ios/archive/Runner.xcarchive/dSYMs',
  )
end
```

CI invokes this lane right after the TestFlight upload completes so
Sentry has matching symbols when the build hits real users.

Manual fallback (when CI is offline):

```bash
cd app
flutter build ipa --release
sentry-cli upload-dif \
  --org rivala \
  --project rivala-ios \
  --include-sources \
  build/ios/archive/Runner.xcarchive/dSYMs
```

## Android — symbol upload (D10.007)

Build with obfuscation + split debug info, then upload:

```bash
cd app
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/symbols

sentry-cli upload-dif \
  --org rivala \
  --project rivala-android \
  --include-sources \
  build/symbols
```

CI step `android_symbol_upload` runs this after each Play Console
upload.

## Alerts (D10.006 / D10.008)

Configure these via the Sentry Alerts UI (cannot be checked in to git
since they reference Slack / email destinations). Each alert is named
after its trigger condition:

### Alert 1 — Crash rate > 1% / 30 min

- Type: Metric Alert
- Metric: `sessions.crash_rate`
- Condition: `> 1%` over 30-minute window
- Destinations: email Anouar + Slack `#rivala-incidents`
- Severity: P0

### Alert 2 — New issue detected

- Type: Issue Alert
- Condition: `event.firstSeen` in current release
- Destination: email digest hourly
- Severity: P2

### Alert 3 — Performance regression — home.load

- Type: Metric Alert
- Metric: transaction `home.load` p95 duration
- Condition: `> 50%` increase vs last 7-day baseline
- Destination: email Anouar
- Severity: P1

### Alert 4 — EF submit-prediction p95 > 1s

- Type: Metric Alert
- Metric: transaction `submit-prediction` p95
- Condition: `> 1000ms` sustained 5 min
- Destination: email Anouar + Slack
- Severity: P1

## Common queries

| Goal                           | Sentry query                               |
| ------------------------------ | ------------------------------------------ |
| Top issues last 24h            | `is:unresolved age:-24h sort:freq`         |
| Issues only in current release | `release:rivala@1.0.0-beta.2+10`           |
| Slow EF transactions           | `transaction:submit-prediction p95:>500ms` |
| iOS-only issues                | `os.name:iOS`                              |
| Premium-tier users only        | `user.tags.is_premium:true`                |

## Triage workflow

1. Acknowledge within 15 min (Sentry → assign to self).
2. Tag severity (P0 / P1 / P2 / P3) using the Sentry tags UI.
3. Cross-link to the GitHub issue for any bug requiring code fix.
4. Mark resolved only when the next release ships with the fix
   (Sentry auto-resolves issues that don't recur in newer releases).

## Compliance

- `sendDefaultPii: false` enforced in `main.dart` Sentry init.
- `attachScreenshot: false` — screenshots could leak PII.
- User context limited to anonymous user ID + locale + platform.

## Known gotchas

- Hot reload during `flutter run` triggers spurious "build failed"
  breadcrumbs in debug. Sentry init is gated on `kReleaseMode` so
  this never reaches the dashboard.
- Native iOS crashes before Flutter engine is up surface as "unknown
  thread" — make sure dSYMs cover the entire bundle, not just the
  Flutter framework slice.
