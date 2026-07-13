import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/scratch_repository.dart';
import 'package:rivala/features/missions/presentation/widgets/holographic_scratch_canvas.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

/// v18.3.24 B11 — remaining ad-granted scratch cooldown-skips today. Gates the
/// "▶ free scratch (ad)" CTA so it only shows when a capped skip is available.
final _scratchSkipsLeftProvider = FutureProvider.autoDispose<int>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final uid = supabase.auth.currentUser?.id;
  if (uid == null) return 0;

  final capStr = await ref
      .watch(featureFlagProvider('ad_scratch_skip_cooldown_cap').future);
  final cap = int.tryParse(capStr ?? '') ?? 1;

  final now = DateTime.now().toUtc();
  final today = '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  var used = 0;
  try {
    final row = await supabase
        .from('ad_game_bonus_claims')
        .select('count')
        .eq('user_id', uid)
        .eq('claimed_on', today)
        .eq('slot', 'scratch_skip_cooldown')
        .maybeSingle();
    used = (row?['count'] as num?)?.toInt() ?? 0;
  } on Object {
    used = 0;
  }
  return (cap - used).clamp(0, cap);
});

// D3.024: scratch cooldown provider — reads last_free_scratch_at from
// scratch_stats and exposes remaining cooldown duration (24h window).
final scratchCooldownProvider = StreamProvider<Duration>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(Duration.zero);

  return ref
      .watch(supabaseClientProvider)
      .from('scratch_stats')
      .stream(primaryKey: ['user_id'])
      .eq('user_id', userId)
      .map((rows) {
        if (rows.isEmpty) return Duration.zero;
        final lastFree = rows.first['last_free_scratch_at'] as String?;
        if (lastFree == null) return Duration.zero;
        final dt = DateTime.tryParse(lastFree);
        if (dt == null) return Duration.zero;
        final remaining =
            dt.add(const Duration(hours: 24)).difference(DateTime.now());
        return remaining.isNegative ? Duration.zero : remaining;
      });
});

/// S75.6 — Scratch Card Screen.
///
/// 3-cell reveal card. Free every 4h, paid 200 coins.
/// Result is server-computed (LAW-39).
class ScratchCardScreen extends ConsumerStatefulWidget {
  const ScratchCardScreen({super.key});

