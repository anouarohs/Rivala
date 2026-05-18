import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_sheet.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v16 CDC-017 / PRC-009 — Bottom sheet that lets the user spend
/// R-Coins to bypass the chat cooldown for 5/30/120 minutes.
///
/// Built on top of `RivalaSheet.show` for the premium glass treatment.
/// Calls the `chat-bypass-purchase` Edge Function and displays a
/// celebratory snackbar on success. Auto-dismisses on success.
class BypassCooldownSheet {
  BypassCooldownSheet._();

  static Future<void> show(BuildContext context, {String? roomId}) async {
    return RivalaSheet.show<void>(
      context,
      builder: (_) => _BypassSheetContent(roomId: roomId),
    );
  }
}

class _BypassSheetContent extends ConsumerStatefulWidget {
  const _BypassSheetContent({this.roomId});
  final String? roomId;

  @override
  ConsumerState<_BypassSheetContent> createState() =>
      _BypassSheetContentState();
}

class _BypassSheetContentState extends ConsumerState<_BypassSheetContent> {
  String? _purchasing;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(resolvedCoinBalanceProvider);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'chat.bypass.sheet_title'.tr(),
            style: BrandTypography.display(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'chat.bypass.sheet_subtitle'.tr(),
            style: BrandTypography.body(
              fontSize: 13,
              color: AppColors.mutedForeground,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          _balanceRow(balance),
          const SizedBox(height: 16),
          _tierTile(
            tier: '5min',
            durationLabel: 'chat.bypass.tier_5min'.tr(),
            cost: 20,
            balance: balance,
          ),
          const SizedBox(height: 8),
          _tierTile(
            tier: '30min',
            durationLabel: 'chat.bypass.tier_30min'.tr(),
            cost: 80,
            balance: balance,
            highlight: true,
            badgeLabel: 'chat.bypass.tier_best_value'.tr(),
          ),
          const SizedBox(height: 8),
          _tierTile(
            tier: '2h',
            durationLabel: 'chat.bypass.tier_2h'.tr(),
            cost: 200,
            balance: balance,
          ),
          const SizedBox(height: 12),
          _adBypassTile(),
          const SizedBox(height: 12),
          Text(
            'chat.bypass.disclaimer'.tr(),
            style: BrandTypography.body(
              fontSize: 11,
              color: AppColors.mutedForeground,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceRow(int balance) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.warning,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                'chat.bypass.balance_label'.tr(
                  namedArgs: {'balance': '$balance'},
                ),
                style: BrandTypography.mono(
                  fontSize: 12,
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tierTile({
    required String tier,
    required String durationLabel,
    required int cost,
    required int balance,
    bool highlight = false,
    String? badgeLabel,
  }) {
    final canAfford = balance >= cost;
    final isBusy = _purchasing == tier;
    final disabled = !canAfford || _purchasing != null;

    return Container(
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight
              ? AppColors.primary.withValues(alpha: 0.40)
              : AppColors.border,
          width: highlight ? 1.0 : 0.5,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      durationLabel,
                      style: BrandTypography.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                      ),
                    ),
                    if (badgeLabel != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badgeLabel,
                          style: BrandTypography.mono(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.background,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColors.warning,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$cost',
                      style: BrandTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: canAfford
                            ? AppColors.warning
                            : AppColors.destructive,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: disabled ? null : () => _purchase(tier),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  highlight ? AppColors.primary : AppColors.surface3,
              foregroundColor:
                  highlight ? AppColors.background : AppColors.foreground,
              elevation: 0,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.background,
                    ),
                  )
                : Text(
                    canAfford
                        ? 'chat.bypass.cta_unlock'.tr()
                        : 'chat.bypass.cta_insufficient'.tr(),
                    style: BrandTypography.display(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// v16 CDC-024 — Watch a rewarded ad to unlock 5min bypass.
  /// Free path; counts against the AdMob daily cap defined elsewhere.
  Widget _adBypassTile() {
    final isBusy = _purchasing == '_ad';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.40),
          width: 0.8,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.play_circle_filled_rounded,
              size: 18,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'chat.bypass.tier_ad_title'.tr(),
                  style: BrandTypography.display(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'chat.bypass.tier_ad_subtitle'.tr(),
                  style: BrandTypography.body(
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _purchasing != null ? null : _purchaseViaAd,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: AppColors.background,
              elevation: 0,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.background,
                    ),
                  )
                : Text(
                    'chat.bypass.tier_ad_cta'.tr(),
                    style: BrandTypography.display(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _purchase(String tier) async {
    setState(() => _purchasing = tier);
    unawaited(HapticFeedback.selectionClick());

    final client = ref.read(supabaseClientProvider);
    try {
      final response = await client.functions.invoke(
        'chat-bypass-purchase',
        body: {
          'tier': tier,
          'source': 'rcoin',
          if (widget.roomId != null) 'room_id': widget.roomId,
        },
      );
      final data = response.data;
      if (data is! Map || data['success'] != true) {
        final code = data is Map ? (data['error']?['code'] as String?) : null;
        if (mounted) {
          RivalaSnackbar.error(
            context,
            _localizeBypassError(code).tr(),
          );
        }
        return;
      }
      // Force balance reload + refresh rate limit ticker (re-fetches new bypass_until).
      ref.invalidate(coinBalanceProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      RivalaSnackbar.success(
        context,
        'chat.bypass.success'.tr(),
      );
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _purchasing = null);
    }
  }

  /// v16 CDC-024 — Watch rewarded ad path. On `onUserEarnedReward`, call
  /// chat-bypass-purchase with source=rewarded_ad to grant 5min free.
  Future<void> _purchaseViaAd() async {
    setState(() => _purchasing = '_ad');
    unawaited(HapticFeedback.selectionClick());

    final ads = ref.read(adsServiceProvider);
    final ad = await ads.loadRewarded();
    if (ad == null) {
      if (mounted) {
        RivalaSnackbar.warning(context, 'ads.load_failed'.tr());
        setState(() => _purchasing = null);
      }
      return;
    }

    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    var earned = false;
    ad.show(onUserEarnedReward: (_, reward) {
      earned = true;
    });
    await completer.future;

    if (!earned) {
      if (mounted) {
        RivalaSnackbar.info(context, 'ads.no_reward'.tr());
        setState(() => _purchasing = null);
      }
      return;
    }

    final client = ref.read(supabaseClientProvider);
    try {
      // Token shape is opaque to v1 EF; ADX-035 SSV will replace with a
      // server-validated nonce passed via AdMob SSV callback.
      final response = await client.functions.invoke(
        'chat-bypass-purchase',
        body: {
          'tier': '5min',
          'source': 'rewarded_ad',
          'ad_reward_token': 'admob:${DateTime.now().millisecondsSinceEpoch}',
          if (widget.roomId != null) 'room_id': widget.roomId,
        },
      );
      final data = response.data;
      if (data is! Map || data['success'] != true) {
        final code = data is Map ? (data['error']?['code'] as String?) : null;
        if (mounted) {
          RivalaSnackbar.error(context, _localizeBypassError(code).tr());
        }
        return;
      }
      ref.invalidate(coinBalanceProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      RivalaSnackbar.success(context, 'chat.bypass.success'.tr());
    } on Object catch (e) {
      if (mounted) RivalaSnackbar.error(context, '$e');
    } finally {
      if (mounted) setState(() => _purchasing = null);
    }
  }
}

String _localizeBypassError(String? code) {
  switch (code) {
    case 'INSUFFICIENT_COINS':
      return 'chat.bypass.error_insufficient';
    case 'INVALID_TIER':
      return 'chat.bypass.error_invalid_tier';
    case 'DAILY_FREE_ALREADY_CLAIMED':
      return 'chat.bypass.error_daily_claimed';
    case 'UNAUTHORIZED':
      return 'errors.unauthorized';
    default:
      return 'chat.bypass.error_generic';
  }
}
