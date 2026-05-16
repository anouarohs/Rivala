import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// v14.6 — Holographic swipe-to-reveal scratch canvas.
///
/// Inspired by FIFA Ultimate Team pack reveal + StockX foil cards.
/// User swipes finger across the card; mask pixels are removed under
/// the touch. When `revealThreshold` is reached (default 60%), the
/// `onRevealed` callback fires and the card auto-completes.
///
/// Below the foil mask: the reward content widget (CoinIcon + amount).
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
  final List<Offset?> _touchPoints = [];
  bool _hasRevealed = false;
  Size? _canvasSize;

  void _onPanUpdate(DragUpdateDetails details) {
    if (_hasRevealed) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    _canvasSize = renderBox.size;
    final localPos = renderBox.globalToLocal(details.globalPosition);

    setState(() => _touchPoints.add(localPos));

    // Light haptic every ~10 points
    if (_touchPoints.length % 10 == 0) {
      HapticFeedback.selectionClick();
    }

    _checkReveal();
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() => _touchPoints.add(null));
  }

  void _checkReveal() {
    if (_canvasSize == null) return;
    final totalArea = _canvasSize!.width * _canvasSize!.height;
    final brushArea = widget.brushSize * widget.brushSize * 3.14;
    // Rough estimate: each non-null touch point covers brushArea
    final scratchedPoints = _touchPoints.where((p) => p != null).length;
    final scratchedArea = scratchedPoints * brushArea * 0.3; // dedup overlap
    final ratio = scratchedArea / totalArea;

    if (ratio >= widget.revealThreshold && !_hasRevealed) {
      _hasRevealed = true;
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
          // Reward content beneath
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: widget.child,
          ),

          // Holographic foil overlay (scratchable)
          if (!_hasRevealed)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(
                painter: _ScratchFoilPainter(
                  touchPoints: _touchPoints,
                  brushSize: widget.brushSize,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScratchFoilPainter extends CustomPainter {
  _ScratchFoilPainter({required this.touchPoints, required this.brushSize});
  final List<Offset?> touchPoints;
  final double brushSize;

  @override
  void paint(Canvas canvas, Size size) {
    // Save layer for blend mode (clear holes from foil)
    canvas.saveLayer(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint(),
    );

    // 1. Holographic foil background (gradient teal -> violet -> gold shifting)
    final foilPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.foilTeal,
          AppColors.foilViolet,
          AppColors.goldBrand,
          AppColors.foilCyan,
          AppColors.foilTeal,
        ],
        stops: const [0.0, 0.3, 0.55, 0.8, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      foilPaint,
    );

    // 2. Diagonal stripes overlay for foil texture
    final stripePaint = Paint()..color = Colors.white.withValues(alpha: 0.18);
    const stripeSpacing = 14.0;
    for (double x = -size.height;
        x < size.width + size.height;
        x += stripeSpacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripePaint..strokeWidth = 1.5,
      );
    }

    // 3. Center "SCRATCH ME" text watermark
    final tp = TextPainter(
      text: const TextSpan(
        text: 'SCRATCH ME',
        style: TextStyle(
          color: Color(0x66FFFFFF),
          fontSize: 24,
          fontWeight: FontWeight.w900,
          fontFamily: 'Anton',
          letterSpacing: 4,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );

    // 4. Punch holes through the foil where user has touched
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
  bool shouldRepaint(covariant _ScratchFoilPainter oldDelegate) {
    return oldDelegate.touchPoints.length != touchPoints.length;
  }
}
