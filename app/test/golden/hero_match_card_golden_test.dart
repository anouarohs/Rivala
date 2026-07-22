import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/features/home/presentation/widgets/hero_match_card_v18.dart';

import '../helpers/load_fonts.dart';

void main() {
  setUpAll(loadRivalaFonts);

  // S109 — hero match card with the vector stadium bowl backdrop.
  // .tr() keys render raw in the harness (judge LAYOUT, not text).
  // Windows-only golden (Skia AA per-platform).
  testWidgets('HeroMatchCardV18 stadium bowl', skip: !Platform.isWindows,
      (tester) async {
    final live = RivalaMatch(
      id: 'm1',
      externalId: 'x1',
      status: 'live',
      kickoffAt: DateTime(2026, 7, 10, 21),
      homeTeamNameEn: 'Real Madrid',
      awayTeamNameEn: 'Barcelona',
      homeScore: 2,
      awayScore: 1,
      minute: 67,
      isLive: true,
      isDerby: true,
      leagueNameEn: 'LaLiga',
    );
    // Pinned clock → deterministic countdown digits (18d 04h 30m).
    HeroMatchCardV18.clockNow = () => DateTime(2026, 7, 13, 12);
    addTearDown(() => HeroMatchCardV18.clockNow = DateTime.now);
    final upcoming = RivalaMatch(
      id: 'm2',
      externalId: 'x2',
      status: 'scheduled',
      kickoffAt: DateTime(2026, 7, 31, 16, 30),
      homeTeamNameEn: 'Wydad AC',
      awayTeamNameEn: 'Raja CA',
      isDerby: true,
      leagueNameEn: 'Botola Pro',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: SizedBox(
              width: 390,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    HeroMatchCardV18(
                      match: live,
                      onTap: () {},
                      onPredict: () {},
                    ),
                    HeroMatchCardV18(
                      match: upcoming,
                      onTap: () {},
                      onPredict: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Bounded pumps: ScoreGlow repeats forever (never pumpAndSettle);
    // momentum bar tween is 700ms.
    await tester.pump(const Duration(milliseconds: 750));
    // S118 — second pump: flutter_svg decodes the stadium ambiance async,
    // one frame is not always enough to get past its placeholder.
    await tester.pump(const Duration(milliseconds: 250));
    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/hero_match_card.png'),
    );
    // Dispose the tree so the countdown Timer.periodic is cancelled
    // before the test ends (pending-timer guard).
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
