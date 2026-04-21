import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// A premium ripple effect that radiates outwards.
/// Used to indicate 'Live' activity or urgent notifications in the Arena.
class PulseRipple extends StatefulWidget {
  const PulseRipple({
    required this.child,
    this.color = AppColors.primary,
    this.isActive = true,
    this.pulseCount = 1,
    super.key,
  });

  final Widget child;
  final Color color;
  final bool isActive;
  final int pulseCount;

  @override
  State<PulseRipple> createState() => _PulseRippleState();
}

class _PulseRippleState extends State<PulseRipple> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(PulseRipple oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive) {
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
    if (!widget.isActive) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            ...List.generate(widget.pulseCount, (index) {
              final progress = (_controller.value + (index / widget.pulseCount)) % 1.0;
              final opacity = (1.0 - progress).clamp(0.0, 1.0);
              final scale = 1.0 + (progress * 0.8);

              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.color.withValues(alpha: opacity * 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: opacity * 0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            }),
            widget.child,
          ],
        );
      },
    );
  }
}

