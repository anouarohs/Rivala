import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/presentation/widgets/wheel_segments.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';

/// Wheel of fortune visual module — extracted from rival_wheel_screen.dart
/// in v18.0.20 (pure cut, no behavioural change).
///
/// Public surface (consumed by _RivalWheelScreenState):
///   - [RivalWheelFace]     the whole wheel: SVG chrome + server-driven face
///   - [RivalWheelPainter]  paints ONLY the server-declared segments
///   - [RivalWheelPointer]  the SVG pointer, with its ±9° tick swing
///
/// S114 — the segment list moved to [WheelSegment]/`wheelSegmentsProvider`:
/// the face is server-driven, so it can no longer drift from the payouts.
///
/// S117 — the hand-painted rim/hub/pointer are replaced by the Claude Design
/// V2 wheel assets. The delivered `wheel_rival.svg` is a full picture: it also
/// engraves 8 wedges, 8 separators and 8 `<text>` prizes
/// (`+50 / ×2 / +100 / REJOUE / +250 / BADGE / +500 / MEGA`). Both the COUNT
/// (server declares 9) and the VALUES (server pays 25/50/100/250/500/10 +
/// xp_boost + energy + jackpot) are wrong, and `flutter_svg` cannot be trusted
/// with `<text>` anyway. So the asset was split into two CHROME-ONLY layers —
/// `wheel_rival_frame.svg` (rim, bolts, bezel, 24 bulbs) and
/// `wheel_rival_hub.svg` (vignette, gloss, hub, Rivala mark) — and everything
/// that carries meaning (wedges, separators, accents, labels) is painted here
/// from `segments`, i.e. from the server table.
const String _kWheelFrameAsset = 'assets/wheel/v2/wheel_rival_frame.svg';
const String _kWheelHubAsset = 'assets/wheel/v2/wheel_rival_hub.svg';
const String _kWheelPointerAsset = 'assets/wheel/v2/wheel_pointer.svg';

/// Chrome tones transcribed from `wheel_rival.svg` (Claude Design V2). They
/// are asset geometry, not semantic colours, hence no AppColors token: the
/// wedge face has to sit inside the SVG bezel without a visible seam.
const Color _kWedgeEven = Color(0xFF0A1522);
const Color _kWedgeOdd = Color(0xFF0D1B27);
const Color _kWedgeSeam = Color(0xFF0B1820);
const Color _kSeparator = Color(0xFF1E3040);

/// Proportions of the 280×280 asset viewBox, expressed as a fraction of the
/// wheel RADIUS (140). Keeping them here is what makes the painted face land
/// exactly inside the SVG bezel at any size.
const double _kFaceR = 126 / 140; // wedge outer edge
const double _kAccentArcR = 121 / 140; // coloured arc under the bezel
const double _kAccentDotR = 112 / 140; // glowing pip
const double _kLabelR = 84 / 140; // label centre
const double _kLabelSize = 16.5 / 140; // short label (e.g. "+250")
const double _kLabelSizeLong = 12.5 / 140; // long label (e.g. "JACKPOT")

/// The full wheel: static SVG frame · rotating server-driven face · static SVG
/// hub. Only the FACE turns — the rim gradient, the bulb speculars and the
/// gloss are lit by a fixed source, so spinning them would break the lighting.
class RivalWheelFace extends StatelessWidget {
  const RivalWheelFace({
    required this.size,
    required this.segments,
    required this.turns,
    super.key,
  });

  final double size;
  final List<WheelSegment> segments;

  /// Rotation, in turns (1.0 = 360°). Clockwise, like the stop angle.
  final double turns;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(_kWheelFrameAsset, width: size, height: size),
          Transform.rotate(
            angle: turns * 2 * math.pi,
            child: CustomPaint(
              size: Size(size, size),
              // S114 — same server table that decides the stop angle.
              painter: RivalWheelPainter(
                segments: segments,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
          SvgPicture.asset(_kWheelHubAsset, width: size, height: size),
        ],
      ),
    );
  }
}

class RivalWheelPainter extends CustomPainter {
  /// S114 — the face is built from the server table (see [WheelSegment]).
  /// Nothing here assumes a segment COUNT any more: the geometry is derived
  /// from `segments.length`, which is what makes the old
  /// `segmentIndex * 45°` misalignment unrepresentable.
  RivalWheelPainter({
    required this.segments,
    this.textDirection = ui.TextDirection.ltr,
  });

  final List<WheelSegment> segments;

