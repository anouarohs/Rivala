import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class ArenaCupRewardDialog extends StatefulWidget {
  const ArenaCupRewardDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (context, anim1, anim2) => const ArenaCupRewardDialog(),
    );
  }

  @override
  State<ArenaCupRewardDialog> createState() => _ArenaCupRewardDialogState();
}

class _ArenaCupRewardDialogState extends State<ArenaCupRewardDialog> {
  late ConfettiController _confettiController;
  bool _showRewards = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: AppConstants.winCelebrationCap);

    // Trigger celebration after a small cinematic delay
    Future.delayed(const Duration(milliseconds: 500), () {
      _confettiController.play();
      HapticFeedback.vibrate();
      setState(() => _showRewards = true);
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Confetti Layer
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                AppColors.primary,
                AppColors.accent,
                Colors.white,
                AppColors.goldBrand
              ],
            ),
          ),

          // 2. Main Cinematic Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events_rounded,
                      color: AppColors.primary, size: 100)
                  .animate()
                  .scale(duration: 800.ms, curve: Curves.elasticOut)
                  .shimmer(duration: 2.seconds),
              const SizedBox(height: 24),
              Text(
                'ELITE TRIUMPH',
                style: BrandTypography.display(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
              const Text(
                'YOU FINISHED IN THE TOP 10',
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1),
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 60),

              // 3. Staggered Rewards Reveal
              if (_showRewards)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _RewardLootCard(
                          icon: Icons.workspace_premium,
                          label: 'SILVER BADGE',
                          color: AppColors.podiumSilver,
                          delay: 800.ms),
                      const SizedBox(width: 16),
                      _RewardLootCard(
                          icon: Icons.monetization_on,
                          label: '+15,000 COINS',
                          color: AppColors.primary,
                          delay: 1100.ms),
                      const SizedBox(width: 16),
                      _RewardLootCard(
                          icon: Icons.bolt,
                          label: '+500 XP',
                          color: AppColors.accent,
                          delay: 1400.ms),
                    ],
                  ),
                ),

              const SizedBox(height: 80),

              // 4. Final Claim Button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 20)
                    ],
                  ),
                  child: const Text('CLAIM REWARD',
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 16)),
                ),
              )
                  .animate()
                  .fadeIn(delay: 2.seconds)
                  .scale(delay: 2.seconds, curve: Curves.elasticOut),
            ],
          ),
        ],
      ),
    );
  }
}

class _RewardLootCard extends StatelessWidget {
  const _RewardLootCard(
      {required this.icon,
      required this.label,
      required this.color,
      required this.delay});
  final IconData icon;
  final String label;
  final Color color;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface2.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 16,
              spreadRadius: -4)
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 16),
          Text(
            label,
            textAlign: TextAlign.center,
            style: BrandTypography.mono(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
