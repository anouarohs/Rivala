import 'package:flutter/widgets.dart';

/// D1.006 - Minimum 44x44 touch target enforcement.
///
/// Apple HIG requires 44x44 pt; Material 3 recommends 48x48 dp. We use 44
/// as the floor since iOS users are stricter and Android deprioritizes a
/// few extra pixels in dense lists.
///
/// Wrap any tappable visual icon smaller than 44 logical pixels in this
/// widget. The visual icon stays its original size while the hit-test
/// area expands transparently to 44 minimum.
///
/// ```dart
/// MinTouchTarget(
///   onTap: _close,
///   child: const Icon(Icons.close_rounded, size: 18),
/// )
/// ```
class MinTouchTarget extends StatelessWidget {
  const MinTouchTarget({
    required this.child,
    required this.onTap,
    this.minSize = 44,
    this.behavior = HitTestBehavior.opaque,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback onTap;
  final double minSize;
  final HitTestBehavior behavior;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tappable = GestureDetector(
      behavior: behavior,
      onTap: onTap,
      child: SizedBox(
        width: minSize,
        height: minSize,
        child: Center(child: child),
      ),
    );
    if (semanticLabel == null) return tappable;
    return Semantics(label: semanticLabel, button: true, child: tappable);
  }
}
