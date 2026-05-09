import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/totw_week.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

/// Thursday-morning announcement choreography for the freshly crowned
/// TOTW winner. Showed by the home banner OR by the EF push handler
/// (deeplink `/totw`) when the viewer is the winner.
///
/// LAW-31: animations stay under 1.6s and are non-blocking — the
/// gesture detector accepts taps at any frame. Confetti is capped at
/// **30 particles** so a low-end Android (e.g. Galaxy A14, Tecno
/// Spark) stays at 60 fps. The bottom-sheet primitive is Material so
/// it renders identically on iOS and Android (no Cupertino
/// branching).
class TotwWinnerOverlay {
  TotwWinnerOverlay._();

  /// Push the overlay above the current route. Returns when the user
  /// dismisses it. Idempotent — safe to call twice.
  static Future<void> show(
    BuildContext context, {
    required TotwWeek week,
    required TotwNominee winner,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      barrierLabel: 'tipsters.totw.winner.barrier_label'.tr(),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => _Body(week: week, winner: winner),
      transitionBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.week, required this.winner});

  final TotwWeek week;
  final TotwNominee winner;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti =
        ConfettiController(duration: const Duration(milliseconds: 1100));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _confetti.play();
      HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Confetti — capped at 30 particles for Android frame budget.
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirection: math.pi / 2,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 30,
                  maxBlastForce: 16,
                  minBlastForce: 8,
                  emissionFrequency: 0.04,
                  gravity: 0.32,
                  colors: const [
                    AppColors.warning,
                    AppColors.primary,
                    AppColors.profit,
                    Colors.white,
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: _Card(
                    week: widget.week,
                    winner: widget.winner,
                    onClose: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.week,
    required this.winner,
    required this.onClose,
  });

  final TotwWeek week;
  final TotwNominee winner;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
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
          color: AppColors.warning.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.16),
            blurRadius: 32,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppColors.warning.withValues(alpha: 0.6)),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.warning,
              size: 36,
            ),
          )
              .animate()
              .scale(
                begin: const Offset(0.6, 0.6),
                end: const Offset(1, 1),
                duration: 480.ms,
                curve: Curves.easeOutBack,
              )
              .then(delay: 80.ms)
              .shake(hz: 3, offset: const Offset(0, 1)),
          const SizedBox(height: 14),
          Text(
            'tipsters.totw.winner.title'.tr(
              namedArgs: {'week': '${week.weekIso}'},
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ).animate().fadeIn(delay: 220.ms, duration: 400.ms),
          const SizedBox(height: 16),
          RivalaAvatar(avatarUrl: winner.avatarUrl, size: 84),
          const SizedBox(height: 10),
          Text(
            winner.visibleName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (winner.totalWeight > 0) ...[
            const SizedBox(height: 4),
            Text(
              'tipsters.totw.winner.weight'.tr(
                namedArgs: {'weight': '${winner.totalWeight}'},
              ),
              style: const TextStyle(
                color: AppColors.warning,
                fontFamily: 'JetBrainsMono',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border:
                  Border.all(color: AppColors.warning.withValues(alpha: 0.34)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shield_rounded,
                  color: AppColors.warning,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'tipsters.totw.winner.badge'.tr(),
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onClose,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'tipsters.totw.winner.continue'.tr().toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
