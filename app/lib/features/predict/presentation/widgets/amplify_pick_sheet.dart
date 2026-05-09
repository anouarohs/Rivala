import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/amplified_pick.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';

/// Bottom sheet that lets a tipster pay coins to amplify a public pending
/// pick. Three tiers (1h / 6h / 24h) → server-side debit + ledger row.
///
/// LAW-26: costs/durations come from the AmplifyDuration enum (mirror) but
/// the success payload is the source of truth for the snackbar copy.
/// LAW-27: directional padding, Latin numerics forced for the cost line.
/// LAW-28: every visible CTA is wired or hidden.
/// LAW-31: inline button spinner; the rest of the sheet stays interactive.
/// LAW-33: emits 4 typed analytics events.
///
/// Usage:
///   await showModalBottomSheet(
///     context: context,
///     isScrollControlled: true,
///     backgroundColor: Colors.transparent,
///     builder: (_) => AmplifyPickSheet(predictionId: id),
///   );
class AmplifyPickSheet extends ConsumerStatefulWidget {
  const AmplifyPickSheet({
    required this.predictionId,
    super.key,
  });

  final String predictionId;

  @override
  ConsumerState<AmplifyPickSheet> createState() => _AmplifyPickSheetState();
}

class _AmplifyPickSheetState extends ConsumerState<AmplifyPickSheet> {
  AmplifyDuration? _selected;
  bool _busy = false;
  bool _trackedOpen = false;

  @override
  Widget build(BuildContext context) {
    if (!_trackedOpen) {
      _trackedOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.pickAmplificationSheetOpened,
          props: {'prediction_id': widget.predictionId},
        );
      });
    }

    final selected = _selected;

    return SafeArea(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHover,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'predict.amplify.title'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'SpaceGrotesk',
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'predict.amplify.subtitle'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              for (final duration in AmplifyDuration.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 10),
                  child: _TierCard(
                    duration: duration,
                    selected: selected == duration,
                    onTap: _busy
                        ? null
                        : () => setState(() => _selected = duration),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed:
                    selected == null || _busy ? null : () => _confirm(selected),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor:
                      AppColors.primary.withValues(alpha: 0.35),
                  disabledForegroundColor:
                      AppColors.background.withValues(alpha: 0.7),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          selected == null
                              ? 'predict.amplify.button_amplify'.tr()
                              : 'predict.amplify.cta_amplify'.tr(
                                  namedArgs: {
                                    'coins': '${selected.costCoins}',
                                  },
                                ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(AmplifyDuration duration) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(predictionRepositoryProvider);
      final result = await repo.amplifyPick(
        predictionId: widget.predictionId,
        duration: duration,
      );

      if (!mounted) return;

      if (result.success) {
        final hours = result.durationHours ?? duration.hours;
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.pickAmplified,
          props: {
            'prediction_id': widget.predictionId,
            'duration_hours': hours,
            'cost': result.cost,
            'extends': result.extends_ ?? false,
            'push_eligible': result.pushEligible,
          },
        );
        Navigator.of(context).pop(result);
        _showSnack(
          (result.extends_ ?? false)
              ? 'predict.amplify.success_extend'.tr(
                  namedArgs: {'hours': '$hours'},
                )
              : 'predict.amplify.success_create'.tr(
                  namedArgs: {'hours': '$hours'},
                ),
          tone: _Tone.success,
        );
      } else {
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.pickAmplificationFailed,
          props: {
            'prediction_id': widget.predictionId,
            'duration_hours': duration.hours,
            'code': result.errorCode ?? 'UNKNOWN',
          },
        );
        _renderError(result);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _renderError(AmplifyPickResult result) {
    switch (result.errorCode) {
      case 'INSUFFICIENT_COINS':
        _showSnack(
          'predict.amplify.error_insufficient'.tr(
            namedArgs: {'missing': '${result.missingCoins ?? 0}'},
          ),
          tone: _Tone.warning,
          action: SnackBarAction(
            label: 'tipsters.follow.cta_top_up'.tr(),
            textColor: AppColors.warning,
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/profile/store');
            },
          ),
        );
        break;
      case 'TOO_LATE':
        _showSnack('predict.amplify.error_late'.tr(), tone: _Tone.warning);
        break;
      case 'PREDICTION_NOT_PENDING':
        _showSnack('predict.amplify.error_not_pending'.tr(), tone: _Tone.warning);
        break;
      case 'NOT_OWNER':
        _showSnack('predict.amplify.error_not_owner'.tr(), tone: _Tone.warning);
        break;
      case 'NOT_PUBLIC':
        _showSnack('predict.amplify.error_not_public'.tr(), tone: _Tone.warning);
        break;
      case 'NOT_A_TIPSTER':
        _showSnack('predict.amplify.error_not_tipster'.tr(), tone: _Tone.warning);
        break;
      default:
        _showSnack('predict.amplify.error_generic'.tr(), tone: _Tone.error);
    }
  }

  void _showSnack(String message, {required _Tone tone, SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        backgroundColor: switch (tone) {
          _Tone.success => AppColors.profit.withValues(alpha: 0.92),
          _Tone.warning => AppColors.warning.withValues(alpha: 0.92),
          _Tone.error => AppColors.loss.withValues(alpha: 0.92),
        },
      ),
    );
  }
}

enum _Tone { success, warning, error }

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.duration,
    required this.selected,
    required this.onTap,
  });

  final AmplifyDuration duration;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = duration == AmplifyDuration.twentyFourHours
        ? AppColors.divElite
        : duration == AmplifyDuration.sixHours
            ? AppColors.primary
            : AppColors.mutedForeground;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.12)
                : AppColors.surface3.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.7)
                  : AppColors.surface3.withValues(alpha: 0.7),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'predict.amplify.tier_${duration.i18nSuffix}.title'.tr(),
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        fontFamily: 'JetBrainsMono',
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'predict.amplify.tier_${duration.i18nSuffix}.description'
                          .tr(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  'predict.amplify.tier_${duration.i18nSuffix}.cost'.tr(
                    namedArgs: {'coins': '${duration.costCoins}'},
                  ),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
