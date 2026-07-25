import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/features/missions/data/wheel_exception.dart';
import 'package:rivala/features/missions/data/wheel_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';
import 'package:rivala/shared/primitives/hologrid_backdrop.dart';
import 'package:rivala/features/missions/presentation/widgets/wheel_painters.dart';
import 'package:rivala/features/missions/presentation/widgets/wheel_segments.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';

/// v18.3.24 B11 — remaining ad-granted free spins today for the Rival Wheel.
/// Reads the per-day counter (RLS select-own) vs the ad_wheel_extra_spin_cap
/// flag so the "▶ free spin (ad)" CTA only shows when a bonus is available.
final _wheelAdSpinsLeftProvider = FutureProvider.autoDispose<int>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final uid = supabase.auth.currentUser?.id;
  if (uid == null) return 0;

  final capStr =
      await ref.watch(featureFlagProvider('ad_wheel_extra_spin_cap').future);
  final cap = int.tryParse(capStr ?? '') ?? 2;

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
        .eq('slot', 'wheel_extra_spin')
        .maybeSingle();
    used = (row?['count'] as num?)?.toInt() ?? 0;
  } on Object {
    used = 0;
  }
  return (cap - used).clamp(0, cap);
});

/// S76.6.3 — Rival Wheel Screen (full UX refonte).
///
/// Design spec: 8-segment weighted wheel, CustomPainter, haptic ticks,
/// mounted guard on all async gaps, WheelException localized errors.
class RivalWheelScreen extends ConsumerStatefulWidget {
  const RivalWheelScreen({super.key});

  @override
  ConsumerState<RivalWheelScreen> createState() => _RivalWheelScreenState();
}

