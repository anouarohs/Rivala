import 'package:flutter/material.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/identity/division_material.dart';

/// Division rank badge. S102 P2: renders via [DivisionMaterial] so the
/// MATERIAL communicates the tier (matte graphite → brushed metal → gold
/// foil with an ambient shimmer). Same API as before — a drop-in upgrade
/// for the ~9 call sites + IdentityRow.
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
    final mat = DivisionMaterial.of(division);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DivisionCrest(material: mat, size: size),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            division.toUpperCase(),
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: mat.rim,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ],
    );
  }
}

/// The shield itself. Stateful only when the material shimmers (top tiers);
/// otherwise a cheap const-ish paint. Honors reduce-motion.
class _DivisionCrest extends StatefulWidget {
  const _DivisionCrest({required this.material, required this.size});

  final DivisionMaterial material;
  final double size;

  @override
  State<_DivisionCrest> createState() => _DivisionCrestState();
}

class _DivisionCrestState extends State<_DivisionCrest>
    with SingleTickerProviderStateMixin {
  AnimationController? _shimmer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wantShimmer = widget.material.shimmer &&
        !MediaQuery.of(context).disableAnimations;
    if (wantShimmer && _shimmer == null) {
      _shimmer = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2600),
      )..repeat();
    } else if (!wantShimmer && _shimmer != null) {
      _shimmer!.dispose();
      _shimmer = null;
    }
  }

  @override
  void dispose() {
    _shimmer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mat = widget.material;
    final size = widget.size;

    final shield = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: mat.face,
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: mat.rim.withValues(alpha: 0.7), width: 0.9),
        boxShadow: mat.glow > 0
            ? [
                BoxShadow(
                  color: mat.rim.withValues(alpha: mat.glow),
                  blurRadius: 9,
                  spreadRadius: -3,
                ),
              ]
            : const [],
      ),
      alignment: Alignment.center,
      child: Icon(Icons.shield_rounded, size: size * 0.58, color: mat.glyph),
    );

    // Metallic specular: a soft top-left white sheen under the glyph.
    final withSpecular = mat.metallic
        ? Stack(
            alignment: Alignment.center,
            children: [
              shield,
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(size * 0.34),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.5],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : shield;

    if (_shimmer == null) return withSpecular;

    // Ambient foil sweep — a thin diagonal highlight travelling across
    // the shield (earned tiers only).
    return AnimatedBuilder(
      animation: _shimmer!,
      builder: (context, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.34),
          child: Stack(
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (rect) {
                      final t = _shimmer!.value;
                      final dx = (t * 2 - 0.5) * rect.width;
                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: const [
                          Colors.transparent,
                          Color(0x66FFFFFF),
                          Colors.transparent,
                        ],
                        stops: const [0.35, 0.5, 0.65],
                        transform: _SweepTranslate(dx),
                      ).createShader(rect);
                    },
                    child: SizedBox(width: size, height: size),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: withSpecular,
    );
  }
}

/// Slides a gradient horizontally for the shimmer sweep.
class _SweepTranslate extends GradientTransform {
  const _SweepTranslate(this.dx);
  final double dx;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(dx, 0, 0);
}
