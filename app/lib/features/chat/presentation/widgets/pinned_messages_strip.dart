import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/models/chat_message_pin.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/glow_pulse.dart';

class PinnedMessagesStrip extends StatelessWidget {
  const PinnedMessagesStrip({
    required this.pins,
    required this.onPinTap,
    super.key,
  });

  final List<PinnedChatMessage> pins;
  final ValueChanged<PinnedChatMessage> onPinTap;

  @override
  Widget build(BuildContext context) {
    if (pins.isEmpty) return const SizedBox.shrink();

    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        border: Border(
          bottom: BorderSide(color: Color(0x1AFFFFFF), width: 0.5),
        ),
      ),
      child: SizedBox(
        height: 96,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 0),
              child: Row(
                children: [
                  const GlowPulse(
                    radius: 10,
                    child: Icon(
                      Icons.push_pin,
                      color: AppColors.primary,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'chat.pinned_strip_label'.tr(
                      namedArgs: {'count': '${pins.length}'},
                    ),
                    style: BrandTypography.monoSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.separated(
                reverse: isRtl,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 10),
                itemBuilder: (context, index) {
                  final pin = pins[index];
                  return _PinnedCard(
                    pin: pin,
                    onTap: () => onPinTap(pin),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: pins.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedCard extends StatelessWidget {
  const _PinnedCard({required this.pin, required this.onTap});

  final PinnedChatMessage pin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final minutesLeft = pin.expiresAt.difference(DateTime.now()).inMinutes;
    final clampedMinutes = minutesLeft < 1 ? 1 : minutesLeft;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 230,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.22),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pin.authorUsername ?? 'Rivala',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BrandTypography.bodySmall.copyWith(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${clampedMinutes}m',
                  textDirection: ui.TextDirection.ltr,
                  style: BrandTypography.monoSmall.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              pin.messageContent.isEmpty ? '-' : pin.messageContent,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: BrandTypography.bodySmall.copyWith(
                color: AppColors.secondaryForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
