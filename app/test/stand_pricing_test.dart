import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/stand_pricing.dart';

void main() {
  group('StandPricing.fromRpc', () {
    test('plain base price (no surge)', () {
      final p = StandPricing.fromRpc(const {
        'success': true,
        'slot_id': 'slot-1',
        'duration': '24h',
        'base_price_usd': 50,
        'effective_price_usd': 50,
        'season_multiplier': 1.0,
        'event_multiplier': 1.0,
        'surge_active': false,
        'modifiers': <Map<String, dynamic>>[],
      });
      expect(p.basePriceUsd, 50);
      expect(p.effectivePriceUsd, 50);
      expect(p.surgeActive, isFalse);
      expect(p.hasEventSurge, isFalse);
      expect(p.isSeasonOnly, isFalse);
      expect(p.multiplierLabel, 'x1');
    });

    test('season-only surge', () {
      final p = StandPricing.fromRpc(const {
        'success': true,
        'slot_id': 's',
        'duration': '7d',
        'base_price_usd': 100,
        'effective_price_usd': 120,
        'season_multiplier': 1.2,
        'event_multiplier': 1.0,
        'surge_active': true,
        'modifiers': [
          {'source': 'season', 'multiplier': 1.2},
        ],
      });
      expect(p.surgeActive, isTrue);
      expect(p.isSeasonOnly, isTrue);
      expect(p.hasEventSurge, isFalse);
      expect(p.eventName, isNull);
      expect(p.totalMultiplier, closeTo(1.2, 0.001));
      expect(p.multiplierLabel, 'x1.2');
    });

    test('event surge with named window', () {
      final p = StandPricing.fromRpc(const {
        'success': true,
        'slot_id': 's',
        'duration': '24h',
        'base_price_usd': 50,
        'effective_price_usd': 65,
        'season_multiplier': 1.0,
        'event_multiplier': 1.3,
        'surge_active': true,
        'modifiers': [
          {
            'source': 'event',
            'multiplier': 1.3,
            'code': 'derby_casa_rabat_20260601',
            'name_en': 'Casa-Rabat Derby',
            'name_fr': 'Derby Casa-Rabat',
            'name_ar': 'ديربي الدار البيضاء-الرباط',
          },
        ],
      });
      expect(p.surgeActive, isTrue);
      expect(p.hasEventSurge, isTrue);
      expect(p.isSeasonOnly, isFalse);
      expect(p.eventCode, 'derby_casa_rabat_20260601');
      expect(p.eventName, 'Casa-Rabat Derby');
      expect(p.multiplierLabel, 'x1.3');
    });

    test('combined season + event surge', () {
      final p = StandPricing.fromRpc(const {
        'success': true,
        'slot_id': 's',
        'duration': '24h',
        'base_price_usd': 50,
        'effective_price_usd': 75,
        'season_multiplier': 1.5,
        'event_multiplier': 1.0,
        'surge_active': true,
        'modifiers': [
          {'source': 'season', 'multiplier': 1.5},
        ],
      });
      // total / base = 1.5
      expect(p.totalMultiplier, closeTo(1.5, 0.001));
      expect(p.multiplierLabel, 'x1.5');
    });
  });

  group('StandPricing.fromView locale picking', () {
    test('AR locale picks ar name', () {
      final p = StandPricing.fromView(
        const {
          'slot_id': 's',
          'duration': '24h',
          'base_price_usd': 50,
          'effective_price_usd': 65,
          'season_multiplier': 1.0,
          'event_multiplier': 1.3,
          'event_code': 'derby_x',
          'event_name_en': 'Derby X',
          'event_name_fr': 'Derby X (FR)',
          'event_name_ar': 'ديربي إكس',
          'surge_active': true,
        },
        preferredLocale: 'ar',
      );
      expect(p.eventName, 'ديربي إكس');
    });

    test('FR locale picks fr name', () {
      final p = StandPricing.fromView(
        const {
          'slot_id': 's',
          'duration': '24h',
          'base_price_usd': 50,
          'effective_price_usd': 65,
          'season_multiplier': 1.0,
          'event_multiplier': 1.3,
          'event_code': 'derby_x',
          'event_name_en': 'Derby X',
          'event_name_fr': 'Derby X (FR)',
          'surge_active': true,
        },
        preferredLocale: 'fr',
      );
      expect(p.eventName, 'Derby X (FR)');
    });

    test('unknown locale falls back to EN', () {
      final p = StandPricing.fromView(
        const {
          'slot_id': 's',
          'duration': '24h',
          'base_price_usd': 50,
          'effective_price_usd': 65,
          'season_multiplier': 1.0,
          'event_multiplier': 1.3,
          'event_code': 'derby_x',
          'event_name_en': 'Derby X',
          'surge_active': true,
        },
        preferredLocale: 'de',
      );
      expect(p.eventName, 'Derby X');
    });
  });
}
