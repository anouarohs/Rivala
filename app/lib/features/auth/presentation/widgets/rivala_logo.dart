import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Rivala wordmark + tagline widget used on auth screens
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({super.key, this.showTagline = true});

  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Teal accent bar above wordmark
        Container(
          width: 48,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'RIVALA',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 40,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
            color: AppColors.foreground,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            'Le foot, en live, entre rivaux.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}
