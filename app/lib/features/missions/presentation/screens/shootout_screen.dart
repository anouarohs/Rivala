import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/missions/data/shootout_exception.dart';
import 'package:rivala/features/missions/data/shootout_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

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
  ShootoutResult? _lastResult;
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
    _ballAnimation = AlignmentTween(
      begin: const Alignment(0, 1),
      end: Alignment.center,
    ).animate(CurvedAnimation(
      parent: _ballController,
      curve: Curves.easeIn,
    ));
  }

  @override
  void dispose() {
    _gkController.dispose();
    _ballController.dispose();
    super.dispose();
  }

  Future<void> _shoot(int zone) async {
    if (_isShooting || _isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
      _isShooting = true;
      _selectedZone = zone;
      _error = null;
      _lastResult = null;
    });

    // Track shot
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.missionShootoutKicked,
      props: {'target_zone': zone},
    );

    try {
      final result = await ref.read(shootoutRepositoryProvider).kick(zone);
      if (!mounted) return;

      setState(() {
        _lastResult = result;
        _isLoading = false;
      });

      // Animate ball to target zone
      _ballAnimation = AlignmentTween(
        begin: const Alignment(0, 1),
        end: _zoneToAlignment(zone),
      ).animate(CurvedAnimation(
        parent: _ballController,
        curve: Curves.easeIn,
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
      'goal' => 'BUT ! +${result.coinsWon} coins',
      'save' => 'ARRET !',
      'miss' => 'POTEAU !',
      _ => '',
    };
    final outcomeColor = switch (result.outcome) {
      'goal' => AppColors.profit,
      'save' => AppColors.loss,
      _ => AppColors.warning,
    };

    showModalBottomSheet(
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
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: outcomeColor,
              ),
            ),
            const SizedBox(height: 16),
            if (result.remainingFree > 0)
              Text(
                'Tirs restants : ${result.remainingFree}/5',
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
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
                  result.remainingFree > 0 ? 'TIRER ENCORE' : 'VOIR MES STATS',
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
      _lastResult = null;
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
        child: Column(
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
                  style: const TextStyle(
                    color: AppColors.loss,
                    fontSize: 13,
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
              ),
            // Paid CTA when free shots exhausted
            _buildPaidCTA(statsAsync),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<ShootoutStats>? statsAsync) {
    final freeShots = statsAsync?.valueOrNull?.freeShotsToday ?? 5;
    return Column(
      children: [
        const Text(
          'PENALTY SHOOTOUT',
          style: TextStyle(
            fontFamily: 'Anton',
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$freeShots tirs gratuits restants',
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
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
        _StatChip(label: 'Tirs', value: '$totalShots'),
        const SizedBox(width: 12),
        _StatChip(label: 'Buts', value: '$totalGoals'),
        const SizedBox(width: 12),
        _StatChip(label: 'Précision', value: '$accuracy%'),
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
                  child: CustomPaint(painter: _PitchPerspectivePainter()),
                ),

                // Goal frame with subtle 3D perspective
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                              painter: _GoalFramePainter(),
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
                    child: const _Goalkeeper(),
                  ),
                ),

                // Ball (animated)
                if (_isShooting)
                  AnimatedBuilder(
                    animation: _ballController,
                    builder: (context, child) {
                      return Align(
                        alignment: _ballAnimation.value,
                        child: child,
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Container(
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
            const Text(
              'TIR SUPPLÉMENTAIRE — 50 coins',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _isShooting ? null : () => _shoot(5),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'TIRER',
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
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
    );
  }
}

// ─── Stat Chip ───────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 10,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Goal Frame Painter (premium chrome posts) ──────────────────────────────

class _GoalFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Goal posts — chrome gradient
    final postPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.foreground, // jersey gradient — closest to white
          AppColors.secondaryForeground,
          AppColors.foreground,
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw 3 posts (left vertical + top horizontal + right vertical)
    final goalPath = Path()
      ..moveTo(2, size.height)
      ..lineTo(2, 4)
      ..lineTo(size.width - 2, 4)
      ..lineTo(size.width - 2, size.height);
    canvas.drawPath(goalPath, postPaint);

    // Net pattern (diagonal hatching for depth)
    final netPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;

    // Diagonal lines for depth
    const spacing = 14.0;
    for (double x = 0; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
          Offset(x, 0), Offset(x - size.height, size.height), netPaint);
    }
    for (double x = 0; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
          Offset(x - size.height, 0), Offset(x, size.height), netPaint);
    }

    // Subtle inner glow
    final innerGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(
      Rect.fromLTWH(2, 4, size.width - 4, size.height - 6),
      innerGlowPaint,
    );

    // Top crossbar shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(
      const Offset(4, 8),
      Offset(size.width - 4, 8),
      shadowPaint..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Pitch Perspective Painter (stadium ground feel) ─────────────────────────

class _PitchPerspectivePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Penalty box converging lines (perspective vanishing point top-center)
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Vanishing point at top-center
    final vp = Offset(size.width / 2, size.height * 0.15);

    // Bottom corners (closer to viewer)
    final blCorner = Offset(0, size.height);
    final brCorner = Offset(size.width, size.height);

    canvas.drawLine(blCorner, vp, linePaint);
    canvas.drawLine(brCorner, vp, linePaint);

    // Penalty spot (white circle on the ground)
    final spotPaint = Paint()..color = Colors.white.withValues(alpha: 0.4);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.85),
      4,
      spotPaint,
    );

    // Grass texture (subtle horizontal lines)
    final grassPaint = Paint()
      ..color = AppColors.pitchGrass.withValues(alpha: 0.15)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    for (double y = size.height * 0.55; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        grassPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Premium Goalkeeper widget ───────────────────────────────────────────────

class _Goalkeeper extends StatelessWidget {
  const _Goalkeeper();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 76,
      child: CustomPaint(painter: _GoalkeeperPainter()),
    );
  }
}

class _GoalkeeperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Body (jersey) — neon teal gradient, premium look
    final jerseyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.jerseyTealHi,
          AppColors.jerseyTealMid,
          AppColors.jerseyTealLo,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Body torso (rounded rect)
    final torsoPath = Path()
      ..addRRect(RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.18, h * 0.32, w * 0.64, h * 0.45),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ));
    canvas.drawPath(torsoPath, jerseyPaint);

    // Arms (extended sideways for ready-to-dive pose)
    final armPaint = Paint()
      ..color = AppColors.jerseyTealMid
      ..strokeWidth = w * 0.18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.18, h * 0.42),
      Offset(0, h * 0.55),
      armPaint,
    );
    canvas.drawLine(
      Offset(w * 0.82, h * 0.42),
      Offset(w, h * 0.55),
      armPaint,
    );

    // Head (skin tone)
    final headPaint = Paint()..color = AppColors.skinTone;
    canvas.drawCircle(Offset(w / 2, h * 0.18), w * 0.20, headPaint);

    // Hair (dark)
    final hairPaint = Paint()..color = AppColors.hairBlack;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w / 2, h * 0.18), radius: w * 0.20),
      3.14,
      3.14,
      true,
      hairPaint,
    );

    // Legs (shorts + skin)
    final shortsPaint = Paint()..color = AppColors.jetBlack;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.74, w * 0.56, h * 0.10),
      shortsPaint,
    );

    // Lower legs
    final legPaint = Paint()
      ..color = AppColors.skinTone
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.36, h * 0.84),
      Offset(w * 0.36, h * 0.96),
      legPaint,
    );
    canvas.drawLine(
      Offset(w * 0.64, h * 0.84),
      Offset(w * 0.64, h * 0.96),
      legPaint,
    );

    // Gloves (large, brand color)
    final glovePaint = Paint()..color = AppColors.goldMid;
    canvas.drawCircle(Offset(0, h * 0.55), w * 0.15, glovePaint);
    canvas.drawCircle(Offset(w, h * 0.55), w * 0.15, glovePaint);

    // Jersey number "1" (centered on torso)
    final tp = TextPainter(
      text: const TextSpan(
        text: '1',
        style: TextStyle(
          color: AppColors.jetBlack,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontFamily: 'Anton',
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, h * 0.48));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
