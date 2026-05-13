import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:share_plus/share_plus.dart';

/// S76.7.1 — TipsterStatCard (9:16 shareable).
///
/// A 360×640 logical pixel card designed for sharing on WhatsApp/Instagram.
/// Uses RepaintBoundary → ui.Image → PNG bytes → Share.shareXFiles.
class TipsterStatCard extends ConsumerStatefulWidget {
  const TipsterStatCard({required this.profile, super.key});
  final TipsterProfile profile;

  @override
  ConsumerState<TipsterStatCard> createState() => _TipsterStatCardState();
}

class _TipsterStatCardState extends ConsumerState<TipsterStatCard> {
  final _repaintKey = GlobalKey();
  bool _isSharing = false;

  Future<void> _shareCard() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    try {
      // Capture the widget as an image
      final boundary = _repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();

      // Track analytics
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.tipsterStatCardShared,
        props: {'username': widget.profile.username},
      );

      // Share
      await Share.shareXFiles(
        [
          XFile.fromData(bytes, mimeType: 'image/png', name: 'rivala_stats.png')
        ],
        text:
            '@${widget.profile.username} · ${widget.profile.winRateDisplay} win rate · rivala.app',
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The card itself (capturable)
        RepaintBoundary(
          key: _repaintKey,
          child: _StatCardVisual(profile: widget.profile),
        ),
        const SizedBox(height: 16),
        // Share button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _isSharing ? null : _shareCard,
            icon: _isSharing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 18),
            label: const Text(
              'PARTAGER MES STATS',
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The visual card (9:16 aspect ratio, 360×640 logical pixels).
class _StatCardVisual extends StatelessWidget {
  const _StatCardVisual({required this.profile});
  final TipsterProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      height: 640,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Background pattern
            const Positioned.fill(
              child: FootballFieldPattern(
                color: AppColors.primary,
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  // TOP: Logo + URL
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'RIVALA',
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.primary.withValues(alpha: 0.8),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'rivala.app',
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // CENTRE: Avatar + Username + Division
                  RivalaAvatar(
                    size: 80,
                    avatarId: profile.avatarId,
                    division: profile.division ?? 'rookie',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '@${profile.username}',
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (profile.divisionLabel.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.divisionColor(profile.division)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.divisionColor(profile.division),
                        ),
                      ),
                      child: Text(
                        profile.divisionLabel.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.divisionColor(profile.division),
                        ),
                      ),
                    ),

                  const Spacer(flex: 2),

                  // STATS BLOCK: 3 columns
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface2.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatColumn(
                          value: profile.winRateDisplay,
                          label: 'WIN RATE',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                        _StatColumn(
                          value: profile.currentStreak > 0
                              ? '🔥${profile.currentStreak}'
                              : '—',
                          label: 'STREAK',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                        _StatColumn(
                          value: '${profile.totalPicks}',
                          label: 'PICKS',
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 1),

                  // QUOTE (if tipster has a pitch)
                  if (profile.pitch != null && profile.pitch!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '« ${profile.pitch} »',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),

                  const Spacer(flex: 2),

                  // BOTTOM: Season + watermark
                  Text(
                    'Saison 2025/26',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'RIVALA',
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.15),
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
