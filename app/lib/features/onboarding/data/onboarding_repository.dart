import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingClubOption {
  const OnboardingClubOption({
    required this.externalId,
    required this.name,
    required this.shortName,
    required this.countryCode,
    required this.isNationalTeam,
    this.logoUrl,
  });

  factory OnboardingClubOption.fromJson(Map<String, dynamic> json) {
    return OnboardingClubOption(
      externalId: '${json['external_id'] ?? ''}',
      name: json['name'] as String? ?? 'Club',
      shortName:
          json['short_name'] as String? ?? json['name'] as String? ?? 'CLB',
      countryCode: json['country_code'] as String? ?? 'OTHER',
      isNationalTeam: json['is_national_team'] as bool? ?? false,
      logoUrl: json['logo_url'] as String?,
    );
  }

  final String externalId;
  final String name;
  final String shortName;
  final String countryCode;
  final bool isNationalTeam;
  final String? logoUrl;
}

class OnboardingRepository {
  OnboardingRepository(this._client);

  final SupabaseClient _client;

  static const List<int> _priorityClubIds = <int>[
    1569,
    1531,
    1532,
    1530,
    1,
    12,
    9,
    10,
    769,
    24,
    541,
    529,
    530,
    85,
    50,
    40,
    33,
    42,
    47,
    49,
    157,
    165,
    489,
    505,
    496,
    2290,
    2291,
    2293,
    2296,
    2292,
    77,
    80,
  ];

  Future<List<OnboardingClubOption>> loadClubOptions({
    required String? countryCode,
  }) async {
    final response = await _client
        .from('clubs')
        .select(
          'external_id, name, short_name, country_code, logo_url, is_national_team',
        )
        .inFilter('external_id', _priorityClubIds);

    final clubs = (response as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(OnboardingClubOption.fromJson)
        .where((club) => club.externalId.isNotEmpty)
        .toList()
      ..sort((a, b) {
        final priorityCompare = _priorityIndex(a, countryCode)
            .compareTo(_priorityIndex(b, countryCode));
        if (priorityCompare != 0) {
          return priorityCompare;
        }
        return a.name.compareTo(b.name);
      });

    return clubs;
  }

  int _priorityIndex(OnboardingClubOption club, String? countryCode) {
    final curatedIndex =
        _priorityClubIds.indexOf(int.tryParse(club.externalId) ?? -1);
    final matchesCountry =
        countryCode != null && club.countryCode == countryCode;

    if (matchesCountry && club.isNationalTeam) {
      return -3;
    }
    if (matchesCountry) {
      return -2;
    }
    if (club.isNationalTeam) {
      return -1;
    }
    return curatedIndex == -1 ? 999 : curatedIndex;
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepository(ref.watch(supabaseClientProvider));
});

final onboardingClubOptionsProvider =
    FutureProvider.family<List<OnboardingClubOption>, String?>(
        (ref, countryCode) {
  return ref.watch(onboardingRepositoryProvider).loadClubOptions(
        countryCode: countryCode,
      );
});

