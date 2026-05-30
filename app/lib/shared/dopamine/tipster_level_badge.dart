import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/tipster_xp_level.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Compact tipster prestige badge. Renders the localized level title and
/// number ("Lv 7 · Sharper") plus a thin XP-to-next-level progress bar.
///
/// LAW-27 RTL: uses directional padding only and forces Latin numerics on
/// the level/xp digits via `Directionality(textDirection: ui.TextDirection.ltr)`.
/// LAW-28: tappable callback opens a localized tooltip; analytics event
/// emits even when the tooltip closes naturally.
/// LAW-29: when no XP is provided (null xp), the widget renders nothing.
/// LAW-31: no blocking animation; the badge is a static control.
class TipsterLevelBadge extends ConsumerWidget {
  const TipsterLevelBadge({
    required this.xp,
    super.key,
    this.serverLevel,
    this.compact = false,
    this.showProgress = true,
  });

  /// Cumulative XP from `tipster_profiles.tipster_xp`.
  final int? xp;

  /// Optional server-side level from `tipster_profiles.tipster_level`.
  /// When provided, we trust it (the column is GENERATED).
  final int? serverLevel;

  /// Compact mode: no progress bar, smaller padding. Used inside cards.
  final bool compact;

  /// Show the thin XP-to-next-level bar under the label.
  final bool showProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (xp == null) return const SizedBox.shrink();

    final lvl = TipsterXpLevel.fromRow({
      'tipster_xp': xp,
      if (serverLevel != null) 'tipster_level': serverLevel,
    });

    final title = 'tipsters.xp.level_titles.${lvl.titleSuffix}'.tr();
    final label = lvl.isMaxLevel
        ? 'tipsters.xp.max_label'.tr()
        : 'tipsters.xp.label'.tr(namedArgs: {'level': '${lvl.level}'});

    return Semantics(
      label: '$label · $title',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _onTap(context, ref, lvl, title),
        child: Container(
          padding: compact
              ? const EdgeInsetsDirectional.symmetric(
                  horizontal: 6,
                  vertical: 3,
                )
              : const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
          decoration: BoxDecoration(
            // v18.3.11 — premium chip recipe (was a flat 14% tinted box):
            // accent-tinted vertical gradient + hairline border + soft glow.
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  _bgFor(lvl).withValues(alpha: 0.30),
                  AppColors.surface2,
                ),
                Color.alphaBlend(
                  _bgFor(lvl).withValues(alpha: 0.12),
                  AppColors.surface3,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _bgFor(lvl).withValues(alpha: 0.45),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: _bgFor(lvl).withValues(alpha: 0.20),
                blurRadius: 8,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.military_tech_rounded,
                    size: compact ? 11 : 13,
                    color: _bgFor(lvl),
                  ),
                  const SizedBox(width: 4),
                  // Force LTR around the numeric "Lv 7" so AR layouts keep
                  // Latin digits (Q33).
                  Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Text(
                      label,
                      style: BrandTypography.mono(
                        fontSize: compact ? 9 : 10,
                        fontWeight: FontWeight.w800,
                        color: _bgFor(lvl),
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.foreground,
                        fontSize: compact ? 9 : 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              if (!compact && showProgress && !lvl.isMaxLevel) ...[
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: lvl.progress,
                    minHeight: 2,
                    backgroundColor: _bgFor(lvl).withValues(alpha: 0.18),
                    color: _bgFor(lvl),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _bgFor(TipsterXpLevel lvl) {
    if (lvl.level >= 20) {
      return AppColors.divIcon == AppColors.jetBlack
          ? AppColors.silverIcon
          : AppColors.divIcon;
    }
    if (lvl.level >= 15) return AppColors.divLegend;
    if (lvl.level >= 10) return AppColors.divUltra;
    if (lvl.level >= 5) return AppColors.divCaptain;
    return AppColors.primary;
  }

  Future<void> _onTap(
    BuildContext context,
    WidgetRef ref,
    TipsterXpLevel lvl,
    String title,
  ) async {
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.tipsterLevelBadgeTapped,
      props: {
        'level': lvl.level,
        'xp': lvl.xp,
      },
    );

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final body = lvl.isMaxLevel
        ? 'tipsters.xp.tooltip_body'.tr()
        : 'tipsters.xp.progress'.tr(
            namedArgs: {
              'xp_to_next': '${lvl.xpToNextLevel}',
              'next_level': '${lvl.level + 1}',
            },
          );

    messenger.showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'tipsters.xp.tooltip_title'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('$title · $body'),
          ],
        ),
        backgroundColor: AppColors.surface3,
      ),
    );
  }
}
