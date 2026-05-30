import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/streak_multiplier.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

class StreakMultiplierBadge extends ConsumerWidget {
  const StreakMultiplierBadge({
    super.key,
    this.matchHomeTeamName,
    this.matchAwayTeamName,
    this.dense = false,
  });

  final String? matchHomeTeamName;
  final String? matchAwayTeamName;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final wcFlag = ref.watch(featureFlagProvider('wc2026_mode')).valueOrNull;
    final snapshot = StreakMultiplierSnapshot.fromProfile(
      profile,
      wc2026Mode: _flagEnabled(wcFlag),
      matchHasMorocco: _matchHasMorocco,
    );

    if (!snapshot.isActive) return const SizedBox.shrink();

    final label = 'streak.multiplier.label'.tr(
      namedArgs: {'multiplier': snapshot.displayMultiplier},
    );
    final message = _message(context, snapshot);

    return Tooltip(
      message: message,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () {
            ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.streakMultiplierBadgeTapped,
              props: {
                'multiplier': snapshot.displayMultiplier,
                'sources': snapshot.modifiers.map((m) => m.code).toList(),
              },
            );
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            RivalaSnackbar.info(context, message);
          },
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: dense ? 8 : 10,
              vertical: dense ? 5 : 7,
            ),
            decoration: BoxDecoration(
              // v18.3.11 — premium chip recipe (was a flat 13% tinted pill).
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.alphaBlend(
                    AppColors.warning.withValues(alpha: 0.30),
                    AppColors.surface2,
                  ),
                  Color.alphaBlend(
                    AppColors.warning.withValues(alpha: 0.12),
                    AppColors.surface3,
                  ),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.45),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withValues(alpha: 0.22),
                  blurRadius: 8,
                  spreadRadius: -3,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                  size: dense ? 14 : 16,
                ),
                SizedBox(width: dense ? 4 : 6),
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    label,
                    style: BrandTypography.mono(
                      fontSize: dense ? 11 : 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _matchHasMorocco {
    final joined =
        '${matchHomeTeamName ?? ''} ${matchAwayTeamName ?? ''}'.toLowerCase();
    return joined.contains('morocco') || joined.contains('maroc');
  }

  bool _flagEnabled(String? rawValue) {
    final normalized = rawValue?.replaceAll('"', '').toLowerCase();
    return normalized == 'true' || normalized == '1';
  }

  String _message(BuildContext context, StreakMultiplierSnapshot snapshot) {
    final sources = snapshot.modifiers
        .map((modifier) => 'streak.multiplier.source_${modifier.code}'.tr())
        .join(' + ');
    final tooltip = 'streak.multiplier.tooltip'.tr(
      namedArgs: {
        'sources': sources,
        'multiplier': snapshot.displayMultiplier,
      },
    );
    final combined = 'streak.multiplier.combined'.tr(
      namedArgs: {'multiplier': snapshot.displayMultiplier},
    );
    return '$tooltip $combined';
  }
}
