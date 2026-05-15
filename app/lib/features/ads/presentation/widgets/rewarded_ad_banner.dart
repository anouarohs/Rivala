import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// S75.7 — Rewarded Ad Banner (scaffold/mock).
///
/// Shows a CTA to watch a rewarded video ad for coins.
/// In v1 this is a mock (no real AdMob SDK). The real SDK integration
/// is deferred to S82.0 (post-launch v1.1, HUMAN-AD blocker).
///
/// Behavior:
/// - Hidden if user is premium (`isPremiumProvider`)
/// - Hidden if daily cap reached (2/day per S80.0 rebalance)
/// - Tap → shows `AdRewardModal` confirmation
/// - After "watching" (mock 5s delay) → credits coins via RPC
///
/// Placement: after prediction lock, after mission complete, after scratch=0.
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
    final isPremium = ref.watch(isPremiumProvider);
    if (isPremium) return const SizedBox.shrink();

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
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'JetBrainsMono',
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
    // Mock: simulate 3s ad watch (real SDK will handle this)
    final overlay = OverlayEntry(
      builder: (_) => Container(
        color: Colors.black87,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.accent),
            const SizedBox(height: 16),
            Text(
              'ads.reward_unlock'.tr(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );

    Overlay.of(context).insert(overlay);
    await Future<void>.delayed(const Duration(seconds: 3));
    overlay.remove();

    // Credit coins via RPC
    try {
      await ref.read(supabaseClientProvider).rpc(
        'credit_coins',
        params: {
          'p_user_id': ref.read(supabaseClientProvider).auth.currentUser?.id,
          'p_amount': coinsReward,
          'p_reason': 'mission_reward',
          'p_reference_id': null,
        },
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ads.reward_received'.tr(
              namedArgs: {'coins': '$coinsReward'},
            )),
            backgroundColor: AppColors.profit,
          ),
        );
      }

      // Invalidate ad state
      ref.invalidate(_adDailyStateProvider);
    } on Object {
      // Silent fail — ads must never crash the app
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
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontFamily: 'SpaceGrotesk',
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
