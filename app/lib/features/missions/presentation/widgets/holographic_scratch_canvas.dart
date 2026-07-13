import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// v14.6 - Holographic swipe-to-reveal scratch canvas.
///
/// Inspired by FIFA Ultimate Team pack reveal + StockX foil cards.
/// User swipes finger across the card; mask pixels are removed under
/// the touch. When [revealThreshold] is reached (default 60%), the
/// [onRevealed] callback fires and the card auto-completes.
///
/// D2.018 perf - touch points stored in a [ValueNotifier], not in
/// State. The foil [CustomPaint] subscribes via [RepaintBoundary] +
/// [ValueListenableBuilder] so each pan update repaints ONLY the
/// foil layer; the surrounding Stack + ClipRRect tree never rebuilds.
/// This avoids the per-frame setState that was triggering N parent
/// widget rebuilds at 120 Hz.
class HolographicScratchCanvas extends StatefulWidget {
  const HolographicScratchCanvas({
    required this.child,
    required this.onRevealed,
    this.revealThreshold = 0.55,
    this.brushSize = 36,
    super.key,
  });

  /// The widget shown beneath the foil (the reward).
  final Widget child;

  /// Callback fired once when threshold is reached.
  final VoidCallback onRevealed;

  /// 0..1 fraction of card area that needs to be scratched.
  final double revealThreshold;

  /// Size of the touch brush in pixels.
  final double brushSize;

  @override
  State<HolographicScratchCanvas> createState() =>
      _HolographicScratchCanvasState();
}

class _HolographicScratchCanvasState extends State<HolographicScratchCanvas> {
  /// D2.018 - touch points published via a ValueNotifier so only the
  /// foil CustomPaint listens. Parent Stack does not rebuild.
  final ValueNotifier<List<Offset?>> _points = ValueNotifier(<Offset?>[]);

  bool _revealed = false;
  Size? _canvasSize;

  @override
  void dispose() {
    _points.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_revealed) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    _canvasSize = renderBox.size;
    final localPos = renderBox.globalToLocal(details.globalPosition);

    // Append + notify (one allocation per pan update is unavoidable;
    // we accept it because the parent does not rebuild).
    _points.value = <Offset?>[..._points.value, localPos];

    // Light haptic every ~10 points.
    if (_points.value.length % 10 == 0) {
      HapticFeedback.selectionClick();
    }

    _checkReveal();
  }

  void _onPanEnd(DragEndDetails _) {
    if (_revealed) return;
    _points.value = <Offset?>[..._points.value, null];
  }

  void _checkReveal() {
    final size = _canvasSize;
    if (size == null) return;
    final totalArea = size.width * size.height;
    final brushArea = widget.brushSize * widget.brushSize * 3.14;
    final scratchedPoints = _points.value.where((p) => p != null).length;
    final scratchedArea = scratchedPoints * brushArea * 0.3;
    final ratio = scratchedArea / totalArea;

    if (ratio >= widget.revealThreshold && !_revealed) {
      _revealed = true;
      HapticFeedback.heavyImpact();
      widget.onRevealed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: widget.child,
          ),
          if (!_revealed)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: RepaintBoundary(
                child: ValueListenableBuilder<List<Offset?>>(
                  valueListenable: _points,
                  builder: (context, value, _) {
                    return CustomPaint(
                      painter: _ScratchFoilPainter(
                        touchPoints: value,
                        brushSize: widget.brushSize,
                        hintText: 'scratch.foil_hint'.tr(),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScratchFoilPainter extends CustomPainter {
  _ScratchFoilPainter({
    required this.touchPoints,
    required this.brushSize,
    required this.hintText,
  });
  final List<Offset?> touchPoints;
  final double brushSize;
  final String hintText;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint(),
    );

    // S108 — brand foil: teal→cyan→gold family only. foilViolet removed
    // (S92: no purple outside Ultra division + wheel — the rainbow foil
    // was the "garish" tell on the founder screenshots).
    final foilPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          AppColors.foilTeal,
          AppColors.foilCyan,
          AppColors.goldBrand,
          AppColors.foilTeal,
        ],
        stops: <double>[0.0, 0.35, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      foilPaint,
    );

    final stripePaint = Paint()..color = Colors.white.withValues(alpha: 0.10);
    const stripeSpacing = 14.0;
    for (var x = -size.height;
        x < size.width + size.height;
        x += stripeSpacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripePaint..strokeWidth = 1.5,
      );
    }

    final tp = TextPainter(
      text: TextSpan(
        text: hintText,
        style: const TextStyle(
          color: Color(0x66FFFFFF),
          fontSize: 24,
          fontWeight: FontWeight.w900,
          fontFamily: 'Anton',
          letterSpacing: 4,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );

    final clearPaint = Paint()
      ..blendMode = BlendMode.clear
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    for (final point in touchPoints) {
      if (point != null) {
        canvas.drawCircle(point, brushSize, clearPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScratchFoilPainter old) {
    return old.touchPoints.length != touchPoints.length;
  }
}
