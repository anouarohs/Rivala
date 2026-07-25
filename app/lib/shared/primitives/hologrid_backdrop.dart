import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// S118 — Claude Design v4 "hologrid": a teal perspective floor with a lit
/// horizon (`assets/fx/hologrid.svg`, 780×300).
///
/// It is a GROUND, not a wallpaper: always anchored to the bottom edge,
/// always UNDER the content, never behind long-form text. The asset already
/// carries its own top fade (a #050E12 → transparent veil covering the top
/// 35%), so it self-blends into the Floodlight stack (aurora + hex + grain)
/// without a second darkener — the trap that flattened the match hero.
///
/// Doctrine: `IgnorePointer` + `RepaintBoundary` (it never repaints), and the
/// SVG's own `preserveAspectRatio="xMidYMax slice"` is expressed here as
/// `BoxFit.cover` + `Alignment.bottomCenter` (flutter_svg ignores the
/// attribute and uses the widget's fit/alignment instead).
class HologridBackdrop extends StatelessWidget {
  const HologridBackdrop({
    super.key,
    this.opacity = 0.6,
    this.heightFactor = 0.42,
    this.maxHeightFraction = 0.5,
  });

  /// Final layer opacity. 0.55 under scrolling content, 0.7 on hero surfaces
  /// where the grid IS the decor (splash, wheel).
  final double opacity;

  /// Band height as a fraction of the available width. 0.42 keeps the render
  /// close to the asset's native 780:300 ratio (0.385) with a touch more
  /// presence, so the side perspective lines survive the cover crop.
  final double heightFactor;

  /// Hard cap relative to the available height — the grid must stay a
  /// horizon, never take over the screen.
  final double maxHeightFraction;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;
            final maxHeight = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : MediaQuery.sizeOf(context).height;
            // If the parent gives us less than 96 logical pixels of room, the
            // grid can't read as a horizon — just don't render it. Without
            // this guard, `clamp(96, upperBound)` throws `ArgumentError` as
            // soon as `upperBound < 96` (Stack with a tight non-Positioned
            // child = the trap that surfaced this).
            final maxAllowed = maxHeight * maxHeightFraction;
            if (maxAllowed < 96) return const SizedBox.shrink();
            final height = (width * heightFactor).clamp(96.0, maxAllowed);

            return Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: width,
                height: height,
                child: Opacity(
                  opacity: opacity,
                  child: SvgPicture.asset(
                    'assets/fx/hologrid.svg',
                    fit: BoxFit.cover,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
