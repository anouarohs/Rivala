import 'package:flutter/material.dart';

/// D2.038 - Horizontal shake animation for error feedback.
///
/// Wrap any widget that needs to "say no" (rejected pick, invalid OTP,
/// insufficient balance) and call [trigger] on the [ErrorShakeController]
/// to play a 320ms horizontal shake.
///
/// Use sparingly - shake is a strong negative signal. Default is 3
/// oscillations of decreasing amplitude (8px, 5px, 2px).
///
/// ```dart
/// final shake = ErrorShakeController();
/// // wrap input
/// ErrorShake(controller: shake, child: TextField(...))
/// // somewhere in callback
/// shake.trigger();
/// ```
class ErrorShakeController {
  _ErrorShakeState? _state;

  void _attach(_ErrorShakeState s) => _state = s;
  void _detach(_ErrorShakeState s) {
    if (_state == s) _state = null;
  }

  /// Plays the shake. Safe to call when not attached.
  void trigger() {
    _state?._play();
  }
}

class ErrorShake extends StatefulWidget {
  const ErrorShake({
    required this.controller,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
    super.key,
  });

  final ErrorShakeController controller;
  final Widget child;
  final Duration duration;

  @override
  State<ErrorShake> createState() => _ErrorShakeState();
}

class _ErrorShakeState extends State<ErrorShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    duration: widget.duration,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    widget.controller._attach(this);
  }

  @override
  void didUpdateWidget(covariant ErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller._detach(this);
      widget.controller._attach(this);
    }
  }

  @override
  void dispose() {
    widget.controller._detach(this);
    _ctrl.dispose();
    super.dispose();
  }

  void _play() {
    if (!mounted) return;
    _ctrl
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        // Three decaying sinusoidal half-cycles: 8 -> 5 -> 2 px.
        final t = _ctrl.value;
        final dx = _shakeOffset(t);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }

  static double _shakeOffset(double t) {
    if (t <= 0 || t >= 1) return 0;
    if (t < 0.33) {
      return 8 * (t / 0.33) * _signWave(t * 18);
    }
    if (t < 0.66) {
      final lt = (t - 0.33) / 0.33;
      return 5 * (1 - lt) * _signWave((t - 0.33) * 18);
    }
    final lt = (t - 0.66) / 0.34;
    return 2 * (1 - lt) * _signWave((t - 0.66) * 18);
  }

  static double _signWave(double x) {
    // Cheap triangle wave in [-1, 1].
    final m = x % 2.0;
    return m < 1.0 ? (m * 2 - 1) : (1 - (m - 1) * 2);
  }
}
