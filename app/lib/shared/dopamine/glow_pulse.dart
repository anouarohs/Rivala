import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';

class GlowPulse extends StatefulWidget {
  const GlowPulse({
    required this.child,
    this.color = AppColors.primary,
    this.radius = 18,
    // S116 Passe 2 — design spec: halo glowPulse 2.6s. Deliberately not the
    // same period as the coin's 3.4s breathe, so the two never lock into a
    // single beat.
    this.duration = DopamineSpecs.haloPulse,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final Color color;
  final double radius;
  final Duration duration;
  final bool enabled;

  @override
  State<GlowPulse> createState() => _GlowPulseState();
}

class _GlowPulseState extends State<GlowPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine);
    if (widget.enabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(GlowPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motionDisabled = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || motionDisabled) {
      return widget.child;
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulse,
        child: widget.child,
        builder: (context, child) {
          final t = _pulse.value;
          final blur = widget.radius + widget.radius * 0.55 * t;
          final spread = 1 + 2 * t;
          final opacity = 0.18 + 0.18 * t;

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: opacity),
                  blurRadius: blur,
                  spreadRadius: spread,
                ),
              ],
            ),
            child: child,
          );
        },
      ),
    );
  }
}
