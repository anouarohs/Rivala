import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/country_war_entry.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_map_widget.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Country War module — extracted from home_screen.dart in v18.0.11
/// (pure cut, no behavioural change).
///
/// Contains the four UI widgets (Section, Item, Drilldown sheet, UserRow)
/// plus the two providers (countryWar stream + countryWarTopUsers family)
/// and the local data-fetch helpers — kept together because nothing
/// outside this module needs them.
///
/// Public surface used by home_screen.dart:
///   - [CountryWarSection]   the home tab section widget
///   - [countryWarProvider]  invalidated by the home RefreshIndicator
///
/// All other widgets/providers/helpers are private to this file.

// ─── Providers ──────────────────────────────────────────────────────────

final countryWarProvider = StreamProvider<List<CountryWarEntry>>((ref) {
  final supabase = ref.watch(supabaseClientProvider);

  // S119 — en LOCAL_VIEW sans session, `_fetchCountryWarEntries` échoue et le
  // catch émet une liste vide : la section disparaissait. On sert la fixture
  // sans ouvrir de canal Realtime (qui ne se connecterait pas de toute façon).
  if (kLocalView && supabase.auth.currentSession == null) {
    return Stream<List<CountryWarEntry>>.value(DemoFixtures.countryWar);
  }

  final controller = StreamController<List<CountryWarEntry>>.broadcast();

  Future<void> refresh() async {
    try {
      final entries = await _fetchCountryWarEntries(supabase);
      if (!controller.isClosed) controller.add(entries);
    } on Object {
      if (!controller.isClosed) controller.add(const <CountryWarEntry>[]);
    }
  }

  final channel = supabase
      .channel('country_war:global')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'leaderboard_snapshots',
        callback: (_) => unawaited(refresh()),
      )
      .subscribe();

  unawaited(refresh());

  ref.onDispose(() {
    supabase.removeChannel(channel);
    unawaited(controller.close());
  });

  return controller.stream;
});

final countryWarTopUsersProvider =
    FutureProvider.family<List<LeaderboardEntry>, String>((ref, countryCode) {
  final supabase = ref.watch(supabaseClientProvider);
  return _fetchCountryWarTopUsers(supabase, countryCode);
});

// ─── Data helpers ───────────────────────────────────────────────────────

Future<List<CountryWarEntry>> _fetchCountryWarEntries(
  SupabaseClient supabase,
) async {
  try {
    final response = await supabase
        .from('mv_country_leaderboard_24h')
        .select()
        .order('rank', ascending: true)
        .limit(5);

    return (response as List<dynamic>)
        .map((row) => CountryWarEntry.fromJson(row as Map<String, dynamic>))
        .toList();
  } on Object {
    return _fetchLegacyCountryWarEntries(supabase);
  }
}

Future<List<CountryWarEntry>> _fetchLegacyCountryWarEntries(
  SupabaseClient supabase,
) async {
  final response = await supabase.from('leaderboard_snapshots').select('''
        points,
        profiles!inner (
          country_code
        )
      ''').eq('scope', 'weekly').limit(200);

  final data = response as List<dynamic>;
  final countryPoints = <String, int>{};
  final activeUsers = <String, int>{};

  for (final entry in data) {
    final row = entry as Map<String, dynamic>;
    final profile = row['profiles'] as Map<String, dynamic>?;
    final country = (profile?['country_code'] as String?)?.toUpperCase();
    if (country == null || country.isEmpty) continue;
    countryPoints[country] =
        (countryPoints[country] ?? 0) + ((row['points'] as num?) ?? 0).toInt();
    activeUsers[country] = (activeUsers[country] ?? 0) + 1;
  }

  final sorted = countryPoints.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return sorted
      .asMap()
      .entries
      .map(
        (entry) => CountryWarEntry(
          rank: entry.key + 1,
          countryCode: entry.value.key,
          points24h: entry.value.value,
          delta24h: 0,
          activeUsers: activeUsers[entry.value.key] ?? 0,
        ),
      )
      .take(5)
      .toList();
}

