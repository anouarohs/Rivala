# Rivala — Bootstrap & Local Test Guide

Last updated: 2026-05-09
Repo state: S74.5 stats-live with xG landed (commit `5db5602`). S74.6 closing pass

This file is not a launch announcement. It documents how to clone the
repo and run **all three layers (Flutter / web / Supabase)** locally,
with every migration and Edge Function exercised against your machine.

If anything below disagrees with committed code, the codebase wins.
Update this file in the same pass.

---

## 1. Current state (verified 2026-05-09)

| Metric                                   |                                            Value |
| ---------------------------------------- | -----------------------------------------------: |
| Tracked files                            |                                             ~520 |
| Migrations                               |                         **69** (`0001` → `0069`) |
| Edge Functions (excl. `_shared`)         |                                           **19** |
| Dart files in `app/lib`                  |                                          **189** |
| Widget classes                           |                                          **115** |
| Tests                                    | **172 / 172 passing** (via the Windows junction) |
| i18n parity                              |                   **615 / 615 / 615** (en/fr/ar) |
| `flutter analyze`                        |                                         0 issues |
| `python scripts/copy_audit.py`           |                                            clean |
| `python scripts/copy_audit.py --asometa` |                                            clean |
| Analytics events                         |               **84** typed (Dart + server CHECK) |

CI pins Flutter `3.41.0`. `pubspec.yaml` tolerates Dart SDK
`>=3.4.0 <4.0.0`.

---

## 2. Prerequisites

| Tool                    | Version  | Notes                                                                                                                      |
| ----------------------- | -------- | -------------------------------------------------------------------------------------------------------------------------- |
| Flutter SDK             | 3.41+    | macOS / Linux / Windows. **Windows: junction `C:\RivalaNoSpace` mandatory** for `flutter test` (see RIVALA_CLAUDE.md §1.1) |
| Dart                    | 3.4+     | bundled with Flutter                                                                                                       |
| Node                    | 20+      | for the web companion                                                                                                      |
| npm                     | 10+      | for the web companion                                                                                                      |
| Python                  | 3.10+    | for `scripts/copy_audit.py` and `scripts/validate_local.sh`                                                                |
| Supabase CLI            | 1.150+   | https://supabase.com/docs/guides/cli                                                                                       |
| Docker                  | latest   | required by `supabase start`                                                                                               |
| jq                      | latest   | optional, used by `launch_local.sh`                                                                                        |
| Xcode 15+               | iOS only | for the iPhone simulator + IPA builds                                                                                      |
| Android Studio + SDK 34 | Android  | for the emulator + APK builds                                                                                              |

---

## 3. First-time setup

```bash
git clone https://github.com/anouarohs/Rivala.git
cd Rivala

# 1. Root env vars
cp .env.example .env
# Fill what you need (Supabase will print local keys after `supabase start`).

# 2. Web companion env vars
cp web/.env.local.example web/.env.local
# Fill at minimum NEXT_PUBLIC_SUPABASE_URL + NEXT_PUBLIC_SUPABASE_ANON_KEY.

# 3. Edge Functions secrets (only if you need to test EFs that call
#    third-party APIs locally — Apple/Google IAP, Stripe, FCM, Mistral)
cp supabase/functions/.env.example supabase/functions/.env
# Fill in the ones you need.

# 4. Flutter deps
( cd app && flutter pub get )

# 5. Web deps
( cd web && npm install )
```

---

## 4. Running locally

### 4.1 One-shot launcher (Supabase + Next.js)

```bash
chmod +x scripts/launch_local.sh
./scripts/launch_local.sh                    # Supabase + Next.js
FLUTTER=1 ./scripts/launch_local.sh          # also `flutter run`
```

Endpoints exposed:

| Service                 | URL                                       |
| ----------------------- | ----------------------------------------- |
| Next.js                 | http://localhost:3000                     |
| Supabase API            | http://localhost:54321                    |
| Supabase Studio         | http://localhost:54323                    |
| Postgres                | localhost:54322 (`postgres` / `postgres`) |
| Inbucket (email outbox) | http://localhost:54324                    |

### 4.2 Manual mode

