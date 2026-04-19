import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/services/app_health_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';

class ArenaSplashScreen extends ConsumerStatefulWidget {
  const ArenaSplashScreen({super.key});

  @override
  ConsumerState<ArenaSplashScreen> createState() => _ArenaSplashScreenState();
}

class _ArenaSplashScreenState extends ConsumerState<ArenaSplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkGate());
  }

  Future<void> _checkGate() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    await ref.read(appHealthProvider.notifier).checkHealth();

    final health = ref.read(appHealthProvider);
    final canEnterArena = health.status == AppHealthStatus.healthy ||
        health.status == AppHealthStatus.error;

    if (canEnterArena && mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF02070A),
                    AppColors.background,
                    Color(0xFF02070A),
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: FootballFieldPattern(
              opacity: 0.025,
              color: AppColors.primary,
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _EnergyPathPainter(),
            ).animate().fadeIn(duration: 1.seconds),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.18),
                          AppColors.primary.withOpacity(0.04),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.24),
                          blurRadius: 56,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: RivalaLogo(isSmall: true, size: 54),
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.55, 0.55),
                        duration: 1400.ms,
                        curve: Curves.easeOutBack,
                      )
                      .shimmer(
                        delay: 900.ms,
                        duration: 1700.ms,
                        color: Colors.white24,
                      )
                      .blurXY(begin: 10, end: 0, duration: 1700.ms),
                  const SizedBox(height: 28),
                  const Text(
                    'RIVALA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.foreground,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 7,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ).animate().fadeIn(delay: 350.ms, duration: 900.ms).slideY(
                        begin: 0.18,
                        end: 0,
                        duration: 900.ms,
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 10),
                  const Text(
                    'Le foot. En live. Entre rivaux.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.secondaryForeground,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ).animate().fadeIn(delay: 800.ms, duration: 700.ms),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _SplashPill(
                        icon: Icons.sports_soccer_rounded,
                        label: 'Pronos',
                      ),
                      _SplashPill(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat live',
                      ),
                      _SplashPill(
                        icon: Icons.workspace_premium_outlined,
                        label: 'Coins',
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: 1050.ms, duration: 800.ms)
                      .slideY(begin: 0.22, end: 0, duration: 800.ms),
                ],
              ),
            ),
          ),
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
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.primary,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ).animate().custom(
                          duration: 3.seconds,
                          builder: (context, value, child) =>
                              FractionallySizedBox(
                            widthFactor: value,
                            child: child,
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
          _buildHealthOverlay(),
        ],
      ),
    );
  }

  Widget _buildHealthOverlay() {
    final health = ref.watch(appHealthProvider);
    if (health.status == AppHealthStatus.healthy ||
        health.status == AppHealthStatus.error) {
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
                health.status == AppHealthStatus.maintenance
                    ? Icons.engineering
                    : Icons.system_update,
                color: AppColors.primary,
                size: 48,
              ),
              const SizedBox(height: 24),
              Text(
                health.status == AppHealthStatus.maintenance
                    ? 'MAINTENANCE'
                    : 'UPDATE REQUIRED',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                health.message ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 32),
              if (health.status == AppHealthStatus.updateRequired)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text(
                      'GO TO STORE',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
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
      ..color = AppColors.primary.withOpacity(0.08)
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

class _SplashPill extends StatelessWidget {
  const _SplashPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 13,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
