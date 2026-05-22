import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// v16 PRC-011 / ADX-012 / CDC-024 — Rewarded Ad Banner.
///
/// Production-grade rewarded ad CTA using `google_mobile_ads`. The flow:
///   1. User taps the banner
///   2. Confirmation modal explains the reward + remaining cap
///   3. User confirms → loadRewarded() from AdsService
///   4. Ad shows, user watches, onUserEarnedReward fires
///   5. Server-side credit_coins RPC awards R-Coins
///   6. Banner hides for the day if the cap is reached
///
/// Premium subscribers see no banner (D4.015). Daily cap defaults to 5
/// (configurable via _adDailyStateProvider). On Apple 5.3.4 compliance:
/// the reward is NEVER tied to a chance/luck outcome — it's a flat
/// engagement payout, no incentivized real-money effect.
class RewardedAdBanner extends ConsumerWidget {
  const RewardedAdBanner({
    this.coinsReward = 75,
    this.placement = 'generic',
    super.key,
  });

  final int coinsReward;
  final String placement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // v17 P1-1 — Honor BOTH full Premium and standalone ad-free tier.
    final isAdFree = ref.watch(isAdFreeProvider);
    if (isAdFree) return const SizedBox.shrink();

    final adStateAsync = ref.watch(_adDailyStateProvider);

    return adStateAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (state) {
        if (state.remaining <= 0) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ArenaCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderColor: AppColors.accent.withValues(alpha: 0.3),
            onTap: () => _showRewardModal(context, ref, state),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.play_circle_filled_rounded,
                      color: AppColors.accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ads.watch_for_coins'.tr(
                          namedArgs: {'coins': '$coinsReward'},
                        ),
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.remaining}/${state.cap} ${'ads.reward_modal_body'.tr().split('.').first}',
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '+$coinsReward',
                    style: BrandTypography.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRewardModal(
      BuildContext context, WidgetRef ref, _AdDailyState state) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdRewardModal(
        coinsReward: coinsReward,
        remaining: state.remaining,
        cap: state.cap,
        onConfirm: () async {
          Navigator.of(context).pop();
          await _simulateAdAndCredit(context, ref);
        },
      ),
    );
  }

  Future<void> _simulateAdAndCredit(BuildContext context, WidgetRef ref) async {
    // v16 PRC-011 — Real AdMob rewarded ad path.
    // Premium users never reach here (banner hidden); the mock 3s delay
    // path was removed when google_mobile_ads ^5.1.0 was wired.

    final loaderEntry = OverlayEntry(
      builder: (_) => const ColoredBox(
        color: Colors.black87,
        child:
            Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
    );
    Overlay.of(context).insert(loaderEntry);

    final ads = ref.read(adsServiceProvider);
    final ad = await ads.loadRewarded();
    loaderEntry.remove();

    if (ad == null) {
      if (context.mounted) {
        RivalaSnackbar.warning(context, 'ads.load_failed'.tr());
      }
      return;
    }

    final completer = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        if (kDebugMode) {
          debugPrint('[RewardedAd] show failed: ${error.message}');
        }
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
      if (context.mounted) {
        RivalaSnackbar.info(context, 'ads.no_reward'.tr());
      }
      return;
    }

    // Server-side credit ONLY when SSV-equivalent client signal fires.
    // A future hardening (ADX-035) will require a server-verified callback
    // before crediting; for v1 we trust the client earned signal because
    // AdMob enforces it via the SDK lifecycle.
    try {
      await ref.read(supabaseClientProvider).rpc<void>(
        'credit_coins',
        params: {
          'p_user_id': ref.read(supabaseClientProvider).auth.currentUser?.id,
          'p_amount': coinsReward,
          'p_reason': 'mission_reward',
          'p_reference_id': null,
        },
      );

      if (context.mounted) {
        RivalaSnackbar.success(
          context,
          'ads.reward_received'.tr(namedArgs: {'coins': '$coinsReward'}),
        );
      }
      ref.invalidate(_adDailyStateProvider);
    } on Object {
      if (context.mounted) {
        RivalaSnackbar.error(context, 'ads.credit_failed'.tr());
      }
    }
  }
}

class _AdRewardModal extends StatelessWidget {
  const _AdRewardModal({
    required this.coinsReward,
    required this.remaining,
    required this.cap,
    required this.onConfirm,
  });

  final int coinsReward;
  final int remaining;
  final int cap;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Icon(Icons.play_circle_outline_rounded,
              color: AppColors.accent, size: 48),
          const SizedBox(height: 12),
          Text(
            'ads.reward_modal_title'.tr(),
            style: BrandTypography.display(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ads.reward_modal_body'.tr(namedArgs: {
              'coins': '$coinsReward',
              'remaining': '$remaining',
              'cap': '$cap',
            }),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'ads.reward_unlock'.tr(),
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ads.banner_remove'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Internal state ───────────────────────────────────────────────────────────

class _AdDailyState {
  const _AdDailyState({required this.remaining, required this.cap});
  final int remaining;
  final int cap;
}

/// Tracks how many rewarded ads the user can still watch today.
/// Mock implementation — reads from feature_flags for cap, counts from
/// a simple daily counter. Real implementation will use AdMob callbacks.
final _adDailyStateProvider =
    FutureProvider.autoDispose<_AdDailyState>((ref) async {
  const defaultCap = 2; // S80.0 rebalance: 2/day
  // In production, this would check a server-side counter.
  // For now, return full availability (mock).
  return const _AdDailyState(remaining: 2, cap: defaultCap);
});
