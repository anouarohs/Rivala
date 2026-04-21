import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';
import 'package:rivala/features/stands/presentation/widgets/social_links_bottom_sheet.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:visibility_detector/visibility_detector.dart';

class StandHeroBanner extends ConsumerStatefulWidget {
  const StandHeroBanner({super.key});

  @override
  ConsumerState<StandHeroBanner> createState() => _StandHeroBannerState();
}

class _StandHeroBannerState extends ConsumerState<StandHeroBanner> {
  bool _hasTrackedImpression = false;

  @override
  Widget build(BuildContext context) {
    final asyncStands = ref.watch(activeStandsProvider('homepage_hero'));

    return asyncStands.when(
      data: (stands) {
        if (stands.isEmpty) return const SizedBox.shrink();
        final stand = stands.first; // Pick first available for hero

        return VisibilityDetector(
          key: Key('stand_${stand.id}'),
          onVisibilityChanged: (info) {
            if (info.visibleFraction > 0.5 && !_hasTrackedImpression) {
              _hasTrackedImpression = true;
              ref
                  .read(standsRepositoryProvider)
                  .trackImpression(stand.id, source: 'homepage_hero');
            }
          },
          child: GestureDetector(
            onTap: () => _handleTap(context, stand),
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(2), // Prestige border
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [AppColors.divElite, AppColors.warning],
                ),
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  color: _parseColor(stand.bgColor),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.warning.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Text(
                              'SPONSORED',
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            stand.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stand.headline,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _CtaButton(label: stand.ctaText),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _StandAvatar(
                      url: stand.tipsterAvatar,
                      name: stand.tipsterName,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox(height: 160),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _handleTap(BuildContext context, Stand stand) {
    showStandLinksSheet(context, ref, stand);
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } on Object {
      return AppColors.surface3;
    }
  }
}

class _CtaButton extends StatelessWidget {
  const _CtaButton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StandAvatar extends StatelessWidget {
  const _StandAvatar({required this.url, required this.name});
  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
        image: url != null
            ? DecorationImage(
                image: CachedNetworkImageProvider(
                  url!,
                  maxWidth: 160,
                ),
                fit: BoxFit.cover,
              )
            : null,
        color: AppColors.surface3,
      ),
      alignment: Alignment.center,
      child: url == null
          ? Text(
              name[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}

class StandChatPin extends ConsumerWidget {
  const StandChatPin({required this.zone, super.key});
  final String zone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStands = ref.watch(activeStandsProvider(zone));

    return asyncStands.when(
      data: (stands) {
        if (stands.isEmpty) return const SizedBox.shrink();
        final stand = stands.first;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            border: const Border(
              bottom: BorderSide(color: AppColors.primary, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.push_pin, color: AppColors.primary, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stand.headline,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => showStandLinksSheet(context, ref, stand),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  stand.ctaText.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class StandFeedCard extends StatefulWidget {
  const StandFeedCard({
    required this.stand,
    required this.onTap,
    this.onImpression,
    super.key,
  });

  final Stand stand;
  final VoidCallback onTap;
  final VoidCallback? onImpression;

  @override
  State<StandFeedCard> createState() => _StandFeedCardState();
}

class _StandFeedCardState extends State<StandFeedCard> {
  bool _hasTrackedImpression = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('stand_feed_${widget.stand.id}'),
      onVisibilityChanged: (info) {
        if (!_hasTrackedImpression && info.visibleFraction > 0.45) {
          _hasTrackedImpression = true;
          widget.onImpression?.call();
        }
      },
      child: ArenaCard(
        padding: const EdgeInsets.all(18),
        borderRadius: 20,
        borderColor: AppColors.divElite.withValues(alpha: 0.45),
        glowColor: AppColors.divElite.withValues(alpha: 0.12),
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.38),
                    ),
                  ),
                  child: const Text(
                    'SPONSORED',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'JetBrainsMono',
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  widget.stand.tipsterName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StandAvatar(
                  url: widget.stand.tipsterAvatar,
                  name: widget.stand.tipsterName,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.stand.title.isNotEmpty
                            ? widget.stand.title
                            : widget.stand.tipsterName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'SpaceGrotesk',
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.stand.headline,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 12,
                          fontFamily: 'Inter',
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomLeft,
              child: _CtaButton(label: widget.stand.ctaText),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showStandLinksSheet(
  BuildContext context,
  WidgetRef ref,
  Stand stand,
) async {
  final tipster = await ref.read(tipsterRepositoryProvider).getTipsterProfile(
        stand.tipsterId,
      );

  if (!context.mounted || tipster == null) {
    await ref.read(standsRepositoryProvider).trackClick(
          stand.id,
        );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => SocialLinksBottomSheet(
      tipster: tipster,
      showSponsoredFootnote: true,
      onDestinationTap: (destinationType) async {
        await ref.read(standsRepositoryProvider).trackClick(
              stand.id,
              destinationType: destinationType,
            );
      },
    ),
  );
}

