import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/features/missions/data/shootout_repository.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/core/providers/supabase_provider.dart';

class ShootoutScreen extends ConsumerStatefulWidget {
  const ShootoutScreen({super.key});

  @override
  ConsumerState<ShootoutScreen> createState() => _ShootoutScreenState();
}

class _ShootoutScreenState extends ConsumerState<ShootoutScreen> {
  Offset _ballOffset = Offset.zero;
  bool _isShooting = false;
  ShootoutResult? _lastResult;
  bool _isLoading = false;

  void _onSwipeEnd(DragEndDetails details, Size screenSize) {
    if (_isShooting || _isLoading) return;

    final velocity = details.velocity.pixelsPerSecond;
    if (velocity.dy >= 0) return; // Only up swipe

    // Determine target zone based on swipe direction (X and Y)
    // Simplified 9-zone logic
    int zone = 5; // Center
    final vx = velocity.dx;
    final vy = velocity.dy;

    if (vx < -500) {
      if (vy < -1500) zone = 1; // Top Left
      else if (vy > -800) zone = 7; // Bottom Left
      else zone = 4; // Mid Left
    } else if (vx > 500) {
      if (vy < -1500) zone = 3; // Top Right
      else if (vy > -800) zone = 9; // Bottom Right
      else zone = 6; // Mid Right
    } else {
      if (vy < -1500) zone = 2; // Top Center
      else if (vy > -800) zone = 8; // Bottom Center
      else zone = 5; // Mid Center
    }

    _playShootout(zone);
  }

  Future<void> _playShootout(int zone) async {
    setState(() {
      _isLoading = true;
      _isShooting = true;
    });

    try {
      final result = await ref.read(shootoutRepositoryProvider).kick(zone);
      setState(() {
        _lastResult = result;
      });

      // Animation delay to sync with ball flight
      await Future.delayed(800.ms);
      
      if (mounted) {
        if (result.coinsWon > 0) {
          FloatingRewardOverlay.show(
            context,
            amount: result.coinsWon,
            type: RewardType.coins,
          );
        }
        _showResultOverlay(result);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() {
        _isLoading = false;
        _isShooting = false;
        _ballOffset = Offset.zero;
      });
      // Refresh stats
      final user = ref.read(currentUserProvider);
      if (user != null) ref.invalidate(shootoutStatsProvider(user.id));
    }
  }

  void _showResultOverlay(ShootoutResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result.outcome == 'goal' ? 'shootout.goal'.tr() : 'shootout.save'.tr(),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: result.outcome == 'goal' ? AppColors.primary : AppColors.loss,
                fontFamily: 'SpaceGrotesk',
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut).shimmer(),
            const SizedBox(height: 20),
            if (result.coinsWon > 0)
              Text(
                'reward.coins_earned'.tr(namedArgs: {'amount': result.coinsWon.toString()}),
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 24,
                  color: AppColors.warning,
                  fontWeight: FontWeight.w900,
                ),
              ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
              child: const Text('CONTINUER', style: TextStyle(color: AppColors.background, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final statsAsync = user != null ? ref.watch(shootoutStatsProvider(user.id)) : null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Stadium Background (Blur HD)
          Positioned.fill(
            child: Image.asset(
              'assets/images/home_hero.png',
              fit: BoxFit.cover,
            ).animate().blur(begin: const Offset(0, 0), end: const Offset(5, 5), duration: 1.seconds),
          ),
          
          Container(color: Colors.black45),

          // 2. The Goal (High-Def Frame)
          _buildGoalArea(),

          // 3. Goalkeeper (Animated)
          _buildGoalkeeper(),

          // 4. The Ball (Interactive)
          if (!_isShooting) _buildBallInteractive(),
          if (_isShooting) _buildBallAnimated(),

          // 5. HUD (Stats & Coins)
          _buildHUD(statsAsync),

          // Back Button
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalArea() {
    return Positioned(
      top: 150,
      left: 20,
      right: 20,
      height: 250,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white70, width: 4),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(8),
          ),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 40, spreadRadius: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalkeeper() {
    // Determine GK animation based on _lastResult
    return Positioned(
      top: 250,
      left: 0,
      right: 0,
      child: Center(
        child: const RivalaAvatar(size: 80, division: 'icon')
            .animate(target: _isShooting ? 1 : 0)
            .moveY(end: -50, duration: 300.ms, curve: Curves.easeOut)
            .slideX(
              begin: 0,
              end: _getGkSlideX(),
              duration: 500.ms,
              curve: Curves.easeOutExpo,
            ),
      ),
    );
  }

  double _getGkSlideX() {
    if (_lastResult == null) return 0;
    // Map zones 1-9 to X offsets (-1 to 1)
    final zone = _lastResult!.gkZone;
    if ([1, 4, 7].contains(zone)) return -1.2;
    if ([3, 6, 9].contains(zone)) return 1.2;
    return 0;
  }

  Widget _buildBallInteractive() {
    return Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onVerticalDragEnd: (details) => _onSwipeEnd(details, MediaQuery.of(context).size),
          child: Hero(
            tag: 'football',
            child: Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: const Icon(Icons.sports_soccer, size: 50, color: Colors.black),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
        ),
      ),
    );
  }

  Widget _buildBallAnimated() {
    return Positioned(
      bottom: 80,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: 70,
          height: 70,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.sports_soccer, size: 50, color: Colors.black),
        )
            .animate()
            .moveY(end: -400, duration: 800.ms, curve: Curves.easeOut)
            .scale(end: const Offset(0.4, 0.4), duration: 800.ms)
            .rotate(end: 5, duration: 800.ms),
      ),
    );
  }

  Widget _buildHUD(AsyncValue<ShootoutStats>? statsAsync) {
    return Positioned(
      top: 100,
      left: 0,
      right: 0,
      child: Column(
        children: [
          const Text(
            'TIR AU BUT UHD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2,
            ),
          ),
          statsAsync?.when(
            data: (stats) => Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.5)),
              ),
              child: Text(
                'TIRS GRATUITS : ${stats.freeShotsToday}/5',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            loading: () => const Text('Chargement...', style: TextStyle(color: Colors.white70)),
            error: (_, __) => const SizedBox.shrink(),
          ) ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}
