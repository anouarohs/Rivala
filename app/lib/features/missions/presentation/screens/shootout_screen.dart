import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/shootout_exception.dart';
import 'package:rivala/features/missions/data/shootout_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/features/missions/presentation/widgets/shootout_painters.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

/// v18.3.24 B11 — remaining ad-granted shootout shots today. Gates the
/// "▶ free shot (ad)" CTA so it only shows when a capped shot is available.
final _shootoutAdShotsLeftProvider =
    FutureProvider.autoDispose<int>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final uid = supabase.auth.currentUser?.id;
  if (uid == null) return 0;

  final capStr =
      await ref.watch(featureFlagProvider('ad_shootout_extra_shots').future);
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
        .eq('slot', 'shootout_extra_shots')
        .maybeSingle();
    used = (row?['count'] as num?)?.toInt() ?? 0;
  } on Object {
    used = 0;
  }
  return (cap - used).clamp(0, cap);
});

/// S76.6.4 — Shootout Screen (full UX refonte).
///
/// Design spec: 3×3 zone grid over goal, animated goalkeeper,
/// ball flight animation, haptic feedback per outcome, mounted guards.
class ShootoutScreen extends ConsumerStatefulWidget {
  const ShootoutScreen({super.key});

  @override
  ConsumerState<ShootoutScreen> createState() => _ShootoutScreenState();
}

