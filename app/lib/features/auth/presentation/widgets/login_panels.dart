import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

/// Login screen panels module — extracted from login_screen.dart in
/// v18.0.23 (pure cut, no behavioural change).
///
/// Public surface (consumed by _LoginScreenState):
///   - [LoginSignInCard]    central sign-in card with auth methods
///   - [LoginHeroStatCard]  the 3 hero stat tiles on top
///
/// _SocialAuthButton (used only inside LoginSignInCard) stays file-private.

class LoginSignInCard extends StatelessWidget {
  const LoginSignInCard({super.key, 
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

enum HeroTone { live, rank, streak }

class LoginHeroStatCard extends StatelessWidget {
  const LoginHeroStatCard({super.key, 
    required this.tone,
    required this.leading,
    required this.content,
  });

  final HeroTone tone;
  final String leading;
  final String content;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      HeroTone.live => AppColors.loss,
      HeroTone.rank => AppColors.primary,
      HeroTone.streak => AppColors.warning,
    };

    final delay = switch (tone) {
      HeroTone.live => 300.ms,
      HeroTone.rank => 400.ms,
      HeroTone.streak => 500.ms,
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
                  borderRadius: BorderRadius.circular(999),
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
