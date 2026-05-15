import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/scratch_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

/// S75.6 — Scratch Card Screen.
///
/// 3-cell reveal card. Free every 4h, paid 200 coins.
/// Result is server-computed (LAW-39).
class ScratchCardScreen extends ConsumerStatefulWidget {
  const ScratchCardScreen({super.key});

  @override
  ConsumerState<ScratchCardScreen> createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends ConsumerState<ScratchCardScreen> {
  bool _isLoading = false;
  bool _isRevealed = false;
  ScratchResult? _result;
  String? _error;
  late ConfettiController _confettiController;

  // Track which cells are scratched
  final _scratchedCells = [false, false, false];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _startScratch({required bool isFree}) async {
    if (_isLoading || _isRevealed) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    ref.read(analyticsServiceProvider).track('scratch.opened');

    try {
      final result = await ref.read(scratchRepositoryProvider).scratch(
            isFree: isFree,
          );
      if (!mounted) return;

      setState(() {
        _result = result;
        _isLoading = false;
      });
    } on ScratchException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == 'SCRATCH_COOLDOWN_ACTIVE'
            ? 'Reviens dans quelques heures pour un grattage gratuit !'
            : e.code == 'SCRATCH_INSUFFICIENT_COINS'
                ? 'errors.wheel.insufficientCoins'.tr()
                : 'common.error_generic'.tr();
        _isLoading = false;
      });
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'common.error_generic'.tr();
        _isLoading = false;
      });
    }
  }

  void _onCellScratched(int index) {
    if (_result == null) return;

    setState(() {
      _scratchedCells[index] = true;
    });

    HapticFeedback.lightImpact();

    // Check if all 3 cells are revealed
    if (_scratchedCells.every((s) => s)) {
      _onFullReveal();
    }
  }

  void _onFullReveal() {
    setState(() => _isRevealed = true);

    ref.read(analyticsServiceProvider).track(
      'scratch.result',
      props: {'tier': _result!.tier, 'coins_won': _result!.coinsWon},
    );

    if (_result!.coinsWon > 0) {
      HapticFeedback.heavyImpact();
      FloatingRewardOverlay.show(
        context,
        amount: _result!.coinsWon,
        type: RewardType.coins,
      );
    }

    if (_result!.tier == 'jackpot' || _result!.tier == 'large') {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Header
                  const Text(
                    'SCRATCH CARD',
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gratte les 3 cases pour révéler ton gain',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(flex: 2),

                  // The scratch card
                  if (_result != null)
                    _buildScratchCard()
                  else
                    _buildStartCard(),

                  const Spacer(flex: 2),

                  // Error
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.loss,
                          fontSize: 13,
                        ),
                      ),
                    ),

                  // Result display
                  if (_isRevealed && _result != null) _buildResultBanner(),

                  const SizedBox(height: 32),
                ],
              ),
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                maxBlastForce: 25,
                numberOfParticles: 30,
                colors: const [
                  AppColors.primary,
                  AppColors.warning,
                  AppColors.accent,
                  Colors.white,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warning.withValues(alpha: 0.2),
            AppColors.surface2,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          const Text(
            '🎰',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          const Text(
            'GRATTE & GAGNE',
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Jusqu\'à 5000 coins !',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 13,
              color: AppColors.warning.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 24),
          // CTA buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      _isLoading ? null : () => _startScratch(isFree: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text(
                          'GRATUIT',
                          style: TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      _isLoading ? null : () => _startScratch(isFree: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.warning),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '200 coins',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScratchCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warning.withValues(alpha: 0.15),
            AppColors.surface2,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'GRATTE LES 3 CASES',
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.warning,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 20),
          // 3 scratch cells
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (i) => _buildCell(i)),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(int index) {
    final isScratched = _scratchedCells[index];
    final tierSymbol = _result != null ? _getTierSymbol(_result!.tier) : '?';

    return GestureDetector(
      onTap: () => _onCellScratched(index),
      onPanEnd: (_) => _onCellScratched(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: isScratched
              ? AppColors.surface2
              : AppColors.warning.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isScratched
                ? _getTierColor(_result?.tier ?? 'zero')
                : AppColors.warning.withValues(alpha: 0.5),
            width: isScratched ? 2 : 1,
          ),
          boxShadow: isScratched
              ? [
                  BoxShadow(
                    color: _getTierColor(_result?.tier ?? 'zero')
                        .withValues(alpha: 0.2),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: isScratched
            ? Text(
                tierSymbol,
                style: const TextStyle(fontSize: 36),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app,
                    color: AppColors.warning.withValues(alpha: 0.6),
                    size: 28,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'GRATTE',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.warning.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildResultBanner() {
    final result = _result!;
    final color = _getTierColor(result.tier);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            result.coinsWon > 0
                ? '🎉 +${result.coinsWon} COINS !'
                : '😤 Pas de chance...',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            result.tier == 'jackpot'
                ? 'JACKPOT ! Tu es incroyable !'
                : result.coinsWon > 0
                    ? 'Bien joué ! Reviens dans 4h.'
                    : 'La prochaine sera la bonne !',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _getTierSymbol(String tier) {
    return switch (tier) {
      'jackpot' => 'MAX',
      'large' => 'TOP',
      'medium' => 'MID',
      'small' => 'LOW',
      'zero' => 'X',
      _ => '?',
    };
  }

  Color _getTierColor(String tier) {
    return switch (tier) {
      'jackpot' => AppColors.warning,
      'large' => AppColors.profit,
      'medium' => AppColors.accent,
      'small' => AppColors.primary,
      'zero' => AppColors.loss,
      _ => AppColors.mutedForeground,
    };
  }
}
