import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/coin_drop.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/glow_pulse.dart';

class CoinDropBanner extends StatefulWidget {
  const CoinDropBanner({
    required this.drop,
    super.key,
  });

  final CoinDrop drop;

  @override
  State<CoinDropBanner> createState() => _CoinDropBannerState();
}

class _CoinDropBannerState extends State<CoinDropBanner> {
  Timer? _hideTimer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _armHideTimer();
  }

  @override
  void didUpdateWidget(CoinDropBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.drop.id != widget.drop.id) {
      _visible = true;
      _armHideTimer();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _armHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final emoji = ChatReaction.emoji[widget.drop.reaction] ?? '🔥';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: !_visible
          ? const SizedBox.shrink()
          : Padding(
              key: ValueKey(widget.drop.id),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 6),
              child: GlowPulse(
                radius: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.38),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'chat.coin_drop.banner_title'.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BrandTypography.displaySmall.copyWith(
                                  color: AppColors.foreground,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'chat.coin_drop.banner_subtitle'.tr(
                                  namedArgs: {
                                    'emoji': emoji,
                                    'coins': widget.drop.rewardCoins.toString(),
                                    'max': widget.drop.maxClaims.toString(),
                                  },
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BrandTypography.bodySmall.copyWith(
                                  color: AppColors.secondaryForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        // S100 Scoreboard Numerals — the drop amount is the
                        // hero number of the banner (the sentence keeps the
                        // full localized context).
                        Text(
                          '+${widget.drop.rewardCoins}',
                          style: BrandTypography.speed(
                            fontSize: 20,
                            color: AppColors.goldBrand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
