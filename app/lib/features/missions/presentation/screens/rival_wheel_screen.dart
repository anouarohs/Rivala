import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:confetti/confetti.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/wheel_exception.dart';
import 'package:rivala/features/missions/data/wheel_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';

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

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );
    _spinAnimation = CurvedAnimation(
      parent: _spinController,
      curve: Curves.easeOutQuart,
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
    // Haptic every 45° of rotation
    final currentDeg = (_spinAnimation.value * 360 * 8).toInt();
    final tick = currentDeg ~/ 45;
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

  Future<void> _startSpin() async {
    if (_isSpinning || _isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _lastResult = null;
    });

    // Track spin started
    ref.read(analyticsServiceProvider).track(AnalyticsEvents.missionWheelSpun);

    try {
      final result = await ref.read(wheelRepositoryProvider).spin();
      if (!mounted) return;

      setState(() {
        _lastResult = result;
        _isLoading = false;
        _isSpinning = true;
      });

      // Calculate target rotation: N full rotations + segment offset
      const fullRotations = 7;
      // Each segment = 45°. We want the pointer (top) to land on the segment.
      // Segment 0 is at 0°, segment 1 at 45°, etc.
      final segmentAngle = result.segmentIndex * 45.0;
      // Add some randomness within the segment (±15°)
      final jitter = (math.Random().nextDouble() - 0.5) * 30;
      final targetDeg = (360.0 * fullRotations) + segmentAngle + jitter;

      _spinController.reset();
      _lastHapticDeg = -1;
      _spinAnimation = Tween<double>(
        begin: 0,
        end: targetDeg / 360.0,
      ).animate(
        CurvedAnimation(
          parent: _spinController,
          curve: Curves.easeOutQuart,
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
              style: BrandTypography.mono(
                fontWeight: FontWeight.bold,
                fontSize: 36,
                color: prizeColor,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (result.prizeType == 'jackpot' || result.prizeValue >= 500)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => _shareWheelWin(result),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(color: prizeColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Icon(Icons.ios_share_rounded,
                            color: prizeColor, size: 20),
                      ),
                    ),
                  ),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        // v16 MG-006 / PRC-012 — RewardedInterstitial AFTER reward shown.
                        // Best-effort fire-and-forget; never block UX on ad failure.
                        unawaited(_maybeShowResultInterstitial());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: prizeColor,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'common.continue'.tr(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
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
      'xp_boost' => 'XP BOOST x2',
      'energy' => 'ENERGY',
      'item' => 'MYSTERY',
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
    final user = ref.watch(currentUserProvider);
    final eligibilityAsync =
        user != null ? ref.watch(wheelEligibilityProvider(user.id)) : null;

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
        const Text(
          'LA ROUE RIVALE',
          style: TextStyle(
            fontFamily: 'Anton',
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '1 spin gratuit / 72h · Relance : 100 coins',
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
            isFree ? 'GRATUIT' : '100 COINS',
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

          // Rotating wheel with 3D perspective tilt
          RepaintBoundary(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateX(0.18), // 10° tilt for 3D feel
              child: Transform.rotate(
                angle: _spinAnimation.value * 2 * math.pi,
                child: CustomPaint(
                  size: Size(size, size),
                  painter: _RivalWheelPainter(),
                ),
              ),
            ),
          ),

          // Center hub
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.background,
              border: Border.all(color: AppColors.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Center(
              child: Text(
                'R',
                style: BrandTypography.display(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          // Pointer (top)
          Positioned(
            top: 0,
            child: CustomPaint(
              size: const Size(24, 20),
              painter: _PointerPainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCTA(bool isFree) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: IgnorePointer(
        ignoring: _isSpinning,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: _isLoading
              ? const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : isFree
                  ? ElevatedButton(
                      onPressed: _startSpin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'LANCER LA ROUE',
                        style: BrandTypography.display(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
                    )
                  : OutlinedButton(
                      onPressed: _startSpin,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.warning,
                        side: const BorderSide(
                          color: AppColors.warning,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        'RELANCER · 100 COINS',
                        style: BrandTypography.display(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  /// v17 GV-017 / DE-022 — Share wheel jackpot/big-win to social.
  Future<void> _shareWheelWin(WheelSpinResult result) async {
    if (!mounted) return;
    final amount = result.prizeValue;
    final isJackpot = result.prizeType == 'jackpot';
    final text = isJackpot
        ? 'JACKPOT 🎰 +$amount R-Coins sur Rivala ! '
            'Rejoins l\'arène : https://rivala.app'
        : 'Gros gain au Rival Wheel : +$amount R-Coins ! '
            'Tente ta chance : https://rivala.app';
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

// ─── Custom Painters ─────────────────────────────────────────────────────────

/// 8-segment wheel with Rivala design system colors.
class _RivalWheelPainter extends CustomPainter {
  // Segment config: [label, bgColor, textColor]
  static const _segments = [
    _Seg('+50', AppColors.surface2, AppColors.primary),
    _Seg('+100', AppColors.surface2, AppColors.accent),
    _Seg('XP x2', AppColors.surface2, AppColors.neonPurple),
    _Seg('ENERGY', AppColors.surface2, AppColors.profit),
    _Seg('+250', AppColors.warning, AppColors.background),
    _Seg('MYSTERY', AppColors.surface1, AppColors.warning),
    _Seg('+500', AppColors.warning, AppColors.background),
    _Seg('JACKPOT', AppColors.primary, AppColors.background),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const segAngle = math.pi * 2 / 8;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (var i = 0; i < 8; i++) {
      final startAngle = i * segAngle - (math.pi / 2) - (segAngle / 2);
      final seg = _segments[i];

      // Fill segment
      paint.color = seg.bg;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segAngle,
        true,
        paint,
      );

      // Border
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segAngle,
        true,
        borderPaint,
      );

      // Label
      _drawSegmentLabel(canvas, center, radius, i, seg);
    }

    // Outer gold rim (premium feel)
    final goldRimPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          AppColors.goldMid,
          AppColors.goldDeep,
          AppColors.goldBrand,
          AppColors.goldDeep,
          AppColors.goldMid,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, goldRimPaint);

    // Inner subtle ring
    final innerRingPaint = Paint()
      ..color = const Color(0x33FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius - 6, innerRingPaint);
  }

  void _drawSegmentLabel(
    Canvas canvas,
    Offset center,
    double radius,
    int index,
    _Seg seg,
  ) {
    const segAngle = math.pi * 2 / 8;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(index * segAngle);

    final tp = TextPainter(
      text: TextSpan(
        text: seg.label,
        style: BrandTypography.mono(
          color: seg.textColor,
          fontSize: seg.label.length > 4 ? 13 : 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(-tp.width / 2, -radius + 35));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Seg {
  const _Seg(this.label, this.bg, this.textColor);
  final String label;
  final Color bg;
  final Color textColor;
}

/// Gold triangle pointer at the top of the wheel.
class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    // Gold gradient fill
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.goldMid, AppColors.goldLo],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);

    // Drop shadow
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x66D4AF37)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