```bash
# Backend
( cd supabase && supabase start )

# Verify migrations
( cd supabase && supabase migration list )

# Edge Functions live (only those you need)
( cd supabase && supabase functions serve match-goal-broadcast --env-file functions/.env )

# Web
( cd web && npm run dev )

# Flutter — pass dart-defines so the app talks to the local Supabase
( cd app && flutter run \
  --dart-define=SUPABASE_URL=http://localhost:54321 \
  --dart-define=SUPABASE_ANON_KEY="<value from supabase status>" )
```

### 4.3 Windows note

Use `scripts/flutter_safe.ps1` for Flutter commands that hit the
`objective_c` native-asset hook (e.g. `flutter test`). It transparently
runs from the `C:\RivalaNoSpace` junction so the path-with-spaces bug
doesn't bite. See `RIVALA_CLAUDE.md` §1.1.

### 4.4 Android Studio (recommended IDE for testing)

Open the project from `C:\RivalaNoSpace\app` (NOT
`C:\Users\<you>\Rivala\app` — the junction-free path avoids the
`objective_c` native-asset hook bug on Windows).

```
1. Open Android Studio Hedgehog (2023.1+) or Iguana (2024.1+)
2. File → Open → C:\RivalaNoSpace\app
3. When prompted: "Trust project" → Yes
4. Wait for Gradle sync (first time: ~3–5 min)
5. Tools → Device Manager → Create Virtual Device
   Recommended: Pixel 6 (API 34, x86_64)
6. Run → Edit Configurations → Flutter
   - Dart entrypoint: lib/main.dart
   - Additional run args:
     --dart-define=SUPABASE_URL=http://10.0.2.2:54321
     --dart-define=SUPABASE_ANON_KEY=<from `supabase status`>
   (Note: 10.0.2.2 is the Android emulator's localhost loopback)
7. Run ▶ — first hot launch ~30 s, subsequent reloads <2 s
```

Common gotchas:

| Symptom                                                      | Cause                                            | Fix                                                                                               |
| ------------------------------------------------------------ | ------------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| `Could not resolve all files for configuration ':classpath'` | Gradle plugin version drift                      | Delete `android/.gradle` and `~/.gradle/caches/`, re-sync                                         |
| `Connection refused` on Supabase                             | Emulator can't reach `localhost:54321`           | Use `10.0.2.2:54321` (Android emulator loopback)                                                  |
| `MissingPluginException` for `firebase_messaging`            | `google-services.json` not in `app/android/app/` | Pull `google-services.json` from Anouar's drive (HUMAN-J blocker) — debug build tolerates absence |
| App crashes on cold start with `No SUPABASE_URL`             | Missing `--dart-define` flags                    | Edit run config (step 6)                                                                          |
| Hot reload doesn't pick up Dart changes                      | Riverpod-generated providers stale               | Press `R` (capital) for full restart, NOT `r`                                                     |

To run unit tests in Android Studio:

```
1. Right-click `app/test/` folder → Run 'tests in test'
2. Or from Terminal: cd C:\RivalaNoSpace\app && flutter test
3. Tests must run from C:\RivalaNoSpace (not the junction-source path)
```

To run iOS-equivalent tests on Mac (when available): same command,
no junction needed.

---

## 5. Running the 4 quality gates

```bash
chmod +x scripts/validate_local.sh
./scripts/validate_local.sh
```

What it runs (LAW-32):

1. `flutter analyze` — must be 0 issues
2. `flutter test` — must be all green (uses `C:\RivalaNoSpace` junction on Windows)
3. `python scripts/copy_audit.py` — i18n parity (615/615/615) + LAW-13 banned-words
4. `python scripts/copy_audit.py --asometa` — character counts on store metadata

Plus a few cross-stack consistency checks (env files exist, migrations ≥ 69, EFs ≥ 19).

---

## 6. What's already in place

