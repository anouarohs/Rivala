import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/chat_rate_limit_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// v16 CDC-006 / PRC-008 — Floating chip that shows either the active
/// cooldown countdown ("Tu peux écrire dans 12s") or the bypass timer
/// ("🔓 Libre 4:32").
///
/// Designed to render above the chat input bar. Returns [SizedBox.shrink]
/// when no cooldown nor bypass is active so it occupies zero space.
class ChatCooldownChip extends ConsumerWidget {
  const ChatCooldownChip({super.key, this.onTapPurchaseBypass});

  /// Optional CTA when the chip is tapped during cooldown — opens the
  /// bypass purchase sheet. If null, the chip is informational only.
  final VoidCallback? onTapPurchaseBypass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(chatRateLimitTickerProvider);
    final state = asyncState.valueOrNull;
    if (state == null || !state.hasActiveWindow) {
      return const SizedBox.shrink();
    }

    if (state.isBypassActive()) {
      return _BypassChip(secondsRemaining: state.bypassSecondsRemaining());
    }
    return _CooldownChip(
      secondsRemaining: state.cooldownSecondsRemaining(),
      onTapPurchaseBypass: onTapPurchaseBypass,
    );
  }
}

class _BypassChip extends StatelessWidget {
  const _BypassChip({required this.secondsRemaining});
  final int secondsRemaining;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.40),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_open_rounded,
            color: AppColors.primary,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            'chat.bypass.active'
                .tr(namedArgs: {'time': _formatMmSs(secondsRemaining)}),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CooldownChip extends StatelessWidget {
  const _CooldownChip({
    required this.secondsRemaining,
    required this.onTapPurchaseBypass,
  });
  final int secondsRemaining;
  final VoidCallback? onTapPurchaseBypass;

  @override
  Widget build(BuildContext context) {
    final clickable = onTapPurchaseBypass != null;
    final chip = Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.borderVariant,
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule_rounded,
            color: AppColors.mutedForeground,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            'chat.cooldown.wait'
                .tr(namedArgs: {'seconds': '$secondsRemaining'}),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedForeground,
              letterSpacing: 0.3,
            ),
          ),
          if (clickable) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.bolt_rounded,
              color: AppColors.warning,
              size: 12,
            ),
            const SizedBox(width: 2),
            Text(
              'chat.cooldown.skip_cta'.tr(),
              style: BrandTypography.display(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.warning,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );

    if (!clickable) return chip;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTapPurchaseBypass,
      child: chip,
    );
  }
}

String _formatMmSs(int totalSeconds) {
  final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final s = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
