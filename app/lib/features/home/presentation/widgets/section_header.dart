import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.subtitle,
    this.onAction,
    this.actionLabel,
    this.onSeeAll,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onAction;
  final String? actionLabel;
  final VoidCallback? onSeeAll;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final effectiveAction = onAction ?? onSeeAll;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: BrandTypography.display(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.foreground,
                  letterSpacing: 0.5,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const Spacer(),
          if (trailing != null) trailing!,
          if (effectiveAction != null)
            GestureDetector(
              onTap: effectiveAction,
              child: Text(
                actionLabel ?? 'common.see_all'.tr(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
