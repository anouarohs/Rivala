import 'dart:async';
import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

class StorePackOpeningDialog extends StatefulWidget {
  const StorePackOpeningDialog({
    required this.title,
    required this.rarityLabel,
    required this.description,
    required this.priceCoins,
    required this.accentColor,
    required this.icon,
    super.key,
  });

  final String title;
  final String rarityLabel;
  final String description;
  final int priceCoins;
  final Color accentColor;
  final IconData icon;

  @override
  State<StorePackOpeningDialog> createState() => _StorePackOpeningDialogState();
}

class _StorePackOpeningDialogState extends State<StorePackOpeningDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final ConfettiController _confettiController;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    _runSequence();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _runSequence() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;

    await HapticFeedback.vibrate();
    unawaited(_shakeController.repeat(reverse: true));

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    _shakeController.stop();
    await HapticFeedback.heavyImpact();
    setState(() => _revealed = true);
    _confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.34),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: const SizedBox.expand(),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 18,
                gravity: 0.18,
                emissionFrequency: 0.04,
                colors: [
                  widget.accentColor,
                  AppColors.warning,
                  AppColors.primary,
                  Colors.white,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                width: 420,
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                decoration: BoxDecoration(
                  color: AppColors.surface3.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'store.pack_opening_title'.tr(),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 10,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedBuilder(
                      animation: _shakeController,
                      builder: (context, child) {
                        final offset = (_shakeController.value - 0.5) * 10;
                        return Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        );
                      },
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                        scale: _revealed ? 1 : 0.88,
                        child: Container(
                          width: 148,
                          height: 176,
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: widget.accentColor.withValues(alpha: 0.45),
                              width: 1.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    widget.accentColor.withValues(alpha: 0.18),
                                blurRadius: 28,
                                spreadRadius: -6,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.accentColor
                                      .withValues(alpha: 0.12),
                                  border: Border.all(
                                    color: widget.accentColor
                                        .withValues(alpha: 0.26),
                                  ),
                                ),
                                child: Icon(
                                  widget.icon,
                                  size: 38,
                                  color: widget.accentColor,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                widget.rarityLabel,
                                style: TextStyle(
                                  color: widget.accentColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'JetBrainsMono',
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: _revealed ? 1 : 0,
                      child: Column(
                        children: [
                          Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'SpaceGrotesk',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.secondaryForeground,
                              fontSize: 13,
                              height: 1.45,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 15,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${widget.priceCoins}',
                                style: const TextStyle(
                                  color: AppColors.warning,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'JetBrainsMono',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.foreground,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                              minimumSize: const Size(0, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              'store.close'.tr(),
                              style: const TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              minimumSize: const Size(0, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _copyPackSummary,
                            child: Text(
                              'store.share_pack'.tr(),
                              style: const TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 220.ms).scale(
                  begin: const Offset(0.96, 0.96),
                  end: const Offset(1, 1),
                  duration: 220.ms,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyPackSummary() async {
    final summary =
        '${widget.title} · ${widget.rarityLabel} · ${widget.priceCoins} coins';
    await Clipboard.setData(ClipboardData(text: summary));

    if (!mounted) return;
    RivalaSnackbar.info(context, 'store.pack_copied'.tr());
  }
}
