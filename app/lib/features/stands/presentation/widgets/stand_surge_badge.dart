import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/stand_pricing.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Compact surge badge that explains why a stand price is higher than
/// the catalog price. Used inline next to the price chip on the stand
/// booking flow (web companion + future Flutter screen).
///
/// LAW-26: the multiplier number and the event name come straight from
/// `compute_stand_price_v1`; the widget only renders.
/// LAW-27: directional padding, the multiplier digits are forced LTR
/// so AR layouts keep `x1.3` / `x1.5` readable.
/// LAW-28: tap reveals a localized snackbar with the exact provenance
/// (season vs event window).
/// LAW-31: no animation; the badge is a static control.
/// LAW-33: emits `stand.surge_seen` once per pricing payload, plus
/// `stand.price_inspected` on tap.
class StandSurgeBadge extends ConsumerStatefulWidget {
  const StandSurgeBadge({
    required this.pricing,
    super.key,
    this.dense = false,
  });

  final StandPricing pricing;
  final bool dense;

  @override
  ConsumerState<StandSurgeBadge> createState() => _StandSurgeBadgeState();
}

class _StandSurgeBadgeState extends ConsumerState<StandSurgeBadge> {
  String? _trackedKey;

  @override
  Widget build(BuildContext context) {
    if (!widget.pricing.surgeActive) return const SizedBox.shrink();

    final key =
        '${widget.pricing.slotId}::${widget.pricing.duration}::${widget.pricing.totalMultiplier}';
    if (_trackedKey != key) {
      _trackedKey = key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.standSurgeSeen,
          props: {
            'slot_id': widget.pricing.slotId,
            'duration': widget.pricing.duration,
            'multiplier': widget.pricing.totalMultiplier,
            'event_code': widget.pricing.eventCode ?? 'season',
          },
        );
      });
    }

    final accent =
        widget.pricing.hasEventSurge ? AppColors.warning : AppColors.divElite;
    final reasonKey = widget.pricing.hasEventSurge
        ? 'stand.surge.reason_event'
        : 'stand.surge.reason_season';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showDetail,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: widget.dense
              ? const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 4,
                )
              : const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
          decoration: BoxDecoration(
            // v18.3.11 — premium chip recipe (was a flat 14% tinted box):
            // accent-tinted vertical gradient + hairline border + soft glow.
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  accent.withValues(alpha: 0.30),
                  AppColors.surface2,
                ),
                Color.alphaBlend(
                  accent.withValues(alpha: 0.12),
                  AppColors.surface3,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: accent.withValues(alpha: 0.45),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.22),
                blurRadius: 8,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.pricing.hasEventSurge
                    ? Icons.local_fire_department_outlined
                    : Icons.trending_up,
                color: accent,
                size: widget.dense ? 12 : 14,
              ),
              const SizedBox(width: 6),
              Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  widget.pricing.multiplierLabel,
                  style: BrandTypography.mono(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: widget.dense ? 10 : 11,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  reasonKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.foreground,
                    fontSize: widget.dense ? 10 : 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail() {
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.standPriceInspected,
      props: {
        'slot_id': widget.pricing.slotId,
        'duration': widget.pricing.duration,
        'multiplier': widget.pricing.totalMultiplier,
        'event_code': widget.pricing.eventCode ?? 'season',
      },
    );

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final body = widget.pricing.hasEventSurge
        ? 'stand.surge.detail_event'.tr(
            namedArgs: {
              'event': widget.pricing.eventName ??
                  widget.pricing.eventCode ??
                  'event',
              'multiplier': widget.pricing.multiplierLabel,
            },
          )
        : 'stand.surge.detail_season'.tr(
            namedArgs: {'multiplier': widget.pricing.multiplierLabel},
          );

    messenger.showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'stand.surge.title'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(body),
          ],
        ),
        backgroundColor: AppColors.surface3,
      ),
    );
  }
}
