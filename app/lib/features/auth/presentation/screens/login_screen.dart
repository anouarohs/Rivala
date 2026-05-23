import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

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
                    const _HeroStatCard(
                      tone: _HeroTone.live,
                      leading: '🔴 LIVE',
                      content: "MCI 2 — 1 RMA · 78'",
                    ),
                    const SizedBox(height: 8),
                    const _HeroStatCard(
                      tone: _HeroTone.rank,
                      leading: '# 1',
                      content: 'Rachid · 28,400 pts',
                    ),
                    const SizedBox(height: 8),
                    const _HeroStatCard(
                      tone: _HeroTone.streak,
                      leading: 'STREAK',
                      content: '7 days · +50 coins today',
                    ),

                    const SizedBox(height: 28),

                    // Sign-in card — liquid glass
                    _SignInCard(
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

class _SignInCard extends StatelessWidget {
  const _SignInCard({
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.error,
    required this.onSubmit,
    required this.showAppleSignIn,
    required this.onAppleSignIn,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final String? error;
  final VoidCallback onSubmit;
  final bool showAppleSignIn;
  final VoidCallback onAppleSignIn;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface2.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.05),
                Colors.transparent,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign In',
                  style: BrandTypography.display(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter your email. 6-digit code. No password.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Email field
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surface3.withValues(alpha: 0.8),
                    hintText: 'your@email.com',
                    hintStyle: TextStyle(
                      color: AppColors.mutedForeground.withValues(alpha: 0.5),
                      fontSize: 14,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    prefixIcon: const Icon(
                      Icons.alternate_email_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return 'auth.email_required'.tr();
                    if (!email.contains('@')) return 'auth.email_invalid'.tr();
                    return null;
                  },
                  onFieldSubmitted: (_) => onSubmit(),
                ),

                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    style: const TextStyle(
                      color: AppColors.loss,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // CTA button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.background,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'ENTER THE ARENA',
                                style: BrandTypography.display(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.8,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 14),

                // Trust signal — right next to CTA
                if (showAppleSignIn) ...[
                  const SizedBox(height: 14),
                  _SocialAuthButton(
                    icon: Icons.apple,
                    label: 'auth.apple_signin'.tr(),
                    isLoading: isLoading,
                    onTap: onAppleSignIn,
                  ),
                ],

                const Center(
                  child: Text(
                    'Virtual coins only · No real money · 18+',
                    style: TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 10.5,
                      height: 1.4,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // DEV BYPASS — signs in as a local dev user so all providers work
                if (kDebugMode)
                  Center(
                    child: TextButton(
                      onPressed: () => _devBypassLogin(context),
                      child: Text(
                        'DEV: BYPASS LOGIN (GUEST)',
                        style: TextStyle(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _devBypassLogin(BuildContext context) async {
    const devEmail = 'dev@rivala.local';
    const devPassword = 'devpass123456';

    final supabase = Supabase.instance.client;

    try {
      await supabase.auth.signInWithPassword(
        email: devEmail,
        password: devPassword,
      );
    } on Object {
      try {
        await supabase.auth.signUp(
          email: devEmail,
          password: devPassword,
          data: {'username': 'dev_user'},
        );
      } on Object {
        if (context.mounted) context.go('/');
        return;
      }
    }

    final user = supabase.auth.currentUser;
    if (user != null) {
      await supabase.from('profiles').upsert({
        'id': user.id,
        'username': 'dev_user',
        'display_name': 'Dev Tester',
        'country_code': 'MA',
        // v18.0.4 — column is coins_balance (not coins). The wrong key
        // was making PostgREST throw PGRST204 schema cache errors on
        // every dev-login bypass.
        'coins_balance': 5000,
        'streak_days': 7,
        'division': 'captain',
        'role': 'member',
      });
    }

    if (context.mounted) context.go('/');
  }
}

// ─── Hero stat cards ──────────────────────────────────────────────────────────

enum _HeroTone { live, rank, streak }

class _HeroStatCard extends StatelessWidget {
  const _HeroStatCard({
    required this.tone,
    required this.leading,
    required this.content,
  });

  final _HeroTone tone;
  final String leading;
  final String content;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      _HeroTone.live => AppColors.loss,
      _HeroTone.rank => AppColors.primary,
      _HeroTone.streak => AppColors.warning,
    };

    final delay = switch (tone) {
      _HeroTone.live => 300.ms,
      _HeroTone.rank => 400.ms,
      _HeroTone.streak => 500.ms,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.surface3.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: color.withValues(alpha: 0.5), blurRadius: 6),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                leading,
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BrandTypography.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: delay)
        .slideX(
          begin: 0.25,
          end: 0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        )
        .fadeIn(duration: 500.ms);
  }
}

class _SocialAuthButton extends StatelessWidget {
  const _SocialAuthButton({
    required this.icon,
    required this.label,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: Icon(icon, color: AppColors.foreground, size: 20),
        label: Text(
          label,
          style: BrandTypography.display(
            fontWeight: FontWeight.w700,
            color: AppColors.foreground,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: AppColors.surface3.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
