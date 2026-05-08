import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/reaction_boost.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/glow_pulse.dart';

class ReactionBoostBanner extends StatelessWidget {
  const ReactionBoostBanner({
    required this.boost,
    super.key,
  });

  final ReactionBoost boost;

  @override
  Widget build(BuildContext context) {
    final emoji = ChatReaction.emoji[boost.reaction] ?? '🔥';

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 6),
      child: GlowPulse(
        color: AppColors.warning,
        radius: 14,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.34),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'chat.boost.banner_title'.tr(
                          namedArgs: {
                            'coins': boost.firstRewardCoins.toString(),
                          },
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BrandTypography.displaySmall.copyWith(
                          color: AppColors.foreground,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'chat.boost.banner_subtitle'.tr(
                          namedArgs: {
                            'coins': boost.regularRewardCoins.toString(),
                            'max': boost.maxAwards.toString(),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
