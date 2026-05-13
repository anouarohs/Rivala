import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

/// S74.7bis Pass A — Featured Match Hero Card (Derby Card).
///
/// Selection logic:
///   1. First match with status='live'
///   2. Else: first match with is_derby=true and kickoff within 24h
///   3. Else: SizedBox.shrink() (LAW-28)
class FeaturedMatchHeroCard extends ConsumerWidget {
  const FeaturedMatchHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveAsync = ref.watch(liveMatchesProvider);
    final upcomingAsync = ref.watch(upcomingMatchesProvider);

    // Selection logic
    RivalaMatch? featured;

    // 1. First live match
    final liveMatches = liveAsync.valueOrNull ?? [];
    if (liveMatches.isNotEmpty) {
      featured = liveMatches.first;
    }

    // 2. First derby within 24h
    if (featured == null) {
      final upcoming = upcomingAsync.valueOrNull ?? [];
      final now = DateTime.now();
      featured = upcoming.cast<RivalaMatch?>().firstWhere(
            (m) => m!.isDerby && m.kickoffAt.difference(now).inHours < 24,
            orElse: () => null,
          );
      // 3. Fallback: first upcoming match
      featured ??= upcoming.isNotEmpty ? upcoming.first : null;
    }

    // LAW-28: CTA works or is hidden
    if (featured == null) return const SizedBox.shrink();

    return _HeroCardContent(match: featured);
  }
}

class _HeroCardContent extends ConsumerWidget {
  const _HeroCardContent({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardHeight = screenWidth > 390 ? 220.0 : 200.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () {
          ref.read(analyticsServiceProvider).track(
            'home.hero_card_tapped',
            props: {
              'match_id': match.id,
              'type': match.isLive ? 'live' : 'derby',
            },
          );
          context.push('/match/${match.id}');
        },
        child: ArenaCard(
          level: ArenaCardLevel.heavy,
          child: SizedBox(
            height: cardHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                children: [
                  // League badge
                  _LeagueBadge(match: match),
                  const Spacer(),
                  // Teams + Score/Countdown
                  Row(
                    children: [
                      // Home team
                      Expanded(
                          child: _TeamColumn(
                        name: match.homeTeamName,
                        logo: match.homeTeamLogo,
                      )),
                      // Center: score or countdown
                      Expanded(child: _CenterDisplay(match: match)),
                      // Away team
                      Expanded(
                          child: _TeamColumn(
                        name: match.awayTeamName,
                        logo: match.awayTeamLogo,
                      )),
                    ],
                  ),
                  const Spacer(),
                  // CTA
                  _HeroCTA(match: match),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LeagueBadge extends StatelessWidget {
  const _LeagueBadge({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        match.leagueName,
        style: const TextStyle(
          fontFamily: 'JetBrainsMono',
          fontSize: 11,
          color: AppColors.mutedForeground,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.name, this.logo});
  final String name;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (logo != null && logo!.isNotEmpty)
          CachedNetworkImage(
            imageUrl: logo!,
            width: 48,
            height: 48,
            errorWidget: (_, __, ___) => _fallbackAvatar(),
          )
        else
          _fallbackAvatar(),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _fallbackAvatar() {
    return CircleAvatar(
      radius: 24,
      backgroundColor: AppColors.surface2,
      child: Text(
        name.isNotEmpty ? name[0] : '?',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}

class _CenterDisplay extends StatefulWidget {
  const _CenterDisplay({required this.match});
  final RivalaMatch match;

  @override
  State<_CenterDisplay> createState() => _CenterDisplayState();
}

class _CenterDisplayState extends State<_CenterDisplay> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    if (!widget.match.isLive) {
      _updateRemaining();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) _updateRemaining();
      });
    }
  }

  void _updateRemaining() {
    setState(() {
      _remaining = widget.match.kickoffAt.difference(DateTime.now());
      if (_remaining.isNegative) _remaining = Duration.zero;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.match.isLive) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Live dot
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.loss,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                widget.match.minute != null
                    ? "${widget.match.minute}'"
                    : 'LIVE',
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 11,
                  color: AppColors.loss,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Score
          Text(
            '${widget.match.homeScore ?? 0} - ${widget.match.awayScore ?? 0}',
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.bold,
              fontSize: 36,
              color: Colors.white,
            ),
          ),
        ],
      );
    }

    // Countdown
    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hours > 0
              ? '${hours}h ${minutes}m'
              : '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'home.hero_upcoming'.tr(),
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            color: AppColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _HeroCTA extends StatelessWidget {
  const _HeroCTA({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    if (match.isLive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.loss.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.loss, width: 1),
        ),
        child: Text(
          'home.hero_live'.tr(),
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.loss,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'home.hero_lock_cta'.tr(),
        style: const TextStyle(
          fontFamily: 'SpaceGrotesk',
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.background,
        ),
      ),
    );
  }
}
