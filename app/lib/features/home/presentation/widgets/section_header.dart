import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Reusable section header with optional subtitle and "See all" action.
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
  // Legacy compat
  final VoidCallback? onSeeAll;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final effectiveAction = onAction ?? onSeeAll;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'SpaceGrotesk',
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
                actionLabel ?? 'See all →',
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
