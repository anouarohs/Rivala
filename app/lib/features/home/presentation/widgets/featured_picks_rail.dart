import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/amplified_pick.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/shared/dopamine/tipster_level_badge.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Horizontal rail of currently-amplified picks targeting the viewer's
/// country (or unrestricted). Hidden when the list is empty so a quiet
/// day produces no "no picks" placeholder (LAW-28: render nothing rather
/// than fake content).
///
/// Tap → match detail (`/match/:id`). Telemetry: a `pick.amplification_tapped`
/// event fires; the server-side counter is incremented via a fire-and-
/// forget RPC so the dashboard knows what converted.
///
/// LAW-27 RTL: `EdgeInsetsDirectional` everywhere; minute counter forced
/// LTR.
/// LAW-30: avatar via `cached_network_image` with crest fallback.
/// LAW-31: no blocking animation; cards are static.
class FeaturedPicksRail extends ConsumerStatefulWidget {
  const FeaturedPicksRail({super.key, this.limit = 8});

  final int limit;

  @override
  ConsumerState<FeaturedPicksRail> createState() => _FeaturedPicksRailState();
}

class _FeaturedPicksRailState extends ConsumerState<FeaturedPicksRail> {
  final Set<String> _trackedImpressions = {};

  @override
  Widget build(BuildContext context) {
    final country = ref
        .watch(currentUserProfileProvider)
        .valueOrNull?['country_code'] as String?;
    final args = (countryCode: country, limit: widget.limit);
    final picksAsync = ref.watch(activeAmplifiedPicksProvider(args));

    return picksAsync.when(
      data: (picks) {
        if (picks.isEmpty) return const SizedBox.shrink();

        // S80.5: Enforce sponsored ratio cap (max 30% of visible rail).
        // If we have more amplified picks than the cap allows,
        // truncate to maintain trust (§7 brainstorm: 1:3 ratio).
        final maxSponsored = (widget.limit * 0.3).ceil();
        final displayPicks = picks.length > maxSponsored
            ? picks.sublist(0, maxSponsored)
            : picks;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                top: 16,
                bottom: 8,
              ),
              child: Text(
                'home.featured_picks.title'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 1.4,
                ),
              ),
            ),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                itemCount: displayPicks.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final pick = displayPicks[i];
                  return _FeaturedPickCard(
                    pick: pick,
                    onVisible: _trackImpression,
                    onTap: () => _onTap(pick),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(height: 0),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  void _trackImpression(String amplificationId) {
    if (_trackedImpressions.contains(amplificationId)) return;
    _trackedImpressions.add(amplificationId);
    // Fire-and-forget; never blocks the rail.
    ref
        .read(predictionRepositoryProvider)
        .trackAmplifiedPickImpression(amplificationId);
  }

  void _onTap(AmplifiedPick pick) {
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.pickAmplificationTapped,
      props: {
        'amplification_id': pick.amplificationId,
        'tipster_id': pick.tipsterId,
        'duration_hours': pick.durationHours,
      },
    );
    ref
        .read(predictionRepositoryProvider)
        .trackAmplifiedPickTap(pick.amplificationId);
    context.push('/match/${pick.matchId}');
  }
}

class _FeaturedPickCard extends StatelessWidget {
  const _FeaturedPickCard({
    required this.pick,
    required this.onVisible,
    required this.onTap,
  });

  final AmplifiedPick pick;
  final ValueChanged<String> onVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = pick.isHotTier ? AppColors.divElite : AppColors.primary;

    return VisibilityDetector(
      key: Key('amp_${pick.amplificationId}'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.5) onVisible(pick.amplificationId);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 240,
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.surface2.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _Avatar(url: pick.tipsterAvatarUrl, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pick.tipsterDisplayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'SpaceGrotesk',
                            ),
                          ),
                          Text(
                            'home.featured_picks.by_tipster'.tr(
                              namedArgs: {
                                'name': '@${pick.tipsterUsername}',
                              },
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 10,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (pick.isHotTier)
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.divElite.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.divElite.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          'predict.amplify.hot_pick_badge'.tr(),
                          style: const TextStyle(
                            color: AppColors.divElite,
                            fontWeight: FontWeight.w900,
                            fontSize: 8,
                            fontFamily: 'JetBrainsMono',
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${pick.matchHomeTeamName} · ${pick.matchAwayTeamName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (pick.tipsterLevel > 1)
                      TipsterLevelBadge(
                        xp: pick.tipsterXp,
                        serverLevel: pick.tipsterLevel,
                        compact: true,
                        showProgress: false,
                      ),
                    const Spacer(),
                    Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: Text(
                        'home.featured_picks.expires_in'.tr(
                          namedArgs: {
                            'minutes': '${pick.minutesRemaining}',
                          },
                        ),
                        style: TextStyle(
                          color: pick.isExpiringSoon ? AppColors.loss : accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.surface3,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child:
          const Icon(Icons.person, size: 16, color: AppColors.mutedForeground),
    );
    if (url == null || url!.isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback,
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}
