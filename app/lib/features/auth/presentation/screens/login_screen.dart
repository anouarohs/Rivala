import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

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
      ref.read(authNotifierProvider.notifier).sendOtp(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    // Navigate to OTP verify when code is sent
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.step == AuthStep.otpSent && previous?.step != AuthStep.otpSent) {
        context.push('/login/otp', extra: _emailController.text.trim());
      }
    });

    final isLoading = authState.step == AuthStep.sendingOtp;

    return ArenaScaffold(
      body: Stack(
        children: [
          // Hero Silhouette
          Positioned(
            bottom: 0,
            right: -60,
            child: Opacity(
              opacity: 0.12,
              child: Image.asset(
                'assets/images/login_hero_silhouette.png',
                height: MediaQuery.of(context).size.height * 0.75,
                fit: BoxFit.contain,
              ),
            ),
          ).animate().fadeIn(duration: 1.seconds).moveX(begin: 100, end: 0, duration: 1.seconds, curve: Curves.easeOutCubic),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 100,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: RivalaLogo(
                        size: 56,
                        showTagline: true,
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                    
                    const SizedBox(height: 60),
                    
                    // Premium Arena Form Card
                    ArenaCard(
                      padding: const EdgeInsets.all(32),
                      blur: 30,
                      borderColor: AppColors.primary.withOpacity(0.2),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'auth.login_title'.tr().toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'SpaceGrotesk',
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'auth.login_subtitle'.tr(),
                              style: const TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 32),
                            
                            // Email Input
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(color: AppColors.foreground, fontSize: 14),
                              decoration: InputDecoration(
                                labelText: 'VOTRE EMAIL',
                                labelStyle: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                                hintText: 'rival@arena.com',
                                hintStyle: TextStyle(color: AppColors.mutedForeground.withOpacity(0.5)),
                                filled: true,
                                fillColor: AppColors.background.withOpacity(0.5),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                                ),
                                prefixIcon: const Icon(Icons.alternate_email, color: AppColors.primary, size: 20),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'auth.email_required'.tr();
                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            
                            if (authState.error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                authState.error!,
                                style: const TextStyle(color: AppColors.loss, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                            
                            const SizedBox(height: 32),
                            
                            // CTA Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.background,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: isLoading
                                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.background))
                                    : const Text(
                                        'ACCÉDER À L\'ARÈNE',
                                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 2, fontFamily: 'SpaceGrotesk'),
                                      ),
                              ),
                            ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 3.seconds, delay: 2.seconds, color: AppColors.background.withOpacity(0.2)),
                          ],
                        ),
                      ),
                    ).animate().slideY(begin: 0.1, end: 0, duration: 800.ms, curve: Curves.easeOutCubic).fadeIn(duration: 800.ms),
                    
                    const SizedBox(height: 32),
                    Center(
                      child: Text(
                        'auth.no_spam'.tr().toUpperCase(),
                        style: const TextStyle(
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
