// v18 D2.006 — ScoreGlow wrapper.
//
// Wraps any text widget (typically the Anton 80px score) with a 3s
// alternating drop-shadow pulse, replicating v13 `scoreGlow 3s
// ease-in-out infinite alternate`. Used on live match scores to make
// them feel "active" without being distracting.

import 'package:flutter/material.dart';

class ScoreGlow extends StatefulWidget {
  const ScoreGlow({
    super.key,
    required this.child,
    required this.color,
    this.minOpacity = 0.35,
    this.maxOpacity = 0.85,
    this.minBlur = 12,
    this.maxBlur = 28,
    this.duration = const Duration(milliseconds: 3000),
  });

  final Widget child;
  final Color color;
  final double minOpacity;
  final double maxOpacity;
  final double minBlur;
  final double maxBlur;
  final Duration duration;

  @override
  State<ScoreGlow> createState() => _ScoreGlowState();
}

class _ScoreGlowState extends State<ScoreGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          final opacity =
              widget.minOpacity + (widget.maxOpacity - widget.minOpacity) * t;
          final blur = widget.minBlur + (widget.maxBlur - widget.minBlur) * t;
          return DefaultTextStyle.merge(
            style: TextStyle(
              shadows: [
                Shadow(
                  color: widget.color.withValues(alpha: opacity),
                  blurRadius: blur,
                ),
              ],
            ),
            child: child!,
          );
        },
        child: widget.child,
      ),
    );
  }
}
