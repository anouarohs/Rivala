import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/follow_tier.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// "Premium follow" section on a tipster profile. Renders three tier
/// cards (free / notify / priority), highlights the viewer's current
/// tier and active window, and triggers the SECURITY DEFINER upgrade
/// RPC when the user taps a paid tier.
///
/// LAW-27 RTL: directional padding everywhere; coin amounts and days
/// remaining are wrapped in `Directionality(ltr)` so they stay Latin
/// even in AR layouts.
/// LAW-28: every visible button is wired (free tier shows the current
/// state, paid tiers either upgrade or renew). No silent no-op.
/// LAW-29: skeleton via shimmerless inline spinner while the
/// `followStateProvider` resolves.
/// LAW-31: no blocking animation; the upgrade button shows an inline
/// progress indicator without locking the rest of the screen.
/// LAW-33: emits `tipster.follow_tiers_opened`, `tipster.follow_upgraded`,
/// and `tipster.follow_renewed` analytics events.
class TipsterFollowTiersCard extends ConsumerStatefulWidget {
  const TipsterFollowTiersCard({
    required this.tipsterId,
    required this.tipsterDisplayName,
    super.key,
  });

  final String tipsterId;
  final String tipsterDisplayName;

  @override
  ConsumerState<TipsterFollowTiersCard> createState() =>
      _TipsterFollowTiersCardState();
}

