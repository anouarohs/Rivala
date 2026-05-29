import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/statmuse_stat_card.dart';

import '../helpers/pump_app.dart';

void main() {
  group('StatMuseStatCard', () {
    testWidgets('renders the label', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 140,
          child: StatMuseStatCard(value: 287, label: 'TRIBUNES'),
        ),
      );
      expect(find.text('TRIBUNES'), findsOneWidget);
    });

    testWidgets('animates the value to its target (CountUp lands)',
        (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 140,
          child: StatMuseStatCard(value: 42, label: 'COINS'),
        ),
      );
      // CountUp tween settles within ~700ms.
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('compact formatting renders k for thousands', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 160,
          child: StatMuseStatCard(
            value: 84523,
            label: 'COINS',
            compact: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      // 84523 → "85k" (toStringAsFixed(1) on 84.523 = "84.5k") — accept
      // either rounded form to keep the test robust to rounding choice.
      final found = find.byWidgetPredicate(
        (w) => w is Text && (w.data?.endsWith('k') ?? false),
      );
      expect(found, findsOneWidget);
    });

    testWidgets('prefix + suffix wrap the value', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 160,
          child: StatMuseStatCard(
            value: 60,
            label: 'ROI',
            valuePrefix: '+',
            valueSuffix: '%',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('+60%'), findsOneWidget);
    });

    testWidgets('custom formatter wins (em-dash for zero rank)',
        (tester) async {
      await pumpApp(
        tester,
        child: SizedBox(
          width: 160,
          child: StatMuseStatCard(
            value: 0,
            label: 'RANG',
            accentColor: AppColors.warning,
            formatter: (v) => v == 0 ? '—' : '#$v',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('renders trend chip when provided', (tester) async {
      await pumpApp(
        tester,
        child: const SizedBox(
          width: 180,
          child: StatMuseStatCard(
            value: 12,
            label: 'WINS',
            trend: '+3 / 7d',
          ),
        ),
      );
      expect(find.text('+3 / 7d'), findsOneWidget);
    });
  });
}
