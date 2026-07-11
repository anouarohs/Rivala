import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/tipsters/presentation/widgets/follow_button.dart';

import '../helpers/pump_app.dart';

TipsterProfile _profile({required bool followed}) => TipsterProfile(
      userId: 'u1',
      username: 'mehdi_ma',
      displayName: 'Mehdi',
      isVerified: true,
      totalPicks: 50,
      picksWon: 30,
      picksLost: 20,
      picksVoid: 0,
      currentStreak: 3,
      bestStreak: 5,
      followersCount: 120,
      isFollowedByMe: followed,
    );

void main() {
  group('FollowButton initial render', () {
    testWidgets('shows FOLLOW when isFollowedByMe is false', (tester) async {
      await pumpApp(
        tester,
        child: Center(child: FollowButton(tipster: _profile(followed: false))),
      );
      // Bare harness has no EasyLocalization → .tr() renders raw keys.
      expect(find.text('tipsters.follow_cta'), findsOneWidget);
      expect(find.text('tipsters.following'), findsNothing);
    });

    testWidgets('shows FOLLOWING when isFollowedByMe is true', (tester) async {
      await pumpApp(
        tester,
        child: Center(child: FollowButton(tipster: _profile(followed: true))),
      );
      expect(find.text('tipsters.following'), findsOneWidget);
      expect(find.text('tipsters.follow_cta'), findsNothing);
    });

    testWidgets('isFullWidth respects parent width constraint', (tester) async {
      // Center loosens the harness's tight full-screen constraints so the
      // SizedBox width actually applies.
      await pumpApp(
        tester,
        child: Center(
          child: SizedBox(
            width: 240,
            child: FollowButton(
              tipster: _profile(followed: false),
              isFullWidth: true,
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(FollowButton));
      // Full-width respects the SizedBox width.
      expect(size.width, 240);
      // Height locked at 44 for full-width per the widget contract.
      expect(size.height, 44);
    });

    testWidgets('compact mode uses 32px height', (tester) async {
      await pumpApp(
        tester,
        child: Center(child: FollowButton(tipster: _profile(followed: false))),
      );
      final size = tester.getSize(find.byType(FollowButton));
      expect(size.height, 32);
    });
  });
}
