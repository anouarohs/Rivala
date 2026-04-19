import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';

class ArenaSplashScreen extends ConsumerStatefulWidget {
  const ArenaSplashScreen({super.key});

  @override
  ConsumerState<ArenaSplashScreen> createState() => _ArenaSplashScreenState();
}

class _ArenaSplashScreenState extends ConsumerState<ArenaSplashScreen> {
  @override
  void initState() {
    super.initState();
    _startReveal();
  }

  void _startReveal() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    if (mounted) {
      context.go('/login'); // Handshake will redirect to Home if already logged in
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Neon Energy Paths (Background)
          Positioned.fill(
            child: CustomPaint(
              painter: _EnergyPathPainter(),
            ).animate().fadeIn(duration: 1.seconds),
          ),

          // 2. Cinematic Logo Reveal
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/rivala_logo.png',
                      width: 80,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.star_rounded,
                        color: AppColors.primary,
                        size: 60,
                      ),
                    ),
                  ),
                )
                .animate()
                .scale(begin: const Offset(0.5, 0.5), duration: 1.5.seconds, curve: Curves.easeOutBack)
                .shimmer(delay: 1.seconds, duration: 2.seconds, color: Colors.white24)
                .blurXY(begin: 10, end: 0, duration: 2.seconds),
                
                const SizedBox(height: 24),
                
                const Text(
                  'R  I  V  A  L  A',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 12,
                    fontFamily: 'SpaceGrotesk',
                  ),
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 1.seconds)
                .slideY(begin: 0.2, end: 0, duration: 1.seconds, curve: Curves.easeOutCubic),
                
                const SizedBox(height: 8),
                
                Text(
                  'THE ULTIMATE ARENA'.toUpperCase(),
                  style: TextStyle(
                    color: AppColors.primary.withOpacity(0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                )
                .animate()
                .fadeIn(delay: 1200.ms, duration: 800.ms),
              ],
            ),
          ),
          
          // 3. Loading Indicator (Luxury Style)
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 40,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(1),
                ),
                child: Stack(
                  children: [
                    Container(
                      width: 0,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(1),
                        boxShadow: [BoxShadow(color: AppColors.primary, blurRadius: 4)],
                      ),
                    )
                    .animate()
                    .custom(
                      duration: 3.seconds,
                      builder: (context, value, child) => FractionallySizedBox(
                        widthFactor: value,
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergyPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final random = math.Random(42);
    for (int i = 0; i < 15; i++) {
      final path = Path();
      final startY = random.nextDouble() * size.height;
      path.moveTo(0, startY);
      
      path.quadraticBezierTo(
        size.width / 2,
        startY + (random.nextDouble() - 0.5) * 200,
        size.width,
        random.nextDouble() * size.height,
      );
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
