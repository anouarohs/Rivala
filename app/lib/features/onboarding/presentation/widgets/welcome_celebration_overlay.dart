import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S76.1 — Welcome celebration overlay.
///
/// Full-screen overlay shown once after onboarding completion.
/// Displays a warm welcome message (locale-aware), drops 50 coins
/// with confetti, and auto-dismisses after 6 seconds or on tap.
class WelcomeCelebrationOverlay extends StatefulWidget {
  const WelcomeCelebrationOverlay({
    super.key,
    required this.username,
    required this.coinsAwarded,
    required this.onDismiss,
  });

  final String username;
  final int coinsAwarded;
  final VoidCallback onDismiss;

  /// Show the overlay as a route-less full-screen modal.
  static Future<void> show(
    BuildContext context, {
    required String username,
    required int coinsAwarded,
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'welcome',
      barrierColor: Colors.black.withValues(alpha: 0.85),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return WelcomeCelebrationOverlay(
          username: username,
          coinsAwarded: coinsAwarded,
          onDismiss: () => Navigator.of(context).pop(),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim1, curve: Curves.easeOut),
          child: child,
        );
      },
    );
  }

  @override
  State<WelcomeCelebrationOverlay> createState() =>
      _WelcomeCelebrationOverlayState();
}

class _WelcomeCelebrationOverlayState extends State<WelcomeCelebrationOverlay> {
  late ConfettiController _confettiController;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
    unawaited(HapticFeedback.heavyImpact());

    _autoDismiss = Timer(const Duration(seconds: 6), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _autoDismiss?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: widget.onDismiss,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppColors.primary,
                  AppColors.warning,
                  AppColors.neonPurple,
                  AppColors.secondary,
                ],
                numberOfParticles: 30,
                maxBlastForce: 20,
                minBlastForce: 8,
                gravity: 0.2,
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Welcome glyph — bundled Material stadium (never emoji, S92).
                  const Icon(
                    Icons.stadium_rounded,
                    size: 64,
                    color: AppColors.primary,
                  ).animate().scale(
                        begin: const Offset(0.3, 0.3),
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      ),

                  const SizedBox(height: 24),

                  // Welcome title
                  Text(
                    'onboarding.welcome_title'.tr(args: [widget.username]),
                    textAlign: TextAlign.center,
                    style: BrandTypography.display(
                      color: AppColors.foreground,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),

                  const SizedBox(height: 12),

                  // Subtitle
                  Text(
                    'onboarding.welcome_subtitle'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  // S114 — the chip is shown only when coins were REALLY
                  // credited. It used to celebrate a hard-coded "+50" while
                  // the server granted nothing at all (D6): the signup bonus
                  // was minted client-side and is now removed entirely, so a
                  // fixed amount here would be a plain lie to the player.
                  if (widget.coinsAwarded > 0) ...[
                  const SizedBox(height: 32),

                  // Coins reward card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.warning,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '+${widget.coinsAwarded}',
                              style: BrandTypography.mono(
                                color: AppColors.warning,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'onboarding.welcome_coins_label'.tr(),
                              style: const TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        curve: Curves.easeOutBack,
                      ),
                  ],

                  const SizedBox(height: 40),

                  // CTA
                  Text(
                    'onboarding.welcome_cta'.tr(),
                    style: TextStyle(
                      color: AppColors.primary.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeIn(
                        delay: 1.seconds,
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
