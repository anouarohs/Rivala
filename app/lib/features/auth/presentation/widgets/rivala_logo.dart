import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Rivala brand icon + wordmark widget
/// Implements the "Double-R Mirror" concept for UHD branding (P27.5)
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({
    super.key, 
    this.showTagline = true,
    this.size = 40,
    this.isSmall = false,
  });

  final bool showTagline;
  final double size;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    if (isSmall) {
      return _buildDoubleRICON(size * 0.8);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDoubleRICON(size),
        const SizedBox(height: 16),
        Text(
          'RIVALA',
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: size,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            color: AppColors.foreground,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Container(
            width: size * 3,
            height: 1.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0),
                  AppColors.primary,
                  AppColors.accent,
                  AppColors.accent.withOpacity(0),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'FOOTBALL • LIVE • RIVALS',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: size * 0.25,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDoubleRICON(double size) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Mirrored R (Left)
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(math.pi),
          child: Text(
            'R',
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: size * 1.5,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ),
        // Normal R (Right)
        Padding(
          padding: EdgeInsets.only(left: size * 0.6),
          child: Text(
            'R',
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: size * 1.5,
              fontWeight: FontWeight.w900,
              color: AppColors.accent,
            ),
          ),
        ),
      ],
    );
  }
}
