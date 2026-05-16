import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/preferences/age_gate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';
import 'package:rivala/shared/widgets/rivala_dialog.dart';

/// D8.008 / D8.009 / D8.010 — Age gate 18+ first launch.
///
/// Required by Apple App Review 5.3 and Google Play policy for apps
/// involving virtual currency tied to predictions. The user MUST self-
/// attest as 18+ before they can pass; refusal exits the app.
///
/// UX:
/// - Branded splash background (logo + tagline)
/// - Single question with two CTAs: "I am 18+" (primary) / "Not yet" (ghost)
/// - "Not yet" → apologetic modal → SystemNavigator.pop on Android, modal
///   non-dismissible on iOS (per HIG, no programmatic exit allowed)
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});

  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  bool _exiting = false;

  Future<void> _confirm() async {
    await ref.read(ageGateProvider.notifier).confirm();
    if (!mounted) return;
    context.go('/');
  }

  Future<void> _refuse() async {
    setState(() => _exiting = true);
    await RivalaDialog.show<void>(
      context,
      barrierDismissible: false,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.warning,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            'age_gate.refuse_title'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'age_gate.refuse_message'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          if (Platform.isAndroid)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  SystemNavigator.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.destructive,
                  foregroundColor: AppColors.foreground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  'age_gate.exit_app'.tr(),
                  style: const TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            )
          else
            // iOS: cannot programmatically exit. The modal is non-
            // dismissible and presents only an explanatory message; the
            // user must close the app via the home gesture themselves.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'age_gate.refuse_ios_close'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.warning,
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
    if (mounted) setState(() => _exiting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: FootballFieldPattern(
              opacity: 0.04,
              color: AppColors.primary,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const RivalaLogo(size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'age_gate.tagline'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.mutedForeground.withValues(alpha: 0.85),
                      fontFamily: 'Inter',
                      fontSize: 13,
                      letterSpacing: 0.4,
                    ),
                  ).animate().fadeIn(delay: 220.ms),
                  const SizedBox(height: 56),
                  Text(
                    'age_gate.title'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ).animate().fadeIn(delay: 320.ms).slideY(
                        begin: 0.06,
                        end: 0,
                        duration: 400.ms,
                      ),
                  const SizedBox(height: 12),
                  Text(
                    'age_gate.subtitle'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontFamily: 'Inter',
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 460.ms),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _exiting ? null : _confirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'age_gate.confirm_cta'.tr(),
                        style: const TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _exiting ? null : _refuse,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mutedForeground,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'age_gate.refuse_cta'.tr(),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ).animate().fadeIn(delay: 720.ms),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'age_gate.disclaimer'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color:
                            AppColors.mutedForeground.withValues(alpha: 0.55),
                        fontFamily: 'Inter',
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
