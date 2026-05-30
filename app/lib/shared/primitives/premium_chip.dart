import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// v18.3.11 — Premium badge chip (iOS-26 recipe).
///
/// The single primitive that replaces flat tinted-box badges (level, role,
/// division, streak). Recipe: accent-tinted vertical gradient (lit-from-top)
/// + 1px specular top sheen + hairline accent border + soft accent glow +
/// optional glyph. Reads as a lit, physical chip — not a flat sticker on the
/// dark field. JetBrains Mono label, tracked caps.
class PremiumChip extends StatelessWidget {
  const PremiumChip({
    required this.label,
    this.glyph,
    this.accent = AppColors.primary,
    this.compact = false,
    this.onTap,
    super.key,
  });

  /// Short label (e.g. "LV 7", "ELITE", "🔥 3"). Rendered in mono caps.
  final String label;

  /// Optional leading glyph (Material Symbol). Tinted with [accent].
  final IconData? glyph;

  /// Tier / semantic accent — drives gradient, border, glyph, and glow.
  final Color accent;

  /// Denser padding + smaller type for inline rows (chat tags, list rows).
  final bool compact;

  /// Optional tap (e.g. opens a tooltip). Wraps in an InkWell when set.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);

    final content = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            Icon(glyph, size: compact ? 11 : 13, color: accent),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: BrandTypography.mono(
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );

    final chip = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              accent.withValues(alpha: 0.30),
              AppColors.surface2,
            ),
            Color.alphaBlend(
              accent.withValues(alpha: 0.12),
              AppColors.surface3,
            ),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.22),
            blurRadius: 9,
            spreadRadius: -3,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            content,
            // iOS-26 specular: a 1px top sheen so the chip reads as lit glass.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) {
      return Semantics(label: label, child: chip);
    }
    return Semantics(
      label: label,
      button: true,
      child: InkWell(borderRadius: radius, onTap: onTap, child: chip),
    );
  }
}
