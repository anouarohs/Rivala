import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/presentation/screens/divisions_screen.dart';
import 'package:rivala/shared/primitives/hologrid_backdrop.dart';

import '../helpers/load_fonts.dart';
import '../helpers/pump_app.dart';

/// S118 — proof that the Claude Design v4 assets are actually ON SCREEN:
/// `assets/fx/hologrid.svg` (splash + games hub + wheel) and
/// `assets/divisions/v2/blason_*.svg` + `sigil_*.svg` (divisions ladder).
///
/// **Why stubs, not the real screens.** `MissionsScreen` and
/// `ArenaSplashScreen` both plant timers that a widget test can't
/// converge: `MissionsScreen` embeds `.animate(...repeat()).shimmer(...)`
/// skeletons that never stop firing (CLAUDE.md gotcha: dispose on a
/// flutter_animate loop does not cancel the Timer); `ArenaSplashScreen`
/// schedules a `Future.delayed(2800ms)` in initState. Rendering those
/// screens leaves `flushTimers` in an infinite loop and every test in the
/// file times out at 10 minutes. Since the point of these goldens is to
/// LOOK AT the v4 assets — not to lock the pixel-exact production layout
/// of screens that already live in feature-specific golden files — we
/// mount minimal stubs that reproduce the visual sandwich (background,
/// hologrid, foreground) with zero timers. If a real-screen golden is
/// needed later, extract the parts and pass through here.
///
/// A wired-but-invisible asset is wasted work, so these goldens exist to
/// be LOOKED AT, not just to lock pixels.
void main() {
  setUpAll(loadRivalaFonts);

  testWidgets('divisions ladder — v4 blasons + sigils',
      timeout: const Timeout(Duration(seconds: 60)),
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone 14 @3x
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(
      tester,
      child: const DivisionsScreen(currentDivision: 'ultra'),
    );
    // flutter_svg decodes asynchronously; bounded pumps let it flush
    // without waiting for the aurora that never settles.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 150));

    await expectLater(
      find.byType(DivisionsScreen),
      matchesGoldenFile('goldens/screen_divisions_v4.png'),
    );
  });

  testWidgets('hologrid over the splash sandwich (background+wordmark)',
      timeout: const Timeout(Duration(seconds: 60)),
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Precache the wordmark PNG into the ImageCache before we mount, so
    // the raster paints on the first frame (fake-async never lets image
    // decoding complete).
    // GOTCHA: do NOT call `precacheImage(_, BuildContext)` inside runAsync
    // — resolving an element while the fake clock is suspended deadlocks
    // (observed: 7-min hang). A direct `ImageStream` listener needs no
    // BuildContext.
    await tester.runAsync(() async {
      final done = Completer<void>();
      void finish() {
        if (!done.isCompleted) done.complete();
      }

      const AssetImage('assets/branding/wordmark_v18.png')
          .resolve(ImageConfiguration.empty)
          .addListener(ImageStreamListener(
            (_, __) => finish(),
            onError: (_, __) => finish(),
          ));
      await done.future.timeout(const Duration(seconds: 5), onTimeout: finish);
    });

    await pumpApp(tester, child: const _SplashSandwich());
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(_SplashSandwich),
      matchesGoldenFile('goldens/screen_splash_hologrid.png'),
    );
  });

  testWidgets('hologrid under a scrolling surface (games-hub sandwich)',
      timeout: const Timeout(Duration(seconds: 60)),
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester, child: const _GamesHubSandwich());
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(_GamesHubSandwich),
      matchesGoldenFile('goldens/screen_games_hub_hologrid.png'),
    );
  });
}

/// The visual sandwich the splash puts the hologrid inside — a deep radial
/// against `AppColors.background`, the RIVALA wordmark centred, hologrid
/// posed on the bottom edge. No timers, no navigation, no health check.
class _SplashSandwich extends StatelessWidget {
  const _SplashSandwich();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [AppColors.splashRadial, AppColors.background],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: HologridBackdrop(opacity: 0.7),
          ),
          Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Image.asset(
                    'assets/branding/wordmark_v18.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sandwich the Games Hub puts the hologrid inside — a title bar
/// mock-up over an empty content area, hologrid posed underneath.
class _GamesHubSandwich extends StatelessWidget {
  const _GamesHubSandwich();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // SizedBox.expand: without it the Stack collapses to the size of the
      // Row (the only non-Positioned child), leaving `Positioned.fill` with
      // ~50 px of height instead of the full viewport.
      body: SizedBox.expand(
        child: Stack(
        children: [
          const Positioned.fill(
            child: HologridBackdrop(opacity: 0.55, maxHeightFraction: 0.34),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 48, left: 20, right: 20),
            child: Row(
              children: [
                Text(
                  'GAMES',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.foreground,
                    letterSpacing: 2,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                    border:
                        Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    '0 coins',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
