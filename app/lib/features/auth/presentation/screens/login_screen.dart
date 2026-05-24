import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/auth/presentation/widgets/login_panels.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref
          .read(authNotifierProvider.notifier)
          .sendOtp(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final screenHeight = MediaQuery.of(context).size.height;

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.step == AuthStep.otpSent && previous?.step != AuthStep.otpSent) {
        context.push('/login/otp', extra: _emailController.text.trim());
      }
    });

    final isLoading = authState.step == AuthStep.sendingOtp ||
        authState.step == AuthStep.verifying;
    final showAppleSignIn =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Background layers ──────────────────────────────────────────
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.splashRadial,
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),

          const Positioned.fill(
            child: FootballFieldPattern(
              opacity: 0.05,
              color: AppColors.primary,
            ),
          ),

          // Footballer silhouette — right side, 35% opacity
          Positioned(
            top: 0,
            right: -60,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.32,
                child: Image.asset(
                  'assets/images/login_hero.png',
                  height: screenHeight * 0.52,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 900.ms).moveX(
                begin: 60,
                end: 0,
                duration: 900.ms,
                curve: Curves.easeOutCubic,
              ),

          // Gradient mask over silhouette (left fade)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      AppColors.background.withValues(alpha: 0),
                      AppColors.background.withValues(alpha: 0.75),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight - 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: RivalaLogo(size: 28),
                    )
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: 0.08, end: 0),

                    const SizedBox(height: 32),

                    // Headline
                    Text(
                      'The Rivalry\nStarts Here',
                      style: BrandTypography.display(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                        height: 1.05,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 80.ms, duration: 600.ms)
                        .slideY(begin: 0.15, end: 0),

                    const SizedBox(height: 10),

                    const Text(
                      'Football. Live. Between rivals.',
                      style: TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ).animate(delay: 150.ms).fadeIn(duration: 500.ms),

                    const SizedBox(height: 28),

                    // Social proof cards
                    const LoginHeroStatCard(
                      tone: HeroTone.live,
                      leading: '🔴 LIVE',
                      content: "MCI 2 — 1 RMA · 78'",
                    ),
                    const SizedBox(height: 8),
                    const LoginHeroStatCard(
                      tone: HeroTone.rank,
                      leading: '# 1',
                      content: 'Rachid · 28,400 pts',
                    ),
                    const SizedBox(height: 8),
                    const LoginHeroStatCard(
                      tone: HeroTone.streak,
                      leading: 'STREAK',
                      content: '7 days · +50 coins today',
                    ),

                    const SizedBox(height: 28),

                    // Sign-in card — liquid glass
                    LoginSignInCard(
                      formKey: _formKey,
                      emailController: _emailController,
                      isLoading: isLoading,
                      error: authState.error,
                      onSubmit: _submit,
                      showAppleSignIn: showAppleSignIn,
                      onAppleSignIn: () => ref
                          .read(authNotifierProvider.notifier)
                          .signInWithApple(),
                    )
                        .animate()
                        .slideY(
                          begin: 0.08,
                          end: 0,
                          duration: 700.ms,
                          curve: Curves.easeOutCubic,
                        )
                        .fadeIn(duration: 700.ms),

                    const SizedBox(height: 20),

                    const Center(
                      child: Text(
                        'NO PASSWORD · NO SPAM · 18+',
                        style: TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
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

// ─── Sign-in card ─────────────────────────────────────────────────────────────


// ─── Login panels ──────────────────────────────────────────────────────

// 3 widgets (_SignInCard, _HeroStatCard, _SocialAuthButton) extracted
// to features/auth/presentation/widgets/login_panels.dart in v18.0.23.
// Public: LoginSignInCard, LoginHeroStatCard.
