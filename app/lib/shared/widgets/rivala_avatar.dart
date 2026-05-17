import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// The primary avatar widget for Rivala, implementing the "Premium Identity" system.
///
/// Features:
/// - Layered rendering (Background + Avatar SVG + Division Frame)
/// - Integrated flutter_animate for high-end divisions (Icon/Legend)
/// - Responsive sizing
class RivalaAvatar extends StatelessWidget {
  const RivalaAvatar({
    required this.size,
    this.avatarId,
    this.avatarUrl,
    this.division = 'rookie',
    this.showFrame = true,
    this.isActive = false,
    this.isPremium = false,
    super.key,
  });

  final double size;
  final String? avatarId;
  final String? avatarUrl;
  final String division;
  final bool showFrame;
  final bool isActive;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    // 1. Calculate frame thickness proportionally to size
    final frameSize = size * 1.15; // Frame is slightly larger than the avatar

    return Container(
      width: frameSize,
      height: frameSize,
      decoration: isActive
          ? BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: size * 0.4,
                  spreadRadius: size * 0.1,
                ),
              ],
            )
          : null,
      child: Stack(
        alignment: CenterAlignment.center,
        children: [
          // --- Layer 1: Avatar Base ---
          _buildAvatarBase(),

          // --- Layer 2: Division Frame (RL/FN Style) ---
          if (showFrame) _buildFrame(),
        ],
      ),
    );
  }

  Widget _buildAvatarBase() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface2,
        shape: BoxShape.circle,
        border: Border.all(
          color: isPremium ? AppColors.goldBrand : AppColors.background,
          width: isPremium ? size * 0.08 : size * 0.05,
        ),
        boxShadow: isPremium
            ? [
                BoxShadow(
                  color: AppColors.goldBrand.withValues(alpha: 0.35),
                  blurRadius: size * 0.25,
                  spreadRadius: size * 0.02,
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: _buildAvatarImage(),
    );
  }

  Widget _buildAvatarImage() {
    if (avatarId != null) {
      // Placeholder for SVG Avatar implementation
      // Once P22 Assets are ready, this will use FlutterSvg
      return Center(
        child: Icon(
          Icons.person_rounded,
          color: AppColors.mutedForeground,
          size: size * 0.6,
        ),
      );
    } else if (avatarUrl != null) {
      // D1.045+046 - cached + dimensioned to prevent layout shift and
      // duplicate downloads. Memory cache is sized to the avatar's
      // logical px times DPR so we don't hold 2048x2048 bytes for a
      // 24x24 chip.
      return Builder(
        builder: (context) {
          final dpr = MediaQuery.devicePixelRatioOf(context);
          final cachePx = (size * dpr).clamp(64, 512).toInt();
          return CachedNetworkImage(
            imageUrl: avatarUrl!,
            fit: BoxFit.cover,
            memCacheWidth: cachePx,
            memCacheHeight: cachePx,
            fadeInDuration: const Duration(milliseconds: 220),
            errorWidget: (context, _, __) => _buildPlaceholder(),
            placeholder: (context, _) => Container(
              color: AppColors.surface3,
            ),
          );
        },
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    // D1.038 — branded teal/navy gradient fallback. Used when no avatarId
    // or network image is available, or when network image fails to load.
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.primary,
            AppColors.surface2,
          ],
        ),
      ),
      child: Center(
        child: Text(
          'R', // Rivala Initial
          style: BrandTypography.display(
            fontSize: size * 0.42,
            fontWeight: FontWeight.w900,
            color: Colors.white.withValues(alpha: 0.95),
            letterSpacing: -1,
          ).copyWith(
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.30),
                offset: const Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrame() {
    Color frameColor;
    double glowIntensity = 0;

    switch (division.toLowerCase()) {
      case 'rookie':
        frameColor = Colors.grey.withValues(alpha: 0.5);
        break;
      case 'starter':
        frameColor = Colors.blueGrey.shade400;
        break;
      case 'captain':
        frameColor = Colors.amber.shade700;
        break;
      case 'ultra':
        frameColor = Colors.cyan.shade400;
        glowIntensity = 0.5;
        break;
      case 'elite':
        frameColor = AppColors.primary;
        glowIntensity = 0.8;
        break;
      case 'legend':
        frameColor = Colors.deepPurpleAccent.shade400;
        glowIntensity = 1.0;
        break;
      case 'icon':
        frameColor = AppColors.rarityMythicPink; // neon pink for top tier
        glowIntensity = 1.2;
        break;
      default:
        return const SizedBox.shrink();
    }

    final frameWidget = Container(
      width: size * 1.12,
      height: size * 1.12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: frameColor,
          width: size * 0.08,
        ),
        boxShadow: glowIntensity > 0
            ? [
                BoxShadow(
                  color: frameColor.withValues(alpha: 0.3),
                  blurRadius: 10 * glowIntensity,
                  spreadRadius: 2 * glowIntensity,
                ),
              ]
            : null,
      ),
    );

    // Apply "Premium" animations for high-tier divisions
    if (division == 'legend' || division == 'icon') {
      return frameWidget
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(duration: 2.seconds, color: Colors.white24)
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.02, 1.02),
            duration: 1.seconds,
            curve: Curves.easeInOut,
          )
          .then()
          .scale(
            begin: const Offset(1.02, 1.02),
            end: const Offset(1, 1),
            duration: 1.seconds,
            curve: Curves.easeInOut,
          );
    }

    return frameWidget;
  }
}

// Custom Alignment for clarity
class CenterAlignment {
  static const Alignment center = Alignment.center;
}