Future<List<LeaderboardEntry>> _fetchCountryWarTopUsers(
  SupabaseClient supabase,
  String countryCode,
) async {
  try {
    final response = await supabase.rpc<List<dynamic>>(
      'get_country_war_top_users_v1',
      params: {
        'p_country_code': countryCode,
        'p_limit': 10,
      },
    );
    return response
        .cast<Object>()
        .map(_leaderboardEntryFromCountryRow)
        .toList();
  } on Object {
    final response = await supabase
        .from('leaderboard_snapshots')
        .select('''
          rank,
          points,
          win_rate,
          picks_count,
          user_id,
          profiles!inner (
            username,
            display_name,
            avatar_url,
            country_code,
            role,
            division
          )
        ''')
        .eq('scope', 'weekly')
        .eq('profiles.country_code', countryCode)
        .order('rank', ascending: true)
        .limit(10);

    return (response as List<dynamic>)
        .cast<Object>()
        .map(_leaderboardEntryFromCountryRow)
        .toList();
  }
}

LeaderboardEntry _leaderboardEntryFromCountryRow(Object row) {
  final json = row as Map<String, dynamic>;
  final profile = json['profiles'] as Map<String, dynamic>?;
  final merged = {
    ...json,
    if (profile != null) ...profile,
  };
  return LeaderboardEntry(
    rank: (merged['rank'] as num?)?.toInt() ?? 0,
    userId: merged['user_id'] as String? ?? '',
    username: merged['username'] as String? ?? '',
    displayName: merged['display_name'] as String? ??
        merged['username'] as String? ??
        '',
    avatarUrl: merged['avatar_url'] as String?,
    countryCode: merged['country_code'] as String?,
    division: merged['division'] as String?,
    role: merged['role'] as String?,
    points: ((merged['points'] as num?) ?? 0).toDouble(),
    winRate: ((merged['win_rate'] as num?) ?? 0).toDouble(),
    picksCount: ((merged['picks_count'] as num?) ?? 0).toInt(),
  );
}

String _countryNameForCode(String code) {
  final names = <String, String>{
    'MA': 'Morocco',
    'DZ': 'Algeria',
    'FR': 'France',
    'TN': 'Tunisia',
    'SA': 'Saudi Arabia',
    'EG': 'Egypt',
    'QA': 'Qatar',
    'GB': 'England',
    'ES': 'Spain',
    'DE': 'Germany',
    'IT': 'Italy',
    'PT': 'Portugal',
    'BR': 'Brazil',
    'AR': 'Argentina',
  };
  return names[code.toUpperCase()] ?? code.toUpperCase();
}

// ─── Widgets ────────────────────────────────────────────────────────────

/// Home tab section: top-5 country leaderboard horizontal rail + map widget
/// with tap-to-drilldown bottom sheet.
class CountryWarSection extends ConsumerWidget {
  const CountryWarSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warAsync = ref.watch(countryWarProvider);
    // D5.023: narrow rebuild scope — only re-render when country_code changes.
    final userCountry = ref
        .watch(currentUserProfileProvider.select(
          (async) => async.valueOrNull?['country_code'] as String?,
        ))
        ?.toUpperCase();

