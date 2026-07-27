import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

final selectedAvatarIndexProvider = StateProvider<int>((ref) => 0);

class AvatarShowcaseScreen extends ConsumerWidget {
  const AvatarShowcaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(avatarRepositoryProvider);
    final avatars = repository.getAvailableAvatars();
    final selectedIndex = ref.watch(selectedAvatarIndexProvider);
    final current = avatars[selectedIndex];

    return ArenaScaffold(
      showBackButton: true,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Cinematic Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.8,
                  colors: [
                    current.auraColor.withValues(alpha: 0.1),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Showcase Area
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Pedestal & Avatar
              Stack(
                alignment: Alignment.center,
                children: [
                  // Aura Glow
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: current.auraColor.withValues(alpha: 0.15),
                          blurRadius: 80,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                      duration: 3.seconds, begin: const Offset(0.8, 0.8)),

                  // Luxury Pedestal
                  CustomPaint(
                    size: const Size(200, 100),
                    painter: _GloryPedestalPainter(color: current.auraColor),
                  ),

                  // The Avatar
                  Positioned(
                    bottom: 40,
                    child: Image.asset(
                      'assets/images/avatars/${current.id}.png',
                      height: 180,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, _, __) => Icon(
                          Icons.account_circle,
                          size: 180,
                          color: current.auraColor.withValues(alpha: 0.5)),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(
                            duration: 4.seconds,
                            begin: const Offset(0.95, 0.95))
                        .moveY(duration: 4.seconds, begin: -5, end: 5),
                  ),
                ],
              ),

              const SizedBox(height: 60),

              // Info Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Text(
                      current.rarity.toUpperCase(),
                      style: BrandTypography.mono(
                        color: current.auraColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    )
                        .animate(key: ValueKey(current.id))
                        .fadeIn()
                        .shimmer(duration: 2.seconds),
                    const SizedBox(height: 8),
                    Text(
                      current.name.toUpperCase(),
                      style: BrandTypography.display(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    )
                        .animate(key: ValueKey(current.id))
                        .fadeIn()
                        .slideY(begin: 0.2),
                    const SizedBox(height: 16),
                    Text(
                      current.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 13,
                          height: 1.5),
                    ).animate(key: ValueKey(current.id)).fadeIn(delay: 200.ms),
                  ],
                ),
              ),

              const SizedBox(height: 80),

              // Action Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: current.auraColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      current.auraColor.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: const Center(
                            child: Text('ÉQUIPER LE JUMEAU',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                    letterSpacing: 1)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms),
            ],
          ),

          // 3. Horizontal Selector Tray
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: avatars.length,
              itemBuilder: (context, index) {
                final avatar = avatars[index];
                final isSelected = selectedIndex == index;
                return GestureDetector(
                  onTap: () => ref
                      .read(selectedAvatarIndexProvider.notifier)
                      .state = index,
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? avatar.auraColor.withValues(alpha: 0.1)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isSelected
                              ? avatar.auraColor
                              : Colors.transparent,
                          width: 2),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/avatars/${avatar.id}.png',
                        width: 50,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, _, __) => Icon(
                            Icons.account_circle,
                            color:
                                isSelected ? avatar.auraColor : Colors.white24),
                      ),
                    ),
                  ),
                ).animate().scale(
                    begin: isSelected
                        ? const Offset(1.1, 1.1)
                        : const Offset(1, 1));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GloryPedestalPainter extends CustomPainter {
  const _GloryPedestalPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.2, 0);
    path.lineTo(size.width * 0.8, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    // Shadow for depth
    canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));

    // Main base
    canvas.drawPath(path, paint);

    // Top reflective edge
    canvas.drawLine(
      Offset(size.width * 0.2, 0),
      Offset(size.width * 0.8, 0),
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );

    // Decorative technical lines
    canvas.drawLine(
      Offset(size.width * 0.4, size.height * 0.5),
      Offset(size.width * 0.6, size.height * 0.5),
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