  @override
  ConsumerState<ScratchCardScreen> createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends ConsumerState<ScratchCardScreen> {
  bool _isLoading = false;
  bool _isRevealed = false;
  ScratchResult? _result;
  String? _error;
  late ConfettiController _confettiController;
  Timer? _cooldownTimer;
  Duration _cooldownRemaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      // D3.027: cap win celebrations at 2s.
      duration: AppConstants.winCelebrationCap,
    );
    // D3.024: tick every second to update cooldown display.
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final asyncCooldown = ref.read(scratchCooldownProvider).valueOrNull;
      if (asyncCooldown != null && asyncCooldown > Duration.zero) {
        setState(() => _cooldownRemaining = asyncCooldown);
      } else {
        setState(() => _cooldownRemaining = Duration.zero);
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _startScratch({required bool isFree, bool adBonus = false}) async {
    if (_isLoading || _isRevealed) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    ref.read(analyticsServiceProvider).track('scratch.opened');

    try {
      final result = await ref.read(scratchRepositoryProvider).scratch(
            isFree: isFree,
            adBonus: adBonus,
          );
      if (!mounted) return;

      setState(() {
        _result = result;
        _isLoading = false;
      });

      // An ad skip-cooldown was consumed server-side → refresh the gate.
      ref.invalidate(_scratchSkipsLeftProvider);
    } on ScratchException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == 'SCRATCH_COOLDOWN_ACTIVE'
            ? 'scratch.cooldown_error'.tr()
            : e.code == 'SCRATCH_INSUFFICIENT_COINS'
                ? 'errors.wheel.insufficientCoins'.tr()
                : 'common.error_generic'.tr();
        _isLoading = false;
      });
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'common.error_generic'.tr();
        _isLoading = false;
      });
    }
  }

  /// v18.3.24 B11 — watch a rewarded ad, then a free scratch that skips the
  /// cooldown. Capped/day; the CTA only shows when a skip is available.
  Future<void> _startScratchWithAd() async {
    if (_isLoading || _isRevealed) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final ad = await ref.read(adsServiceProvider).loadRewarded();
    if (!mounted) return;
    if (ad == null) {
      setState(() {
        _isLoading = false;
        _error = 'ads.load_failed'.tr();
      });
      return;
    }

    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );

    var earned = false;
    unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
    await completer.future;
    if (!mounted) return;

    setState(() => _isLoading = false);
    if (earned) {
      await _startScratch(isFree: true, adBonus: true);
    }
  }

  void _onFullReveal() {
    setState(() => _isRevealed = true);

    ref.read(analyticsServiceProvider).track(
      'scratch.result',
      props: {'tier': _result!.tier, 'coins_won': _result!.coinsWon},
    );

    if (_result!.coinsWon > 0) {
      HapticFeedback.heavyImpact();
      FloatingRewardOverlay.show(
        context,
        amount: _result!.coinsWon,
        type: RewardType.coins,
      );
    }

    if (_result!.tier == 'jackpot' || _result!.tier == 'large') {
      _confettiController.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: Stack(
          children: [
            // S106 — stadium 3D card background (scratch_hero.png was a
            // CASINO scene: poker chips + slot machines = LAW-13 risk).
            // Subtle 10% opacity so it doesn't compete with the foil layer.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.10,
                  child: Image.asset(
                    'assets/scratch/scratch_card_3d.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // Header
                  Text(
                    'scratch.title'.tr(),
                    style: BrandTypography.display(
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'scratch.subtitle'.tr(),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(flex: 2),

                  // The scratch card
                  if (_result != null)
                    _buildScratchCard()
                  else
                    _buildStartCard(),

                  const Spacer(flex: 2),

                  // Error
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.loss,
                          fontSize: 13,
                        ),
                      ),
                    ),

                  // Result display
                  if (_isRevealed && _result != null) _buildResultBanner(),

                  const SizedBox(height: 32),
                ],
              ),
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                maxBlastForce: 25,
                numberOfParticles: 30,
                colors: const [
                  AppColors.primary,
                  AppColors.warning,
                  AppColors.accent,
                  Colors.white,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartCard() {
    // D3.024: read cooldown from provider for initial sync.
    final cooldown =
        ref.watch(scratchCooldownProvider).valueOrNull ?? Duration.zero;
    final isOnCooldown =
        cooldown > Duration.zero || _cooldownRemaining > Duration.zero;
    final displayCooldown =
        _cooldownRemaining > Duration.zero ? _cooldownRemaining : cooldown;
    final isAdFree = ref.watch(isAdFreeProvider);
    final skipsLeft = ref.watch(_scratchSkipsLeftProvider).valueOrNull ?? 0;
    // ▶ ad → skip cooldown (B11): only while on cooldown, non-Premium, capped.
    final showAdSkip = isOnCooldown && !isAdFree && skipsLeft > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warning.withValues(alpha: 0.2),
            AppColors.surface2,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // Premium R-Coin instead of emoji
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.3, -0.3),
                colors: [
                  AppColors.goldMid,
                  AppColors.goldBrand,
                  AppColors.goldDeep
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'R',
                style: TextStyle(
                  fontFamily: 'Anton',
                  fontSize: 48,
                  color: AppColors.goldShadow,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'scratch.hero_title'.tr(),
            style: const TextStyle(
              fontFamily: 'Anton',
              fontWeight: FontWeight.bold,
              fontSize: 28,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'scratch.hero_subtitle'.tr(),
            style: BrandTypography.mono(
              fontSize: 12,
              color: AppColors.warning.withValues(alpha: 0.8),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 24),
          // CTA buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: (_isLoading || isOnCooldown)
                      ? null
                      : () => _startScratch(isFree: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isOnCooldown ? AppColors.surface3 : AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : isOnCooldown
                          ? Text(
                              _formatCooldown(displayCooldown),
                              style: BrandTypography.mono(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: AppColors.mutedForeground,
                              ),
                            )
                          : Text(
                              'common.free'.tr(),
                              style: BrandTypography.display(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      _isLoading ? null : () => _startScratch(isFree: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.warning),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'scratch.paid_cta'.tr(namedArgs: {'cost': '200'}),
                    style: BrandTypography.mono(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (showAdSkip) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _startScratchWithAd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'ads.watch_to_skip_cooldown'.tr(),
                  style: BrandTypography.display(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // D3.024: format remaining cooldown as "Xh Ym" or "Xm".
  String _formatCooldown(Duration d) {
    final String time;
    if (d.inHours > 0) {
      final h = d.inHours;
      final m = d.inMinutes.remainder(60);
      time = '${h}h${m > 0 ? ' ${m}m' : ''}';
    } else if (d.inMinutes > 0) {
      time = '${d.inMinutes}m';
    } else {
      time = '<1m';
    }
    return 'scratch.available_in'.tr(namedArgs: {'time': time});
  }

  Widget _buildScratchCard() {
    final result = _result!;
    final tierColor = _getTierColor(result.tier);

    return Column(
      children: [
        Text(
          'scratch.swipe_hint'.tr(),
          style: BrandTypography.display(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: AppColors.warning,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        // Holographic foil scratch canvas
        AspectRatio(
          aspectRatio: 9 / 12,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: tierColor.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: -4,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: HolographicScratchCanvas(
              onRevealed: _onFullReveal,
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.2),
                    radius: 1.0,
                    colors: [
                      tierColor.withValues(alpha: 0.4),
                      AppColors.surface2,
                      AppColors.surface1,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: tierColor.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Tier label
                    Text(
                      _getTierSymbol(result.tier),
                      style: BrandTypography.mono(
                        color: tierColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Reward amount big
                    Text(
                      result.coinsWon > 0 ? '+${result.coinsWon}' : '0',
                      style: TextStyle(
                        color: tierColor,
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Anton',
                        letterSpacing: -2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'scratch.coins_label'.tr(),
                      style: BrandTypography.mono(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultBanner() {
    final result = _result!;
    final color = _getTierColor(result.tier);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            result.coinsWon > 0
                ? '+${result.coinsWon} ${'scratch.coins_label'.tr()} !'
                : 'scratch.no_luck'.tr(),
            // S106 speed rollout — the win banner is a scoreboard moment.
            style: BrandTypography.speed(
              fontSize: 20,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            // S107 — i18n + LAW-13: no near-miss copy on a chance surface.
            result.tier == 'jackpot'
                ? 'scratch.jackpot_sub'.tr()
                : result.coinsWon > 0
                    ? 'scratch.won_sub'.tr()
                    : 'scratch.lost_sub'.tr(),
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _getTierSymbol(String tier) {
    return switch (tier) {
      'jackpot' => 'MAX',
      'large' => 'TOP',
      'medium' => 'MID',
      'small' => 'LOW',
      'zero' => 'X',
      _ => '?',
    };
  }

  Color _getTierColor(String tier) {
    return switch (tier) {
      'jackpot' => AppColors.warning,
      'large' => AppColors.profit,
      'medium' => AppColors.accent,
      'small' => AppColors.primary,
      'zero' => AppColors.loss,
      _ => AppColors.mutedForeground,
    };
  }
}
