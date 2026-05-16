import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/core/preferences/user_preferences.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/sound_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/live/data/match_events_repository.dart';
import 'package:rivala/features/live/data/match_stats_repository.dart';
import 'package:rivala/features/live/presentation/widgets/arena_stats_viz.dart';
import 'package:rivala/features/live/presentation/widgets/goal_celebration_overlay.dart';
import 'package:rivala/features/live/presentation/widgets/ia_analyst_card.dart';
import 'package:rivala/features/live/presentation/widgets/lineups_card.dart';
import 'package:rivala/features/live/presentation/widgets/live_ticker_bar.dart';
import 'package:rivala/features/live/presentation/widgets/match_chat_preview.dart';
import 'package:rivala/features/live/presentation/widgets/match_commentary_widget.dart';
import 'package:rivala/features/live/presentation/widgets/match_h2h_widget.dart';
import 'package:rivala/features/live/presentation/widgets/match_timeline_widget.dart';
import 'package:rivala/features/live/presentation/widgets/prediction_viz_rail.dart';
import 'package:rivala/features/predict/presentation/widgets/prediction_sheet.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class MatchDetailScreen extends ConsumerWidget {
  const MatchDetailScreen({required this.matchId, super.key});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streamAsync = ref.watch(watchMatchProvider(matchId));

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child:
                Container(color: AppColors.background.withValues(alpha: 0.5)),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'MATCH HUB'.toUpperCase(),
          style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              fontFamily: 'SpaceGrotesk',
              letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: streamAsync.when(
        loading: () => _MatchDetailSkeleton(matchId: matchId, ref: ref),
        error: (err, _) => _ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(watchMatchProvider(matchId))),
        data: (match) => _MatchDetailBody(match: match),
      ),
    );
  }
}

class _MatchDetailSkeleton extends ConsumerWidget {
  const _MatchDetailSkeleton({required this.matchId, required this.ref});
  final String matchId;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef r) {
    final futureAsync = r.watch(matchByIdProvider(matchId));
    return futureAsync.when(
      loading: () => const _LoadingScaffold(),
      error: (_, __) => const _LoadingScaffold(),
      data: (match) => match == null
          ? const _LoadingScaffold()
          : _MatchDetailBody(match: match),
    );
  }
}

class _MatchDetailBody extends ConsumerStatefulWidget {
  const _MatchDetailBody({required this.match});
  final RivalaMatch match;

  @override
  ConsumerState<_MatchDetailBody> createState() => _MatchDetailBodyState();
}

