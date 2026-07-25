import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class DivisionsScreen extends StatelessWidget {
  const DivisionsScreen({required this.currentDivision, super.key});
  final String currentDivision;

  // S118 — the ladder is data only: names + descriptions are i18n keys
  // (LAW-27), the crest is `assets/divisions/v2/blason_<id>.svg` and the
  // rank emblem `sigil_<id>.svg` (Claude Design v4).
  static const List<Map<String, dynamic>> divisions = [
    {'id': 'rookie', 'wins': 0, 'color': AppColors.divRookie},
    {'id': 'starter', 'wins': 5, 'color': AppColors.divStarter},
    {'id': 'captain', 'wins': 15, 'color': AppColors.divCaptain},
    {'id': 'ultra', 'wins': 35, 'color': AppColors.divUltra},
    {'id': 'elite', 'wins': 75, 'color': AppColors.divElite},
    {'id': 'legend', 'wins': 150, 'color': AppColors.divLegend},
    {'id': 'icon', 'wins': 500, 'color': AppColors.primary},
  ];

  @override
  Widget build(BuildContext context) {
    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'profile.divisions_title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        itemCount: divisions.length,
        itemBuilder: (context, index) {
          final div = divisions[index];
          final isReached = _isReached(div['id'] as String);
          final isCurrent = (div['id'] as String) == currentDivision;

          return _DivisionStep(
            division: div,
            isReached: isReached,
            isCurrent: isCurrent,
            isLast: index == divisions.length - 1,
          );
        },
      ),
    );
  }

  bool _isReached(String divId) {
    final currentIdx = divisions.indexWhere((d) => d['id'] == currentDivision);
    final targetIdx = divisions.indexWhere((d) => d['id'] == divId);
    return targetIdx <= currentIdx;
  }
}

class _DivisionStep extends StatelessWidget {
  const _DivisionStep({
    required this.division,
    required this.isReached,
    required this.isCurrent,
    required this.isLast,
  });

  final Map<String, dynamic> division;
  final bool isReached;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = division['color'] as Color;
    final id = division['id'] as String;
    final wins = division['wins'] as int;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline part — the crest IS the node (S118).
          Column(
            children: [
              _DivisionBlason(
                id: id,
                color: color,
                isReached: isReached,
                isCurrent: isCurrent,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isReached ? color.withValues(alpha: 0.3) : AppColors.surface3,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content part
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'profile.division_names.$id'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // S100 Scoreboard Numerals — division names are the
                          // brand moment: Archivo swagger (expanded black).
                          style: BrandTypography.swagger(
                            fontSize: 18,
                            color: isReached ? color : AppColors.mutedForeground,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      if (isCurrent)
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: color.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'profile.current_badge'.tr(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      const Spacer(),
                      // Rank sigil — the compact Claude Design v4 emblem.
                      _DivisionSigil(id: id, isReached: isReached),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'profile.division_desc.$id'.tr(),
                    style: TextStyle(
                      color: isReached ? AppColors.foreground : AppColors.mutedForeground.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    wins == 0
                        ? 'profile.division_requirement_start'.tr()
                        : 'profile.division_requirement'
                            .tr(namedArgs: {'count': '$wins'}),
                    style: TextStyle(
                      color: isReached ? color.withValues(alpha: 0.7) : AppColors.mutedForeground.withValues(alpha: 0.3),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// S118 — the division crest (`assets/divisions/v2/blason_<id>.svg`).
/// The asset is self-coloured (gradient shield + tinted glyph), so it is
/// rendered raw: NO tint, NO veil — a darkener here would kill it, the same
/// way a 30% scrim flattened the match hero. Locked tiers are desaturated
/// instead, which keeps the metal readable while reading clearly as locked.
class _DivisionBlason extends StatelessWidget {
  const _DivisionBlason({
    required this.id,
    required this.color,
    required this.isReached,
    required this.isCurrent,
  });

  final String id;
  final Color color;
  final bool isReached;
  final bool isCurrent;

  /// Luminance-preserving greyscale (ITU-R BT.601 weights).
  static const List<double> _greyscale = <double>[
    0.299, 0.587, 0.114, 0, 0, //
    0.299, 0.587, 0.114, 0, 0, //
    0.299, 0.587, 0.114, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final crest = SvgPicture.asset(
      'assets/divisions/v2/blason_$id.svg',
      width: 48,
      height: 48,
    );

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isCurrent)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          if (isReached)
            crest
          else
            Opacity(
              opacity: 0.5,
              child: ColorFiltered(
                colorFilter: const ColorFilter.matrix(_greyscale),
                child: crest,
              ),
            ),
          if (!isReached)
            Positioned(
              right: 0,
              bottom: 2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 11,
                  color: AppColors.mutedForeground,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// S118 — the compact rank sigil (`assets/divisions/v2/sigil_<id>.svg`),
/// trailing the division name. Full colour once earned, dimmed when locked.
class _DivisionSigil extends StatelessWidget {
  const _DivisionSigil({required this.id, required this.isReached});

  final String id;
  final bool isReached;

  @override
  Widget build(BuildContext context) {
    final sigil = SvgPicture.asset(
      'assets/divisions/v2/sigil_$id.svg',
      width: 30,
      height: 30,
    );
    return Opacity(
      opacity: isReached ? 1 : 0.25,
      child: sigil,
    );
  }
}
