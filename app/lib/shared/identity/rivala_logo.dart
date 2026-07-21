import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// The RIVALA wordmark — serves the Claude Design asset.
///
/// S117 — the hand-built version (Anton italic + painted football + speed
/// slash) is gone: the founder judged the design deliverable clearly better,
/// and it is his brand. [RivalaMark] and [RivalaLockup] below expose the
/// other two brand lockups from the same set.
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({
    super.key,
    this.size = 32,
    this.color,
    this.showTagline = false,
    this.accent = true,
    // Legacy compat — kept so existing call sites don't break.
    this.isSmall = false,
  });

  final double size;
  final Color? color;
  final bool showTagline;

  /// Teal accent on the "LA" suffix + the speed-slash + the ball rim.
  final bool accent;

  /// Legacy param kept for backward compat — no effect.
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final base = color ?? AppColors.foreground;

    // S117 — serves the DESIGN wordmark (`assets/branding/v2/`), not the
    // hand-built Anton + painted-ball mark. Founder call, and it is his
    // brand. The asset is pure stroked paths (no `<text>`), so flutter_svg
    // renders it exactly — an earlier read of "broken letterforms" was my
    // misjudgement of a too-small render, not a real limitation.
    //
    // `currentColor` on the SVG means a single colorFilter re-tints the
    // whole wordmark, so [color] keeps working for every call site.
    final wordmark = SvgPicture.asset(
      'assets/branding/v2/logo_wordmark.svg',
      height: size,
      colorFilter: ColorFilter.mode(base, BlendMode.srcIn),
      semanticsLabel: 'Rivala',
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        wordmark,
        if (showTagline) ...[
          SizedBox(height: size * 0.18),
          Text(
            'app.tagline_caps'.tr(),
            style: BrandTypography.mono(
              fontSize: size * 0.22,
              fontWeight: FontWeight.w600,
              color: base.withValues(alpha: 0.55),
              letterSpacing: size * 0.04,
            ),
          ),
        ],
      ],
    );
  }
}

/// The brand mark alone — the "clash" of two opposing triangles (two rivals
/// facing off). Same geometry the R-Coin is struck from, which is what makes
/// coin and logo read as one system.
class RivalaMark extends StatelessWidget {
  const RivalaMark({super.key, this.size = 32, this.mono = false, this.color});

  final double size;

  /// Single-colour variant, for surfaces where the teal/cyan gradient would
  /// fight the content (dark chips, print, watermarks).
  final bool mono;

  /// Tint for the [mono] variant. Ignored by the gradient variant, which
  /// carries its own teal→cyan.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // S118 — the mono asset paints with `currentColor`, which flutter_svg
    // does NOT resolve from the SVG's `color` attribute: without an explicit
    // colorFilter it renders BLACK on our dark surfaces. Same trap that hit
    // the lockup in S117; the gradient variant is unaffected (real hexes).
    return SvgPicture.asset(
      mono
          ? 'assets/branding/v2/logo_mark_mono.svg'
          : 'assets/branding/v2/logo_mark.svg',
      width: size,
      height: size,
      colorFilter: mono
          ? ColorFilter.mode(color ?? AppColors.foreground, BlendMode.srcIn)
          : null,
      semanticsLabel: 'Rivala',
    );
  }
}

/// Mark + wordmark side by side — the app-bar lockup.
///
/// Composed in Flutter rather than served from `logo_lockup.svg`: that file
/// paints its wordmark with `currentColor`, and flutter_svg does not resolve
/// the SVG `color` attribute — the text came out BLACK on our dark surfaces.
/// Composing also lets the mark keep its teal→cyan gradient while the
/// wordmark is tinted independently; a single colorFilter over the whole
/// lockup would have flattened the gradient to one flat colour.
class RivalaLockup extends StatelessWidget {
  const RivalaLockup({super.key, this.height = 28, this.color});

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        RivalaMark(size: height),
        SizedBox(width: height * 0.28),
        RivalaLogo(size: height * 0.86, color: color),
      ],
    );
  }
}