class _MatchDetailBodyState extends ConsumerState<_MatchDetailBody>
    with WidgetsBindingObserver {
  StreamSubscription<MatchEvent>? _goalSubscription;

  RivalaMatch get match => widget.match;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _touchPresence(isActive: true);
      _subscribeToGoals();
    });
  }

  @override
  void didUpdateWidget(covariant _MatchDetailBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.match.id != widget.match.id) {
      _goalSubscription?.cancel();
      _touchPresence(isActive: true);
      _subscribeToGoals();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _touchPresence(isActive: true);
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _touchPresence(isActive: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_goalSubscription?.cancel());
    _touchPresence(isActive: false);
    super.dispose();
  }

  void _subscribeToGoals() {
    final repo = ref.read(matchEventsRepositoryProvider);
    _goalSubscription = repo.watchGoalEvents(match).listen(_handleGoalEvent);
  }

  void _touchPresence({required bool isActive}) {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final repo = ref.read(matchEventsRepositoryProvider);
    unawaited(
      repo
          .touchMatchRoomPresence(match.id, isActive: isActive)
          .catchError((Object _) {}),
    );
  }

  Future<void> _handleGoalEvent(MatchEvent event) async {
    if (!mounted || !event.isGoal) return;

    ref.invalidate(matchEventsProvider(match.id));
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.matchGoalReceived,
      props: {
        'match_id': match.id,
        'event_id': event.id,
        'minute': event.minute,
        'team': event.isHomeTeam ? 'home' : 'away',
      },
    );

    unawaited(Haptic.trigger(DopamineHaptic.impact));
    unawaited(ref.read(soundServiceProvider).playGoal());

    if (!ref.read(goalOverlayEnabledProvider)) return;

    final teamName = event.isHomeTeam
        ? context.getLocalizedHomeTeamName(match)
        : context.getLocalizedAwayTeamName(match);
    final teamLogo = event.isHomeTeam ? match.homeTeamLogo : match.awayTeamLogo;
    final scorerName = event.playerName == null
        ? null
        : 'match.goal.scorer'.tr(namedArgs: {'name': event.playerName!});
    final pickStatusLabel = await _pickStatusLabel();

    if (!mounted) return;
    final data = GoalCelebrationData(
      title: 'match.goal.title'.tr(),
      teamName: teamName,
      teamLogo: teamLogo,
      minute: event.minute,
      scorerName: scorerName,
      pickStatusLabel: pickStatusLabel,
    );

    await showGoalCelebrationOverlay(
      context,
      data: data,
      onDismissed: () {
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.matchGoalOverlayDismissed,
          props: {
            'match_id': match.id,
            'event_id': event.id,
          },
        );
      },
    );
  }

  Future<String?> _pickStatusLabel() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return null;

    try {
      final rows = await ref
          .read(supabaseClientProvider)
          .from('predictions')
          .select('pick_type, pick_value')
          .eq('match_id', match.id)
          .eq('user_id', userId)
          .eq('status', 'pending')
          .limit(1);

      if (rows.isEmpty) return null;
      final row = rows.first;
      if (row['pick_type'] != '1x2') return null;

      final pickValue = row['pick_value'];
      if (pickValue is! Map) return null;
      final side = pickValue['side'] as String?;
      final home = match.homeScore ?? 0;
      final away = match.awayScore ?? 0;
      final winningSide = home == away
          ? 'draw'
          : home > away
              ? 'home'
              : 'away';

      return side == winningSide
          ? 'match.goal.your_pick_winning'.tr()
          : 'match.goal.your_pick_losing'.tr();
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPredict = !match.isFinished;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            const SliverPadding(padding: EdgeInsets.only(top: 100)),
            SliverToBoxAdapter(child: _HeroScorePanel(match: match)),
            // S74.1 — Live ticker (renders only while match.isLive).
            // Sits above the IA Analyst card so a viewer's first
            // glance after the score panel is the realtime sub-events
            // strip.
            SliverToBoxAdapter(child: LiveTickerBar(match: match)),
            // S74.2 — Lineups + formations. Renders the empty-hint
            // pre-30-min and the full pitch once API-Football has
            // synced lineups.
            SliverToBoxAdapter(child: LineupsCard(match: match)),
            // S74.3 — Community prediction split + my-pick overlay.
            // Sits above the IA Analyst card so the social-proof
            // bars are visible before the AI commentary.
            SliverToBoxAdapter(child: PredictionVizRail(match: match)),
            // S74.5 — IA Analyst Card. Moved here to provide expert
            // context immediately after community sentiment.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IAAnalystCard(match: match),
              ),
            ),
            // S74.4 — Embedded chat preview. 3 latest messages + CTA
            // pill linking to the full match-room. Hidden when the
            // create-match-room EF hasn't fired yet.
            SliverToBoxAdapter(child: MatchChatPreview(match: match)),
            SliverToBoxAdapter(child: _MatchInfoSection(match: match)),
            SliverPadding(
                padding: EdgeInsets.only(bottom: canPredict ? 140 : 100)),
          ],
        ),
        if (canPredict)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _PredictBar(match: match, ref: ref),
          ),
      ],
    );
  }
}

class _PredictBar extends StatelessWidget {
  const _PredictBar({required this.match, required this.ref});
  final RivalaMatch match;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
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

class _HeroScorePanel extends StatelessWidget {
  const _HeroScorePanel({required this.match});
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
                  Text(showScore ? (match.homeScore?.toString() ?? '0') : '-',
                      style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 52,
                          fontWeight: FontWeight.w900,
                          height: 1,
                          fontFamily: 'JetBrainsMono')),
                  const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(':',
                          style: TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 32,
                              fontWeight: FontWeight.w900))),
                  Text(showScore ? (match.awayScore?.toString() ?? '0') : '-',
                      style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 52,
                          fontWeight: FontWeight.w900,
                          height: 1,
                          fontFamily: 'JetBrainsMono')),
                ],
              ),
              if (match.isLive && match.homeScoreHt != null)
                Text('HT: ${match.homeScoreHt}-${match.awayScoreHt}',
                    style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'JetBrainsMono')),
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
    if (match.isFinished) return _FinishedBadge();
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
    return Container(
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
              style: const TextStyle(
                  color: AppColors.loss,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _FinishedBadge extends StatelessWidget {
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
          style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              fontFamily: 'JetBrainsMono')),
    );
  }
}

class _MatchInfoSection extends ConsumerWidget {
  const _MatchInfoSection({required this.match});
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
                loading: () => const SizedBox(
                    height: 100,
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary))),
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
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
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
                loading: () => const SizedBox(
                    height: 100,
                    child: Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary))),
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
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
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
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontSize: 10,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        fontFamily: 'JetBrainsMono',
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

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
            child: CircularProgressIndicator(
                color: AppColors.primary, strokeWidth: 2)));
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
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
