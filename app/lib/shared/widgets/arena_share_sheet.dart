import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class ArenaShareSheet extends StatelessWidget {
  const ArenaShareSheet({
    required this.title,
    required this.subtitle,
    super.key,
    this.child,
  });

  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceHover,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 32),

          // Share Preview Card
          ArenaCard(
            padding: const EdgeInsets.all(24),
            borderColor: AppColors.primary.withValues(alpha: 0.3),
            child: Column(
              children: [
                const Icon(Icons.shield_outlined,
                        color: AppColors.primary, size: 48)
                    .animate()
                    .scale(
                      duration: RivalaTokens.of(context).celebrate,
                      curve: RivalaTokens.of(context).bounce,
                    ),
                const SizedBox(height: 16),
                Text(
                  title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: BrandTypography.display(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.foreground,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 14,
                  ),
                ),
                if (child != null) ...[
                  const SizedBox(height: 24),
                  child!,
                ],
                const SizedBox(height: 32),
                Text(
                  'JOIN THE ARENA — RIVALA.APP',
                  style: BrandTypography.mono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Share Actions
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareAction(icon: Icons.copy, label: 'COPY LINK'),
              _ShareAction(icon: Icons.camera_alt, label: 'SAVE IMAGE'),
              _ShareAction(icon: Icons.share, label: 'MORE', isPrimary: true),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ShareAction extends StatelessWidget {
  const _ShareAction(
      {required this.icon, required this.label, this.isPrimary = false});
  final IconData icon;
  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isPrimary ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Icon(icon,
              color: isPrimary ? AppColors.background : AppColors.foreground),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.mutedForeground,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