- Flutter mobile app in `app/`
- Next.js public web companion in `web/`
- Supabase backend-as-code in `supabase/`
- Shared design tokens in `shared/tokens.json`
- AR / FR / EN localization assets in `app/assets/translations/` (parity 615/615/615)
- Public legal pages: `/`, `/boost`, `/privacy`, `/terms`, `/support`, `/sitemap.xml`
- IAP server-side verification (Apple + Google) via `verify-receipt` EF + `credit_iap_purchase_v1` RPC
- Dopamine layer: pinned chat messages (paid), goal-cam choreography, reaction boosts, streak multipliers, Country War rail, surprise coin drops
- **Tipster economy (S73 closed)**: XP track + 20-level prestige (S73.1), premium follow tiers `notify` / `priority` + 30 % kickback (S73.2), dynamic stand pricing (S73.3), sponsored pick amplification 1h/6h/24h (S73.4), profile pin slots × 3 with quote moderation (S73.5), Tipster of the Week community vote + epic badge (S73.6)
- Privacy manifest `app/ios/Runner/PrivacyInfo.xcprivacy`
- ASO metadata submission-ready in `docs/ASO_METADATA.md`
- **Match-detail polish (S74 closed)**: live ticker bar (S74.1), lineups + formations renderer (S74.2), prediction visualization rail with my-pick overlay (S74.3), embedded chat preview (S74.4), live stats tab with xG (S74.5)
- 172 Dart tests + Python copy-audit gate

---

## 7. What's still blocking launch

| Blocker                                  | Impact                                                                        |
| ---------------------------------------- | ----------------------------------------------------------------------------- |
| `[HUMAN-C]` Supabase Pro EU + staging    | Bloque déploiement migrations 0053-0064 et 8 nouveaux EFs (incl. `totw-cron`) |
| `[HUMAN-H]` App Store Connect IAP × 5    | Bloque sandbox + prod IAP iOS                                                 |
| `[HUMAN-I]` Google Play Billing IAP × 5  | Bloque IAP Android                                                            |
| `[HUMAN-J]` FCM project + serverKey prod | Bloque push prod (incl. TOTW winner notification)                             |
| `[HUMAN-K]` Sentry DSN prod              | Bloque crash S77                                                              |
| `[HUMAN-M]` Screenshots Figma 96 images  | Bloque store listings                                                         |
| `[HUMAN-N]` Privacy Policy + ToS hostés  | Bloque App Privacy panel                                                      |
| `[HUMAN-O]` Apple Tax + Bank             | Bloque IAP revenue                                                            |
| `[HUMAN-Q]` Supabase scheduler cron jobs | Bloque TOTW (Sun 23:00 UTC nominate, Thu 00:00 UTC close)                     |

Full list with all 17 blockers in `RIVALA_CLAUDE.md` §8.

---

## 8. Source of truth order

When documents disagree:

1. Committed code and migrations
2. `RIVALA_CLAUDE.md` (operating guide)
3. `docs/CHANGELOG.md` (Section 21 closing reports per pass)
4. `docs/REPO_MAP.md`
5. Older historical reports

Any file claiming "released", "launch ready", or "production ready"
without fresh validation in the same pass should be treated as stale.

---

## 9. Calendar

- 2026-05-08 — directive v5 received
- 2026-05-09 — S73 closed + S74.1→S74.5 landed (live ticker + lineups + prediction viz + chat preview + DB-backed xG stats). S74.6 closing pass
- 2026-05-10 → 2026-05-22 — S75 Notifications · S76 Onboarding · S77 Perf · S78 Pre-launch QA
- 2026-05-23 → 2026-05-27 — **S79 Marketing & SEO Foundation** (web companion polish, OG images, sitemap depth, App Store / Play Store optimization, share-asset factory) — see `docs/SPRINT_S79_MARKETING_SEO.md`
- 2026-05-28 — store submission deadline
- 2026-06-01 — soft launch
- 2026-06-10 — hard launch (WC2026 kickoff)

---

## Riverpod Codegen Workflow (D6.008)

The project uses `riverpod_generator` for new providers. Legacy manual providers
coexist and will be migrated incrementally.

### Running codegen

```bash
cd app
dart run build_runner build --delete-conflicting-outputs
```

### Adding a new provider (codegen style)

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'my_provider.g.dart';

@riverpod
Stream<int> coinBalance(CoinBalanceRef ref) {
  // ...
}
```

### Migration strategy

- New providers: always use @riverpod annotation
- Existing providers: migrate per-feature when touching the file
- Never mix manual + codegen in the same file
- Run `build_runner` after any @riverpod change
- CI runs codegen as part of the build step
