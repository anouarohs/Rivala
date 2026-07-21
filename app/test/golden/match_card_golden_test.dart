import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/features/home/presentation/widgets/match_card.dart';

import '../helpers/load_fonts.dart';

/// S116 — the list-row MatchCard, upgraded to the prototype's premium
/// signals: teal tabular score for live, red pulsing minute, and a
/// match-progress line. This golden pins the three states side by side so
/// the "live reads as alive, finished reads calm" hierarchy is visible.
void main() {
  setUpAll(loadRivalaFonts);

  testWidgets('MatchCard — live / upcoming / finished',
      skip: !Platform.isWindows, (tester) async {
    tester.view.physicalSize = const Size(430, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final live = RivalaMatch(
      id: 'm1',
      externalId: 'x1',
      status: 'live',
      kickoffAt: DateTime(2026, 7, 10, 21),
      homeTeamNameEn: 'Raja CA',
      awayTeamNameEn: 'Wydad AC',
      homeScore: 1,
      awayScore: 1,
      minute: 67,
      isLive: true,
      isDerby: true,
      leagueNameEn: 'Botola Pro',
    );
    final upcoming = RivalaMatch(
      id: 'm2',
      externalId: 'x2',
      status: 'scheduled',
      kickoffAt: DateTime(2026, 7, 31, 16, 30),
      homeTeamNameEn: 'Real Madrid',
      awayTeamNameEn: 'Barcelona',
      isDerby: true,
      leagueNameEn: 'LaLiga',
    );
    final finished = RivalaMatch(
      id: 'm3',
      externalId: 'x3',
      status: 'finished',
      kickoffAt: DateTime(2026, 7, 8, 20),
      homeTeamNameEn: 'PSG',
      awayTeamNameEn: 'Marseille',
      homeScore: 3,
      awayScore: 0,
      isFinished: true,
      leagueNameEn: 'Ligue 1',
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF050E12),
          body: Center(
            child: SizedBox(
              width: 430,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MatchCard(match: live),
                  MatchCard(match: upcoming),
                  MatchCard(match: finished),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Bounded pumps — the live card has an infinite pulse + gradient border,
    // pumpAndSettle would never converge.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/match_card.png'),
    );
  });
}
