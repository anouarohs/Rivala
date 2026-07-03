// v18 D2.005 — LiveBadge, the v13 dot+expanding-ring+minute pill.
//
// The expanding ring is the signature "in-progress live" cue: a circle
// scales 1.0 → 2.5 while fading 1.0 → 0 over 2s, repeating. This is the
// 2nd most visually identifying element of v13 after the Anton score.
//
// Animation respects MediaQuery.disableAnimations (a11y reduce-motion).

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class LiveBadge extends StatefulWidget {
  const LiveBadge({
    super.key,
    this.minute,
    this.size = LiveBadgeSize.medium,
    this.showLabel = true,
    this.label = 'LIVE',
  });

  final int? minute;
  final LiveBadgeSize size;
  final bool showLabel;
  final String label;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

enum LiveBadgeSize { small, medium, large }

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: 2.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = Tween<double>(begin: 1.0, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _dotSize {
    switch (widget.size) {
      case LiveBadgeSize.small:
        return 6;
      case LiveBadgeSize.medium:
        return 8;
      case LiveBadgeSize.large:
        return 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dot = _dotSize;
    return RepaintBoundary(
      child: Semantics(
        label: widget.minute != null
            ? '${widget.label} ${widget.minute} minutes'
            : widget.label,
        // S100 "Speed Slant" — the one consistent -8° skew for anything
        // live/in-motion. Upright = settled fact, slanted = happening now.
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.skewX(-8 * 3.14159 / 180),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.live.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.live.withValues(alpha: 0.32),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: dot + 8,
                  height: dot + 8,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => Container(
                          width: dot,
                          height: dot,
                          transform: Matrix4.identity()
                            ..scale(_scale.value, _scale.value),
                          transformAlignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  AppColors.live.withValues(alpha: _fade.value),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: dot,
                        height: dot,
                        decoration: const BoxDecoration(
                          color: AppColors.live,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.showLabel) ...[
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: BrandTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.live,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
                if (widget.minute != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    "${widget.minute}'",
                    style: BrandTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.foreground,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
