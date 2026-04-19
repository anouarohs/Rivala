import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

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
      ref.read(authNotifierProvider.notifier).sendOtp(
            _emailController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.step == AuthStep.otpSent && previous?.step != AuthStep.otpSent) {
        context.push('/login/otp', extra: _emailController.text.trim());
      }
    });

    final isLoading = authState.step == AuthStep.sendingOtp;
    final screenHeight = MediaQuery.of(context).size.height;

    return ArenaScaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background,
                    AppColors.surface2.withOpacity(0.98),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: -100,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.16,
                child: Image.asset(
                  'assets/images/login_hero.png',
                  height: screenHeight * 0.52,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ).animate().fadeIn(duration: 900.ms).moveX(
                begin: 72,
                end: 0,
                duration: 900.ms,
                curve: Curves.easeOutCubic,
              ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withOpacity(0.2),
                      AppColors.background.withOpacity(0.08),
                      AppColors.background,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight - 72,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: RivalaLogo(
                        size: 30,
                        showTagline: false,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 450.ms)
                        .slideY(begin: 0.08, end: 0),
                    const SizedBox(height: 28),
                    Text(
                      'auth.welcome'.tr(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        height: 1.02,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'auth.tagline'.tr(),
                      style: const TextStyle(
                        color: AppColors.secondaryForeground,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children: const [
                        _HeroStatCard(
                          tone: _HeroTone.live,
                          leading: 'LIVE',
                          content: 'PSG 2-1 BAR  78\'',
                        ),
                        SizedBox(height: 10),
                        _HeroStatCard(
                          tone: _HeroTone.rank,
                          leading: '#1',
                          content: 'Rachid  28 400 pts',
                        ),
                        SizedBox(height: 10),
                        _HeroStatCard(
                          tone: _HeroTone.streak,
                          leading: 'STREAK',
                          content: '7 jours  +50 coins bonus',
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 100.ms, duration: 700.ms)
                        .slideX(begin: 0.07, end: 0, duration: 700.ms),
                    const SizedBox(height: 28),
                    ArenaCard(
                      padding: const EdgeInsets.all(28),
                      blur: 30,
                      borderColor: AppColors.primary.withOpacity(0.18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'auth.login_title'.tr().toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'SpaceGrotesk',
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Entre ton email. OTP sans spam.',
                              style: TextStyle(
                                color: AppColors.secondaryForeground,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ton acces se fait par code. Pas de mot de passe a retenir.',
                              style: TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                labelText: 'EMAIL',
                                labelStyle: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                                hintText: 'auth.email_hint'.tr(),
                                hintStyle: TextStyle(
                                  color: AppColors.mutedForeground
                                      .withOpacity(0.55),
                                ),
                                filled: true,
                                fillColor:
                                    AppColors.background.withOpacity(0.54),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 18,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.4,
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
                                if (email.isEmpty) {
                                  return 'auth.email_required'.tr();
                                }
                                if (!email.contains('@')) {
                                  return 'auth.email_invalid'.tr();
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            if (authState.error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                authState.error!,
                                style: const TextStyle(
                                  color: AppColors.loss,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _submit,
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
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: AppColors.background,
                                        ),
                                      )
                                    : const Text(
                                        'ENTRER DANS L\'ARENE',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                          letterSpacing: 1.8,
                                          fontFamily: 'SpaceGrotesk',
                                        ),
                                      ),
                              ),
                            )
                                .animate(
                                    onPlay: (controller) =>
                                        controller.repeat(reverse: true))
                                .shimmer(
                                  duration: 3.seconds,
                                  delay: 1800.ms,
                                  color: AppColors.background.withOpacity(0.18),
                                ),
                            const SizedBox(height: 14),
                            const Text(
                              'Coins virtuels uniquement. Aucun gain reel possible.',
                              style: TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 10.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        .animate()
                        .slideY(
                          begin: 0.08,
                          end: 0,
                          duration: 800.ms,
                          curve: Curves.easeOutCubic,
                        )
                        .fadeIn(duration: 800.ms),
                    const SizedBox(height: 24),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface3.withOpacity(0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            leading,
            style: TextStyle(
              color: color,
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.foreground,
                fontFamily: 'JetBrainsMono',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
