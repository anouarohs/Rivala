import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/preferences/age_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AgeGateController (D8.008)', () {
    test('virgin state - confirmed false, no timestamp', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl = AgeGateController(prefs);

      expect(ctrl.state.confirmed, isFalse);
      expect(ctrl.state.confirmedAt, isNull);
      expect(ctrl.state.remoteSynced, isFalse);
    });

    test('confirm() sets flag + timestamp + clears remote sync', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl = AgeGateController(prefs);

      await ctrl.confirm();

      expect(ctrl.state.confirmed, isTrue);
      expect(ctrl.state.confirmedAt, isNotNull);
      expect(ctrl.state.remoteSynced, isFalse);
      expect(prefs.getBool('age_confirmed'), isTrue);
      expect(prefs.getString('age_confirmed_at'), isNotNull);
    });

    test('confirm() is idempotent - second call does not overwrite ts',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl = AgeGateController(prefs);

      await ctrl.confirm();
      final firstTs = ctrl.state.confirmedAt;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await ctrl.confirm();

      expect(ctrl.state.confirmedAt, firstTs);
    });

    test('persistence - re-instantiate from prefs preserves state', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl1 = AgeGateController(prefs);
      await ctrl1.confirm();

      final ctrl2 = AgeGateController(prefs);
      expect(ctrl2.state.confirmed, isTrue);
      expect(ctrl2.state.confirmedAt, isNotNull);
    });

    test('markRemoteSynced() requires prior confirmation', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl = AgeGateController(prefs);

      await ctrl.markRemoteSynced();
      // Was never confirmed - markRemoteSynced should be a no-op.
      expect(ctrl.state.remoteSynced, isFalse);

      await ctrl.confirm();
      await ctrl.markRemoteSynced();
      expect(ctrl.state.remoteSynced, isTrue);
      expect(prefs.getBool('age_confirmed_remote_synced'), isTrue);
    });

    test('reset() clears all keys', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ctrl = AgeGateController(prefs);

      await ctrl.confirm();
      await ctrl.markRemoteSynced();
      await ctrl.reset();

      expect(ctrl.state.confirmed, isFalse);
      expect(ctrl.state.confirmedAt, isNull);
      expect(ctrl.state.remoteSynced, isFalse);
      expect(prefs.getBool('age_confirmed'), isNull);
      expect(prefs.getString('age_confirmed_at'), isNull);
    });
  });
}
