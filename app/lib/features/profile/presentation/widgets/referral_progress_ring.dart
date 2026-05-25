import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/referrals_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/count_up.dart';

/// "X / N friends signed up" progress ring shown next to a milestone
/// callout (e.g. "5 confirmed → 5000 R-Coins bonus").
///
/// v18.1.3 — shipped per the v18.0.15 brief directive: referral
/// progress visualization beats a flat counter for engagement.
class ReferralProgressRing extends ConsumerWidget {
  const ReferralProgressRing({
    super.key,
    this.milestone = 5,
    this.milestoneBonus = 5000,
    this.size = 96,
  });

  /// The next milestone threshold (default 5 confirmed referrals).
  final int milestone;

  /// R-Coin bonus awarded at the milestone (display-only — actual
  /// payout is server-side in the apply-referral EF).
  final int milestoneBonus;

  /// Ring outer diameter in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(myReferralStatsProvider);

    return statsAsync.when(
      data: (stats) => _RingDisplay(
        stats: stats,
        milestone: milestone,
        milestoneBonus: milestoneBonus,
        size: size,
      ),
      loading: () => _RingDisplay(
        stats: const ReferralStats(
          confirmedCount: 0,
          pendingCount: 0,
          lifetimeEarned: 0,
        ),
        milestone: milestone,
        milestoneBonus: milestoneBonus,
        size: size,
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _RingDisplay extends StatelessWidget {
  const _RingDisplay({
    required this.stats,
    required this.milestone,
    required this.milestoneBonus,
    required this.size,
  });

  final ReferralStats stats;
  final int milestone;
  final int milestoneBonus;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reached = stats.confirmedCount >= milestone;
    final accent = reached ? AppColors.warning : AppColors.primary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Animated ring + count
        SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (stats.confirmedCount / milestone).clamp(0.0, 1.0),
            ),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Ring backdrop + foreground arc
                  CustomPaint(
                    size: Size(size, size),
                    painter: _RingPainter(
                      progress: progress,
                      backdrop: AppColors.surface3,
                      foreground: accent,
                    ),
                  ),
                  // Centre count — CountUp for the dopamine pulse
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CountUp(
                        value: stats.confirmedCount,
                        style: BrandTypography.display(
                          fontSize: size * 0.30,
                          fontWeight: FontWeight.w900,
                          color: AppColors.foreground,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        '/ $milestone',
                        style: BrandTypography.mono(
                          fontSize: size * 0.11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedForeground,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 18),

        // Milestone copy + reward callout
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                reached ? 'MILESTONE UNLOCKED' : 'NEXT MILESTONE',
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  color: accent.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                reached
                    ? '+$milestoneBonus R-Coins claimed'
                    : '$milestone friends → +$milestoneBonus R-Coins',
                style: BrandTypography.display(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.foreground,
                  height: 1.25,
                ),
              ),
              if (stats.pendingCount > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${stats.pendingCount} signed up — waiting first pick',
                  style: BrandTypography.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedForeground,
                    height: 1.3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.backdrop,
    required this.foreground,
  });

  final double progress;
  final Color backdrop;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 6;
    final rect = Rect.fromCircle(center: centre, radius: radius);

    // Backdrop (full circle)
    final backdropPaint = Paint()
      ..color = backdrop.withValues(alpha: 0.7)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(centre, radius, backdropPaint);

    // Foreground arc (clockwise from 12 o'clock)
    final fgPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          foreground.withValues(alpha: 0.7),
          foreground,
        ],
      ).createShader(rect)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.backdrop != backdrop ||
      old.foreground != foreground;
}
