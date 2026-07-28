import 'dart:math' as math;
import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/services/app_health_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/identity/rivala_logo.dart';
import 'package:rivala/shared/primitives/hologrid_backdrop.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class ArenaSplashScreen extends ConsumerStatefulWidget {
  const ArenaSplashScreen({super.key});

  @override
  ConsumerState<ArenaSplashScreen> createState() => _ArenaSplashScreenState();
}

class _ArenaSplashScreenState extends ConsumerState<ArenaSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkGate());
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _checkGate() async {
    await Future<void>.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    await ref.read(appHealthProvider.notifier).checkHealth();
    if (!mounted) return;
    final health = ref.read(appHealthProvider);
    final canEnter = health.status == AppHealthStatus.healthy ||
        health.status == AppHealthStatus.error;
    if (!canEnter) return;
    // S119 — en LOCAL_VIEW, atterrir directement dans l'app.
    // Le `redirect` du router autorise déjà la navigation sans session
    // (`if (session == null) return null`, app_router.dart), mais le splash
    // envoyait sur `/login` en dur : le founder — qui n'a pas de device et
    // dont la seule fenêtre est ce build web — restait coincé derrière un
    // formulaire e-mail qui ne peut pas aboutir sans Supabase.
    context.go(kLocalView ? '/' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Layer 0 — deep gradient
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    AppColors.splashRadial,
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),

          // Layer 1 — football field texture
          const Positioned.fill(
            child: FootballFieldPattern(
              opacity: 0.04,
              color: AppColors.primary,
            ),
          ),

          // Layer 2 — radial floodlight glow
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.2),
                    radius: 0.65,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.07),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Layer 3 — energy paths
          Positioned.fill(
            child: CustomPaint(
              painter: _EnergyPathPainter(),
            ).animate().fadeIn(duration: 1200.ms),
          ),

          // Layer 3b — S118 Claude Design v4 hologrid: the perspective floor
          // anchored to the bottom edge. Opacity .7 here (hero surface, no
          // text below the pills) so the horizon actually reads through the
          // splash radial; the asset carries its own top fade, so NO extra
          // darkener is added over it.
          const Positioned.fill(
            child: HologridBackdrop(opacity: 0.7),
          ),

          // Layer 4 — center content
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // S112 — the REAL brand hero: the pro-rendered metallic
                  // wordmark (assets/branding/wordmark_v18.png, gold→teal
                  // beveled 3D). No more hand-drawn logo on the #1 brand
                  // surface; the vector RivalaLogo stays for dense bars.
                  Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(48),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 70,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(48),
                      child: Image.asset(
                        'assets/branding/wordmark_v18.png',
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (_, __, ___) =>
                            const Center(child: RivalaLogo(size: 28)),
                      ),
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.6, 0.6),
                        duration: 900.ms,
                        curve: Curves.easeOutBack,
                      )
                      .fadeIn(duration: 600.ms),

                  const SizedBox(height: 24),

                  // Tagline
                  Text(
                    'app.tagline_caps'.tr(),
                    style: BrandTypography.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedForeground,
                      letterSpacing: 3.5,
                    ),
                  ).animate(delay: 300.ms).fadeIn(duration: 500.ms),

                  const SizedBox(height: 6),

                  // Subtitle
                  Text(
                    'app.subtitle'.tr(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedForeground,
                      height: 1.4,
                      fontFamily: 'Inter',
                    ),
                  ).animate(delay: 450.ms).fadeIn(duration: 500.ms),

                  const SizedBox(height: 32),

                  // Product pills — liquid glass style
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _SplashPill(
                          icon: Icons.sports_soccer_rounded,
                          label: 'Live Scores'),
                      SizedBox(width: 8),
                      _SplashPill(
                          icon: Icons.bolt_rounded, label: 'Predictions'),
                      SizedBox(width: 8),
                      _SplashPill(
                          icon: Icons.people_outline_rounded,
                          label: 'Community'),
                    ],
                  )
                      .animate(delay: 500.ms)
                      .slideY(
                          begin: 0.3,
                          duration: 500.ms,
                          curve: Curves.easeOutCubic)
                      .fadeIn(duration: 500.ms),
                ],
              ),
            ),
          ),

          // Layer 5 — progress bar (bottom edge, full width, 2px)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _progressController,
              builder: (context, _) {
                return RepaintBoundary(
                  child: LinearProgressIndicator(
                    value: _progressController.value,
                    minHeight: 2,
                    backgroundColor: AppColors.surface3,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                );
              },
            ),
          ),

          // Health overlay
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

    return Positioned.fill(
      child: ClipRect(
        child: BackdropFilter(
          filter: V4Glass.chrome,
          child: Container(
            color: Colors.black.withValues(alpha: 0.85),
            child: Center(
              child: Container(
                margin: const EdgeInsets.all(32),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.surface2.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(24),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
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
                    const SizedBox(height: 20),
                    Text(
                      health.status == AppHealthStatus.maintenance
                          ? 'MAINTENANCE'
                          : 'UPDATE REQUIRED',
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      health.message ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Energy path painter ──────────────────────────────────────────────────────

class _EnergyPathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final random = math.Random(42);
    for (var i = 0; i < 12; i++) {
      final path = Path();
      final startY = random.nextDouble() * size.height;
      path.moveTo(0, startY);
      path.quadraticBezierTo(
        size.width / 2,
        startY + (random.nextDouble() - 0.5) * 180,
        size.width,
        random.nextDouble() * size.height,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Splash pill ──────────────────────────────────────────────────────────────

class _SplashPill extends StatelessWidget {
  const _SplashPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: V4Glass.content,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.20),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.primary, size: 13),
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
        ),
      ),
    );
  }
}
