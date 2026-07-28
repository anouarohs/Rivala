import 'dart:async';
import 'dart:ui';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/services/iap_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// Full-screen modal that mirrors the IAP lifecycle with three visual states:
///   - [IapPurchaseStatus.starting] / [IapPurchaseStatus.pending] → spinner + "Ouverture du paiement…"
///   - [IapPurchaseStatus.verifying]                              → spinner + "Vérification…"
///   - [IapPurchaseStatus.success]                                → confetti + coin-counter tween + auto-dismiss
///
/// Dismisses itself on terminal states (success/cancelled/error). Errors are
/// surfaced via a snackbar by the caller, not inside this overlay.
class PurchaseOverlay extends StatefulWidget {
  const PurchaseOverlay({
    required this.initialStatus,
    required this.expectedCoins,
    super.key,
  });

  final IapPurchaseStatus initialStatus;
  final int expectedCoins;

  /// Push the overlay, wire it to [updates], and return the terminal update
  /// (success / error / cancelled). Callers show a snackbar based on the result.
  static Future<IapPurchaseUpdate?> show(
    BuildContext context, {
    required Stream<IapPurchaseUpdate> updates,
    required int expectedCoins,
  }) {
    return showGeneralDialog<IapPurchaseUpdate>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, __) => _OverlayHost(
        updates: updates,
        expectedCoins: expectedCoins,
      ),
      transitionBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: child,
      ),
    );
  }

  @override
  State<PurchaseOverlay> createState() => _PurchaseOverlayState();
}

class _PurchaseOverlayState extends State<PurchaseOverlay> {
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _OverlayHost extends StatefulWidget {
  const _OverlayHost({required this.updates, required this.expectedCoins});

  final Stream<IapPurchaseUpdate> updates;
  final int expectedCoins;

  @override
  State<_OverlayHost> createState() => _OverlayHostState();
}

class _OverlayHostState extends State<_OverlayHost> {
  StreamSubscription<IapPurchaseUpdate>? _sub;
  IapPurchaseStatus _status = IapPurchaseStatus.starting;
  int _coinsCredited = 0;
  late final ConfettiController _confetti;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900));
    _sub = widget.updates.listen(_onUpdate);
  }

  void _onUpdate(IapPurchaseUpdate u) {
    if (!mounted) return;
    setState(() {
      _status = u.status;
      if (u.coinsCredited != null) _coinsCredited = u.coinsCredited!;
    });

    switch (u.status) {
      case IapPurchaseStatus.success:
        HapticFeedback.mediumImpact();
        _confetti.play();
        _autoDismiss = Timer(const Duration(milliseconds: 1800), () {
          if (mounted) Navigator.of(context).maybePop(u);
        });
        break;
      case IapPurchaseStatus.cancelled:
      case IapPurchaseStatus.error:
        Navigator.of(context).maybePop(u);
        break;
      case IapPurchaseStatus.starting:
      case IapPurchaseStatus.pending:
      case IapPurchaseStatus.verifying:
      case IapPurchaseStatus.idle:
        break;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _autoDismiss?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        BackdropFilter(
          filter: V4Glass.content,
          child: const SizedBox.expand(),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 28,
            maxBlastForce: 22,
            minBlastForce: 10,
            gravity: 0.35,
            emissionFrequency: 0.04,
            colors: const [
              AppColors.divElite,
              AppColors.profit,
              Colors.white,
            ],
          ),
        ),
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: _buildCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildCard() {
    switch (_status) {
      case IapPurchaseStatus.success:
        return _SuccessCard(
          key: const ValueKey('success'),
          coins: _coinsCredited == 0 ? widget.expectedCoins : _coinsCredited,
        );
      case IapPurchaseStatus.verifying:
        return _StatusCard(
          key: const ValueKey('verifying'),
          label: 'store.purchase.verifying'.tr(),
        );
      case IapPurchaseStatus.starting:
      case IapPurchaseStatus.pending:
      case IapPurchaseStatus.idle:
      case IapPurchaseStatus.cancelled:
      case IapPurchaseStatus.error:
        return _StatusCard(
          key: const ValueKey('starting'),
          label: 'store.purchase.starting'.tr(),
        );
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(AppColors.divElite),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({required this.coins, super.key});
  final int coins;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.profit.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.profit,
              size: 34,
            ),
          ).animate().scale(
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutBack,
              ),
          const SizedBox(height: 14),
          Text(
            'store.purchase.success'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: coins.toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (ctx, value, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.divElite,
                    size: 22,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '+${value.toInt()}',
                    style: const TextStyle(
                      color: AppColors.divElite,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      margin: const EdgeInsets.symmetric(horizontal: 48),
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }
}