class _ShootoutScreenState extends ConsumerState<ShootoutScreen>
    with TickerProviderStateMixin {
  bool _isShooting = false;
  bool _isLoading = false;
  int? _selectedZone;
  String? _error;

  // Goalkeeper animation
  late AnimationController _gkController;
  late Animation<Offset> _gkAnimation;

  // Ball animation
  late AnimationController _ballController;
  late Animation<Alignment> _ballAnimation;

  @override
  void initState() {
    super.initState();
    _gkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _gkAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _gkController,
      curve: Curves.easeOutBack,
    ));

    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _ballAnimation = const _BallisticAlignment(
      begin: Alignment(0, 1),
      end: Alignment.center,
    ).animate(CurvedAnimation(
      parent: _ballController,
      curve: Curves.easeOutSine,
    ));
  }

  @override
  void dispose() {
    _gkController.dispose();
    _ballController.dispose();
    super.dispose();
  }

  Future<void> _shoot(int zone, {bool adBonus = false}) async {
    if (_isShooting || _isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
      _isShooting = true;
      _selectedZone = zone;
      _error = null;
    });

    // Track shot
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.missionShootoutKicked,
      props: {'target_zone': zone},
    );

    try {
      final result = await ref.read(shootoutRepositoryProvider).kick(
            zone,
            adBonus: adBonus,
          );
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // An ad-granted shot was consumed server-side → refresh the gate.
      ref.invalidate(_shootoutAdShotsLeftProvider);

      // Animate ball to target zone — ballistic arc (S108).
      _ballAnimation = _BallisticAlignment(
        begin: const Alignment(0, 1),
        end: _zoneToAlignment(zone),
      ).animate(CurvedAnimation(
        parent: _ballController,
        curve: Curves.easeOutSine,
      ));
      _ballController.reset();
      unawaited(_ballController.forward());

      // Animate goalkeeper to their zone
      _gkAnimation = Tween<Offset>(
        begin: Offset.zero,
        end: _gkZoneToOffset(result.gkZone),
      ).animate(CurvedAnimation(
        parent: _gkController,
        curve: Curves.easeOutBack,
      ));
      _gkController.reset();
      unawaited(_gkController.forward());

      // Wait for animations
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;

      // Haptic based on outcome
      switch (result.outcome) {
        case 'goal':
          HapticFeedback.heavyImpact();
        case 'save':
          HapticFeedback.mediumImpact();
        case 'miss':
          HapticFeedback.lightImpact();
      }

      // Show reward
      if (result.coinsWon > 0) {
        FloatingRewardOverlay.show(
          context,
          amount: result.coinsWon,
          type: RewardType.coins,
        );
      }

      // Show result bottom sheet
      if (mounted) _showResultSheet(result);

      // Refresh stats
      final user = ref.read(currentUserProvider);
      if (user != null) ref.invalidate(shootoutStatsProvider(user.id));
    } on ShootoutException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.localizedMessage();
        _isLoading = false;
        _isShooting = false;
      });
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'common.error_generic'.tr();
        _isLoading = false;
        _isShooting = false;
      });
    }
  }

  /// v18.3.24 B11 — watch a rewarded ad, then take a free extra shot.
  /// Capped/day; the CTA only shows when a shot is available.
  Future<void> _shootWithAd(int zone) async {
    if (_isShooting || _isLoading || !mounted) return;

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
      await _shoot(zone, adBonus: true);
    }
  }

  Alignment _zoneToAlignment(int zone) {
    // Map 1-9 zones to alignment within the goal area
    return switch (zone) {
      1 => const Alignment(-0.8, -0.8),
      2 => const Alignment(0, -0.8),
      3 => const Alignment(0.8, -0.8),
      4 => const Alignment(-0.8, 0),
      5 => Alignment.center,
      6 => const Alignment(0.8, 0),
      7 => const Alignment(-0.8, 0.8),
      8 => const Alignment(0, 0.8),
      9 => const Alignment(0.8, 0.8),
      _ => Alignment.center,
    };
  }

  Offset _gkZoneToOffset(int gkZone) {
    // GK dives: left zones → negative X, right zones → positive X
    final x = switch (gkZone) {
      1 || 4 || 7 => -60.0,
      3 || 6 || 9 => 60.0,
      _ => 0.0,
    };
    final y = switch (gkZone) {
      1 || 2 || 3 => -20.0,
      7 || 8 || 9 => 20.0,
      _ => 0.0,
    };
    return Offset(x, y);
  }

  void _showResultSheet(ShootoutResult result) {
    final outcomeText = switch (result.outcome) {
      'goal' =>
        'shootout.goal'.tr(namedArgs: {'coins': '${result.coinsWon}'}),
      'save' => 'shootout.save'.tr(),
      'miss' => 'shootout.miss'.tr(),
      _ => '',
    };
    final outcomeColor = switch (result.outcome) {
      'goal' => AppColors.profit,
      'save' => AppColors.loss,
      _ => AppColors.warning,
    };

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: outcomeColor, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              outcomeText,
              style: BrandTypography.display(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: outcomeColor,
              ),
            ),
            const SizedBox(height: 16),
            if (result.remainingFree > 0)
              Text(
                'shootout.free_left'
                    .tr(namedArgs: {'count': '${result.remainingFree}'}),
                style: BrandTypography.mono(
                  fontSize: 14,
                  color: AppColors.mutedForeground,
                ),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _resetForNextShot();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: outcomeColor,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  result.remainingFree > 0
                      ? 'shootout.again_cta'.tr()
                      : 'shootout.stats_cta'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).then((_) => _resetForNextShot());
  }

  void _resetForNextShot() {
    if (!mounted) return;
    setState(() {
      _isShooting = false;
      _selectedZone = null;
    });
    _gkController.reset();
    _ballController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final statsAsync =
        user != null ? ref.watch(shootoutStatsProvider(user.id)) : null;

    return ArenaScaffold(
      showBackButton: true,
      body: SafeArea(
        child: Stack(
          children: [
            // v18.2.5 — penalty hero behind the gameplay. 8% opacity to
            // not fight with the goal frame + keeper + ball trajectory.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.08,
                  child: Image.asset(
                    'assets/penalty/penalty_hero.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                const SizedBox(height: 8),
                // Header
                _buildHeader(statsAsync),
                const SizedBox(height: 16),
                // Stats row
                _buildStatsRow(statsAsync),
                const Spacer(flex: 1),
                // Goal area with zones
                _buildGoalWithZones(),
                const Spacer(flex: 2),
                // Error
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
                // Paid CTA when free shots exhausted
                _buildPaidCTA(statsAsync),
                const SizedBox(height: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<ShootoutStats>? statsAsync) {
    final freeShots = statsAsync?.valueOrNull?.freeShotsToday ?? 5;
    return Column(
      children: [
        Text(
          'shootout.title'.tr(),
          style: const TextStyle(
            fontFamily: 'Anton',
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'shootout.free_left_header'
              .tr(namedArgs: {'count': '$freeShots'}),
          style: BrandTypography.mono(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(AsyncValue<ShootoutStats>? statsAsync) {
    final stats = statsAsync?.valueOrNull;
    final totalShots = stats?.totalShotsLifetime ?? 0;
    final totalGoals = stats?.totalGoalsLifetime ?? 0;
    final accuracy =
        totalShots > 0 ? ((totalGoals / totalShots) * 100).round() : 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShootoutStatChip(
            label: 'shootout.stat_shots'.tr(), value: '$totalShots'),
        const SizedBox(width: 12),
        ShootoutStatChip(
            label: 'shootout.stat_goals'.tr(), value: '$totalGoals'),
        const SizedBox(width: 12),
        ShootoutStatChip(
            label: 'shootout.stat_accuracy'.tr(), value: '$accuracy%'),
      ],
    );
  }

  Widget _buildGoalWithZones() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AspectRatio(
        aspectRatio: 16 / 11,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            // Stadium night gradient background
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.stadiumNavy,
                AppColors.stadiumGreen.withValues(alpha: 0.6),
                AppColors.stadiumDark,
              ],
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                // Pitch lines (perspective)
                Positioned.fill(
                  child: CustomPaint(painter: ShootoutPitchPerspectivePainter()),
                ),

                // Goal frame with subtle 3D perspective
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0008)
                        ..rotateX(-0.08),
                      child: Stack(
                        children: [
                          // Goal frame
                          Positioned.fill(
                            child: CustomPaint(
                              painter: ShootoutGoalFramePainter(),
                            ),
                          ),
                          // 3×3 zone grid
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: _buildZoneGrid(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Goalkeeper (animated, premium styled)
                Center(
                  child: AnimatedBuilder(
                    animation: _gkController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: _gkAnimation.value,
                        child: child,
                      );
                    },
                    child: const ShootoutGoalkeeper(),
                  ),
                ),

                // Ball — ballistic arc + spin + perspective shrink (the
                // ball flies AWAY from the camera into the goal, S108).
                if (_isShooting)
                  AnimatedBuilder(
                    animation: _ballController,
                    builder: (context, child) {
                      final t = _ballController.value;
                      return Align(
                        alignment: _ballAnimation.value,
                        child: Transform.rotate(
                          angle: t * 3 * math.pi,
                          child: Transform.scale(
                            scale: 1.0 - 0.38 * Curves.easeOut.transform(t),
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.3),
                            blurRadius: 12,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.sports_soccer,
                        size: 28,
                        color: AppColors.jetBlack,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildZoneGrid() {
    return Column(
      children: [
        Expanded(child: _buildZoneRow([1, 2, 3])),
        Expanded(child: _buildZoneRow([4, 5, 6])),
        Expanded(child: _buildZoneRow([7, 8, 9])),
      ],
    );
  }

  Widget _buildZoneRow(List<int> zones) {
    return Row(
      children: zones.map((zone) => Expanded(child: _buildZone(zone))).toList(),
    );
  }

  Widget _buildZone(int zone) {
    final isSelected = _selectedZone == zone;
    final isDisabled = _isShooting || _isLoading;

    return GestureDetector(
      onTap: isDisabled ? null : () => _shoot(zone),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.18),
            width: isSelected ? 2.5 : 0.8,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _buildPaidCTA(AsyncValue<ShootoutStats>? statsAsync) {
    final freeShots = statsAsync?.valueOrNull?.freeShotsToday ?? 5;
    if (freeShots > 0) return const SizedBox.shrink();

    final isAdFree = ref.watch(isAdFreeProvider);
    final shotsLeft = ref.watch(_shootoutAdShotsLeftProvider).valueOrNull ?? 0;
    // ▶ ad → free shot (B11): only once free shots are spent, non-Premium, capped.
    final showAdShot = !isAdFree && shotsLeft > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Column(
        children: [
          if (showAdShot) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_isShooting || _isLoading)
                    ? null
                    : () => _shootWithAd(5),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'ads.watch_for_free_shot'.tr(),
                  style: BrandTypography.display(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.warning, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'shootout.extra_cta'.tr(namedArgs: {'cost': '50'}),
                  style: BrandTypography.mono(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isShooting ? null : () => _shoot(5),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'shootout.shoot_cta'.tr(),
                      style: BrandTypography.display(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ─── Shootout painters ──────────────────────────────────────────────────

// 5 widgets/painters (StatChip, GoalFramePainter, PitchPerspectivePainter,
// Goalkeeper, _GoalkeeperPainter) previously inlined here extracted to
// features/missions/presentation/widgets/shootout_painters.dart in v18.0.17
// (pure cut, no behavioural change). Public classes now: ShootoutStatChip,
// ShootoutGoalFramePainter, ShootoutPitchPerspectivePainter, ShootoutGoalkeeper.

/// S108 — ballistic ball flight: quadratic bezier in Alignment space.
/// The ball rises above the straight line to the target (never above the
/// crossbar) then dips into the zone — replaces the flat linear tween
/// that read as "the ball slides on the floor".
class _BallisticAlignment extends Animatable<Alignment> {
  const _BallisticAlignment({required this.begin, required this.end});

  final Alignment begin;
  final Alignment end;

  @override
  Alignment transform(double t) {
    // Control point: lifted above the straight midpoint, clamped under
    // the crossbar region so top-corner shots don't fly over the goal.
    final cx = (begin.x + end.x) / 2;
    final cy = math.max((begin.y + end.y) / 2 - 0.35, -0.95);
    final mt = 1 - t;
    return Alignment(
      mt * mt * begin.x + 2 * mt * t * cx + t * t * end.x,
      mt * mt * begin.y + 2 * mt * t * cy + t * t * end.y,
    );
  }
}