    return warAsync.when(
      data: (countries) {
        if (countries.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              'home.country_war'.tr(),
              trailing: Text(
                'home.country_war_live'.tr().toUpperCase(),
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: AppColors.mutedForeground,
                  letterSpacing: 1,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () {
                  ref.read(analyticsServiceProvider).track(
                        AnalyticsEvents.leaderboardCountryWarOpened,
                      );
                  context.push('/global-activity');
                },
                child: const ArenaMapWidget(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 124,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  return _CountryWarItem(
                    country: countries[index],
                    isUserCountry: countries[index].countryCode == userCountry,
                    onTap: () => _openCountryDrilldown(
                      context,
                      ref,
                      countries[index],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
      loading: () => const SizedBox(height: 100),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _openCountryDrilldown(
    BuildContext context,
    WidgetRef ref,
    CountryWarEntry country,
  ) {
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.leaderboardCountryDrilldownOpened,
      props: {
        'country_code': country.countryCode,
        'rank': country.rank,
      },
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _CountryWarDrilldown(country: country),
    );
  }
}

class _CountryWarItem extends StatelessWidget {
  const _CountryWarItem({
    required this.country,
    required this.isUserCountry,
    required this.onTap,
  });

  final CountryWarEntry country;
  final bool isUserCountry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final code = country.countryCode;
    final points = country.points24h;
    final isLeader = country.rank == 1;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: SizedBox(
        width: 172,
        child: ArenaCard(
          level: ArenaCardLevel.subtle,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          onTap: onTap,
          borderColor: isUserCountry
              ? AppColors.warning.withValues(alpha: 0.65)
              : isLeader
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.surfaceHover,
          glowColor: isUserCountry
              ? AppColors.warning.withValues(alpha: 0.08)
              : isLeader
                  ? AppColors.primary.withValues(alpha: 0.05)
                  : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  CountryFlag(code: country.countryCode, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _countryNameForCode(code).toUpperCase(),
                          style: BrandTypography.display(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AppColors.foreground,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${_formatSpaced(points)} pts',
                          style: BrandTypography.mono(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: isLeader
                                ? AppColors.primary
                                : AppColors.mutedForeground,
                          ),
                        ),
                        Text(
                          'leaderboard.country.active_users'.tr(
                            namedArgs: {
                              'count': country.activeUsers.toString(),
                            },
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '#${country.rank}',
                    style: BrandTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.white24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    country.isRising
                        ? Icons.trending_up_rounded
                        : Icons.trending_flat_rounded,
                    color: country.isRising
                        ? AppColors.profit
                        : AppColors.mutedForeground,
                    size: 12,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'leaderboard.country.delta'.tr(
                        namedArgs: {
                          'delta': _formatSigned(country.delta24h),
                        },
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Stack(
                children: [
                  Container(
                    height: 3,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 3,
                    width: (points / 20000).clamp(0.1, 1.0) * 138,
                    decoration: BoxDecoration(
                      color: isLeader
                          ? AppColors.primary
                          : AppColors.mutedForeground.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: isLeader
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ]
                          : null,
                    ),
                  ).animate().scaleX(
                        begin: 0,
                        duration: 1.seconds,
                        curve: Curves.easeOutCubic,
                      ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatSigned(int value) {
    if (value > 0) return '+${_formatSpaced(value)}';
    if (value < 0) return '-${_formatSpaced(value.abs())}';
    return '0';
  }

  String _formatSpaced(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]} ',
        );
  }
}

class _CountryWarDrilldown extends ConsumerWidget {
  const _CountryWarDrilldown({required this.country});

  final CountryWarEntry country;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync =
        ref.watch(countryWarTopUsersProvider(country.countryCode));
    final countryName = _countryNameForCode(country.countryCode);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CountryFlag(code: country.countryCode, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'leaderboard.country.top_users'.tr(
                      namedArgs: {'country': countryName},
                    ),
                    style: BrandTypography.display(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            usersAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'leaderboard.country.empty'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: users.length,
                    separatorBuilder: (_, __) => Divider(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return _CountryUserRow(entry: user);
                    },
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'common.connection_error'.tr(),
                  style: const TextStyle(color: AppColors.mutedForeground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountryUserRow extends StatelessWidget {
  const _CountryUserRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            '#${entry.rank}',
            style: BrandTypography.mono(
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ),
        RivalaAvatar(
          avatarUrl: entry.avatarUrl,
          avatarId: entry.avatarId,
          seed: entry.username,
          size: 34,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            entry.displayName.isEmpty ? entry.username : entry.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          entry.points.toStringAsFixed(0),
          style: BrandTypography.mono(
            fontWeight: FontWeight.w900,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }
}
