# Rivala — Impeller Validation Runbook (D5.001)

Generated 2026-05-16. Operational runbook for verifying that Impeller
(the new Flutter renderer) is enabled + healthy on iOS + Android API
29+ before each release.

## Why Impeller?

Skia's CPU shader compilation caused jank spikes on first-render of
each new shader. Impeller pre-compiles all shaders at build time and
runs entirely on the GPU (Metal on iOS, Vulkan on Android), giving
predictable frame timing.

Status:

- iOS — Impeller is the default since Flutter 3.16.
- Android — Vulkan-backed Impeller default since Flutter 3.22.

## Validation procedure

### iOS

1. Connect device + run release build:
   ```bash
   flutter run --release --device-id <id>
   ```
2. Open Console.app, filter by app bundle id.
3. On first launch you should see:
   ```
   [VERBOSE-2:FlutterDarwinContextMetalImpeller.mm:N] Using the Impeller rendering backend.
   ```
   If you see `Using the Skia rendering backend` instead, the build
   regressed. Add `<key>FLTEnableImpeller</key><true/>` to
   `app/ios/Runner/Info.plist` to force Impeller.
4. Profile with Xcode Instruments → Metal System Trace → 60s of
   scroll on home + match detail. GPU frames must complete < 8 ms.

### Android API 29+

1. Connect device + run release build:
   ```bash
   flutter run --release --device-id <id>
   ```
2. Tail logcat:
   ```bash
   adb logcat -s flutter:V
   ```
3. Look for:
   ```
   I/flutter: Using the Vulkan rendering backend.
   ```
   On Android API < 29 (Vulkan unavailable) the runtime falls back
   to OpenGL ES + Skia — that's expected.
4. Profile with Android Studio → Profiler → Graphics. GPU frame time
   < 8 ms target.

## Known regressions to watch

- **Custom shaders** (`flutter_shaders` package): Impeller is more
  strict about uniform binding. Test the wheel + scratch overlays
  specifically — they use shader fragments.
- **PlatformView** (Maps, AdMob banner): renders into a separate
  surface that Impeller cannot composite efficiently. We currently
  have **zero** PlatformViews in Rivala, keep it that way.
- **BackdropFilter blur sigma > 30**: hits the Impeller fast-path
  ceiling. RivalaGlass primitives cap at 24 (modal) so we are safe.

## Pre-release gate

Add to `docs/PRE_LAUNCH_QA.md` section E (Performance):

- [ ] E.5 Impeller log line confirmed on iPhone 12 + Pixel 6 release builds.
- [ ] E.6 GPU frame p95 < 8 ms across home scroll + match detail + wheel mission.

## Rollback

If Impeller introduces a P0 regression on a real device after release,
disable per-platform via:

iOS — `app/ios/Runner/Info.plist`:

```xml
<key>FLTEnableImpeller</key>
<false/>
```

Android — `app/android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="io.flutter.embedding.android.EnableImpeller"
    android:value="false" />
```

Both are guarded by Flutter framework — no app code changes needed.
Ship the rollback as a hotfix patch release, not as a config flag at
runtime.

## References

- https://docs.flutter.dev/perf/impeller
- Apple Metal Best Practices Guide
- Android Vulkan profiling docs
