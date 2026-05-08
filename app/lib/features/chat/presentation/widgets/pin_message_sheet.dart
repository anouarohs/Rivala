import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/models/chat_message_pin.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/counter_tween.dart';

class PinMessageSheet extends StatefulWidget {
  const PinMessageSheet({
    required this.activePins,
    required this.coinBalance,
    required this.onConfirm,
    this.onTierSelected,
    super.key,
  });

  final List<PinnedChatMessage> activePins;
  final int coinBalance;
  final Future<void> Function(ChatPinTier tier) onConfirm;
  final ValueChanged<ChatPinTier>? onTierSelected;

  @override
  State<PinMessageSheet> createState() => _PinMessageSheetState();
}

class _PinMessageSheetState extends State<PinMessageSheet> {
  ChatPinTier _selected = ChatPinTier.pin1h;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final selectedCost = _selected.coinCost;
    final canAfford = widget.coinBalance >= selectedCost;
    final availability = _availabilityFor(_selected);
    final canBuy = canAfford && availability.available > 0 && !_isSubmitting;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'chat.pin.title'.tr(),
              style: BrandTypography.displayMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'chat.pin.subtitle'.tr(),
              style: BrandTypography.bodySmall,
            ),
            const SizedBox(height: 16),
            for (final tier in ChatPinTier.values) ...[
              _TierCard(
                tier: tier,
                isSelected: tier == _selected,
                availability: _availabilityFor(tier),
                coinBalance: widget.coinBalance,
                onTap: () {
                  setState(() => _selected = tier);
                  widget.onTierSelected?.call(tier);
                },
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'chat.wallet_after'.tr(),
                    style: BrandTypography.bodySmall,
                  ),
                ),
                AnimatedCoinCounter(
                  from: widget.coinBalance,
                  to: canAfford
                      ? widget.coinBalance - selectedCost
                      : widget.coinBalance,
                  style: BrandTypography.monoMedium,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: canBuy ? _submit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.surfaceHover,
                  foregroundColor: AppColors.background,
                  disabledForegroundColor: AppColors.mutedForeground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : Text(
                        _buttonLabel(canAfford, availability),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Inter',
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    try {
      await widget.onConfirm(_selected);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  _TierAvailability _availabilityFor(ChatPinTier tier) {
    final now = DateTime.now();
    final active = widget.activePins
        .where((pin) => pin.tier == tier && pin.expiresAt.isAfter(now))
        .toList();
    active.sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    return _TierAvailability(
      available: (tier.maxSlots - active.length).clamp(0, tier.maxSlots),
      maxSlots: tier.maxSlots,
      nextAvailableAt: active.length >= tier.maxSlots
          ? active.first.expiresAt
          : null,
    );
  }

  String _buttonLabel(bool canAfford, _TierAvailability availability) {
    if (!canAfford) {
      final missing = _selected.coinCost - widget.coinBalance;
      return 'chat.pin.insufficient'.tr(namedArgs: {'missing': '$missing'});
    }
    if (availability.available <= 0) {
      final minutes = availability.minutesUntilNext;
      return 'chat.pin.tier_full'.tr(namedArgs: {'minutes': '$minutes'});
    }
    return 'chat.pin.confirm_button'.tr(
      namedArgs: {'coins': '${_selected.coinCost}'},
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.isSelected,
    required this.availability,
    required this.coinBalance,
    required this.onTap,
  });

  final ChatPinTier tier;
  final bool isSelected;
  final _TierAvailability availability;
  final int coinBalance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final canAfford = coinBalance >= tier.coinCost;
    final isFull = availability.available <= 0;
    final color = isSelected ? AppColors.primary : AppColors.border;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 1.2),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.push_pin : Icons.push_pin_outlined,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tier.titleKey.tr(), style: BrandTypography.displaySmall),
                  const SizedBox(height: 3),
                  Text(
                    tier.slotsKey.tr(
                      namedArgs: {'available': '${availability.available}'},
                    ),
                    style: BrandTypography.bodySmall.copyWith(
                      color: isFull ? AppColors.loss : AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'chat.pin.tier_cost'.tr(namedArgs: {'coins': '${tier.coinCost}'}),
              textDirection: ui.TextDirection.ltr,
              style: BrandTypography.monoMedium.copyWith(
                color: canAfford ? AppColors.warning : AppColors.loss,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierAvailability {
  const _TierAvailability({
    required this.available,
    required this.maxSlots,
    this.nextAvailableAt,
  });

  final int available;
  final int maxSlots;
  final DateTime? nextAvailableAt;

  int get minutesUntilNext {
    final next = nextAvailableAt;
    if (next == null) return 0;
    final diff = next.difference(DateTime.now()).inMinutes;
    return diff < 1 ? 1 : diff;
  }
}
