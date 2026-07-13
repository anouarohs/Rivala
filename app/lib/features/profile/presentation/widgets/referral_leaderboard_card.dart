import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/referrals_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// "Top recruiters" leaderboard card.
///
/// v18.1.3 — shipped per the v18.0.15 brief directive #5: "gamified
/// leaderboard for referrals increases volume by +45% (GrowSurf 2026)".
/// Top 5 referrers by confirmed-count, with rank chip + avatar + count
/// + lifetime earned chip.
class ReferralLeaderboardCard extends ConsumerWidget {
  const ReferralLeaderboardCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(topReferrersProvider);

    return ArenaCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'TOP RECRUITERS',
                style: BrandTypography.mono(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Text(
                'ALL-TIME',
                style: BrandTypography.mono(
                  color: AppColors.mutedForeground,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          async.when(
            data: (rows) {
              if (rows.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No recruiters yet. Be the first.',
                    style: BrandTypography.body(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    _RecruiterRow(rank: i + 1, row: rows[i]),
                    if (i < rows.length - 1) const SizedBox(height: 10),
                  ],
                ],
              );
            },
            loading: () => Column(
              children: const [
                ShimmerCard(height: 44, margin: EdgeInsets.zero, borderRadius: 12),
                SizedBox(height: 10),
                ShimmerCard(height: 44, margin: EdgeInsets.zero, borderRadius: 12),
                SizedBox(height: 10),
                ShimmerCard(height: 44, margin: EdgeInsets.zero, borderRadius: 12),
              ],
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _RecruiterRow extends StatelessWidget {
  const _RecruiterRow({required this.rank, required this.row});

  final int rank;
  final TopReferrerRow row;

  @override
  Widget build(BuildContext context) {
    final isPodium = rank <= 3;
    final rankColors = [
      AppColors.warning, // 1st — gold
      AppColors.foregroundSecondary, // 2nd — silver
      const Color(0xFFCD7F32), // 3rd — bronze
    ];
    final rankColor = isPodium ? rankColors[rank - 1] : AppColors.mutedForeground;
    final displayName = row.displayName?.isNotEmpty == true
        ? row.displayName!
        : row.username;

    return Row(
      children: [
        // Rank chip
        SizedBox(
          width: 28,
          child: Text(
            '#$rank',
            style: BrandTypography.mono(
              color: rankColor,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: 10),
        // Avatar
        RivalaAvatar(
          avatarUrl: row.avatarUrl,
          seed: row.username,
          size: 32,
        ),
        const SizedBox(width: 10),
        // Display name + @username
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  color: AppColors.foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '@${row.username}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.mono(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Confirmed count chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            '${row.confirmedCount}',
            style: BrandTypography.mono(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}
