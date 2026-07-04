import 'package:flutter/material.dart';

/// S102 P2 — Stadium LED matrix text (signature kit §8, "dot-matrix
/// stadium-LED accents for the live data layer").
///
/// Renders a numeric string the way a stadium board does: a 5×7 dot
/// grid per glyph, lit dots glowing over faintly-visible OFF pixels —
/// the texture that makes it read "arena screen", not retro-game.
/// Rides Fontfabric's 2026 "Digital Narrative" trend.
///
/// Glyph set is deliberately minimal (digits, `:`, `+`, `'`, space) —
/// countdowns, live minutes, momentum ticks. Anything textual belongs
/// to the type system, not the board.
///
/// Cheap by construction: pure CustomPaint, no blur filters (the glow
/// is a second, larger low-alpha circle per lit dot), repaints only
/// when [text] or [color] changes. Wrap call-sites that tick every
/// second in a RepaintBoundary (the POWER chip already is).
class LedMatrixText extends StatelessWidget {
  const LedMatrixText(
    this.text, {
    required this.color,
    super.key,
    this.dotSize = 2.6,
    this.dotGap = 1.4,
    this.unlitAlpha = 0.07,
  });

  final String text;
  final Color color;

  /// Diameter of one lit dot, logical px.
  final double dotSize;

  /// Space between dot cells.
  final double dotGap;

  /// Alpha of the OFF pixels (0 hides the board texture entirely).
  final double unlitAlpha;

  double get _cell => dotSize + dotGap;

  @override
  Widget build(BuildContext context) {
    final width = _LedFont.textCols(text) * _cell;
    final height = _LedFont.rows * _cell;
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(width, height),
          painter: _LedPainter(
            text: text,
            color: color,
            dotSize: dotSize,
            dotGap: dotGap,
            unlitAlpha: unlitAlpha,
          ),
        ),
      ),
    );
  }
}

class _LedPainter extends CustomPainter {
  const _LedPainter({
    required this.text,
    required this.color,
    required this.dotSize,
    required this.dotGap,
    required this.unlitAlpha,
  });

  final String text;
  final Color color;
  final double dotSize;
  final double dotGap;
  final double unlitAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = dotSize + dotGap;
    final r = dotSize / 2;
    final lit = Paint()..color = color;
    final halo = Paint()..color = color.withValues(alpha: 0.16);
    final off = Paint()..color = color.withValues(alpha: unlitAlpha);

    var colCursor = 0;
    for (final ch in text.split('')) {
      final glyph = _LedFont.glyphs[ch];
      if (glyph == null) {
        colCursor += _LedFont.spaceCols;
        continue;
      }
      final glyphCols = glyph.first.length;
      for (var row = 0; row < _LedFont.rows; row++) {
        for (var col = 0; col < glyphCols; col++) {
          final cx = (colCursor + col) * cell + r;
          final cy = row * cell + r;
          if (glyph[row][col] == '1') {
            canvas.drawCircle(Offset(cx, cy), r * 1.9, halo);
            canvas.drawCircle(Offset(cx, cy), r, lit);
          } else if (unlitAlpha > 0) {
            canvas.drawCircle(Offset(cx, cy), r * 0.72, off);
          }
        }
      }
      colCursor += glyphCols + 1; // 1 blank column between glyphs
    }
  }

  @override
  bool shouldRepaint(covariant _LedPainter old) =>
      old.text != text ||
      old.color != color ||
      old.dotSize != dotSize ||
      old.dotGap != dotGap ||
      old.unlitAlpha != unlitAlpha;
}

/// 5×7 dot font, numeric board subset. Rows top→bottom, '1' = lit.
abstract final class _LedFont {
  static const int rows = 7;
  static const int spaceCols = 3;

  /// Total column count for [text] (glyph cols + 1 spacing col between
  /// glyphs; unknown chars count as a space).
  static int textCols(String text) {
    var cols = 0;
    for (final ch in text.split('')) {
      final g = glyphs[ch];
      cols += g == null ? spaceCols : g.first.length + 1;
    }
    return cols == 0 ? 0 : cols - 1; // no trailing spacing column
  }

  static const Map<String, List<String>> glyphs = {
    '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
    '3': ['11111', '00010', '00100', '00010', '00001', '10001', '01110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
    ':': ['00', '11', '11', '00', '11', '11', '00'],
    '+': ['00000', '00100', '00100', '11111', '00100', '00100', '00000'],
    "'": ['01', '01', '10', '00', '00', '00', '00'],
  };
}
