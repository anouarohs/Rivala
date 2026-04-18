import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/missions/data/wheel_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

class RivalWheelScreen extends ConsumerStatefulWidget {
  const RivalWheelScreen({super.key});

  @override
  ConsumerState<RivalWheelScreen> createState() => _RivalWheelScreenState();
}

class _RivalWheelScreenState extends ConsumerState<RivalWheelScreen> with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _animation;
  double _currentRotation = 0.0;
  bool _isSpinning = false;
  WheelSpinResult? _lastResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(seconds: 5));
    _animation = CurvedAnimation(parent: _spinController, curve: Curves.easeOutQuart);
    
    _spinController.addListener(() {
      setState(() {
         // Add friction/suspense noise
         _currentRotation = _spinController.value;
         // Trigger haptic tick every 45 degrees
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

      // Calculate target rotation
      // Segment 0 is at -22.5 to 22.5
      // Each segment is 45 degrees
      // We want to stop at segmentIndex
      const fullRotations = 5;
      final targetAngle = (360 * fullRotations) + (result.segmentIndex * 45.0);
      
      _spinController.reset();
      _animation = Tween<double>(begin: 0, end: targetAngle / 360).animate(
        CurvedAnimation(parent: _spinController, curve: Curves.easeOutQuart),
      );
      
      _spinController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _onSpinEnd() {
    setState(() {
      _isSpinning = false;
    });

    if (_lastResult != null) {
      if (_lastResult!.prizeValue > 0) {
        FloatingRewardOverlay.show(
          context,
          amount: _lastResult!.prizeValue,
          type: RewardType.coins,
        );
      }
      _showResultOverlay(_lastResult!);
      // Refresh balance and eligibility
      final user = ref.read(authNotifierProvider).user;
      if (user != null) {
        ref.invalidate(wheelEligibilityProvider(user.id));
      }
    }
  }

  void _showResultOverlay(WheelSpinResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result.prizeType == 'jackpot' ? 'wheel.jackpot'.tr() : 'wheel.winner'.tr(),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFamily: 'SpaceGrotesk',
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut).shimmer(),
            const SizedBox(height: 10),
            Text(
              'reward.coins_earned'.tr(namedArgs: {'amount': result.prizeValue.toString()}),
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 28,
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: const Text('EXCELLENT', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).user;
    final eligibilityAsync = user != null ? ref.watch(wheelEligibilityProvider(user.id)) : null;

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
                  center: Alignment.center,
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
                  // Outer Glow
                  Container(
                    width: 340,
                    height: 340,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 60, spreadRadius: 10),
                      ],
                    ),
                  ),

                  // The Rotating Wheel
                  RotationTransition(
                    turns: _animation,
                    child: CustomPaint(
                      size: const Size(320, 320),
                      painter: WheelPainter(),
                    ),
                  ),

                  // Center Pin
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)],
                      gradient: const RadialGradient(colors: [Colors.white, Color(0xFFB0BEC5)]),
                    ),
                    child: Center(
                      child: Image.asset('assets/images/rivala_logo.png', width: 40, errorBuilder: (_, __, ___) => const Icon(Icons.star, color: AppColors.primary)),
                    ),
                  ),

                  // Indicator (Fixed)
                  Positioned(
                    top: 0,
                    child: const Icon(Icons.arrow_drop_down, color: Colors.white, size: 50).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(end: 5, duration: 1.seconds),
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

          // Back Button
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.chevron_left, color: Colors.white, size: 40),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHUD(AsyncValue<WheelEligibility>? eligibilityAsync) {
    return Positioned(
      top: 120,
      left: 0,
      right: 0,
      child: Column(
        children: [
          const Text(
            'THE RIVAL WHEEL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2,
            ),
          ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.2),
          const SizedBox(height: 8),
          Text(
            'TEST YOUR LUCK, CLAIM YOUR GLORY',
            style: TextStyle(color: AppColors.primary.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildSpinButton(WheelEligibility? eligibility) {
    final bool isFree = eligibility?.canSpinFree ?? false;
    
    return GestureDetector(
      onTap: _startSpin,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: const LinearGradient(colors: [Colors.white, Color(0xFFCFD8DC)]),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 5)),
          ],
        ),
        child: _isLoading 
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
          : Text(
              isFree ? 'SPIN FOR FREE' : 'SPIN FOR 100 COINS',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16),
            ),
      ),
    ).animate(target: _isSpinning ? 0 : 1).scale(begin: const Offset(0.9, 0.9), duration: 2.seconds, curve: Curves.easeInOut).shimmer(color: Colors.white30);
  }
}

class WheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    
    final paint = Paint()..style = PaintingStyle.fill;
    
    final List<Color> colors = [
      const Color(0xFF0D47A1), // Blue
      const Color(0xFF1976D2),
      const Color(0xFF0D47A1),
      const Color(0xFF1976D2),
      const Color(0xFF2196F3),
      const Color(0xFF1565C0),
      const Color(0xFF004D40), // Dark Teal
      const Color(0xFF00BFA5), // Neon Teal (JACKPOT)
    ];

    const double segmentAngle = math.pi * 2 / 8;

    for (int i = 0; i < 8; i++) {
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, i * segmentAngle - (math.pi / 2) - (segmentAngle / 2), segmentAngle, true, paint);
      
      // Draw border
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(rect, i * segmentAngle - (math.pi / 2) - (segmentAngle / 2), segmentAngle, true, borderPaint);

      // Draw values (Simplified icons)
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * segmentAngle);
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: _getPrizeLabel(i),
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(-textPainter.width / 2, -radius + 40));
      canvas.restore();
    }

    // Outer ring
    final ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, ringPaint);
  }

  String _getPrizeLabel(int i) {
    return switch (i) {
      0 => '50 🪙',
      1 => '100 🪙',
      2 => 'XP x2',
      3 => '⚡',
      4 => '250 🪙',
      5 => '🎁',
      6 => '500 🪙',
      7 => 'JACKPOT',
      _ => '',
    };
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
