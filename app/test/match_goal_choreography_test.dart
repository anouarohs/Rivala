import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/features/live/presentation/widgets/goal_celebration_overlay.dart';

void main() {
  test('MatchEvent.fromJson maps goal rows to the home side', () {
    final event = MatchEvent.fromJson(
      {
        'id': 'event-1',
        'type': 'goal',
        'minute': 67,
        'team_id': 10,
        'player_name': 'A. Striker',
        'assist_player_name': 'A. Creator',
        'detail': 'Normal Goal',
      },
      homeTeamId: 10,
      awayTeamId: 20,
    );

    expect(event.isGoal, isTrue);
    expect(event.isHomeTeam, isTrue);
    expect(event.minute, 67);
    expect(event.playerName, 'A. Striker');
    expect(event.assistName, 'A. Creator');
  });

  testWidgets('goal overlay renders latin score minute and team context', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: GoalCelebrationOverlay(
            data: GoalCelebrationData(
              title: 'GOAL!',
              teamName: 'Morocco',
              minute: 77,
              scorerName: 'by A. Striker',
              pickStatusLabel: 'Your pick is winning',
            ),
          ),
        ),
      ),
    );

    expect(find.text('GOAL!'), findsOneWidget);
    expect(find.text("77' - Morocco"), findsOneWidget);
    expect(find.text('by A. Striker'), findsOneWidget);
    expect(find.text('Your pick is winning'), findsOneWidget);
  });
}
