import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/services/responsible_play_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ResponsiblePlayService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    service = ResponsiblePlayService(prefs);
  });

  group('Spending limit (D3.021)', () {
    test('disabled by default - no purchase blocked', () {
      expect(service.spendingLimitEnabled, isFalse);
      expect(service.wouldExceedSpendingLimit(99999), isFalse);
    });

    test('opt-in stores cap and exceed check works', () async {
      await service.setSpendingLimit(enabled: true, dailyCapCents: 5000);
      expect(service.spendingLimitEnabled, isTrue);
      expect(service.spendingDailyCapCents, 5000);
      expect(service.wouldExceedSpendingLimit(4000), isFalse);
      expect(service.wouldExceedSpendingLimit(6000), isTrue);
    });

    test('recordSpending accumulates and trips cap', () async {
      await service.setSpendingLimit(enabled: true, dailyCapCents: 5000);
      await service.recordSpending(2000);
      expect(service.spendingSpentTodayCents, 2000);
      expect(service.wouldExceedSpendingLimit(2000), isFalse);
      await service.recordSpending(2000);
      expect(service.wouldExceedSpendingLimit(2000), isTrue);
    });
  });

  group('Self-exclusion (D3.022)', () {
    test('not excluded by default', () {
      expect(service.isSelfExcluded, isFalse);
      expect(service.selfExclusionUntil, isNull);
    });

    test('start 7 days then check active', () async {
      await service.startSelfExclusion(const Duration(days: 7));
      expect(service.isSelfExcluded, isTrue);
      final until = service.selfExclusionUntil!;
      final delta = until.difference(DateTime.now()).inDays;
      expect(delta, anyOf(equals(6), equals(7)));
    });

    test('clear removes active exclusion', () async {
      await service.startSelfExclusion(const Duration(days: 30));
      expect(service.isSelfExcluded, isTrue);
      await service.clearSelfExclusion();
      expect(service.isSelfExcluded, isFalse);
    });
  });

  group('Daily session cap (D3.026)', () {
    test('default cap is 120 minutes', () {
      expect(service.sessionDailyCapMinutes, 120);
    });

    test('no warn before session start', () {
      expect(service.shouldShowSessionCap(), isFalse);
    });

    test('custom cap respected', () async {
      await service.setSessionDailyCapMinutes(60);
      expect(service.sessionDailyCapMinutes, 60);
    });
  });
}
