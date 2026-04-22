import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EmojiRainEffect extends StatefulWidget {
  const EmojiRainEffect({required this.emoji, required this.onFinished, super.key});
  final String emoji;
  final VoidCallback onFinished;

  @override
  State<EmojiRainEffect> createState() => _EmojiRainEffectState();
}

class _EmojiRainEffectState extends State<EmojiRainEffect> {
  final List<_Particle> _particles = [];
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    // Generate particles
    for (var i = 0; i < 30; i++) {
      _particles.add(_Particle(
        x: _random.nextDouble(),
        delay: _random.nextInt(1500),
        duration: 2000 + _random.nextInt(1000),
        size: 20.0 + _random.nextDouble() * 20.0,
      ),);
    }
    
    // Cleanup after rain
    Future.delayed(const Duration(milliseconds: 5000), widget.onFinished);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: Stack(
          children: _particles.map((p) {
            return _EmojiParticle(
              emoji: widget.emoji,
              particle: p,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({required this.x, required this.delay, required this.duration, required this.size});
  final double x; // 0.0 to 1.0
  final int delay; // ms
  final int duration; // ms
  final double size;
}

class _EmojiParticle extends StatelessWidget {
  const _EmojiParticle({required this.emoji, required this.particle});
  final String emoji;
  final _Particle particle;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(particle.x * 2 - 1, -1.2),
      child: Text(
        emoji,
        style: TextStyle(fontSize: particle.size),
      )
          .animate(delay: particle.delay.ms)
          .moveY(begin: 0, end: MediaQuery.of(context).size.height * 1.2, duration: particle.duration.ms, curve: Curves.easeInQuad)
          .rotate(begin: 0, end: 1, duration: particle.duration.ms),
    );
  }
}
