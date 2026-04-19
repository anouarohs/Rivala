import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/core/services/app_health_service.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

class ArenaSplashScreen extends ConsumerStatefulWidget {
  const ArenaSplashScreen({super.key});

  @override
  ConsumerState<ArenaSplashScreen> createState() => _ArenaSplashScreenState();
}

class _ArenaSplashScreenState extends ConsumerState<ArenaSplashScreen> {
  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to handle navigation after health check
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkGate());
  }

  void _checkGate() async {
    // 1. Minimum display time for brand impact
    await Future.delayed(const Duration(milliseconds: 3500));
    
    // 2. Refresh health
    await ref.read(appHealthProvider.notifier).checkHealth();
    
    final health = ref.read(appHealthProvider);
    if (health.status == AppHealthStatus.healthy && mounted) {
      context.go('/login');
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
                  child: const Center(
                    child: RivalaLogo(isSmall: true, size: 45),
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
          // 4. Overlays (Blocking)
          _buildHealthOverlay(),
        ],
      ),
    );
  }

  Widget _buildHealthOverlay() {
    final health = ref.watch(appHealthProvider);
    if (health.status == AppHealthStatus.healthy || health.status == AppHealthStatus.error) {
      // We allow error to pass for now to not block if API fails, or we can handle differently
      return const SizedBox.shrink();
    }

    return Container(
      color: Colors.black.withOpacity(0.9),
      padding: const EdgeInsets.all(40),
      child: Center(
        child: ArenaCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                health.status == AppHealthStatus.maintenance ? Icons.engineering : Icons.system_update,
                color: AppColors.primary,
                size: 48,
              ),
              const SizedBox(height: 24),
              Text(
                health.status == AppHealthStatus.maintenance ? 'MAINTENANCE' : 'UPDATE REQUIRED',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 16),
              Text(
                health.message ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedForeground, fontSize: 13),
              ),
              const SizedBox(height: 32),
              if (health.status == AppHealthStatus.updateRequired)
                 SizedBox(
                   width: double.infinity,
                   child: ElevatedButton(
                     onPressed: () { /* Link to Store */ },
                     style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
                     child: const Text('GO TO STORE', style: TextStyle(fontWeight: FontWeight.w900)),
                   ),
                 ),
            ],
          ),
        ),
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
