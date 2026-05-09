import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_picks_split.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/predict/data/match_picks_split_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// PredictionVizRail — three-bar community split (Home / Draw / Away)
/// with a "MY PICK" overlay pill above the matching bar when the
/// viewer has already locked in. Drives social proof + contrarian
/// dopamine ("you picked the underdog — 18 % of the community
/// agrees").
///
/// Three states:
///   1. Loading  → ShimmerCard 140 dp
///   2. Empty    → "Be the first to pick" pill (zero community data)
///   3. Loaded   → 3-bar histogram with my-pick highlight
///
/// LAW-31: bar grow animation 600ms ease-out, non-blocking. LAW-33:
/// `match.pick_viz_seen` once per mount when the loaded state appears.
/// iOS+Android: Material primitives, EdgeInsetsDirectional for AR-RTL.
class PredictionVizRail extends ConsumerStatefulWidget {
  const PredictionVizRail({required this.match, super.key});

  final RivalaMatch match;

  @override
  ConsumerState<PredictionVizRail> createState() =>
      _PredictionVizRailState();
}

class _PredictionVizRailState extends ConsumerState<PredictionVizRail> {
  bool _viewedTracked = false;

  @override
  Widget build(BuildContext context) {
    final splitAsync = ref.watch(matchPicksSplitProvider(widget.match.id));

    return splitAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ShimmerCard(
          height: 140,
          borderRadius: 18,
          margin: EdgeInsets.zero,
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (split) {
        if (split == null) return const SizedBox.shrink();

        if (!_viewedTracked) {
          _viewedTracked = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.matchPickVizSeen,
              props: {
                'match_id': widget.match.id,
                'total_picks': split.totalPicks,
                'has_viewer_pick': split.viewerSide != null,
                'is_contrarian': split.viewerIsContrarian,
              },
            );
          });
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ArenaCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            borderRadius: 18,
            child: split.hasCommunityData
                ? _LoadedRail(match: widget.match, split: split)
                : const _EmptyRail(),
          ),
        ).animate().fadeIn(duration: 320.ms);
      },
    );
  }
}

class _EmptyRail extends StatelessWidget {
  const _EmptyRail();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.poll_rounded,
            color: AppColors.primary,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'match.pickviz.empty_title'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontFamily: 'SpaceGrotesk',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'match.pickviz.empty_subtitle'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontFamily: 'JetBrainsMono',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadedRail extends StatelessWidget {
  const _LoadedRail({required this.match, required this.split});

  final RivalaMatch match;
  final MatchPicksSplit split;

  @override
  Widget build(BuildContext context) {
    final homeName = context.getLocalizedHomeTeamName(match);
    final awayName = context.getLocalizedAwayTeamName(match);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Header(split: split),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _Bar(
                side: PickSide.home,
                label: _twoLetters(homeName),
                pct: split.homePct,
                isMine: split.viewerSide == PickSide.home,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Bar(
                side: PickSide.draw,
                label: 'X',
                pct: split.drawPct,
                isMine: split.viewerSide == PickSide.draw,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Bar(
                side: PickSide.away,
                label: _twoLetters(awayName),
                pct: split.awayPct,
                isMine: split.viewerSide == PickSide.away,
              ),
            ),
          ],
        ),
        if (split.viewerSide != null) ...[
          const SizedBox(height: 10),
          _ViewerHint(split: split),
        ],
      ],
    );
  }

  /// Take the first 2 chars of each whitespace-separated token,
  /// uppercased — gives clean labels like "MA" for Morocco, "PSG"
  /// for Paris Saint-Germain (capped at 3 chars).
  String _twoLetters(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '—';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length == 1) {
      return words.first.length <= 3
          ? words.first.toUpperCase()
          : words.first.substring(0, 3).toUpperCase();
    }
    final letters = words.take(3).map((w) => w[0]).join();
    return letters.toUpperCase();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.split});

  final MatchPicksSplit split;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.poll_rounded,
          color: AppColors.primary,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'match.pickviz.title'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            'match.pickviz.total_picks'.tr(
              namedArgs: {'count': '${split.totalPicks}'},
            ),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'JetBrainsMono',
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.side,
    required this.label,
    required this.pct,
    required this.isMine,
  });

  final PickSide side;
  final String label;
  final double pct;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    // Bar height grows from 6 dp (0 %) to 80 dp (100 %).
    const barMax = 80.0;
    const barMin = 6.0;
    final clamped = pct.clamp(0.0, 100.0);
    final height = barMin + (barMax - barMin) * (clamped / 100.0);

    final color = _colorFor(side, isMine);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isMine)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              'match.pickviz.my_pick'.tr().toUpperCase(),
              style: const TextStyle(
                color: Colors.black,
                fontFamily: 'SpaceGrotesk',
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        Text(
          '${pct.toStringAsFixed(0)}%',
          style: TextStyle(
            color: isMine ? AppColors.warning : color,
            fontFamily: 'JetBrainsMono',
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isMine ? 0.45 : 0.22),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withValues(alpha: isMine ? 0.95 : 0.5),
              width: isMine ? 1.6 : 1,
            ),
            boxShadow: isMine
                ? [
                    BoxShadow(
                      color: AppColors.warning.withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
        ).animate().scaleY(
              begin: 0,
              end: 1,
              alignment: Alignment.bottomCenter,
              duration: 600.ms,
              curve: Curves.easeOutCubic,
            ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  Color _colorFor(PickSide s, bool isMine) {
    if (isMine) return AppColors.warning;
    switch (s) {
      case PickSide.home:
        return AppColors.primary;
      case PickSide.draw:
        return AppColors.mutedForeground;
      case PickSide.away:
        return AppColors.accent;
    }
  }
}

class _ViewerHint extends StatelessWidget {
  const _ViewerHint({required this.split});

  final MatchPicksSplit split;

  @override
  Widget build(BuildContext context) {
    final isContrarian = split.viewerIsContrarian;
    final color = isContrarian ? AppColors.warning : AppColors.profit;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.36)),
      ),
      child: Row(
        children: [
          Icon(
            isContrarian
                ? Icons.flash_on_rounded
                : Icons.thumb_up_alt_rounded,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isContrarian
                  ? 'match.pickviz.viewer_contrarian'.tr(
                      namedArgs: {
                        'pct': split
                            .pctFor(split.viewerSide!)
                            .toStringAsFixed(0),
                      },
                    )
                  : 'match.pickviz.viewer_majority'.tr(
                      namedArgs: {
                        'pct': split
                            .pctFor(split.viewerSide!)
                            .toStringAsFixed(0),
                      },
                    ),
              maxLines: 2,
              style: TextStyle(
                color: color,
                fontFamily: 'SpaceGrotesk',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
