import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S102 P2 flagship — ClothWarpBg: the Apple Sports cloth-shader move.
///
/// A woven flag texture slowly breathing behind the match hero, tinted
/// by the two clubs' colors (Arena Wash palette). GPU fragment shader
/// (shaders/cloth_warp.frag), whisper-level alpha so content reads.
///
/// PRUDENT BY CONSTRUCTION — the three failure modes all degrade to a
/// static two-color gradient, never a crash, never a blank:
///   1. shader asset fails to load (old device/driver) → fallback;
///   2. reduce-motion → shader renders ONE static frame (no ticker);
///   3. while the FragmentProgram future resolves → fallback shows.
class ClothWarpBg extends StatefulWidget {
  const ClothWarpBg({
    super.key,
    this.colorA,
    this.colorB,
    this.intensity = 1.0,
  });

  /// Left/right cloth tints. Null = brand teal / cyan.
  final Color? colorA;
  final Color? colorB;

  /// Global alpha multiplier (1.0 = the tuned whisper level).
  final double intensity;

  @override
  State<ClothWarpBg> createState() => _ClothWarpBgState();
}

class _ClothWarpBgState extends State<ClothWarpBg>
    with SingleTickerProviderStateMixin {
  /// One compile per process — every instance shares the program.
  static Future<ui.FragmentProgram>? _programFuture;

  AnimationController? _ticker;

  @override
  void initState() {
    super.initState();
    _programFuture ??=
        ui.FragmentProgram.fromAsset('shaders/cloth_warp.frag');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (!reduce && _ticker == null) {
      _ticker = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 12),
      )..repeat();
    } else if (reduce && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  Color get _a => widget.colorA ?? AppColors.primary;
  Color get _b => widget.colorB ?? AppColors.accent;

  Widget get _fallback => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _a.withValues(alpha: 0.10 * widget.intensity),
              _b.withValues(alpha: 0.10 * widget.intensity),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ui.FragmentProgram>(
      future: _programFuture,
      builder: (context, snap) {
        if (!snap.hasData) return _fallback; // loading OR error → gradient
        final program = snap.data!;
        if (_ticker == null) {
          // Reduce-motion: one static frame of cloth, no ticking.
          return CustomPaint(
            painter: _ClothPainter(
              program: program,
              time: 0,
              colorA: _a,
              colorB: _b,
              intensity: widget.intensity,
            ),
          );
        }
        return AnimatedBuilder(
          animation: _ticker!,
          builder: (context, _) => CustomPaint(
            painter: _ClothPainter(
              program: program,
              time: _ticker!.value * 6.2831, // one full phase per loop
              colorA: _a,
              colorB: _b,
              intensity: widget.intensity,
            ),
          ),
        );
      },
    );
  }
}

class _ClothPainter extends CustomPainter {
  _ClothPainter({
    required this.program,
    required this.time,
    required this.colorA,
    required this.colorB,
    required this.intensity,
  });

  final ui.FragmentProgram program;
  final double time;
  final Color colorA;
  final Color colorB;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = program.fragmentShader()
      // Uniform layout mirrors cloth_warp.frag declaration order:
      // uSize(2) uTime(1) uColorA(4) uColorB(4) uIntensity(1).
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, colorA.r)
      ..setFloat(4, colorA.g)
      ..setFloat(5, colorA.b)
      ..setFloat(6, 1)
      ..setFloat(7, colorB.r)
      ..setFloat(8, colorB.g)
      ..setFloat(9, colorB.b)
      ..setFloat(10, 1)
      ..setFloat(11, intensity);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _ClothPainter old) =>
      old.time != time ||
      old.colorA != colorA ||
      old.colorB != colorB ||
      old.intensity != intensity;
}
