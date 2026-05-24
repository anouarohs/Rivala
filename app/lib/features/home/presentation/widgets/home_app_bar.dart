import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/number_format.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/streak_multiplier_badge.dart';

/// Home top app bar — glass capsule with RivalaLogo, optional LIVE badge,
/// coin balance chip, streak multiplier badge, and notifications bell.
///
/// Extracted from home_screen.dart in v18.0.9 (pure cut — no behavioural
/// change). Sub-pieces live in this file too: [LiveBadge],
/// [CoinBalanceChip], [NotificationBellButton].
class RivalaAppBar extends ConsumerWidget {
  const RivalaAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(coinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;
    final liveMatchesAsync = ref.watch(watchLiveMatchesProvider);
    final hasLive = liveMatchesAsync.valueOrNull?.isNotEmpty ?? false;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.85),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              Row(
                children: [
                  const RivalaLogo(size: 22),
                  if (hasLive) ...[
                    const SizedBox(width: 10),
                    const LiveBadge(),
                  ],
                ],
              ),
              const Spacer(),
              CoinBalanceChip(balance: balance),
              const SizedBox(width: 6),
              const StreakMultiplierBadge(dense: true),
              const SizedBox(width: 6),
              NotificationBellButton(
                unreadCount: unreadCount,
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bell icon with a small unread-count pill (clamps at "99+").
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppColors.mutedForeground,
            size: 22,
          ),
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.loss,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.background,
                  width: 1.5,
                ),
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Center(
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Small red "LIVE" badge with a pulsing dot. Rendered to the right of
/// the RivalaLogo when any live match is in flight.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.loss.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.loss.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.loss,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.loss.withValues(alpha: 0.6),
                  blurRadius: 4,
                ),
              ],
            ),
          ).animate(onPlay: (controller) => controller.repeat()).fade(
                begin: 0.4,
                end: 1,
                duration: 900.ms,
              ),
          const SizedBox(width: 5),
          Text(
            'LIVE',
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: AppColors.loss,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.15);
  }
}

/// Glass chip showing the user coin balance with bolt icon. Taps push to
/// `/profile/store`. Animates from 0 → current balance on first render
/// for a quick dopamine count-up.
class CoinBalanceChip extends StatelessWidget {
  const CoinBalanceChip({super.key, required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/profile/store'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.warning,
                  size: 15,
                ),
                const SizedBox(width: 5),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: balance),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, animatedBalance, _) {
                    return Text(
                      NumberFormatRivala.compactCoins(animatedBalance),
                      style: BrandTypography.mono(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warning,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
