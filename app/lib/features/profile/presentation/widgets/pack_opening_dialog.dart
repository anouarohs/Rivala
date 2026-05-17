import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class PackOpeningDialog extends ConsumerStatefulWidget {
  const PackOpeningDialog({required this.pack, super.key});
  final BoosterPack pack;

  @override
  ConsumerState<PackOpeningDialog> createState() => _PackOpeningDialogState();
}

class _PackOpeningDialogState extends ConsumerState<PackOpeningDialog>
    with TickerProviderStateMixin {
  bool _isOpened = false;
  // ignore: use_late_for_private_fields_and_variables
  AvatarMetadata? _revealedAvatar;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: 100.ms);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _handleOpen() async {
    if (_isOpened) return;

    // Phase 1: Vibration
    await HapticFeedback.vibrate();
    unawaited(_shakeController.repeat(reverse: true));
    await Future<void>.delayed(1500.ms);
    _shakeController.stop();

    // Phase 2: Opening Logic
    final userId = ref.read(supabaseClientProvider).auth.currentUser!.id;
    final result = await ref.read(avatarRepositoryProvider).openPack(
          userId: userId,
          packId: widget.pack.id,
          price: widget.pack.price,
        );

    // Phase 3: Explosion
    await HapticFeedback.heavyImpact();
    setState(() {
      _revealedAvatar = result;
      _isOpened = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!_isOpened) ...[
              // The Vibrating Pack
              GestureDetector(
                onTap: _handleOpen,
                child: AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final offset = _shakeController.value * 5;
                    return Transform.translate(
                      offset: Offset(offset, 0),
                      child: child,
                    );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glow Pulse
                      Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 100,
                                spreadRadius: 20),
                          ],
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                          duration: 800.ms, begin: const Offset(0.8, 0.8)),

                      const Icon(Icons.inventory_2,
                              size: 160, color: Colors.white)
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .shimmer(duration: 2.seconds),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Text(
                'TOUCH TO OPEN',
                style: BrandTypography.display(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  fontSize: 14,
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .fadeIn(duration: 1.seconds),
            ] else ...[
              // The Revealed Item
              _ItemRevealSequence(avatar: _revealedAvatar!),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1))),
                ),
                child: const Text('JOIN THE ARENA',
                    style: TextStyle(
                        fontWeight: FontWeight.w900, letterSpacing: 1)),
              ).animate().fadeIn(delay: 2.seconds),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemRevealSequence extends StatelessWidget {
  const _ItemRevealSequence({required this.avatar});
  final AvatarMetadata avatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Card Reveal
        Stack(
          alignment: Alignment.center,
          children: [
            // Circular Aura Boom
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: avatar.auraColor.withValues(alpha: 0.3),
                      blurRadius: 150,
                      spreadRadius: 30),
                ],
              ),
            ).animate().scale(
                duration: 600.ms,
                curve: Curves.easeOutBack,
                begin: Offset.zero),

            // The Avatar Card
            Container(
              width: 200,
              height: 280,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: avatar.auraColor.withValues(alpha: 0.5), width: 2),
                boxShadow: [
                  BoxShadow(
                      color: avatar.auraColor.withValues(alpha: 0.1),
                      blurRadius: 20)
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle,
                          size: 100, color: Colors.white24)
                      .animate()
                      .fadeIn(delay: 500.ms)
                      .scale(begin: const Offset(0.5, 0.5)),
                  const SizedBox(height: 20),
                  Text(
                    avatar.rarity.toUpperCase(),
                    style: BrandTypography.mono(
                      color: avatar.auraColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ).animate().fadeIn(delay: 800.ms),
                  const SizedBox(height: 8),
                  Text(
                    avatar.name.toUpperCase(),
                    style: BrandTypography.display(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ).animate().fadeIn(delay: 1.seconds),
                ],
              ),
            )
                .animate()
                .scale(
                    duration: 800.ms,
                    curve: Curves.elasticOut,
                    begin: const Offset(0.5, 0.5))
                .rotate(begin: 0.1, end: 0),
          ],
        ),
      ],
    );
  }
}
