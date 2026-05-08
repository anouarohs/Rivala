import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/models/country_war_entry.dart';

void main() {
  test('parses materialized country war rows', () {
    final entry = CountryWarEntry.fromJson({
      'rank': 2,
      'country_code': 'ma',
      'points_24h': 4200,
      'delta_24h': 350,
      'active_users': 18,
      'refreshed_at': '2026-05-08T20:00:00.000Z',
    });

    expect(entry.rank, 2);
    expect(entry.countryCode, 'MA');
    expect(entry.points24h, 4200);
    expect(entry.delta24h, 350);
    expect(entry.activeUsers, 18);
    expect(entry.isRising, isTrue);
    expect(
      entry.refreshedAt?.toUtc().toIso8601String(),
      '2026-05-08T20:00:00.000Z',
    );
  });

  test('falls back to legacy points shape', () {
    final entry = CountryWarEntry.fromJson({
      'country_code': 'dz',
      'points': 900,
    });

    expect(entry.countryCode, 'DZ');
    expect(entry.points24h, 900);
    expect(entry.delta24h, 0);
  });
}
