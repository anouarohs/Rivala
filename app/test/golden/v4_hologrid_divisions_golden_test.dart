import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/missions/presentation/screens/missions_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/arena_splash_screen.dart';
import 'package:rivala/features/profile/presentation/screens/divisions_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/load_fonts.dart';
import '../helpers/pump_app.dart';

/// S118 — proof that the Claude Design v4 assets are actually ON SCREEN:
/// `assets/fx/hologrid.svg` (splash + games hub + wheel) and
/// `assets/divisions/v2/blason_*.svg` + `sigil_*.svg` (divisions ladder).
/// A wired-but-invisible asset is wasted work, so these goldens exist to be
/// LOOKED AT, not just to lock pixels.
/// Decodes the splash wordmark into the process-wide [ImageCache]. Returns
/// even on error (a missing asset must fail the golden by LOOKING wrong, not
/// by hanging the suite), and is time-boxed for the same reason.
Future<void> _warmImageCache() async {
  final done = Completer<void>();
  void finish() {
    if (!done.isCompleted) done.complete();
  }

  const AssetImage('assets/branding/wordmark_v18.png')
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener(
          (_, __) => finish(),
          onError: (_, __) => finish(),
        ),
      );
  await done.future.timeout(const Duration(seconds: 5), onTimeout: finish);
}

void main() {
  setUpAll(loadRivalaFonts);

  // Offline stand-in: SupabaseClient's constructor is pure Dart (no I/O),
  // which is enough for screens that only READ providers on first frame.
  // GOTCHA: `new GoTrueClient` starts a periodic auto-refresh Timer, which
  // trips flutter_test's "a Timer is still pending" invariant. That check
  // runs BEFORE addTearDown callbacks, so the client must be disposed at
  // the end of the test BODY, not in a tear-down.
  SupabaseClient fakeClient() => SupabaseClient(
        'http://localhost:54321',
        'test-anon-key',
      );

  testWidgets('divisions ladder — v4 blasons + sigils',
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone 14 @3x
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(
      tester,
      child: const DivisionsScreen(currentDivision: 'ultra'),
    );
    // flutter_svg decodes asynchronously; the aurora never settles.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));

    await expectLater(
      find.byType(DivisionsScreen),
      matchesGoldenFile('goldens/screen_divisions_v4.png'),
    );
  });

  testWidgets('splash — hologrid floor', skip: !Platform.isWindows,
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // S118 — the splash paints `wordmark_v18.png`, a RASTER, and image
    // decoding is real async work that a fake-async `pump()` never lets
    // finish: the golden captured whichever frame won the race. Decode it
    // into the GLOBAL image cache first, so the widget resolves it
    // synchronously on its first build.
    // GOTCHA: do NOT use `precacheImage(..., tester.element(...))` inside
    // `runAsync` — resolving an element while the fake clock is suspended
    // deadlocks the run (observed: the test hung for 7+ minutes). Resolving
    // the provider directly needs no BuildContext and cannot deadlock.
    await tester.runAsync(() => _warmImageCache());

    final client = fakeClient();
    await pumpApp(
      tester,
      child: const ArenaSplashScreen(),
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    // Bounded pumps: the splash progress bar + energy fade are timed, and
    // `_checkGate` only fires after 2.8s (we never get there).
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 600));

    await expectLater(
      find.byType(ArenaSplashScreen),
      matchesGoldenFile('goldens/screen_splash_hologrid.png'),
    );
    await client.dispose();
  });

  testWidgets('games hub — hologrid floor', skip: !Platform.isWindows,
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = fakeClient();
    await pumpApp(
      tester,
      child: const MissionsScreen(),
      overrides: [supabaseClientProvider.overrideWithValue(client)],
    );
    // Shimmer skeletons loop forever → bounded pumps, never pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MissionsScreen),
      matchesGoldenFile('goldens/screen_games_hub_hologrid.png'),
    );
    await client.dispose();
  });
}
