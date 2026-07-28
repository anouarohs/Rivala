import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/identity/division_material.dart';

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
    this.seed,
    this.division = 'rookie',
    this.showFrame = true,
    this.isActive = false,
    this.isPremium = false,
    super.key,
  });

  final double size;
  final String? avatarId;
  final String? avatarUrl;

  /// Stable seed (user id / username) for a deterministic premium DiceBear
  /// avatar, used when no custom [avatarUrl] and no equipped [avatarId] is
  /// set. Same seed → same avatar on every device (the Web3-app pattern).
  final String? seed;

  /// Builds the DiceBear avatar URL for [seed]. Style `shapes` = abstract
  /// geometric (brand-safe, no faces), brand-surface background. Free API
  /// (MIT), PNG so it caches as raster; offline/error falls back to the
  /// branded initial. Self-hostable later for privacy/control.
  static String dicebearUrl(String seed) {
    final s = Uri.encodeComponent(seed.trim());
    return 'https://api.dicebear.com/9.x/shapes/png'
        '?seed=$s&backgroundColor=0D1924,15242F&size=128';
  }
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
    // 1. Custom uploaded avatar (highest priority).
    if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      return _cachedNetwork(avatarUrl!);
    }
    // 2. Equipped cosmetic avatar (bundled PNG). Falls through to the seed/
    //    placeholder if the id has no bundled asset (e.g. a UUID).
    if (avatarId != null && avatarId!.isNotEmpty) {
      return Image.asset(
        'assets/images/avatars/$avatarId.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _seedOrPlaceholder(),
      );
    }
    return _seedOrPlaceholder();
  }

  /// 3. Deterministic premium DiceBear avatar from a stable seed, else 4. the
  /// branded gradient initial. Replaces the old generic person-icon / single
  /// "R" so every user gets a unique, consistent, premium identity.
  Widget _seedOrPlaceholder() {
    final s = seed;
    if (s != null && s.isNotEmpty) {
      return _cachedNetwork(dicebearUrl(s));
    }
    return _buildPlaceholder();
  }

  /// Cached, DPR-sized network image (D1.045+046): memory cache is sized to
  /// the avatar's logical px × DPR so we never hold 2048² bytes for a 24px
  /// chip. Offline/error → branded initial.
  Widget _cachedNetwork(String url) {
    return Builder(
      builder: (context) {
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final cachePx = (size * dpr).clamp(64, 512).toInt();
        return CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          memCacheWidth: cachePx,
          memCacheHeight: cachePx,
          fadeInDuration: RivalaTokens.of(context).enter,
          errorWidget: (context, _, __) => _buildPlaceholder(),
          placeholder: (context, _) => Container(
            color: AppColors.surface3,
          ),
        );
      },
    );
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
    // S120 — le cadre inventait sa propre échelle de divisions
    // (grey / blueGrey / amber / cyan / deepPurpleAccent) pendant que
    // l'écran Divisions, la fiche tipster et `DivisionMaterial` lisaient
    // tous `AppColors.div*`. Résultat : « Captain » était ambre sur
    // l'avatar et vert partout ailleurs, « Ultra » cyan ici et violet
    // là-bas — pour le même joueur, dans la même session.
    //
    // Le matériau est désormais la seule autorité : le rim donne la
    // couleur, son `glow` donne l'intensité. Une division ajoutée au
    // matériau apparaît ici sans qu'on y touche.
    const known = <String>{
      'rookie', 'starter', 'captain', 'ultra', 'elite', 'legend', 'icon',
    };
    final key = division.toLowerCase();
    if (!known.contains(key)) return const SizedBox.shrink();

    final material = DivisionMaterial.of(key);
    final frameColor = material.rim;
    // `glow` du matériau vaut 0.12→0.26 ; le cadre attend 0→1.2.
    final glowIntensity = key == 'rookie' ? 0.0 : material.glow * 5;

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
