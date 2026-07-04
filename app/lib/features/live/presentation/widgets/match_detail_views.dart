import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/live/data/match_events_repository.dart';
import 'package:rivala/features/live/data/match_stats_repository.dart';
import 'package:rivala/features/live/presentation/widgets/arena_stats_viz.dart';
import 'package:rivala/features/live/presentation/widgets/match_commentary_widget.dart';
import 'package:rivala/features/live/presentation/widgets/match_h2h_widget.dart';
import 'package:rivala/features/live/presentation/widgets/match_timeline_widget.dart';
import 'package:rivala/features/predict/presentation/widgets/prediction_sheet.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// Match detail visual module — extracted from match_detail_screen.dart
/// in v18.0.18 (pure cut, no behavioural change).
///
/// Public surface (consumed by MatchDetailScreen + _MatchDetailBodyState):
///   - [MatchDetailPredictBar]   sticky bottom CTA
///   - [MatchDetailHeroScorePanel] big score block
///   - [MatchDetailInfoSection]  H2H + analytics + commentary + timeline + info cards
///   - [MatchDetailLoadingScaffold] full-screen spinner
///   - [MatchDetailErrorView]    full-screen retry surface
///
/// All other internal helpers (ScoreRow, TeamBlock, StatusBadge, LiveBadge,
/// FinishedBadge, ScheduledBadge, SectionTitle, InfoCard) stay file-private.

class MatchDetailPredictBar extends StatelessWidget {
  const MatchDetailPredictBar({super.key, required this.match, required this.ref});
  final RivalaMatch match;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 40),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.8),
            border: Border(
                top: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.1))),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () async {
                final prediction =
                    await showPredictionSheet(context, match: match);
                if (prediction != null)
                  ref.invalidate(matchByIdProvider(match.id));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text('predict.cta'.tr(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      fontSize: 13)),
            ),
          ),
        ),
      ),
    )
        .animate()
        .slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
  }
}

class MatchDetailHeroScorePanel extends StatelessWidget {
  const MatchDetailHeroScorePanel({super.key, required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        _ScoreRow(match: match),
        const SizedBox(height: 24),
        _StatusBadge(match: match),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    final showScore = match.isLive || match.isFinished;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _TeamBlock(
              name: context.getLocalizedHomeTeamName(match),
              logo: match.homeTeamLogo,
              isWinner: match.isFinished &&
                  (match.homeScore ?? 0) > (match.awayScore ?? 0)),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // S100 — hero match score is Anton (v13 signature), not
                  // mono: the "wow" numeric role per BrandTypography.
                  Text(showScore ? (match.homeScore?.toString() ?? '0') : '-',
                      style: BrandTypography.display1(
                          color: AppColors.foreground, fontSize: 52)),
                  const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(':',
                          style: TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 32,
                              fontWeight: FontWeight.w900))),
                  Text(showScore ? (match.awayScore?.toString() ?? '0') : '-',
                      style: BrandTypography.display1(
                          color: AppColors.foreground, fontSize: 52)),
                ],
              ),
              if (match.isLive && match.homeScoreHt != null)
                Text('HT: ${match.homeScoreHt}-${match.awayScoreHt}',
                    style: BrandTypography.mono(
                        color: AppColors.mutedForeground,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
            ],
          ),
          _TeamBlock(
              name: context.getLocalizedAwayTeamName(match),
              logo: match.awayTeamLogo,
              isWinner: match.isFinished &&
                  (match.awayScore ?? 0) > (match.homeScore ?? 0)),
        ],
      ),
    );
  }
}

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({required this.name, this.logo, this.isWinner = false});
  final String name;
  final String? logo;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(20),
            border: isWinner
                ? Border.all(color: AppColors.primary, width: 2)
                : Border.all(color: AppColors.surfaceHover),
          ),
          child: logo != null
              ? CachedNetworkImage(
                  imageUrl: logo!,
                  fit: BoxFit.contain,
                  memCacheWidth: 168,
                  memCacheHeight: 168,
                  fadeInDuration: const Duration(milliseconds: 220),
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.sports_soccer,
                    color: AppColors.mutedForeground,
                    size: 30,
                  ),
                  placeholder: (_, __) => const SizedBox.shrink(),
                )
              : const Icon(
                  Icons.sports_soccer,
                  color: AppColors.mutedForeground,
                  size: 30,
                ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 80,
          child: Text(name,
              style: TextStyle(
                  color: isWinner
                      ? AppColors.foreground
                      : AppColors.secondaryForeground,
                  fontSize: 11,
                  fontWeight: isWinner ? FontWeight.w900 : FontWeight.w700,
                  letterSpacing: 0.5),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    if (match.isLive) return _LiveStatusBadge(minute: match.minute);
    if (match.isFinished) return const _FinishedBadge();
    return _ScheduledBadge(
        label:
            DateFormat('EEE d MMM · HH:mm').format(match.kickoffAt.toLocal()));
  }
}

class _LiveStatusBadge extends StatefulWidget {
  const _LiveStatusBadge({this.minute});
  final int? minute;
  @override
  State<_LiveStatusBadge> createState() => _LiveStatusBadgeState();
}

