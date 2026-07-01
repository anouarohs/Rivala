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
///   5. Server-side claim_ad_reward RPC awards R-Coins (cap-enforced)
///   6. Banner hides for the day once the daily cap is spent
///
/// Premium subscribers see no banner (D4.015). Daily cap + payout are
/// server-driven (feature_flags: ad_reward_daily_cap / ad_reward_coins_base).
/// On Apple 5.3.4 compliance:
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
                  child: const Icon(
                    Icons.play_circle_filled_rounded,
                    color: AppColors.accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ads.watch_for_coins'.tr(
                          namedArgs: {'coins': '${state.coinsPerAd}'},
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
                    '+${state.coinsPerAd}',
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
    BuildContext context,
    WidgetRef ref,
    _AdDailyState state,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdRewardModal(
        coinsReward: state.coinsPerAd,
        remaining: state.remaining,
        cap: state.cap,
        onConfirm: () async {
          Navigator.of(context).pop();
          await _watchAdAndClaim(context, ref);
        },
      ),
    );
  }

  Future<void> _watchAdAndClaim(BuildContext context, WidgetRef ref) async {
    // v16 PRC-011 / v18.3.18 B6 — Real AdMob rewarded ad path.
    // Premium users never reach here (banner hidden). On the earned signal we
    // call the server-authoritative claim_ad_reward RPC (enforces the daily cap
    // + reads the payout from feature_flags) — never credit_coins direct.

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
    unawaited(
      ad.show(
        onUserEarnedReward: (_, reward) {
          earned = true;
        },
      ),
    );

    await completer.future;
    if (!earned) {
      if (context.mounted) {
        RivalaSnackbar.info(context, 'ads.no_reward'.tr());
      }
      return;
    }

    // Server-authoritative credit. claim_ad_reward re-checks the daily cap and
    // reads the payout from feature_flags, then mints via credit_coins under the
    // 'ad_reward' reason (separable ad-minted supply for the airdrop). SSV
    // hardening (ADX-035) will move this to a signed AdMob server callback.
    try {
      final result = await ref
          .read(supabaseClientProvider)
          .rpc<Map<String, dynamic>>('claim_ad_reward');
      final amount = (result['amount'] as num?)?.toInt() ?? 0;
      ref.invalidate(_adDailyStateProvider);
      if (context.mounted) {
        RivalaSnackbar.success(
          context,
          'ads.reward_received'.tr(namedArgs: {'coins': '$amount'}),
        );
      }
    } on Object catch (e) {
      ref.invalidate(_adDailyStateProvider);
      if (!context.mounted) return;
      if (e.toString().contains('AD_DAILY_CAP_REACHED')) {
        RivalaSnackbar.info(context, 'ads.no_reward'.tr());
      } else {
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
          const Icon(
            Icons.play_circle_outline_rounded,
            color: AppColors.accent,
            size: 48,
          ),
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
            'ads.reward_modal_body'.tr(
              namedArgs: {
                'coins': '$coinsReward',
                'remaining': '$remaining',
                'cap': '$cap',
              },
            ),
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
  const _AdDailyState({
    required this.remaining,
    required this.cap,
    required this.coinsPerAd,
  });
  final int remaining;
  final int cap;
  final int coinsPerAd;
}

/// v18.3.18 B6 — Server-authoritative rewarded-ad state.
/// Reads the live cap + per-ad payout from feature_flags and the user's real
/// claims-today count from `ad_reward_claims`. The `claim_ad_reward` RPC is the
/// single source of truth (it re-checks the cap on credit); this provider only
/// drives display + hides the banner once the daily cap is spent.
final _adDailyStateProvider =
    FutureProvider.autoDispose<_AdDailyState>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final uid = supabase.auth.currentUser?.id;

  final capStr =
      await ref.watch(featureFlagProvider('ad_reward_daily_cap').future);
  final baseStr =
      await ref.watch(featureFlagProvider('ad_reward_coins_base').future);
  final cap = int.tryParse(capStr ?? '') ?? 8;
  final coinsPerAd = int.tryParse(baseStr ?? '') ?? 25;

  var usedToday = 0;
  if (uid != null) {
    final now = DateTime.now().toUtc();
    final today = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    try {
      final row = await supabase
          .from('ad_reward_claims')
          .select('count')
          .eq('user_id', uid)
          .eq('claimed_on', today)
          .maybeSingle();
      usedToday = (row?['count'] as num?)?.toInt() ?? 0;
    } on Object {
      usedToday = 0;
    }
  }

  final remaining = (cap - usedToday).clamp(0, cap);
  return _AdDailyState(remaining: remaining, cap: cap, coinsPerAd: coinsPerAd);
});
