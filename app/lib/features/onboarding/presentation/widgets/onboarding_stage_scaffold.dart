import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';

class OnboardingStageScaffold extends StatelessWidget {
  const OnboardingStageScaffold({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
    super.key,
    this.bottomAction,
    this.onBack,
  });

  final int step;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? bottomAction;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final action = bottomAction;

    return Scaffold(
      backgroundColor: AppColors.background,
      // D1.044 - resize body to avoid keyboard overlay (default true,
      // but explicit for clarity). The bottom action stays glued to
      // the keyboard top edge instead of being hidden behind it.
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        // D1.044 - tap outside any text input dismisses the soft keyboard.
        // Behavior matches iOS native onboarding ergonomics (think Cash App,
        // Robinhood account creation).
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            const Positioned.fill(
              child: FootballFieldPattern(
                opacity: 0.035,
                color: AppColors.primary,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.9),
                    radius: 0.95,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      Colors.transparent,
                      AppColors.background,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: onBack == null
                              ? const SizedBox.shrink()
                              : IconButton(
                                  onPressed: onBack,
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: AppColors.foreground,
                                    size: 18,
                                  ),
                                  splashRadius: 22,
                                ),
                        ),
                        const Spacer(),
                        Text(
                          'STEP $step OF 4',
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'JetBrainsMono',
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: step / 4,
                        minHeight: 3,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: RivalaLogo(size: 24)),
                          const SizedBox(height: 28),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'SpaceGrotesk',
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 14,
                              fontFamily: 'Inter',
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 28),
                          child,
                        ],
                      )
                          .animate()
                          .fadeIn(duration: 350.ms)
                          .slideY(begin: 0.08, end: 0),
                    ),
                  ),
                  if (action != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: action,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPrimaryButton extends StatelessWidget {
  const OnboardingPrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          disabledBackgroundColor: AppColors.surfaceHover,
          disabledForegroundColor: AppColors.mutedForeground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.9,
          ),
        ),
      ),
    );
  }
}
