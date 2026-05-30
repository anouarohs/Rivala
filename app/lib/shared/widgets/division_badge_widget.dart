import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class DivisionBadgeWidget extends StatelessWidget {
  const DivisionBadgeWidget({
    required this.division,
    super.key,
    this.size = 20,
    this.showLabel = false,
  });

  final String division;
  final double size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final divisionColor = _divisionColor(division);
    final label = division.toUpperCase();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            // v18.3.11 — premium chip recipe (was a flat 16% tinted box).
            // The 'icon' division keeps its signature solid jet fill.
            color: division.toLowerCase() == 'icon' ? AppColors.divIcon : null,
            gradient: division.toLowerCase() == 'icon'
                ? null
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        divisionColor.withValues(alpha: 0.30),
                        AppColors.surface2,
                      ),
                      Color.alphaBlend(
                        divisionColor.withValues(alpha: 0.12),
                        AppColors.surface3,
                      ),
                    ],
                  ),
            borderRadius: BorderRadius.circular(size * 0.34),
            border: Border.all(
              color: division.toLowerCase() == 'icon'
                  ? AppColors.divElite
                  : divisionColor.withValues(alpha: 0.45),
              width: division.toLowerCase() == 'icon' ? 1.0 : 0.8,
            ),
            boxShadow: division.toLowerCase() == 'icon'
                ? null
                : [
                    BoxShadow(
                      color: divisionColor.withValues(alpha: 0.22),
                      blurRadius: 8,
                      spreadRadius: -3,
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.shield_rounded,
            size: size * 0.58,
            color: division.toLowerCase() == 'icon'
                ? AppColors.divElite
                : divisionColor,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            label,
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: divisionColor,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ],
    );
  }

  Color _divisionColor(String rawDivision) {
    switch (rawDivision.toLowerCase()) {
      case 'starter':
        return AppColors.divStarter;
      case 'captain':
        return AppColors.divCaptain;
      case 'ultra':
        return AppColors.divUltra;
      case 'elite':
        return AppColors.divElite;
      case 'legend':
        return AppColors.divLegend;
      case 'icon':
        return AppColors.divElite;
      default:
        return AppColors.divRookie;
    }
  }
}
