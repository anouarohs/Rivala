import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S110 — the ONE canonical Rivala button.
///
/// Before this, 132 raw `ElevatedButton/OutlinedButton/TextButton` were
/// styled ad-hoc across 40 files (heights 52/56, radii 16/26/999, solid
/// vs gradient vs outline) — the single biggest "cheap" tell in the app
/// (inconsistent interactive surface). This component is the source of
/// truth: token-driven radius/height/padding, press feedback + haptics
/// via [RivalaTokens], loading/disabled states, and a strict variant set.
///
/// Doctrine: exactly ONE [RivalaButtonVariant.primary] per screen (the
/// hero action). Everything else is secondary / outline / ghost.
enum RivalaButtonVariant {
  /// The hero action — teal→cyan gradient pill with glow. One per screen.
  primary,

  /// A second real action — filled slate, hairline border, light text.
  secondary,

  /// A bordered action — transparent fill, accent border + accent text.
  outline,

  /// A tertiary / dismiss action — text only, muted.
  ghost,

  /// A dangerous action — loss-tinted (leave, delete, report).
  danger,
}

enum RivalaButtonSize {
  /// 52pt — primary CTAs, sheets, paywalls.
  large,

  /// 44pt — the default; meets the 44pt touch-target minimum.
  medium,

  /// 36pt — inline / dense row actions.
  small,
}

class RivalaButton extends StatefulWidget {
  const RivalaButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = RivalaButtonVariant.primary,
    this.size = RivalaButtonSize.large,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.tone,
  });

  final String label;

  /// Null → the button renders in its disabled style and ignores taps.
  final VoidCallback? onPressed;

  final RivalaButtonVariant variant;
  final RivalaButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  /// Swaps the label + spinner for a centered spinner. Taps are ignored.
  final bool isLoading;

  /// Full-width by default; set false to size to content (inline rows).
  final bool expand;

  /// Overrides the accent color (gradient/border/text) for [primary],
  /// [outline] and [ghost] — e.g. a gold "claim" or a division-tinted CTA.
  /// Ignored by [danger] (always loss) and [secondary] (always slate).
  final Color? tone;

  @override
  State<RivalaButton> createState() => _RivalaButtonState();
}

class _RivalaButtonState extends State<RivalaButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
        RivalaButtonSize.large => 52,
        RivalaButtonSize.medium => 44,
        RivalaButtonSize.small => 36,
      };

  double get _fontSize => switch (widget.size) {
        RivalaButtonSize.large => 15,
        RivalaButtonSize.medium => 14,
        RivalaButtonSize.small => 13,
      };

  double get _hPad => switch (widget.size) {
        RivalaButtonSize.large => AppSpacing.x6, // 24
        RivalaButtonSize.medium => AppSpacing.x5, // 20
        RivalaButtonSize.small => AppSpacing.x4, // 16
      };

  double get _iconSize => switch (widget.size) {
        RivalaButtonSize.large => 18,
        RivalaButtonSize.medium => 16,
        RivalaButtonSize.small => 14,
      };

  @override
  Widget build(BuildContext context) {
    final tokens = RivalaTokens.of(context);
    final enabled = widget.onPressed != null && !widget.isLoading;
    final accent = widget.tone ?? AppColors.primary;

    final child = AnimatedScale(
      scale: _pressed && enabled ? tokens.pressScale : 1,
      duration: tokens.feedback,
      curve: tokens.curveMove,
      child: Opacity(
        opacity: enabled || widget.isLoading ? 1 : 0.4,
        child: _surface(accent, enabled),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!.call();
              }
            : null,
        child: child,
      ),
    );
  }

  Widget _surface(Color accent, bool enabled) {
    final radius = BorderRadius.circular(AppRadius.full);
    final decoration = switch (widget.variant) {
      RivalaButtonVariant.primary => BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(accent, Colors.white, 0.12)!,
              // Default teal sweeps to cyan; a custom tone (gold, division)
              // deepens into itself instead of turning green.
              widget.tone == null
                  ? AppColors.accent
                  : Color.lerp(accent, Colors.black, 0.18)!,
            ],
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.32),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
      RivalaButtonVariant.secondary => BoxDecoration(
          borderRadius: radius,
          color: AppColors.surface3,
          border: Border.all(color: AppColors.borderTranslucentHi),
        ),
      RivalaButtonVariant.outline => BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.5),
        ),
      RivalaButtonVariant.ghost => BoxDecoration(borderRadius: radius),
      RivalaButtonVariant.danger => BoxDecoration(
          borderRadius: radius,
          color: AppColors.loss.withValues(alpha: 0.14),
          border: Border.all(color: AppColors.loss.withValues(alpha: 0.5)),
        ),
    };

    final fg = switch (widget.variant) {
      RivalaButtonVariant.primary => AppColors.background,
      RivalaButtonVariant.secondary => AppColors.foreground,
      RivalaButtonVariant.outline => accent,
      RivalaButtonVariant.ghost => accent,
      RivalaButtonVariant.danger => AppColors.loss,
    };

    return Container(
      height: _height,
      width: widget.expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: _hPad),
      decoration: decoration,
      alignment: Alignment.center,
      child: widget.isLoading
          ? SizedBox(
              width: _iconSize + 4,
              height: _iconSize + 4,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
            )
          : Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.leadingIcon != null) ...[
                  Icon(widget.leadingIcon, size: _iconSize, color: fg),
                  const SizedBox(width: AppSpacing.x2),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: BrandTypography.display(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w800,
                      color: fg,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: AppSpacing.x2),
                  Icon(widget.trailingIcon, size: _iconSize, color: fg),
                ],
              ],
            ),
    );
  }
}