  /// Arabic prize labels ("الجائزة الكبرى") need RTL shaping.
  final ui.TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final faceRadius = radius * _kFaceR;
    final segAngle = math.pi * 2 / segments.length;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = _kSeparator
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, radius * (1.4 / 140));

    final faceRect = Rect.fromCircle(center: center, radius: faceRadius);

    for (var i = 0; i < segments.length; i++) {
      final startAngle = i * segAngle - (math.pi / 2) - (segAngle / 2);
      final seg = segments[i];

      // Wedge fill — alternating asset tones. An ODD segment count (the
      // server ships 9) would otherwise put two identical tones side by side
      // at the wrap-around, so the last wedge gets the in-between tone.
      paint.color = _wedgeTone(i);
      canvas.drawArc(faceRect, startAngle, segAngle, true, paint);

      // Separator — derived from segments.length, never from a fixed 45°.
      canvas.drawArc(faceRect, startAngle, segAngle, true, borderPaint);

      _drawSegmentAccent(canvas, center, radius, i, seg, segAngle);
      _drawSegmentLabel(canvas, center, radius, i, seg, segAngle);
    }
  }

  Color _wedgeTone(int i) {
    final isLast = i == segments.length - 1;
    if (isLast && segments.length.isOdd) return _kWedgeSeam;
    return i.isEven ? _kWedgeEven : _kWedgeOdd;
  }

  /// What the segment is WORTH decides its accent, so a re-ordered server
  /// table still reads correctly. Palette transcribed from the asset
  /// (teal `#14E7B8` · cyan `#1FD5FF` · gold `#FFE269` · violet `#A46EF0` —
  /// violet is the documented wheel exception to the no-purple doctrine).
  Color _accentFor(WheelSegment seg) => switch (seg.type) {
        'jackpot' => AppColors.goldHi,
        'xp_boost' => AppColors.neonPurple,
        'energy' => AppColors.profit,
        'coins' when seg.value >= 500 => AppColors.warning,
        'coins' when seg.value >= 100 => AppColors.accent,
        _ => AppColors.primary,
      };

  /// The coloured arc + pip the asset draws under the bezel for each wedge.
  void _drawSegmentAccent(
    Canvas canvas,
    Offset center,
    double radius,
    int index,
    WheelSegment seg,
    double segAngle,
  ) {
    final accent = _accentFor(seg);
    final arcRadius = radius * _kAccentArcR;
    // The asset insets the arc ~15 % of the half-wedge on each side.
    final sweep = segAngle * 0.845;
    final start = index * segAngle - (math.pi / 2) - (sweep / 2);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: arcRadius),
      start,
      sweep,
      false,
      Paint()
        ..color = accent.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.5, radius * (2.8 / 140)),
    );

    final pipAngle = index * segAngle - (math.pi / 2);
    final pip = center +
        Offset(
          math.cos(pipAngle) * radius * _kAccentDotR,
          math.sin(pipAngle) * radius * _kAccentDotR,
        );
    canvas
      ..drawCircle(
        pip,
        radius * (3.6 / 140),
        Paint()..color = accent.withValues(alpha: 0.18),
      )
      ..drawCircle(
        pip,
        radius * (2.1 / 140),
        Paint()..color = accent.withValues(alpha: 0.85),
      );
  }

  void _drawSegmentLabel(
    Canvas canvas,
    Offset center,
    double radius,
    int index,
    WheelSegment seg,
    double segAngle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(index * segAngle);

    final label = seg.label;
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: BrandTypography.mono(
          color: _accentFor(seg),
          fontSize: radius * (label.length > 4 ? _kLabelSizeLong : _kLabelSize),
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      textDirection: textDirection,
    );
    tp.layout();

    // Chord available at the label radius — a 9-segment wheel is narrower
    // than the asset's 8, and "الجائزة الكبرى" is longer than "MEGA", so the
    // label is scaled to fit instead of bleeding over the separators.
    final labelRadius = radius * _kLabelR;
    final maxWidth = 2 * labelRadius * math.sin(segAngle / 2) * 0.82;
    final scale = tp.width > maxWidth ? maxWidth / tp.width : 1.0;
    if (scale != 1.0) canvas.scale(scale);

    tp.paint(
      canvas,
      Offset(-tp.width / 2, -(labelRadius / scale) - (tp.height / 2)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RivalWheelPainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.textDirection != textDirection;
}

/// Gold pointer at the top of the wheel — `wheel_pointer.svg` (Claude Design
/// V2). While the wheel spins it ticks ±9° every 220 ms, per
/// [DopamineSpecs.wheelPointerTick]; the swing is driven from the top of the
/// pointer so it reads as a peg being pushed aside.
class RivalWheelPointer extends StatefulWidget {
  const RivalWheelPointer({
    this.height = 34,
    this.spinning = false,
    super.key,
  });

  final double height;
  final bool spinning;

  @override
  State<RivalWheelPointer> createState() => _RivalWheelPointerState();
}

class _RivalWheelPointerState extends State<RivalWheelPointer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tick = AnimationController(
    vsync: this,
    duration: DopamineSpecs.wheelPointerTick,
  );

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _tick.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(RivalWheelPointer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spinning == oldWidget.spinning) return;
    if (widget.spinning) {
      _tick.repeat(reverse: true);
    } else {
      // Never leave a repeating controller running: an infinite animation
      // makes pumpAndSettle hang forever (see CLAUDE.md gotchas).
      _tick
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Asset viewBox is 36×44.
    final width = widget.height * (36 / 44);
    final pointer = SvgPicture.asset(
      _kWheelPointerAsset,
      width: width,
      height: widget.height,
    );

    return AnimatedBuilder(
      animation: _tick,
      child: pointer,
      builder: (context, child) {
        final swing = (_tick.value * 2 - 1) *
            DopamineSpecs.wheelPointerSwingDeg *
            math.pi /
            180;
        return Transform.rotate(
          alignment: Alignment.topCenter,
          angle: swing,
          child: child,
        );
      },
    );
  }
}
