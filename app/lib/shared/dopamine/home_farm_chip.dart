import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/farming_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/glow_pulse.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v17 DE-011 / Phase 1.1 — HomeFarmChip mining-style farming widget.
///
/// Three states with distinct visuals:
///   IDLE     — Teal outline, "Lance ta récolte" CTA
///   FARMING  — Pulsing teal circle with countdown HH:MM:SS
///   READY    — Gold pulsing CTA "Récolter +N R-Coins"
///
/// Built for the home screen top section. Auto-hides for users who
/// haven't completed onboarding (no profile row yet) — failsafe via
/// AsyncValue.when.
class HomeFarmChip extends ConsumerWidget {
  const HomeFarmChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(farmingStateProvider);
    return asyncState.when(
      loading: () => const _SkeletonChip(),
      error: (_, __) => const SizedBox.shrink(),
      data: (state) {
        return switch (state) {
          FarmingIdle() => const _IdleChip(),
          FarmingFarming() => _FarmingChip(state: state),
          FarmingReady() => const _ReadyChip(),
        };
      },
    );
  }
}

class _SkeletonChip extends StatelessWidget {
  const _SkeletonChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _IdleChip extends ConsumerStatefulWidget {
  const _IdleChip();
  @override
  ConsumerState<_IdleChip> createState() => _IdleChipState();
}

class _IdleChipState extends ConsumerState<_IdleChip> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.40),
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _busy ? null : _start,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            child: Row(
              children: [
                _CircleIcon(
                  child: Icon(
                    Icons.eco_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'farm.idle_title'.tr(),
                        style: BrandTypography.display(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'farm.idle_subtitle'.tr(),
                        style: BrandTypography.body(
                          fontSize: 11,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                _busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    unawaited(HapticFeedback.selectionClick());
    try {
      await ref.read(farmingServiceProvider).start();
      ref.invalidate(farmingStateProvider);
      if (!mounted) return;
      RivalaSnackbar.success(context, 'farm.started'.tr());
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _FarmingChip extends StatelessWidget {
  const _FarmingChip({required this.state});
  final FarmingFarming state;

  @override
  Widget build(BuildContext context) {
    final remaining = state.remaining;
    final hh = remaining.inHours.toString().padLeft(2, '0');
    final mm = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final ss = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    final progress = 1.0 -
        (remaining.inSeconds / const Duration(hours: 24).inSeconds.toDouble());

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.40),
          width: 0.8,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
      child: Row(
        children: [
          GlowPulse(
            color: AppColors.primary,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                  ),
                  const Icon(
                    Icons.eco_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'farm.farming_title'.tr(),
                  style: BrandTypography.display(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'farm.farming_subtitle'.tr(
                    namedArgs: {'time': '$hh:$mm:$ss'},
                  ),
                  style: BrandTypography.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyChip extends ConsumerStatefulWidget {
  const _ReadyChip();
  @override
  ConsumerState<_ReadyChip> createState() => _ReadyChipState();
}

class _ReadyChipState extends ConsumerState<_ReadyChip> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withValues(alpha: 0.18),
            AppColors.warning.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.65),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.20),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _busy ? null : _claim,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            child: Row(
              children: [
                GlowPulse(
                  color: AppColors.warning,
                  child: const _CircleIcon(
                    bgColor: AppColors.warning,
                    child: Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.background,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'farm.ready_title'.tr(),
                        style: BrandTypography.display(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'farm.ready_subtitle'.tr(),
                        style: BrandTypography.body(
                          fontSize: 11,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                _busy
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.warning,
                        ),
                      )
                    : Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.warning,
                        size: 24,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _claim() async {
    setState(() => _busy = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final result = await ref.read(farmingServiceProvider).claim();
      ref
        ..invalidate(farmingStateProvider)
        ..invalidate(coinBalanceProvider);
      if (!mounted) return;
      RivalaSnackbar.success(
        context,
        'farm.claimed'.tr(namedArgs: {'amount': '${result.reward}'}),
      );
    } on FarmingException catch (e) {
      if (!mounted) return;
      RivalaSnackbar.warning(
        context,
        e.code == 'not_ready' ? 'farm.not_ready'.tr() : 'farm.error'.tr(),
      );
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.child, this.bgColor});
  final Widget child;
  final Color? bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor ?? AppColors.primary.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}
