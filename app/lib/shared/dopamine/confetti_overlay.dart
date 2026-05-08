import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

enum ConfettiPreset {
  pinSuccess,
  badgeUnlock,
  bigWin,
  divisionUp,
}

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    required this.child,
    required this.preset,
    this.play = true,
    this.alignment = AlignmentDirectional.topCenter,
    super.key,
  });

  final Widget child;
  final ConfettiPreset preset;
  final bool play;
  final AlignmentGeometry alignment;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late final ConfettiController _controller;

  _ConfettiSettings get _settings => _ConfettiSettings.forPreset(widget.preset);

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(duration: _settings.duration);
    if (widget.play) {
      _controller.play();
    }
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.play && widget.play) {
      _controller.play();
    }
    if (oldWidget.play && !widget.play) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: widget.alignment,
              child: ConfettiWidget(
                confettiController: _controller,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: settings.emissionFrequency,
                numberOfParticles: settings.particles,
                maxBlastForce: settings.maxBlastForce,
                minBlastForce: settings.minBlastForce,
                gravity: settings.gravity,
                colors: settings.colors,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfettiSettings {
  const _ConfettiSettings({
    required this.duration,
    required this.particles,
    required this.emissionFrequency,
    required this.minBlastForce,
    required this.maxBlastForce,
    required this.gravity,
    required this.colors,
  });

  factory _ConfettiSettings.forPreset(ConfettiPreset preset) {
    return switch (preset) {
      ConfettiPreset.pinSuccess => const _ConfettiSettings(
        duration: Duration(milliseconds: 900),
        particles: 10,
        emissionFrequency: 0.08,
        minBlastForce: 6,
        maxBlastForce: 14,
        gravity: 0.2,
        colors: [
          AppColors.primary,
          AppColors.accent,
          AppColors.warning,
        ],
      ),
      ConfettiPreset.badgeUnlock => const _ConfettiSettings(
        duration: Duration(milliseconds: 1400),
        particles: 20,
        emissionFrequency: 0.06,
        minBlastForce: 8,
        maxBlastForce: 20,
        gravity: 0.24,
        colors: [
          AppColors.primary,
          AppColors.accent,
          AppColors.neonPurple,
          AppColors.warning,
        ],
      ),
      ConfettiPreset.bigWin => const _ConfettiSettings(
        duration: Duration(milliseconds: 1800),
        particles: 30,
        emissionFrequency: 0.05,
        minBlastForce: 10,
        maxBlastForce: 26,
        gravity: 0.22,
        colors: [
          AppColors.primary,
          AppColors.accent,
          AppColors.profit,
          AppColors.warning,
        ],
      ),
      ConfettiPreset.divisionUp => const _ConfettiSettings(
        duration: Duration(milliseconds: 1800),
        particles: 24,
        emissionFrequency: 0.06,
        minBlastForce: 10,
        maxBlastForce: 24,
        gravity: 0.2,
        colors: [
          AppColors.primary,
          AppColors.neonPurple,
          AppColors.warning,
          AppColors.roleFounder,
        ],
      ),
    };
  }

  final Duration duration;
  final int particles;
  final double emissionFrequency;
  final double minBlastForce;
  final double maxBlastForce;
  final double gravity;
  final List<Color> colors;
}
