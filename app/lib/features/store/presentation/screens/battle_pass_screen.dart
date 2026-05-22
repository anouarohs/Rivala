import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/store/data/battle_pass_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// v17 P1-4 — WC2026 Battle Pass screen.
///
/// Visual design pulls from 2026 references:
///   - Apple Liquid Glass iOS 26 (translucent layered surfaces)
///   - Battle pass conventions (Fortnite / Apex / Pokemon Champions):
///     two-track layout (free/premium), tier nodes with rarity glow,
///     central legendary card slightly larger.
///   - Rivala brand: dark navy bg + teal accents + gold for premium.
///
/// Layout structure (top → bottom):
///   1. Hero header — pass name, days remaining, current tier
///   2. XP progress bar with "Tier X → Tier X+1" countdown
///   3. Premium status banner (CTA "Unlock $9.99" or "Premium ✓")
///   4. Horizontal tier track — slanted parallelogram cards, 2 rows
///      (free top / premium bottom), legendary tier 60 in gold burst
class BattlePassScreen extends ConsumerWidget {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBundle = ref.watch(activeBattlePassProvider);

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: asyncBundle.when(
          loading: () => const _BattlePassSkeleton(),
          error: (e, _) => Center(
            child: EmptyStateWidget(
              icon: Icons.error_outline,
              title: 'battle_pass.error_title'.tr(),
              subtitle: 'battle_pass.error_subtitle'.tr(),
            ),
          ),
          data: (bundle) {
            if (bundle == null) {
              return Center(
                child: EmptyStateWidget(
                  icon: Icons.event_busy_rounded,
                  title: 'battle_pass.no_pass_title'.tr(),
                  subtitle: 'battle_pass.no_pass_subtitle'.tr(),
                ),
              );
            }
            return _BattlePassBody(bundle: bundle);
          },
        ),
      ),
    );
  }
}

