import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/match_hotspot.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_map_widget.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class GlobalActivityScreen extends ConsumerWidget {
  const GlobalActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotspots = <MatchHotspot>[
      const MatchHotspot(
          matchId: '1',
          cityName: 'PARIS',
          relativePosition: Offset(0.49, 0.35),
          heatLevel: 0.9,
          isLive: true),
      const MatchHotspot(
          matchId: '2',
          cityName: 'MADRID',
          relativePosition: Offset(0.47, 0.38),
          heatLevel: 0.7,
          isLive: true),
      const MatchHotspot(
          matchId: '3',
          cityName: 'RIYADH',
          relativePosition: Offset(0.55, 0.48),
          heatLevel: 0.95,
          isLive: true),
      const MatchHotspot(
          matchId: '4',
          cityName: 'LONDON',
          relativePosition: Offset(0.48, 0.32),
          heatLevel: 0.6),
      const MatchHotspot(
          matchId: '5',
          cityName: 'ALGIERS',
          relativePosition: Offset(0.48, 0.45),
          heatLevel: 0.8,
          isLive: true),
    ];

    return ArenaScaffold(
      showBackButton: true,
      body: Stack(
        children: [
          // 1. Immersive Map Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 450,
            child: ArenaMapWidget(
              height: 450,
              hotspots: hotspots,
              onHotspotTap: (hs) {
                // Navigate to match
              },
            ),
          ),

          // 2. Monitoring Data Overlay
          CustomScrollView(
            slivers: [
              const SliverPadding(padding: EdgeInsets.only(top: 400)),
              SliverToBoxAdapter(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.background.withValues(alpha: 0.9),
                        AppColors.background
                      ],
                      stops: const [0, 0.1, 0.2],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'LIVE HOTSPOTS'.toUpperCase(),
                            style: BrandTypography.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                              letterSpacing: 2,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.loss.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4)),
                            child: const Text('LIVE SCAN',
                                style: TextStyle(
                                    color: AppColors.loss,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900)),
                          )
                              .animate(onPlay: (c) => c.repeat())
                              .shimmer(duration: 2.seconds),
                        ],
                      ),
                      const SizedBox(height: 24),
                      ...hotspots.map((hs) => _HotspotListItem(hotspot: hs)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 3. Floating HUD Title
          Positioned(
            top: 60,
            left: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ARENA MONITORING STATION',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1),
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2),
                Text(
                  'SECTOR : GLOBAL / ALL_MATCHES'.toUpperCase(),
                  style: BrandTypography.mono(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 2,
                  ),
                ).animate().fadeIn(delay: 600.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HotspotListItem extends StatelessWidget {
  const _HotspotListItem({required this.hotspot});
  final MatchHotspot hotspot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ArenaCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            _ActivityIndicator(heat: hotspot.heatLevel),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hotspot.cityName,
                    style: BrandTypography.display(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1,
                    )),
                Text(
                  'MATCH_ID_${hotspot.matchId} / HEAT_${(hotspot.heatLevel * 100).toInt()}%'
                      .toUpperCase(),
                  style: BrandTypography.mono(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.radar_rounded, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2);
  }
}

class _ActivityIndicator extends StatelessWidget {
  const _ActivityIndicator({required this.heat});
  final double heat;

  @override
  Widget build(BuildContext context) {
    final color = heat > 0.8 ? AppColors.primary : AppColors.accent;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
                width: 4,
                height: 4,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.3))),
            )
                .animate(onPlay: (c) => c.repeat())
                .scale(duration: 2.seconds, end: const Offset(1.5, 1.5))
                .fadeOut(),
          ],
        ),
      ),
    );
  }
}
