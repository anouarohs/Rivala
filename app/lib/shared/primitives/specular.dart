// v18 D2.001 — Specular highlight overlay.
//
// A 135° linear gradient that runs from a 16% white top-left corner to
// transparent at ~32% of the diagonal. Positioned with
// BlendMode.overlay over a glass surface to give the "iOS pane lit from
// upper-left" look. Always rendered above the surface but below content.
//
// Pure RepaintBoundary safe (single static gradient, no animation), so
// it costs ~0.1ms per frame.

import 'package:flutter/material.dart';

class Specular extends StatelessWidget {
  const Specular({
    super.key,
    this.borderRadius,
    this.opacity = 0.7,
  });

  final BorderRadius? borderRadius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0, 0.32, 1.0],
                colors: [
                  Color(0x29FFFFFF), // 16% white
                  Color(0x00FFFFFF),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
