import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_leaderboard_card.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_progress_ring.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ReferralCard extends ConsumerStatefulWidget {
  const ReferralCard(
      {required this.referralCode, required this.isOwnProfile, super.key});
  final String? referralCode;
  final bool isOwnProfile;

  @override
  ConsumerState<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends ConsumerState<ReferralCard> {
  final TextEditingController _codeController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.isOwnProfile) return const SizedBox.shrink();

    // S114 (D7) — the pitch used to hard-code « 500 / 200 » in French while
    // the server paid 250/100, and claimed the referee is paid at first win
    // when they're really paid at code application. Amounts now descend
    // from the same flags the server reads (0158); fallbacks = the seeds.
    final rewardReferrer = int.tryParse(
          ref
                  .watch(featureFlagProvider('referral_reward_referrer_coins'))
                  .valueOrNull ??
              '',
        ) ??
        250;
    final rewardReferee = int.tryParse(
          ref
                  .watch(featureFlagProvider('referral_reward_referee_coins'))
                  .valueOrNull ??
              '',
        ) ??
        100;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface2,
            AppColors.surface3.withValues(alpha: 0.5)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people_alt_outlined,
                  color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Text(
                'profile.referral.title'.tr(),
                style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
              const Spacer(),
              _Badge(
                  label: 'profile.referral.badge'.tr(), color: AppColors.goldBrand),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'profile.referral.pitch'.tr(namedArgs: {
              'referrer': '$rewardReferrer',
              'referee': '$rewardReferee',
            }),
            style: const TextStyle(
                color: AppColors.mutedForeground, fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Own Code Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceHover),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('profile.referral.your_code'.tr(),
                        style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      // S114 — never display a FAKE code (the old
                      // 'PIONNIER-001' placeholder read as real, LAW-28).
                      widget.referralCode ?? '—',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 1),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy,
                      color: AppColors.primary, size: 20),
                  onPressed: () {
                    unawaited(HapticFeedback.lightImpact());
                    Clipboard.setData(
                        ClipboardData(text: widget.referralCode ?? ''));
                    RivalaSnackbar.success(
                        context, 'profile.referral.code_copied'.tr());
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined,
                      color: AppColors.foreground, size: 20),
                  onPressed: () {
                    unawaited(HapticFeedback.selectionClick());
                    _shareReferral();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // v18.3.0 — Security Circle mining-boost banner. Closes the
          // visual loop between the referral arm and the mining arm
          // (the moat center per S89 §2): inviting friends visibly
          // boosts your POWER mining. Pi-Network Security-Circle framing.
          const _MiningBoostBanner(),
          const SizedBox(height: 16),

          // v18.1.3 — Progress ring showing the current user's confirmed
          // referrals vs the next milestone bonus. Animates on update.
          const ReferralProgressRing(),
          const SizedBox(height: 16),

          // v18.1.3 — Gamified leaderboard tile (top 5 all-time).
          // Per GrowSurf 2026: gamified leaderboards lift referral
          // volume by +45%.
          const ReferralLeaderboardCard(),

          const SizedBox(height: 20),
          const Divider(color: AppColors.surface3),
          const SizedBox(height: 12),

          // Enter Code Section
          Text(
            'profile.referral.been_referred'.tr(),
            style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    hintText: 'profile.referral.code_hint'.tr(),
                    filled: true,
                    fillColor: AppColors.surface3,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  style: const TextStyle(
                      color: AppColors.foreground, fontSize: 14),
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              RivalaButton(
                label: 'profile.referral.apply_cta'.tr(),
                isLoading: _isSubmitting,
                size: RivalaButtonSize.medium,
                expand: false,
                onPressed: _isSubmitting ? null : _applyCode,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _shareReferral() async {
    final code = widget.referralCode;
    if (code == null || code.isEmpty) {
      RivalaSnackbar.warning(
          context, 'profile.referral.code_unavailable'.tr());
      return;
    }
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'profile.referral.share_subject'.tr(),
      text: 'profile.referral.share_text'.tr(namedArgs: {'code': code}),
      errorFallback: 'profile.referral.share_failed'.tr(),
    );
  }

  Future<void> _applyCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final supabase = ref.read(supabaseClientProvider);
      final response = await supabase.rpc<Map<String, dynamic>>(
        'apply_referral_code',
        params: {'p_code': code},
      );

      if (mounted) {
        unawaited(
          showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: AppColors.surface2,
              title: Text('profile.referral.apply_success_title'.tr(),
                  style: const TextStyle(color: AppColors.primary)),
              content: Text('profile.referral.apply_success_body'.tr(
                  namedArgs: {'coins': '${response['bonus_received']}'})),
              actions: [
                RivalaButton(
                  label: 'profile.referral.apply_success_cta'.tr(),
                  variant: RivalaButtonVariant.ghost,
                  size: RivalaButtonSize.small,
                  expand: false,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
        _codeController.clear();
      }
    } on Exception {
      // S114 — the raw `Error: $e` leak exposed Postgres exception text to
      // the player (LAW-27 + ugly). Generic, localized failure instead.
      if (mounted) {
        RivalaSnackbar.error(context, 'common.error_generic'.tr());
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

/// v18.3.0 — Security Circle mining-boost banner. Reads the live
/// network boost from [miningDashboardProvider] (migration 0124/0126)
/// and shows the user that their referral circle compounds their POWER
/// mining. Pi-Network Security-Circle framing, football-native. When
/// the user has no boost yet (0 confirmed referrals), shows a
/// call-to-action variant instead of an empty state.
class _MiningBoostBanner extends ConsumerWidget {
  const _MiningBoostBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(miningDashboardProvider);
    final dashboard = dashboardAsync.valueOrNull ?? MiningDashboard.empty;
    final hasBoost = dashboard.hasNetworkBoost;
    final accent = hasBoost ? AppColors.accent : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              'assets/badges/glyphs/rocket.svg',
              width: 16,
              height: 16,
              colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
              placeholderBuilder: (_) => const SizedBox(width: 16),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'profile.referral.boost_title'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: accent,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hasBoost
                      ? 'profile.referral.boost_active'.tr(
                          namedArgs: {
                            'pct': '${dashboard.boostPercent}',
                            'count': '${dashboard.confirmedReferrals}',
                          },
                        )
                      : 'profile.referral.boost_cta'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (hasBoost) ...[
            const SizedBox(width: 10),
            Text(
              '+${dashboard.boostPercent}%',
              style: BrandTypography.display(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900),
      ),
    );
  }
}
