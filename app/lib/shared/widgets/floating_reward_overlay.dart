import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';

enum RewardType { coins, xp }

class FloatingRewardOverlay {
  static void show(
    BuildContext context, {
    required int amount,
    required RewardType type,
    Offset? origin,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    HapticFeedback.heavyImpact();

    entry = OverlayEntry(
      builder: (context) => RepaintBoundary(
        child: _FloatingRewardWidget(
          amount: amount,
          type: type,
          origin: origin,
          onComplete: () => entry.remove(),
        ),
      ),
    );

    overlay.insert(entry);
  }
}

class _FloatingRewardWidget extends StatefulWidget {
  const _FloatingRewardWidget({
    required this.amount,
    required this.type,
    required this.onComplete,
    this.origin,
  });

  final int amount;
  final RewardType type;
  final VoidCallback onComplete;
  final Offset? origin;

  @override
  State<_FloatingRewardWidget> createState() => _FloatingRewardWidgetState();
}

class _FloatingRewardWidgetState extends State<_FloatingRewardWidget>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), widget.onComplete);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final startPos = widget.origin ?? Offset(size.width / 2, size.height * 0.7);

    final color =
        widget.type == RewardType.coins ? AppColors.warning : AppColors.primary;
    // Premium glyphs — the branded R-Coin for coins, a bundled star for XP
    // (never emoji, S92 visual doctrine).
    final Widget iconWidget = widget.type == RewardType.coins
        ? RivalaIcons.coin(size: 22)
        : const Icon(Icons.auto_awesome_rounded,
            size: 20, color: AppColors.primary);
    final label = widget.type == RewardType.coins
        ? 'reward.coins_earned'
            .tr(namedArgs: {'amount': widget.amount.toString()})
        : 'reward.xp_earned'
            .tr(namedArgs: {'amount': widget.amount.toString()});

    return Positioned(
      left: startPos.dx - 100,
      top: startPos.dy - 30,
      width: 200,
      child: IgnorePointer(
        child: DefaultTextStyle(
          style: const TextStyle(),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(30),
                border:
                    Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  iconWidget,
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: BrandTypography.mono(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(duration: RivalaTokens.of(context).enter)
              .scale(
                duration: 300.ms,
                curve: Curves.elasticOut,
                begin: Offset.zero,
                end: const Offset(1, 1),
              )
              // S116 Passe 2 — design spec: floatUp -72px · 900ms.
              .moveY(
                begin: 0,
                end: DopamineSpecs.rewardFloatDy,
                duration: DopamineSpecs.rewardFloat,
                curve: Curves.easeOut,
              )
              .fadeOut(delay: 500.ms, duration: 300.ms),
        ),
      ),
    );
  }
}
