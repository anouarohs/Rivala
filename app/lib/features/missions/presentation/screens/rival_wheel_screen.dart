import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/wheel_repository.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

class RivalWheelScreen extends ConsumerStatefulWidget {
  const RivalWheelScreen({super.key});

  @override
  ConsumerState<RivalWheelScreen> createState() => _RivalWheelScreenState();
}

class _RivalWheelScreenState extends ConsumerState<RivalWheelScreen>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _animation;
  late ConfettiController _confettiController;
  double _currentRotation = 0;
  bool _isSpinning = false;
  WheelSpinResult? _lastResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _spinController =
        AnimationController(vsync: this, duration: const Duration(seconds: 5));
    _animation =
        CurvedAnimation(parent: _spinController, curve: Curves.easeOutQuart);
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));

    _spinController.addListener(() {
      setState(() {
        _currentRotation = _spinController.value;
        if ((_currentRotation * 360 * 10).toInt() % 450 == 0) {
          HapticFeedback.lightImpact();
        }
      });
    });

    _spinController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onSpinEnd();
      }
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _startSpin() async {
    if (_isSpinning || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ref.read(wheelRepositoryProvider).spin();
      setState(() {
        _lastResult = result;
        _isLoading = false;
        _isSpinning = true;
      });

      const fullRotations = 6;
      final targetAngle = (360 * fullRotations) + (result.segmentIndex * 45.0);

      _spinController.reset();
      _animation = Tween<double>(begin: 0, end: targetAngle / 360).animate(
        CurvedAnimation(parent: _spinController, curve: Curves.easeOutQuart),
      );

      unawaited(_spinController.forward());
    } on Exception catch (_) {
      if (mounted) setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('errors.generic'.tr())));
      }
    }
  }

  void _onSpinEnd() {
    setState(() {
      _isSpinning = false;
    });

    if (_lastResult != null) {
      HapticFeedback.heavyImpact();

      if (_lastResult!.prizeType == 'jackpot' ||
          _lastResult!.prizeValue >= 250) {
        _confettiController.play();
      }

      if (_lastResult!.prizeValue > 0) {
        FloatingRewardOverlay.show(
          context,
          amount: _lastResult!.prizeValue,
          type: RewardType.coins,
        );
      }
      _showResultOverlay(_lastResult!);

      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.invalidate(wheelEligibilityProvider(user.id));
      }
    }
  }

  void _showResultOverlay(WheelSpinResult result) {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) => Center(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                result.prizeType == 'jackpot'
                    ? 'wheel.jackpot'.tr()
                    : 'wheel.magnificent'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  fontFamily: 'SpaceGrotesk',
                  letterSpacing: -1,
                ),
              )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .shimmer(),
              const SizedBox(height: 12),
              Text(
                'wheel.win_coins'.tr(
                  namedArgs: {'amount': '${result.prizeValue}'},
                ),
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 32,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 60),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 20)
                    ],
                  ),
                  child: Text(
                    'wheel.claim'.tr(),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final eligibilityAsync =
        user != null ? ref.watch(wheelEligibilityProvider(user.id)) : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Immersive Deep Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xFF1A237E), Colors.black],
                  radius: 1.2,
                ),
              ),
            ),
          ),

          // 2. Centered HUD
          _buildHUD(eligibilityAsync),

          // 3. The 3D Wheel (Centered & Immersive)
          Center(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // Perspective
                ..rotateX(-0.2), // Slight tilt
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Glow (Dynamic based on spin speed)
                  AnimatedBuilder(
                    animation: _spinController,
                    builder: (context, child) {
                      final intensity = _isSpinning
                          ? (1.0 - (_spinController.value * 0.5))
                          : 0.0;
                      return Container(
                        width: 340,
                        height: 340,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary
                                  .withValues(alpha: 0.2 + (0.3 * intensity)),
                              blurRadius: 40 + (40 * intensity),
                              spreadRadius: 5 + (15 * intensity),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Light Trails (Speed sensitive)
                  if (_isSpinning)
                    ...List.generate(
                      3,
                      (i) => RotationTransition(
                        turns: AlwaysStoppedAnimation(
                            _spinController.value * (1 + i * 0.1)),
                        child: Container(
                          width: 330,
                          height: 330,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary
                                  .withValues(alpha: 0.1 - (i * 0.03)),
                              width: 2,
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 500.ms),
                    ),

                  // The Rotating Wheel
                  RepaintBoundary(
                    child: RotationTransition(
                      turns: _animation,
                      child: CustomPaint(
                        size: const Size(320, 320),
                        painter: WheelPainter(),
                      ),
                    ),
                  ),

                  // Center Pin
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 15)
                      ],
                      gradient: const RadialGradient(
                        colors: [Colors.white, Color(0xFF90A4AE)],
                        stops: [0.3, 1.0],
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          'images/rivala_logo.png',
                          errorBuilder: (_, __, ___) => const Icon(Icons.star,
                              color: Colors.blueGrey, size: 30),
                        ),
                      ),
                    ),
                  ),

                  // Indicator (Fixed) - Reactive to ticks
                  Positioned(
                    top: -10,
                    child: const Icon(Icons.arrow_drop_down,
                            color: Colors.white, size: 60)
                        .animate(target: _isSpinning ? 1 : 0)
                        .shake(hz: 8, rotation: 0.1)
                        .moveY(end: 5),
                  ),
                ],
              ),
            ),
          ),

          // 4. Action Button
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: _buildSpinButton(eligibilityAsync?.valueOrNull),
            ),
          ),

          // 5. Celebration (Confetti)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                AppColors.primary,
                AppColors.accent,
                Colors.white,
                Colors.amber
              ],
              createParticlePath: _drawStar,
            ),
          ),

          // Back Button
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon:
                  const Icon(Icons.chevron_left, color: Colors.white, size: 40),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Path _drawStar(Size size) {
    // Basic star path for particles
    double degToRad(double deg) => deg * (math.pi / 180.0);
    const numberOfPoints = 5;
    final halfWidth = size.width / 2;
    final externalRadius = halfWidth;
    final internalRadius = halfWidth / 2.5;
    final degreesPerStep = degToRad(360 / numberOfPoints);
    final halfDegreesPerStep = degreesPerStep / 2;
    final path = Path();
    final fullAngle = degToRad(360);
    path.moveTo(size.width, halfWidth);
    for (double step = 0; step < fullAngle; step += degreesPerStep) {
      path.lineTo(halfWidth + externalRadius * math.cos(step),
          halfWidth + externalRadius * math.sin(step));
      path.lineTo(
          halfWidth + internalRadius * math.cos(step + halfDegreesPerStep),
          halfWidth + internalRadius * math.sin(step + halfDegreesPerStep));
    }
    path.close();
    return path;
  }

  Widget _buildHUD(AsyncValue<WheelEligibility>? eligibilityAsync) {
    return Positioned(
      top: 120,
      left: 0,
      right: 0,
      child: Column(
        children: [
          Text(
            'wheel.title'.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2,
            ),
          ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.2),
          const SizedBox(height: 8),
          Text(
            'wheel.tagline'.tr(),
            style: TextStyle(
              color: AppColors.primary.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildSpinButton(WheelEligibility? eligibility) {
    final isFree = eligibility?.canSpinFree ?? false;

    return GestureDetector(
      onTap: _startSpin,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient:
              const LinearGradient(colors: [Colors.white, Color(0xFFCFD8DC)]),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 5)),
          ],
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black))
            : Text(
                isFree
                    ? 'wheel.spin_free'.tr()
                    : 'wheel.spin_paid'.tr(namedArgs: const {'amount': '100'}),
                style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 16),
              ),
      ),
    )
        .animate(target: _isSpinning ? 0 : 1)
        .scale(
            begin: const Offset(0.9, 0.9),
            duration: 2.seconds,
            curve: Curves.easeInOut)
        .shimmer(color: Colors.white30);
  }
}

class WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()..style = PaintingStyle.fill;

    final colors = <Color>[
      const Color(0xFF0D47A1), // Deep Blue
      const Color(0xFF1565C0),
      const Color(0xFF0D47A1),
      const Color(0xFF1565C0),
      const Color(0xFF1E88E5),
      const Color(0xFF1565C0),
      const Color(0xFF004D40), // Dark Teal
      const Color(0xFFFFD700), // PURE GOLD (JACKPOT)
    ];

    const segmentAngle = math.pi * 2 / 8;

    for (var i = 0; i < 8; i++) {
      final startAngle = i * segmentAngle - (math.pi / 2) - (segmentAngle / 2);

      // 1. Segment Base with Gradient
      paint.shader = RadialGradient(
        colors: [
          colors[i % colors.length].withValues(alpha: 0.9),
          colors[i % colors.length].withValues(alpha: 0.6),
        ],
        radius: 0.8,
      ).createShader(rect);

      canvas.drawArc(rect, startAngle, segmentAngle, true, paint);

      // 2. Segment Highlights (Specular edge)
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawArc(
          rect.deflate(2), startAngle, segmentAngle, true, highlightPaint);

      // 3. Segment Borders (Neon lines)
      final borderPaint = Paint()
        ..color = i == 7
            ? Colors.amber.withValues(alpha: 0.5)
            : Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(rect, startAngle, segmentAngle, true, borderPaint);

      // 4. Rim Pins (Neon Dots)
      _drawRimPin(canvas, center, radius, i * segmentAngle - (math.pi / 2));

      // 5. Draw Value Labels
      _drawLabel(canvas, center, radius, i);
    }

    // Outer Hub (Metallic Ring)
    final ringPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.white, Color(0xFF78909C), Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, ringPaint);
  }

  void _drawRimPin(Canvas canvas, Offset center, double radius, double angle) {
    final pinPos = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );

    // Pin Glow
    canvas.drawCircle(
        pinPos,
        6,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    // Pin Core
    canvas.drawCircle(pinPos, 3, Paint()..color = Colors.white);
  }

  void _drawLabel(Canvas canvas, Offset center, double radius, int i) {
    const segmentAngle = math.pi * 2 / 8;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(i * segmentAngle);

    final textPainter = TextPainter(
      text: TextSpan(
        text: _getPrizeLabel(i),
        style: TextStyle(
          color: i == 7 ? Colors.black : Colors.white,
          fontSize: i == 7 ? 16 : 14,
          fontWeight: FontWeight.w900,
          fontFamily: 'SpaceGrotesk',
          letterSpacing: 1,
          shadows: [
            Shadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4)
          ],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -radius + 45));
    canvas.restore();
  }

  String _getPrizeLabel(int i) {
    return switch (i) {
      0 => '50 🔥',
      1 => '100 🪙',
      2 => 'XP x2',
      3 => '50 ⚡',
      4 => '250 💎',
      5 => 'GIFT 🎁',
      6 => '500 🪙',
      7 => 'JACKPOT',
      _ => '',
    };
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) => false;
}
