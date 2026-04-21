import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:visibility_detector/visibility_detector.dart';

class NativeAdCard extends StatefulWidget {
  const NativeAdCard({
    required this.adId,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.fallbackLabel,
    super.key,
    this.avatarUrl,
    this.badgeLabel = 'PARTNER',
    this.onTap,
    this.onImpression,
  });

  final String adId;
  final String title;
  final String description;
  final String ctaLabel;
  final String fallbackLabel;
  final String? avatarUrl;
  final String badgeLabel;
  final VoidCallback? onTap;
  final VoidCallback? onImpression;

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  bool _hasTrackedImpression = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('native_ad_${widget.adId}'),
      onVisibilityChanged: (info) {
        if (!_hasTrackedImpression && info.visibleFraction > 0.45) {
          _hasTrackedImpression = true;
          widget.onImpression?.call();
        }
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    _PartnerAvatar(
                      avatarUrl: widget.avatarUrl,
                      fallbackLabel: widget.fallbackLabel,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 12,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        widget.ctaLabel.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Text(
                    widget.badgeLabel,
                    style: TextStyle(
                      color: AppColors.mutedForeground.withValues(alpha: 0.7),
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Inter',
                      letterSpacing: 0.5,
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
}

class _PartnerAvatar extends StatelessWidget {
  const _PartnerAvatar({
    required this.avatarUrl,
    required this.fallbackLabel,
  });

  final String? avatarUrl;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) {
    final initial = fallbackLabel.isNotEmpty
        ? fallbackLabel.characters.first.toUpperCase()
        : 'R';

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null && avatarUrl!.trim().isNotEmpty
          ? CachedNetworkImage(
              imageUrl: avatarUrl!,
              fit: BoxFit.cover,
              memCacheWidth: 80,
              maxWidthDiskCache: 160,
              fadeInDuration: const Duration(milliseconds: 180),
              placeholder: (_, __) => const SizedBox.expand(),
              errorWidget: (_, __, ___) => Center(
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontFamily: 'JetBrainsMono',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontFamily: 'JetBrainsMono',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
    );
  }
}