class _LiveStatusBadgeState extends State<_LiveStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: 800.ms)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // S100 Speed Slant — the one -8° skew on the live-indicator CONTAINER
    // (numeric minute + latin "LIVE" only; never skew Arabic copy).
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.skewX(-8 * 3.14159 / 180),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
            color: AppColors.loss.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.loss.withValues(alpha: 0.3))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
                opacity: Tween<double>(begin: 0.4, end: 1).animate(_ctrl),
                child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.loss, shape: BoxShape.circle))),
            const SizedBox(width: 10),
            Text(widget.minute != null ? "${widget.minute}' LIVE" : 'LIVE',
                style: BrandTypography.speed(
                    color: AppColors.loss, fontSize: 11, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

class _FinishedBadge extends StatelessWidget {
  const _FinishedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: AppColors.surface3, borderRadius: BorderRadius.circular(24)),
      child: const Text('FINISHED',
          style: TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1)),
    );
  }
}

class _ScheduledBadge extends StatelessWidget {
  const _ScheduledBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: AppColors.surface3, borderRadius: BorderRadius.circular(24)),
      child: Text(label.toUpperCase(),
          style: BrandTypography.mono(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1)),
    );
  }
}

class MatchDetailInfoSection extends ConsumerWidget {
  const MatchDetailInfoSection({super.key, required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(matchStatsEffectiveProvider(match.id));
    final eventsAsync = ref.watch(matchEventsEffectiveProvider(match));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const _SectionTitle(title: 'HEAD TO HEAD'),
          const SizedBox(height: 16),
          ref.watch(matchH2HProvider(match.id)).when(
                data: (h2h) => ArenaCard(
                  padding: const EdgeInsets.all(24),
                  child: MatchH2HWidget(h2h: h2h),
                ),
                loading: () => const ShimmerCard(
                  height: 120,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
                error: (err, _) => Center(child: Text('H2H Error: $err')),
              ),
          const SizedBox(height: 32),
          const _SectionTitle(title: 'MATCH ANALYTICS'),
          const SizedBox(height: 16),
          statsAsync.when(
            data: (stats) => ArenaCard(
              padding: const EdgeInsets.all(24),
              child: ArenaStatsViz(stats: stats),
            ),
            loading: () => const ShimmerCard(
              height: 180,
              margin: EdgeInsets.zero,
              borderRadius: 20,
            ),
            error: (err, _) =>
                const SizedBox.shrink(), // Fallback handled by provider
          ),
          const SizedBox(height: 32),
          const _SectionTitle(title: 'LIVE COMMENTARY'),
          const SizedBox(height: 16),
          ref.watch(matchCommentaryProvider(match.id)).when(
                data: (commentaries) => ArenaCard(
                  padding: const EdgeInsets.all(24),
                  child: MatchCommentaryWidget(commentaries: commentaries),
                ),
                loading: () => const ShimmerCard(
                  height: 140,
                  margin: EdgeInsets.zero,
                  borderRadius: 20,
                ),
                error: (err, _) =>
                    Center(child: Text('Commentary Error: $err')),
              ),
          const SizedBox(height: 32),
          const _SectionTitle(title: 'TIMELINE'),
          const SizedBox(height: 16),
          eventsAsync.when(
            data: (events) => ArenaCard(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: MatchTimelineWidget(events: events),
            ),
            loading: () => const ShimmerCard(
              height: 160,
              margin: EdgeInsets.zero,
              borderRadius: 20,
            ),
            error: (err, _) =>
                const SizedBox.shrink(), // Fallback handled by provider
          ),
          const SizedBox(height: 32),
          if ((match.isLive || match.isFinished) &&
              match.homeScoreHt != null) ...[
            _InfoCard(
                label: 'Half-Time Score',
                value: '${match.homeScoreHt} - ${match.awayScoreHt}'),
            const SizedBox(height: 16),
          ],
          _InfoCard(
              label: 'Kick-off',
              value: DateFormat('EEE d MMM y · HH:mm')
                  .format(match.kickoffAt.toLocal())),
          const SizedBox(height: 12),
          if (match.venue != null) ...[
            _InfoCard(label: 'Venue', value: match.venue!),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: BrandTypography.mono(
        color: AppColors.mutedForeground,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceHover)),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class MatchDetailLoadingScaffold extends StatelessWidget {
  const MatchDetailLoadingScaffold({super.key});
  @override
  Widget build(BuildContext context) {
    // v18.1.1 — match-shaped skeleton instead of a generic spinner so the
    // user sees the hero score block + sections "morph in" rather than a
    // blank screen with a wheel.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              // Hero score block placeholder
              ShimmerCard(height: 220, borderRadius: 24),
              SizedBox(height: 24),
              // H2H section placeholder
              ShimmerCard(height: 120, borderRadius: 20),
              SizedBox(height: 16),
              // Analytics section placeholder
              ShimmerCard(height: 180, borderRadius: 20),
              SizedBox(height: 16),
              // Commentary section placeholder
              ShimmerCard(height: 140, borderRadius: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class MatchDetailErrorView extends StatelessWidget {
  const MatchDetailErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            IconButton(
                alignment: Alignment.centerLeft,
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: AppColors.foreground),
                onPressed: () => context.pop()),
            const Spacer(),
            const Icon(Icons.wifi_off,
                color: AppColors.mutedForeground, size: 40),
            const SizedBox(height: 16),
            const Text('Connection Error',
                style: TextStyle(color: AppColors.foreground, fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background),
                child: const Text('Retry')),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