class _TipsterFollowTiersCardState
    extends ConsumerState<TipsterFollowTiersCard> {
  bool _busy = false;
  bool _trackedOpenOnce = false;

  @override
  Widget build(BuildContext context) {
    if (!_trackedOpenOnce) {
      _trackedOpenOnce = true;
      // Defer to post-frame so the analytics event doesn't fire during
      // the synchronous build pass.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.tipsterFollowTiersOpened,
          props: {
            'tipster_id': widget.tipsterId,
          },
        );
      });
    }

    final stateAsync = ref.watch(followStateProvider(widget.tipsterId));

    return Container(
      margin: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'tipsters.follow.section_title'.tr(),
            style: BrandTypography.display(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'tipsters.follow.section_subtitle'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          stateAsync.when(
            data: (state) => _Tiers(
              state: state,
              busy: _busy,
              onUpgrade: _handleUpgrade,
            ),
            loading: () => const _LoadingTiers(),
            error: (_, __) => _Tiers(
              state: FollowState.unfollowed(),
              busy: _busy,
              onUpgrade: _handleUpgrade,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleUpgrade(FollowTier target) async {
    if (_busy) return;
    if (target == FollowTier.free) return;

    setState(() => _busy = true);

    // v18.1.15 — Either<Failure, FollowUpgradeResult>. Left = infra
    // (was the old `on Object` catch-all). Right = business result
    // including success + the existing typed errorCode.
    final repo = ref.read(tipsterRepositoryProvider);
    final outcome = await repo.upgradeFollowTier(
      tipsterId: widget.tipsterId,
      tier: target,
    );

    if (!mounted) {
      return;
    }

    outcome.match(
      (failure) {
        _showSnackBar(
          'tipsters.follow.error_generic'.tr(),
          tone: _Tone.error,
        );
      },
      (result) {
        if (result.success) {
          // Refresh the follow state so the active window updates without
          // an extra round-trip from the screen.
          ref.invalidate(followStateProvider(widget.tipsterId));

          final analytics = ref.read(analyticsServiceProvider);
          analytics.track(
            result.isRenewal
                ? AnalyticsEvents.tipsterFollowRenewed
                : AnalyticsEvents.tipsterFollowUpgraded,
            props: {
              'tipster_id': widget.tipsterId,
              'tier': target.wire,
              'cost': result.cost,
            },
          );

          _showSnackBar(
            'tipsters.follow.success_toast'.tr(
              namedArgs: {
                'tier': 'tipsters.follow.${target.i18nSuffix}.title'.tr(),
                'days': '${target.durationDays}',
              },
            ),
            tone: _Tone.success,
          );
        } else {
          _handleUpgradeError(result);
        }
      },
    );

    if (mounted) setState(() => _busy = false);
  }

  void _handleUpgradeError(FollowUpgradeResult result) {
    switch (result.errorCode) {
      case 'INSUFFICIENT_COINS':
        _showSnackBar(
          'tipsters.follow.error_insufficient'.tr(
            namedArgs: {'missing': '${result.missingCoins ?? 0}'},
          ),
          tone: _Tone.warning,
          action: SnackBarAction(
            label: 'tipsters.follow.cta_top_up'.tr(),
            textColor: AppColors.warning,
            onPressed: () => context.push('/store'),
          ),
        );
        break;
      case 'CANNOT_FOLLOW_SELF':
        _showSnackBar(
          'tipsters.follow.error_self'.tr(),
          tone: _Tone.warning,
        );
        break;
      case 'NOT_AUTHENTICATED':
      case 'PROFILE_NOT_FOUND':
      case 'INVALID_TIER':
      case 'UNEXPECTED_PAYLOAD':
      default:
        _showSnackBar(
          'tipsters.follow.error_generic'.tr(),
          tone: _Tone.error,
        );
    }
  }

  void _showSnackBar(
    String message, {
    required _Tone tone,
    SnackBarAction? action,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: switch (tone) {
          _Tone.success => AppColors.profit.withValues(alpha: 0.92),
          _Tone.warning => AppColors.warning.withValues(alpha: 0.92),
          _Tone.error => AppColors.loss.withValues(alpha: 0.92),
        },
        action: action,
      ),
    );
  }
}

enum _Tone { success, warning, error }

class _LoadingTiers extends StatelessWidget {
  const _LoadingTiers();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _Tiers extends StatelessWidget {
  const _Tiers({
    required this.state,
    required this.busy,
    required this.onUpgrade,
  });

  final FollowState state;
  final bool busy;
  final ValueChanged<FollowTier> onUpgrade;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final tier in [
          FollowTier.free,
          FollowTier.notify,
          FollowTier.priority,
        ])
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 10),
            child: _TierCard(
              tier: tier,
              state: state,
              busy: busy,
              onTap: () => onUpgrade(tier),
            ),
          ),
      ],
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.state,
    required this.busy,
    required this.onTap,
  });

  final FollowTier tier;
  final FollowState state;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = state.tier == tier && state.isPaidActive;
    final isFree = tier == FollowTier.free;
    final accent = _accentFor(tier);
    final cost = tier.costCoins;

    final ctaLabelKey = isFree
        ? (state.tier == FollowTier.free
            ? 'tipsters.follow.cta_free_default'
            : 'tipsters.follow.cta_free_downgrade')
        : isActive
            ? 'tipsters.follow.cta_renew'
            : 'tipsters.follow.cta_upgrade';

    return Container(
      decoration: BoxDecoration(
        color: isActive
            ? accent.withValues(alpha: 0.1)
            : AppColors.surface3.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? accent.withValues(alpha: 0.6)
              : AppColors.surface3.withValues(alpha: 0.7),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'tipsters.follow.${tier.i18nSuffix}.title'.tr(),
                  style: BrandTypography.mono(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              if (cost > 0)
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    'tipsters.follow.cost'.tr(
                      namedArgs: {'coins': '$cost'},
                    ),
                    style: BrandTypography.mono(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'tipsters.follow.${tier.i18nSuffix}.description'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (isActive) ...[
            const SizedBox(height: 6),
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Text(
                'tipsters.follow.active_until'.tr(
                  namedArgs: {'days': '${state.daysRemaining}'},
                ),
                style: BrandTypography.mono(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
          if (!isFree) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: busy ? null : onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : Text(
                        ctaLabelKey.tr(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                ctaLabelKey.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _accentFor(FollowTier tier) {
    switch (tier) {
      case FollowTier.free:
        return AppColors.mutedForeground;
      case FollowTier.notify:
        return AppColors.primary;
      case FollowTier.priority:
        return AppColors.divElite;
    }
  }
}