class _BattlePassSkeleton extends StatelessWidget {
  const _BattlePassSkeleton();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const ShimmerCard(
              width: double.infinity, height: 160, borderRadius: 20),
          const SizedBox(height: 16),
          const ShimmerCard(
              width: double.infinity, height: 56, borderRadius: 16),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: 8,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, __) => const ShimmerCard(
                width: double.infinity,
                height: 96,
                borderRadius: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BattlePassBody extends ConsumerWidget {
  const _BattlePassBody({required this.bundle});
  final BattlePassBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _HeroHeader(bundle: bundle),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
          sliver: SliverToBoxAdapter(child: _ProgressBar(bundle: bundle)),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
          sliver: SliverToBoxAdapter(child: _PremiumBanner(bundle: bundle)),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
          sliver: SliverList.separated(
            itemCount: bundle.tiers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, idx) => _TierRow(
              tier: bundle.tiers[idx],
              bundle: bundle,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.bundle});
  final BattlePassBundle bundle;

  @override
  Widget build(BuildContext context) {
    final remaining = bundle.pass.remaining;
    final days = remaining.inDays;
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F2733),
            Color(0xFF071018),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.goldBrand.withValues(alpha: 0.30),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldBrand.withValues(alpha: 0.10),
            blurRadius: 30,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldBrand.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.goldBrand.withValues(alpha: 0.40),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  'battle_pass.season_label'.tr(),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.goldBrand,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const Spacer(),
              if (days > 0)
                Text(
                  'battle_pass.days_remaining'.tr(namedArgs: {'days': '$days'}),
                  style: BrandTypography.mono(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bundle.pass.nameFr,
            style: BrandTypography.display(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            bundle.pass.descriptionFr ?? '',
            style: BrandTypography.body(
              fontSize: 12,
              color: AppColors.mutedForeground,
              height: 1.4,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).moveY(begin: -8, end: 0);
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.bundle});
  final BattlePassBundle bundle;

  @override
  Widget build(BuildContext context) {
    final cur = bundle.currentTier;
    final next = (cur + 1).clamp(1, bundle.pass.totalTiers);
    final progress = bundle.progressToNextTier();
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.16),
                ),
                child: Text(
                  '$cur',
                  style: BrandTypography.mono(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'battle_pass.tier_label'.tr(
                        namedArgs: {'tier': '$cur'},
                      ),
                      style: BrandTypography.display(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'battle_pass.next_tier_label'.tr(
                        namedArgs: {'next': '$next'},
                      ),
                      style: BrandTypography.body(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.toDouble(),
              minHeight: 6,
              backgroundColor: AppColors.primary.withValues(alpha: 0.10),
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumBanner extends ConsumerWidget {
  const _PremiumBanner({required this.bundle});
  final BattlePassBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = bundle.progress?.isPremium ?? false;
    if (isPremium) {
      return Container(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.goldBrand.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.goldBrand.withValues(alpha: 0.40),
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.goldBrand,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'battle_pass.premium_active'.tr(),
                style: BrandTypography.display(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldBrand,
                ),
              ),
            ),
          ],
        ),
      );
    }
    final price = bundle.pass.iapPriceUsd?.toStringAsFixed(2) ?? '9.99';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _onUnlockTap(context, ref),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.goldBrand.withValues(alpha: 0.18),
                AppColors.goldBrand.withValues(alpha: 0.04),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.goldBrand.withValues(alpha: 0.55),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldBrand.withValues(alpha: 0.18),
                blurRadius: 16,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.goldBrand,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'battle_pass.unlock_title'.tr(),
                      style: BrandTypography.display(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldBrand,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'battle_pass.unlock_subtitle'.tr(
                        namedArgs: {'price': '\$$price'},
                      ),
                      style: BrandTypography.body(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.goldBrand,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onUnlockTap(BuildContext context, WidgetRef ref) {
    HapticFeedback.selectionClick();
    // Wire-up to existing IAP flow comes in a separate ship. For now,
    // clear feedback so the BLOCKED humain SKU dependency is visible.
    RivalaSnackbar.info(context, 'battle_pass.unlock_pending'.tr());
  }
}

class _TierRow extends ConsumerWidget {
  const _TierRow({required this.tier, required this.bundle});
  final BattlePassTier tier;
  final BattlePassBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = bundle.progress;
    final reached = progress != null && progress.currentTier >= tier.tierNumber;
    final isLegendary = tier.isLegendary;
    final accent = isLegendary ? AppColors.goldBrand : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.surface2,
        border: Border.all(
          color: reached ? accent.withValues(alpha: 0.55) : AppColors.border,
          width: reached ? 1.0 : 0.5,
        ),
        boxShadow: isLegendary
            ? [
                BoxShadow(
                  color: AppColors.goldBrand.withValues(alpha: 0.20),
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
      child: Row(
        children: [
          _TierNumberBadge(
            tier: tier,
            reached: reached,
            isLegendary: isLegendary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _RewardLine(
                  label: 'battle_pass.free'.tr(),
                  reward: tier.freeReward,
                  reached: reached,
                  claimed: progress?.isFreeClaimed(tier.tierNumber) ?? false,
                  premiumLocked: false,
                  onClaim: progress != null && reached
                      ? () => _claim(context, ref, 'free')
                      : null,
                ),
                const SizedBox(height: 6),
                _RewardLine(
                  label: 'battle_pass.premium'.tr(),
                  reward: tier.premiumReward,
                  reached: reached,
                  claimed: progress?.isPremiumClaimed(tier.tierNumber) ?? false,
                  premiumLocked: !(progress?.isPremium ?? false),
                  onClaim: progress != null && reached && (progress.isPremium)
                      ? () => _claim(context, ref, 'premium')
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _claim(BuildContext context, WidgetRef ref, String track) async {
    HapticFeedback.mediumImpact();
    final repo = ref.read(battlePassRepositoryProvider);
    try {
      final result = await repo.claimTier(tier: tier.tierNumber, track: track);
      if (!context.mounted) return;
      ref
        ..invalidate(activeBattlePassProvider)
        ..invalidate(coinBalanceProvider);
      RivalaSnackbar.success(
        context,
        'battle_pass.claimed'.tr(
          namedArgs: {'amount': '${result.coinsCredited}'},
        ),
      );
    } on BattlePassException catch (e) {
      if (!context.mounted) return;
      RivalaSnackbar.warning(
        context,
        'battle_pass.error_${e.code}'.tr(),
      );
    } on Object catch (e) {
      if (!context.mounted) return;
      RivalaSnackbar.error(context, '$e');
    }
  }
}

class _TierNumberBadge extends StatelessWidget {
  const _TierNumberBadge({
    required this.tier,
    required this.reached,
    required this.isLegendary,
  });
  final BattlePassTier tier;
  final bool reached;
  final bool isLegendary;

  @override
  Widget build(BuildContext context) {
    final accent = isLegendary ? AppColors.goldBrand : AppColors.primary;
    return Container(
      width: isLegendary ? 56 : 48,
      height: isLegendary ? 56 : 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: reached
            ? LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.30),
                  accent.withValues(alpha: 0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: reached ? null : AppColors.surface3,
        border: Border.all(
          color: accent.withValues(alpha: reached ? 0.55 : 0.20),
          width: 0.8,
        ),
      ),
      child: isLegendary
          ? const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.goldBrand,
              size: 22,
            )
          : Text(
              '${tier.tierNumber}',
              style: BrandTypography.mono(
                fontSize: tier.tierNumber >= 10 ? 14 : 16,
                fontWeight: FontWeight.w900,
                color: reached ? accent : AppColors.mutedForeground,
              ),
            ),
    );
  }
}

class _RewardLine extends StatelessWidget {
  const _RewardLine({
    required this.label,
    required this.reward,
    required this.reached,
    required this.claimed,
    required this.premiumLocked,
    required this.onClaim,
  });

  final String label;
  final Map<String, dynamic>? reward;
  final bool reached;
  final bool claimed;
  final bool premiumLocked;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    final coins = (reward?['coins'] as num?)?.toInt() ?? 0;
    final hasReward = reward != null &&
        (coins > 0 ||
            reward!['cosmetic_pack'] != null ||
            reward!['badge_code'] != null);
    final state = !hasReward
        ? _State.empty
        : !reached
            ? _State.locked
            : claimed
                ? _State.claimed
                : premiumLocked
                    ? _State.premiumLocked
                    : _State.claimable;

    return Row(
      children: [
        Container(
          width: 50,
          padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: state == _State.claimable
                ? AppColors.primary.withValues(alpha: 0.16)
                : AppColors.surface3,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: BrandTypography.mono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: state == _State.claimable
                  ? AppColors.primary
                  : AppColors.mutedForeground,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: _rewardText(state, coins, reward)),
        const SizedBox(width: 6),
        _trailingButton(state),
      ],
    );
  }

  Widget _rewardText(_State state, int coins, Map<String, dynamic>? reward) {
    if (state == _State.empty) {
      return Text(
        '—',
        style: BrandTypography.body(
          fontSize: 12,
          color: AppColors.mutedForeground,
        ),
      );
    }
    final cosmetic = reward?['cosmetic_pack'] as String?;
    final badge = reward?['badge_code'] as String?;
    final segments = <String>[];
    if (coins > 0) segments.add('+$coins R-Coins');
    if (cosmetic != null) segments.add('🎨 $cosmetic');
    if (badge != null) segments.add('🏆 $badge');
    return Text(
      segments.join(' · '),
      style: BrandTypography.body(
        fontSize: 12,
        color: state == _State.claimed
            ? AppColors.mutedForeground
            : AppColors.foreground,
        height: 1.3,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _trailingButton(_State state) {
    return switch (state) {
      _State.empty => const SizedBox.shrink(),
      _State.locked => Icon(
          Icons.lock_outline_rounded,
          size: 16,
          color: AppColors.mutedForeground.withValues(alpha: 0.6),
        ),
      _State.claimed => const Icon(
          Icons.check_circle_rounded,
          size: 18,
          color: AppColors.profit,
        ),
      _State.premiumLocked => const Icon(
          Icons.workspace_premium_rounded,
          size: 16,
          color: AppColors.goldBrand,
        ),
      _State.claimable => SizedBox(
          height: 30,
          child: ElevatedButton(
            onPressed: onClaim,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 0,
              ),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: Text(
              'battle_pass.claim_cta'.tr(),
              style: BrandTypography.display(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
    };
  }
}

enum _State { empty, locked, claimed, premiumLocked, claimable }
