import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/power_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/led_matrix_text.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v18.0.6 — POWER chip. Premium minimalist single-tile design:
///   • 3-slot dotted progress (S1 / S2 / S3) with check states
///   • Pulse ring (1.2s scale loop) around centered countdown
///   • Anton mono countdown when on cooldown
///   • Single "CHARGE NOW" CTA when ready (rewarded ad on mobile)
///   • "POWER TRIPLE ⚡" celebration when cycle complete
///
/// Replaces the old 24h cycle with the on-brand POWER metaphor —
/// the on-brand POWER metaphor — energy flowing into your Rivala account.
class HomePowerChip extends ConsumerStatefulWidget {
  const HomePowerChip({super.key});

  @override
  ConsumerState<HomePowerChip> createState() => _HomePowerChipState();
}

class _HomePowerChipState extends ConsumerState<HomePowerChip> {
  Timer? _ticker;
  bool _busy = false;
  // Re-trigger build every second so the countdown derived from
  // (state.nextSlotAt - DateTime.now()) stays fresh. Cheap setState
  // on a single widget — no list rebuild.
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(powerStateProvider);
    return asyncState.when(
      loading: () => const _SkeletonChip(),
      error: (_, __) => const SizedBox.shrink(),
      data: (state) {
        // Compute remaining seconds from the server-anchored nextSlotAt
        // so the countdown is always accurate, even across claim/refresh
        // round-trips. _tick triggers a 1-second rebuild cadence.
        final remaining =
            state.nextSlotAt.difference(DateTime.now()).inSeconds;
        return _PowerCard(
          state: state,
          secondsRemaining: remaining < 0 ? 0 : remaining,
          busy: _busy,
          onCharge: _claim,
        );
      },
    );
  }

  Future<void> _claim() async {
    setState(() => _busy = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      // TODO(v18.1): show a real rewarded ad here on mobile (kIsWeb skips).
      //   final adWatched = kIsWeb ? false : await AdsService.showRewarded();
      //   For v18.0.6 we credit the full reward — ad infra wires later.
      final claim = await ref.read(powerServiceProvider).claim(adWatched: true);

      // Force-refresh the provider so the new cooldown state is picked up
      // immediately (refresh > invalidate: refresh awaits the new value).
      ref.invalidate(coinBalanceProvider);
      // ignore: unused_result
      ref.refresh(powerStateProvider);

      if (!mounted) return;
      if (claim.cycleComplete) {
        unawaited(HapticFeedback.heavyImpact());
        RivalaSnackbar.success(
          context,
          'power.triple_complete'.tr(
            namedArgs: {'amount': '${claim.reward + claim.cycleBonus}'},
          ),
        );
      } else {
        RivalaSnackbar.success(
          context,
          'power.charged'.tr(namedArgs: {'amount': '${claim.reward}'}),
        );
      }
    } on PowerException catch (e) {
      if (!mounted) return;
      RivalaSnackbar.warning(
        context,
        'power.error_${e.code}'.tr(),
      );
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _PowerCard extends StatefulWidget {
  const _PowerCard({
    required this.state,
    required this.secondsRemaining,
    required this.busy,
    required this.onCharge,
  });

  final PowerState state;
  final int secondsRemaining;
  final bool busy;
  final Future<void> Function() onCharge;

  @override
  State<_PowerCard> createState() => _PowerCardState();
}

class _PowerCardState extends State<_PowerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final ready = s.kind == PowerStateKind.ready;
    final complete = s.kind == PowerStateKind.cycleComplete;
    final accent = complete ? AppColors.goldBrand : AppColors.primary;

    final hh = (widget.secondsRemaining ~/ 3600).toString().padLeft(2, '0');
    final mm = ((widget.secondsRemaining ~/ 60) % 60).toString().padLeft(2, '0');
    final ss = (widget.secondsRemaining % 60).toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: 0.30),
          width: 0.8,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header row: ⚡ POWER · Slot N / 3 ─────────────────────
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 16, color: accent),
              const SizedBox(width: 6),
              Text(
                'power.title'.tr(),
                style: BrandTypography.display(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accent,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              Text(
                'power.slot_label'.tr(namedArgs: {
                  'n': '${math.min(s.slotIndex + 1, s.slotsTotal)}',
                  'total': '${s.slotsTotal}',
                }),
                style: BrandTypography.body(
                  fontSize: 11,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Slot dots progress ──────────────────────────────────
          _SlotDots(
            slotsCompleted: s.slotIndex,
            slotsTotal: s.slotsTotal,
            accent: accent,
          ),
          const SizedBox(height: 14),

          // ── Center display: countdown OR reward number ─────────
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final scale = 1.0 + (_pulse.value * 0.04);
              return Transform.scale(
                scale: ready ? scale : 1.0,
                child: SizedBox(
                  width: double.infinity,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: ready ? 0.10 : 0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accent.withValues(alpha: ready ? 0.50 : 0.20),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          22, 10, 22, 10),
                      // S102 — three display roles on one board:
                      //   cooldown  → stadium LED matrix (the "next block"
                      //               tick belongs to the arena screen)
                      //   ready     → Archivo speed (a reward moment)
                      //   complete  → display type (a WORD, not a tick)
                      child: complete
                          ? Text(
                              'power.cycle_done'.tr(),
                              style: BrandTypography.display(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: accent,
                                letterSpacing: 1.6,
                              ),
                            )
                          : ready
                              ? Text(
                                  '+${s.nextReward}',
                                  style: BrandTypography.speed(
                                    fontSize: 22,
                                    color: accent,
                                    letterSpacing: 1.0,
                                  ),
                                )
                              : LedMatrixText(
                                  '$hh:$mm:$ss',
                                  color: accent,
                                  dotSize: 2.8,
                                ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          Text(
            ready
                ? 'power.next_reward'.tr(namedArgs: {
                    'n': '${s.nextReward}',
                  })
                : complete
                    ? 'power.next_cycle_in'.tr(namedArgs: {
                        'time': '$hh:$mm',
                      })
                    : 'power.cooldown_subtitle'.tr(),
            style: BrandTypography.body(
              fontSize: 11,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 14),

          // ── CTA ───────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: ready && !widget.busy ? widget.onCharge : null,
              style: FilledButton.styleFrom(
                backgroundColor: ready ? accent : AppColors.surface3,
                foregroundColor:
                    ready ? AppColors.background : AppColors.mutedForeground,
                disabledBackgroundColor: AppColors.surface3,
                disabledForegroundColor: AppColors.mutedForeground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: widget.busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      ready
                          ? 'power.charge_now'.tr()
                          : complete
                              ? 'power.cycle_complete_cta'.tr()
                              : 'power.cooldown_cta'.tr(),
                      style: BrandTypography.display(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: ready
                            ? AppColors.background
                            : AppColors.mutedForeground,
                        letterSpacing: 1.4,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotDots extends StatelessWidget {
  const _SlotDots({
    required this.slotsCompleted,
    required this.slotsTotal,
    required this.accent,
  });

  final int slotsCompleted;
  final int slotsTotal;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(slotsTotal * 2 - 1, (i) {
        if (i.isOdd) {
          // connector line
          final filled = (i ~/ 2) < slotsCompleted;
          return Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
              decoration: BoxDecoration(
                color: filled
                    ? accent.withValues(alpha: 0.7)
                    : AppColors.borderTranslucent,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          );
        }
        final idx = i ~/ 2;
        final done = idx < slotsCompleted;
        final isNext = idx == slotsCompleted && slotsCompleted < slotsTotal;
        return Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: done
                ? accent
                : isNext
                    ? accent.withValues(alpha: 0.18)
                    : AppColors.surface3,
            shape: BoxShape.circle,
            border: Border.all(
              color: isNext
                  ? accent.withValues(alpha: 0.6)
                  : done
                      ? accent
                      : AppColors.borderTranslucent,
              width: isNext ? 1.4 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
              : Text(
                  '${idx + 1}',
                  style: BrandTypography.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isNext ? accent : AppColors.mutedForeground,
                  ),
                ),
        );
      }),
    );
  }
}

class _SkeletonChip extends StatelessWidget {
  const _SkeletonChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
      height: 156,
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderTranslucent,
          width: 0.8,
        ),
      ),
    );
  }
}