class _RivalWheelScreenState extends ConsumerState<RivalWheelScreen>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  late ConfettiController _confettiController;

  bool _isSpinning = false;
  bool _isLoading = false;
  WheelSpinResult? _lastResult;
  String? _error;

  // Track last haptic tick to avoid over-firing
  int _lastHapticDeg = -1;

  /// Arc of ONE segment, from the server table. Drives the haptic ticks so a
  /// 9-segment wheel clicks nine times per turn, not eight.
  double _degreesPerSegment = 360.0 / kWheelFallbackSegments.length;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      // S117 — timing/curve now come from the Claude Design library.
      duration: DopamineSpecs.wheelSpin,
    );
    _spinAnimation = CurvedAnimation(
      parent: _spinController,
      curve: DopamineSpecs.wheelSpinCurve,
    );
    _confettiController = ConfettiController(
      // D3.027: cap win celebrations at 2s.
      duration: AppConstants.winCelebrationCap,
    );

    _spinController.addListener(_onSpinTick);
    _spinController.addStatusListener(_onSpinStatus);
  }

  @override
  void dispose() {
    _spinController.removeListener(_onSpinTick);
    _spinController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _onSpinTick() {
    if (!mounted) return;
    // One haptic per segment boundary crossed — the peg passing the pointer.
    final currentDeg = _spinAnimation.value * 360;
    final tick = (currentDeg / _degreesPerSegment).floor();
    if (tick != _lastHapticDeg) {
      _lastHapticDeg = tick;
      HapticFeedback.lightImpact();
    }
    setState(() {});
  }

  void _onSpinStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _onSpinComplete();
    }
  }

  Future<void> _startSpin({bool adBonus = false}) async {
    if (_isSpinning || _isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _lastResult = null;
    });

    // Track spin started
    ref.read(analyticsServiceProvider).track(AnalyticsEvents.missionWheelSpun);

    try {
      final result = await ref.read(wheelRepositoryProvider).spin(
            adBonus: adBonus,
          );
      if (!mounted) return;

      setState(() {
        _lastResult = result;
        _isLoading = false;
        _isSpinning = true;
      });

      // An ad-bonus spin was consumed server-side → refresh the "N left" gate.
      ref.invalidate(_wheelAdSpinsLeftProvider);

      // Calculate target rotation: N full rotations + segment offset
      const fullRotations = DopamineSpecs.wheelSpinTurns;
      // S114 — the arc per segment is derived from the SERVER table, not from
      // a hard-coded 45°. With 9 server segments (0112) and a face that drew
      // 8, `segmentIndex == 8` used to compute 8×45° = 360°: the pointer did a
      // clean extra turn and parked on segment 0, so 2 % of spins showed the
      // player a prize that wasn't the one credited.
      final segments = ref.read(wheelSegmentsProvider).valueOrNull ??
          kWheelFallbackSegments;
      final degreesPerSegment = 360.0 / segments.length;
      _degreesPerSegment = degreesPerSegment;
      // S117 — `360 − seg×arc`, exactly as the design library states it
      // (dopamine_specs.dart:56). The face turns CLOCKWISE while the pointer
      // stays at 12 o'clock, so parking segment i under it means rotating by
      // MINUS its angular position; the old `+ segmentAngle` stopped on
      // segment (n − i) and only agreed with the ledger when i == 0.
      final segmentAngle =
          (360.0 - result.segmentIndex * degreesPerSegment) % 360.0;
      // Keep the jitter inside the segment whatever its width, so the pointer
      // never drifts into a neighbour and contradicts the ledger.
      final jitter =
          (math.Random().nextDouble() - 0.5) * (degreesPerSegment * 0.6);
      final targetDeg = (360.0 * fullRotations) + segmentAngle + jitter;

      _spinController.reset();
      _lastHapticDeg = -1;
      _spinAnimation = Tween<double>(
        begin: 0,
        end: targetDeg / 360.0,
      ).animate(
        CurvedAnimation(
          parent: _spinController,
          curve: DopamineSpecs.wheelSpinCurve,
        ),
      );

      unawaited(_spinController.forward());
    } on WheelException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.localizedMessage();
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

  /// v18.3.24 B11 — watch a rewarded ad, then spin for free (ad_bonus).
  /// Server-capped via ad_wheel_extra_spin_cap; the CTA is only shown when a
  /// bonus is available, so the user's ad-watch is never wasted.
  Future<void> _startSpinWithAd() async {
    if (_isSpinning || _isLoading || !mounted) return;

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

    // Release the loading guard the ad-load set, then spin for free.
    setState(() => _isLoading = false);
    if (earned) {
      await _startSpin(adBonus: true);
    }
  }

  void _onSpinComplete() {
    if (!mounted) return;
    setState(() => _isSpinning = false);

    final result = _lastResult;
    if (result == null) return;

    HapticFeedback.heavyImpact();

    // Jackpot or big win → confetti
    if (result.prizeType == 'jackpot' || result.prizeValue >= 500) {
      _confettiController.play();
    }

    // Floating reward
    if (result.prizeValue > 0 &&
        (result.prizeType == 'coins' || result.prizeType == 'jackpot')) {
      FloatingRewardOverlay.show(
        context,
        amount: result.prizeValue,
        type: RewardType.coins,
      );
    }

    // Refresh eligibility
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.invalidate(wheelEligibilityProvider(user.id));
    }

    // Show result card
    _showResultCard(result);
  }

  void _showResultCard(WheelSpinResult result) {
    // Determine prize color
    final prizeColor = switch (result.prizeType) {
      'jackpot' => AppColors.warning,
      'coins' when result.prizeValue >= 500 => AppColors.warning,
      'coins' when result.prizeValue >= 250 => AppColors.warning,
      'coins' => AppColors.primary,
      'xp_boost' => AppColors.neonPurple,
      'energy' => AppColors.profit,
      _ => AppColors.accent,
    };

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: prizeColor, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _getPrizeTitle(result),
              style: BrandTypography.display(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getPrizeValueText(result),
              // S106 speed rollout — the wheel prize is a scoreboard moment.
              style: BrandTypography.speed(
                fontSize: 36,
                color: prizeColor,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                // Icon action (not a labelled CTA) → an IconButton, framed.
                if (result.prizeType == 'jackpot' || result.prizeValue >= 500)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.x2),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: prizeColor),
                      ),
                      child: IconButton(
                        onPressed: () => _shareWheelWin(result),
                        icon: Icon(Icons.ios_share_rounded,
                            color: prizeColor, size: 20),
                      ),
                    ),
                  ),
                Expanded(
                  child: RivalaButton(
                    label: 'common.continue'.tr(),
                    tone: prizeColor,
                    size: RivalaButtonSize.medium,
                    onPressed: () async {
                      Navigator.pop(ctx);
                      // v16 MG-006 / PRC-012 — RewardedInterstitial AFTER
                      // reward shown. Fire-and-forget; never block on ad.
                      unawaited(_maybeShowResultInterstitial());
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPrizeTitle(WheelSpinResult result) {
    return switch (result.prizeType) {
      'jackpot' => 'wheel.jackpot'.tr(),
      'coins' => 'wheel.winner'.tr(),
      'xp_boost' => 'wheel.prize_xp'.tr(),
      'energy' => 'wheel.prize_energy'.tr(),
      'item' => 'wheel.prize_mystery'.tr(),
      _ => 'wheel.winner'.tr(),
    };
  }

  String _getPrizeValueText(WheelSpinResult result) {
    return switch (result.prizeType) {
      'coins' || 'jackpot' => '+${result.prizeValue}',
      'xp_boost' => 'x2 · 1h',
      'energy' => '+100%',
      'item' => '???',
      _ => '+${result.prizeValue}',
    };
  }

  @override
  Widget build(BuildContext context) {
    // S116 — LOCAL_VIEW has no session; without a synthetic id the provider
    // was never even subscribed, leaving the wheel in an indeterminate state.
    final user = ref.watch(currentUserProvider);
    final wheelUserId = user?.id ?? (kLocalView ? 'demo' : null);
    final eligibilityAsync = wheelUserId != null
        ? ref.watch(wheelEligibilityProvider(wheelUserId))
        : null;

    final isFree = eligibilityAsync?.valueOrNull?.canSpinFree ?? false;
    // D3.025: cooldown enforced here — isFree is false when cooldown active,
    // hiding the free spin CTA and showing paid-only option.
    final screenWidth = MediaQuery.of(context).size.width;
    final wheelSize = (screenWidth * 0.75).clamp(240.0, 320.0);

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: Stack(
          children: [
            // v18.2.5 — premium hero background. Subtle (12% opacity)
            // so the wheel + CTA remain the focal point. Asset already
            // shipped in assets/wheel/.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.12,
                  child: Image.asset(
                    'assets/wheel/wheel_hero.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            // S118 Claude Design v4 — hologrid floor. The wheel is a game
            // stage: the grid gives it a ground to stand on. .7 because the
            // hero PNG above sits at .12 and the CTA area is empty below.
            const Positioned.fill(
              child: HologridBackdrop(opacity: 0.7),
            ),

            // Main content
            Column(
              children: [
                const SizedBox(height: 16),
                // Header
                _buildHeader(isFree),
                const Spacer(flex: 1),
                // Wheel
                _buildWheel(wheelSize),
                const Spacer(flex: 1),
                // CTA Button
                _buildCTA(isFree),
                const SizedBox(height: 16),
                // Error message
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: BrandTypography.display(
                        color: AppColors.loss,
                        fontSize: 13,
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  maxBlastForce: 30,
                  minBlastForce: 10,
                  numberOfParticles: 40,
                  colors: const [
                    AppColors.primary,
                    AppColors.accent,
                    AppColors.warning,
                    AppColors.profit,
                    Colors.white,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isFree) {
    return Column(
      children: [
        Text(
          'wheel.title'.tr(),
          style: const TextStyle(
            fontFamily: 'Anton',
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'wheel.tagline'.tr(namedArgs: {'cost': '100'}),
          style: BrandTypography.mono(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 12),
        // Eligibility badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isFree
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isFree
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.warning.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Text(
            isFree
                ? 'common.free'.tr()
                : 'wheel.cost_badge'.tr(namedArgs: {'cost': '100'}),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: isFree ? AppColors.primary : AppColors.warning,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWheel(double size) {
    return SizedBox(
      width: size + 40,
      height: size + 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow behind wheel
          Container(
            width: size + 20,
            height: size + 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(
                    alpha: _isSpinning ? 0.4 : 0.15,
                  ),
                  blurRadius: _isSpinning ? 60 : 30,
                  spreadRadius: _isSpinning ? 10 : 2,
                ),
              ],
            ),
          ),

          // S117 — Claude Design V2 chrome (SVG frame + hub) with the
          // server-driven face painted between the two layers. The 3D tilt
          // now wraps the WHOLE assembly so rim, face and hub stay coplanar.
          RepaintBoundary(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateX(0.18), // 10° tilt for 3D feel
              child: RivalWheelFace(
                size: size,
                turns: _spinAnimation.value,
                segments: ref.watch(wheelSegmentsProvider).valueOrNull ??
                    kWheelFallbackSegments,
              ),
            ),
          ),

          // Pointer (top) — sits outside the tilt, physically in front.
          Positioned(
            top: 0,
            child: RivalWheelPointer(spinning: _isSpinning),
          ),
        ],
      ),
    );
  }

  Widget _buildCTA(bool isFree) {
    final isAdFree = ref.watch(isAdFreeProvider);
    final adSpinsLeft = ref.watch(_wheelAdSpinsLeftProvider).valueOrNull ?? 0;
    // ▶ ad → free spin (B11): only once the free daily spin is spent, the user
    // is not ad-free (Premium), and a capped bonus is still available today.
    final showAdSpin = !isFree && !isAdFree && adSpinsLeft > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: IgnorePointer(
        ignoring: _isSpinning,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // S110 — canonical RivalaButton (was a 4-way ternary of ad-hoc
            // ElevatedButton/OutlinedButton, radius 26). isFree = teal
            // primary; ad-spin = cyan-toned primary; else = gold respin.
            if (_isLoading)
              RivalaButton(
                label: 'wheel.spin_cta'.tr(),
                onPressed: null,
                isLoading: true,
              )
            else if (isFree)
              RivalaButton(
                label: 'wheel.spin_cta'.tr(),
                onPressed: _startSpin,
              )
            else if (showAdSpin)
              RivalaButton(
                label: 'ads.watch_for_free_spin'
                    .tr(namedArgs: {'left': '$adSpinsLeft'}),
                onPressed: _startSpinWithAd,
                tone: AppColors.accent,
                leadingIcon: Icons.play_circle_fill_rounded,
              )
            else
              RivalaButton(
                label: 'wheel.respin_cta'.tr(namedArgs: {'cost': '100'}),
                onPressed: _startSpin,
                variant: RivalaButtonVariant.outline,
                tone: AppColors.warning,
              ),
            if (showAdSpin && !_isLoading) ...[
              const SizedBox(height: AppSpacing.x2),
              RivalaButton(
                label: 'wheel.respin_cta'.tr(namedArgs: {'cost': '100'}),
                onPressed: _startSpin,
                variant: RivalaButtonVariant.ghost,
                tone: AppColors.warning,
                size: RivalaButtonSize.small,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// v17 GV-017 / DE-022 — Share wheel jackpot/big-win to social.
  Future<void> _shareWheelWin(WheelSpinResult result) async {
    if (!mounted) return;
    final amount = result.prizeValue;
    final isJackpot = result.prizeType == 'jackpot';
    // S107 — i18n + LAW-13: no slot-machine emoji, no "tente ta chance".
    final text = isJackpot
        ? 'wheel.share_jackpot'.tr(namedArgs: {'amount': '$amount'})
        : 'wheel.share_win'.tr(namedArgs: {'amount': '$amount'});
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'Rivala — Rival Wheel',
      text: text,
    );
  }

  /// v16 MG-006 / PRC-012 — RewardedInterstitial after wheel result.
  ///
  /// Frequency cap: 50% of wheel results show the interstitial. Keeps the
  /// in-game flow smooth while preserving revenue. Premium users skip
  /// (handled at AdsService bootstrap level via mediation rules).
  Future<void> _maybeShowResultInterstitial() async {
    // Coarse 50% gate based on millis parity. Replace with Firebase Remote
    // Config A/B once analytics_events ad pipeline is wired (ADX-049).
    if (DateTime.now().millisecondsSinceEpoch.isOdd) return;
    final ads = ref.read(adsServiceProvider);
    final ad = await ads.loadRewardedInterstitial();
    if (ad == null || !mounted) return;
    final completer = Completer<void>();
    ad.fullScreenContentCallback =
        FullScreenContentCallback<RewardedInterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );
    ad.show(onUserEarnedReward: (_, reward) {});
    await completer.future;
  }
}

// ─── Wheel painters ─────────────────────────────────────────────────────

// _RivalWheelPainter / _PointerPainter / _Seg helper class previously
// inlined here extracted to
// features/missions/presentation/widgets/wheel_painters.dart in v18.0.20.
// Public surface now: RivalWheelFace, RivalWheelPainter, RivalWheelPointer.
// The wheel FACE is server-driven (segments.length), the chrome is the
// Claude Design V2 SVG — see wheel_painters.dart for what was neutralised.
