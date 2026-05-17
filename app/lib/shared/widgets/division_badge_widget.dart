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
            color: division.toLowerCase() == 'icon'
                ? AppColors.divIcon
                : divisionColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(size * 0.34),
            border: Border.all(
              color: division.toLowerCase() == 'icon'
                  ? AppColors.divElite
                  : divisionColor,
            ),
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
