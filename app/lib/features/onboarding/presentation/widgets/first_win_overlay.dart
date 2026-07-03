import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';

/// S76.4 — First-win choreography overlay.
///
/// Full-screen celebration shown when the user wins their first prediction.
/// Triggered once per user lifetime (SharedPreferences flag).
/// Auto-dismisses after 8 seconds or on tap.
class FirstWinOverlay extends StatefulWidget {
  const FirstWinOverlay({
    super.key,
    required this.coinsWon,
    required this.matchLabel,
    required this.onDismiss,
  });

  final int coinsWon;
  final String matchLabel;
  final VoidCallback onDismiss;

  static Future<void> show(
    BuildContext context, {
    required int coinsWon,
    required String matchLabel,
  }) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'first_win',
      barrierColor: Colors.black.withValues(alpha: 0.9),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, anim1, anim2) {
        return FirstWinOverlay(
          coinsWon: coinsWon,
          matchLabel: matchLabel,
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
  State<FirstWinOverlay> createState() => _FirstWinOverlayState();
}

class _FirstWinOverlayState extends State<FirstWinOverlay> {
  late ConfettiController _confettiController;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    // D3.027: cap the confetti at 2s. The overlay itself can stay
    // visible longer so the user reads the message, but the active
    // particle emission stops at 2s.
    _confettiController =
        ConfettiController(duration: AppConstants.winCelebrationCap);
    _confettiController.play();
    unawaited(HapticFeedback.heavyImpact());

    _autoDismiss = Timer(const Duration(seconds: 8), () {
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
            // Confetti from top
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppColors.primary,
                  AppColors.profit,
                  AppColors.warning,
                  AppColors.neonPurple,
                ],
                numberOfParticles: 50, // D2.016: capped at 50 max per audit
                maxBlastForce: 25,
                minBlastForce: 10,
                gravity: 0.15,
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Trophy — premium tier-colored glyph (never emoji, S92).
                  RivalaIcons.trophy(size: 88)
                      .animate()
                      .scale(
                        begin: const Offset(0.2, 0.2),
                        duration: 800.ms,
                        curve: Curves.elasticOut,
                      ),

                  const SizedBox(height: 24),

                  // Title
                  Text(
                    'onboarding.first_win_title'.tr(),
                    textAlign: TextAlign.center,
                    style: BrandTypography.display(
                      color: AppColors.profit,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),

                  const SizedBox(height: 8),

                  // Match label
                  Text(
                    widget.matchLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 14,
                    ),
                  ).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 32),

                  // Coins won
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.profit.withValues(alpha: 0.15),
                          AppColors.primary.withValues(alpha: 0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.profit.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '+${widget.coinsWon}',
                          style: BrandTypography.mono(
                            color: AppColors.profit,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'onboarding.first_win_coins'.tr(),
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 700.ms).scale(
                        begin: const Offset(0.7, 0.7),
                        curve: Curves.easeOutBack,
                      ),

                  const SizedBox(height: 32),

                  // Subtitle
                  Text(
                    'onboarding.first_win_subtitle'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 1.seconds),

                  const SizedBox(height: 40),

                  // Dismiss hint
                  Text(
                    'onboarding.first_win_dismiss'.tr(),
                    style: TextStyle(
                      color: AppColors.primary.withValues(alpha: 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(
                        begin: 0.4,
                        end: 1,
                        delay: 2.seconds,
                        duration: 1500.ms,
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
