import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class DivisionsScreen extends StatelessWidget {
  const DivisionsScreen({required this.currentDivision, super.key});
  final String currentDivision;

  static const List<Map<String, dynamic>> divisions = [
    {'id': 'rookie', 'name': 'ROOKIE', 'desc': 'Le début de l''aventure.', 'wins': 0, 'color': AppColors.divRookie},
    {'id': 'starter', 'name': 'STARTER', 'desc': 'Vous commencez à avoir du flair.', 'wins': 5, 'color': AppColors.divStarter},
    {'id': 'captain', 'name': 'CAPTAIN', 'desc': 'Un leader sur le terrain.', 'wins': 15, 'color': AppColors.divCaptain},
    {'id': 'ultra', 'name': 'ULTRA', 'desc': 'La passion coule dans vos veines.', 'wins': 35, 'color': AppColors.divUltra},
    {'id': 'elite', 'name': 'ELITE', 'desc': 'Seulement pour les meilleurs.', 'wins': 75, 'color': AppColors.divElite},
    {'id': 'legend', 'name': 'LEGEND', 'desc': 'Entrez dans l''histoire.', 'wins': 150, 'color': AppColors.divLegend},
    {'id': 'icon', 'name': 'ICON', 'desc': 'Le sommet absolu. Intouchable.', 'wins': 500, 'color': AppColors.primary},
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
        padding: const EdgeInsets.all(24),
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

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline part
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isReached ? color : AppColors.surface3,
                  border: isCurrent ? Border.all(color: Colors.white, width: 2) : null,
                  boxShadow: isCurrent ? [
                    BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2),
                  ] : null,
                ),
                child: Icon(
                  isReached ? Icons.check : Icons.lock_outline,
                  color: isReached ? Colors.black : AppColors.mutedForeground,
                  size: 16,
                ),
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
          const SizedBox(width: 20),
          // Content part
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        division['name'] as String,
                        // S100 Scoreboard Numerals — division names are the
                        // brand moment: Archivo swagger (expanded black).
                        style: BrandTypography.swagger(
                          fontSize: 18,
                          color: isReached ? color : AppColors.mutedForeground,
                          letterSpacing: 1,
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
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    division['desc'] as String,
                    style: TextStyle(
                      color: isReached ? AppColors.foreground : AppColors.mutedForeground.withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'profile.division_requirement'.tr(namedArgs: {'count': '${division['wins']}'}),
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

