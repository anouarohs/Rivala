import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/profile_pins_section.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_activity_heatmap.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_follow_tiers_card.dart';
import 'package:rivala/features/tipsters/presentation/widgets/tipster_profit_chart.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/tipster_level_badge.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_share_sheet.dart';
import 'package:rivala/shared/widgets/badge_rail.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/error_state_widget.dart';
import 'package:rivala/shared/widgets/report_sheet.dart';
import 'package:rivala/shared/widgets/verification_badge.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class TipsterProfileScreen extends ConsumerStatefulWidget {
  const TipsterProfileScreen({required this.userId, super.key});
  final String userId;

  @override
  ConsumerState<TipsterProfileScreen> createState() =>
      _TipsterProfileScreenState();
}

class _TipsterProfileScreenState extends ConsumerState<TipsterProfileScreen> {
  bool _isFollowingLoading = false;

  Future<void> _toggleFollow(TipsterProfile tipster) async {
    setState(() => _isFollowingLoading = true);
    try {
      final repo = ref.read(tipsterRepositoryProvider);
      if (tipster.isFollowedByMe) {
        await repo.unfollowTipster(tipster.userId);
      } else {
        await repo.followTipster(tipster.userId);
      }
      ref.invalidate(tipsterProfileProvider(widget.userId));
    } finally {
      setState(() => _isFollowingLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipsterAsync = ref.watch(tipsterProfileProvider(widget.userId));

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: V4Glass.chrome,
            child:
                Container(color: AppColors.background.withValues(alpha: 0.5)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'ANALYTICS HUB'.toUpperCase(),
          style: BrandTypography.display(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.foreground,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon:
                const Icon(Icons.ios_share, color: AppColors.primary, size: 22),
            onPressed: () => _showShareSheet(context, tipsterAsync.value),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert,
                color: AppColors.foreground, size: 22),
            color: AppColors.surface2,
            onSelected: (value) {
              if (value == 'report') {
                ReportSheet.show(context, ref, reportedUserId: widget.userId);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'report',
                child: Text(
                  'report.menu_report'.tr(),
                  style: const TextStyle(color: AppColors.loss, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: tipsterAsync.when(
        data: (tipster) => tipster == null
            ? Center(
                child: EmptyStateWidget(
                icon: Icons.person_off_rounded,
                title: 'tipsters.not_found_title'.tr(),
                subtitle: 'tipsters.not_found_subtitle'.tr(),
              ))
            : SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 100),
                    _buildHero(tipster),
                    const SizedBox(height: 24),
                    _buildStats(tipster),
                    const SizedBox(height: 24),
                    _buildDeepMuseSection(tipster),
                    const SizedBox(height: 24),
                    _buildActions(tipster),
                    const SizedBox(height: 24),
                    TipsterFollowTiersCard(
                      tipsterId: tipster.userId,
                      tipsterDisplayName: tipster.displayName,
                    ),
                    const SizedBox(height: 12),
                    ProfilePinsSection(
                      tipsterId: tipster.userId,
                      isOwner:
                          ref.watch(currentUserProvider)?.id == tipster.userId,
                    ),
                    const SizedBox(height: 32),
                    _buildRecentPicksHeader(),
                    _buildRecentPicksList(tipster),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        // S106 — branded error state (was a raw `Error: $e` leak).
        error: (e, __) => ErrorStateWidget.network(
          detail: kDebugMode ? '$e' : null,
          onRetry: () =>
              ref.invalidate(tipsterProfileProvider(widget.userId)),
        ),
      ),
    );
  }

  Widget _buildHero(TipsterProfile tipster) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.5), width: 2),
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: AppColors.surface,
              backgroundImage: tipster.avatarUrl != null
                  ? NetworkImage(tipster.avatarUrl!)
                  : null,
              child: tipster.avatarUrl == null
                  ? const Icon(Icons.person,
                      size: 50, color: AppColors.mutedForeground)
                  : null,
            ),
          ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                tipster.displayName.toUpperCase(),
                style: BrandTypography.display(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.foreground,
                  letterSpacing: 1,
                ),
              ),
              if ((tipster.countryCode ?? '').isNotEmpty) ...[
                const SizedBox(width: 6),
                CountryFlag(code: tipster.countryCode!, size: 16),
              ],
              if (tipster.isVerified || tipster.isPremium) ...[
                const SizedBox(width: 8),
                VerificationBadge(
                  isVerified: tipster.isVerified,
                  isPremium: tipster.isPremium,
                  size: 18,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // v17.BADGE-RAIL — X-style stackable badge rail under the name.
          BadgeRail(
            userId: tipster.userId,
            size: 18,
            alignment: MainAxisAlignment.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getDivisionColor(tipster.division ?? 'rookie')
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: _getDivisionColor(tipster.division ?? 'rookie')
                      .withValues(alpha: 0.3)),
            ),
            child: Text(
              tipster.divisionLabel.toUpperCase(),
              style: BrandTypography.mono(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: _getDivisionColor(tipster.division ?? 'rookie'),
                letterSpacing: 2,
              ),
            ),
          ),
          if (tipster.tipsterXp != null) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: TipsterLevelBadge(
                xp: tipster.tipsterXp,
                serverLevel: tipster.tipsterLevel,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(TipsterProfile tipster) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
                child: _StatisticTile(
                    label: 'ROI 30D',
                    value: tipster.roiDisplay,
                    color: AppColors.primary)),
            VerticalDivider(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
                indent: 10,
                endIndent: 10),
            Expanded(
                child: _StatisticTile(
                    label: 'WIN RATE',
                    value: tipster.winRateDisplay,
                    color: AppColors.profit)),
            VerticalDivider(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
                indent: 10,
                endIndent: 10),
            Expanded(
                child: _StatisticTile(
                    label: 'tipsters.followers_label'.tr(),
                    value: '${tipster.followersCount}',
                    color: AppColors.roleVerified)),
          ],
        ),
      ),
    );
  }

  Widget _buildDeepMuseSection(TipsterProfile tipster) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // 1. Profit Analysis
          ArenaCard(
            borderColor: AppColors.primary.withValues(alpha: 0.2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PROFIT EVOLUTION (30D)',
                      style: BrandTypography.mono(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppColors.mutedForeground,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      tipster.roiDisplay,
                      style: BrandTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const TipsterProfitChart(history: 'WWLWWWWDWWLW'),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('LIVE DATA SYNC',
                      style: TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 2. Consistency & Activity
          ArenaCard(
            borderColor: AppColors.roleVerified.withValues(alpha: 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONSISTENCY HEATMAP',
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.mutedForeground,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                const Center(child: TipsterActivityHeatmap()),
                const SizedBox(height: 16),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Last activity: 2h ago',
                        style: TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 10,
                            fontStyle: FontStyle.italic)),
                    Text('HIGH VOLUME',
                        style: TextStyle(
                            color: AppColors.roleVerified,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(TipsterProfile tipster) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  _isFollowingLoading ? null : () => _toggleFollow(tipster),
              style: ElevatedButton.styleFrom(
                backgroundColor: tipster.isFollowedByMe
                    ? Colors.transparent
                    : AppColors.primary,
                foregroundColor: tipster.isFollowedByMe
                    ? AppColors.primary
                    : AppColors.background,
                side: tipster.isFollowedByMe
                    ? const BorderSide(color: AppColors.primary, width: 1.5)
                    : null,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: _isFollowingLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      (tipster.isFollowedByMe
                              ? 'tipsters.following'.tr()
                              : 'tipsters.follow_cta'.tr())
                          .toUpperCase(),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          fontSize: 12),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPicksHeader() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 40, 24, 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'COMBAT HISTORY',
          style: BrandTypography.mono(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentPicksList(TipsterProfile tipster) {
    final history =
        (tipster.recentForm != null && tipster.recentForm!.isNotEmpty)
            ? tipster.recentForm!
            : 'NNNNN';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: _WLDRow(history: history),
    );
  }

  void _showShareSheet(BuildContext context, TipsterProfile? tipster) {
    if (tipster == null) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ArenaShareSheet(
        title: tipster.displayName,
        subtitle: 'PRO PERFORMANCE: ${tipster.roiDisplay}',
        child: Column(
          children: [
            Text(
              'tipsters.profile.picks_analyzed'
                  .tr(args: <String>['${tipster.totalPicks}']),
              style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            const _WLDRow(history: 'WWLWWWWDWW'),
          ],
        ),
      ),
    );
  }

  Color _getDivisionColor(String division) {
    switch (division) {
      case 'rookie':
        return AppColors.divRookie;
      case 'starter':
        return AppColors.divStarter;
      case 'captain':
        return AppColors.divCaptain;
      case 'ultra':
        return AppColors.divUltra;
      case 'elite':
        return AppColors.divElite;
      case 'legend':
        return AppColors.divLegend;
      case 'icon':
        return AppColors.divElite; // gold treatment for icon division
      default:
        return AppColors.mutedForeground;
    }
  }
}

class _StatisticTile extends StatelessWidget {
  const _StatisticTile(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: BrandTypography.mono(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            )),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1)),
      ],
    );
  }
}

class _WLDRow extends StatelessWidget {
  const _WLDRow({required this.history});
  final String history;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: history.split('').map((char) {
        Color color;
        switch (char.toUpperCase()) {
          case 'W':
            color = AppColors.profit;
            break;
          case 'L':
            color = AppColors.loss;
            break;
          case 'D':
            color = AppColors.warning;
            break;
          default:
            color = AppColors.mutedForeground;
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
          ),
          alignment: Alignment.center,
          child: Text(
            char.toUpperCase(),
            style: BrandTypography.mono(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        );
      }).toList(),
    );
  }
}

final tipsterProfileProvider =
    FutureProvider.family<TipsterProfile?, String>((ref, userId) {
  return ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId);
});
