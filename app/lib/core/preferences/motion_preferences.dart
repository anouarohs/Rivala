import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// D1.025 — Reduce-motion respect.
///
/// Reads the OS-level `disableAnimations` flag (iOS Settings → Accessibility →
/// Motion → Reduce Motion · Android Settings → Accessibility → Remove
/// animations). Consumers should skip non-essential motion when ON:
///
///   - Parallax scrolling
///   - Long shimmer loops
///   - Confetti / particle effects (or reduce particles to 0)
///   - 3D wheel perspective tilt
///   - Long stagger sequences
///
/// Critical motion (button press, sheet slide-in) is always kept because
/// it conveys hierarchy.
///
/// Usage:
/// ```dart
/// final reduceMotion = ref.watch(reduceMotionProvider);
/// if (reduceMotion) return const SizedBox.shrink();
/// ```
final reduceMotionProvider = Provider<bool>((ref) {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  return MediaQueryData.fromView(view).disableAnimations;
});

/// Re-evaluation hook  call when the system setting may have changed
/// (e.g. on app resume from Settings).
class ReduceMotionListener extends StatefulWidget {
  const ReduceMotionListener({required this.child, super.key});

  final Widget child;

  @override
  State<ReduceMotionListener> createState() => _ReduceMotionListenerState();
}

class _ReduceMotionListenerState extends State<ReduceMotionListener>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAccessibilityFeatures() {
    // Force rebuild  the provider re-reads MediaQueryData.fromView.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
