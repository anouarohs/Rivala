import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// v18.0.3 — RIVALA wordmark, AAA+ editorial style.
///
/// The previous implementation drew a football emoji-style dot above the R
/// (CustomPainter circle + 5-patch pentagon) which read as "indie game" not
/// "premium sport platform". This version uses the v13/v18 spec:
///
///   - Anton italic 900 wordmark
///   - Linear text gradient (white -> teal) for the "AL" suffix when accent
///     is enabled
///   - Tight letter-spacing (-0.04em) for editorial weight (StatMuse vibe)
///   - Optional teal underbar accent (4px tall, 36% width)
///
/// No ball glyph. The brand letter form is the logo.
class RivalaLogo extends StatelessWidget {
  const RivalaLogo({
    super.key,
    this.size = 32,
    this.color,
    this.showTagline = false,
    this.accent = true,
    // Legacy compat — ignored now.
    this.isSmall = false,
  });

  final double size;
  final Color? color;
  final bool showTagline;

  /// Whether to render the teal accent on the "AL" suffix + the underbar.
  final bool accent;

  /// Legacy param kept for backward compat with a few call sites — does
  /// nothing in the new implementation.
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    final base = color ?? AppColors.foreground;
    final teal = AppColors.primary;

    Widget word = Text(
      'RIVALA',
      style: TextStyle(
        fontFamily: 'Anton',
        fontSize: size,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w900,
        color: base,
        letterSpacing: -size * 0.02,
        height: 0.95,
      ),
    );

    if (accent) {
      word = ShaderMask(
        shaderCallback: (rect) => LinearGradient(
          colors: [base, base, teal, teal],
          stops: const [0, 0.66, 0.78, 1],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(rect),
        child: Text(
          'RIVALA',
          style: TextStyle(
            fontFamily: 'Anton',
            fontSize: size,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -size * 0.02,
            height: 0.95,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        word,
        if (accent) ...[
          SizedBox(height: size * 0.06),
          Container(
            width: size * 1.2,
            height: size * 0.06,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  teal,
                  teal.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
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
