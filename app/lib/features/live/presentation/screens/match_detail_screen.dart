import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/branding/club_brand_colors.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/core/preferences/user_preferences.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/sound_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/live/data/match_events_repository.dart';
import 'package:rivala/features/live/presentation/widgets/goal_celebration_overlay.dart';
import 'package:rivala/features/live/presentation/widgets/ia_analyst_card.dart';
import 'package:rivala/features/live/presentation/widgets/lineups_card.dart';
import 'package:rivala/features/live/presentation/widgets/live_ticker_bar.dart';
import 'package:rivala/features/live/presentation/widgets/match_detail_views.dart';
import 'package:rivala/features/live/presentation/widgets/match_chat_preview.dart';
import 'package:rivala/features/live/presentation/widgets/prediction_viz_rail.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

class MatchDetailScreen extends ConsumerWidget {
  const MatchDetailScreen({required this.matchId, super.key});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streamAsync = ref.watch(watchMatchProvider(matchId));

    // S102 Arena Wash — peek the loaded match to tint the aurora with the
    // two clubs' colors; null until loaded → the default stadium aurora.
    final peek = streamAsync.valueOrNull;

    return ArenaScaffold(
      washColor1: peek == null ? null : clubPrimary(peek.homeTeamName),
      washColor2: peek == null ? null : clubPrimary(peek.awayTeamName),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: V4Glass.chrome,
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
          style: BrandTypography.display(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: streamAsync.when(
        loading: () => _MatchDetailSkeleton(matchId: matchId, ref: ref),
        error: (err, _) => MatchDetailErrorView(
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
      loading: () => const MatchDetailLoadingScaffold(),
      error: (_, __) => const MatchDetailLoadingScaffold(),
      data: (match) => match == null
          ? const MatchDetailLoadingScaffold()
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
            SliverToBoxAdapter(child: MatchDetailHeroScorePanel(match: match)),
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
            SliverToBoxAdapter(child: MatchDetailInfoSection(match: match)),
            SliverPadding(
                padding: EdgeInsets.only(bottom: canPredict ? 140 : 100)),
          ],
        ),
        if (canPredict)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MatchDetailPredictBar(match: match, ref: ref),
          ),
      ],
    );
  }
}


// ─── Detail views ────────────────────────────────────────────────────────

// 14 widgets (PredictBar, HeroScorePanel, ScoreRow, TeamBlock, StatusBadge,
// LiveStatusBadge(+State), FinishedBadge, ScheduledBadge, MatchInfoSection,
// SectionTitle, InfoCard, LoadingScaffold, ErrorView) previously inlined here
// extracted to features/live/presentation/widgets/match_detail_views.dart in
// v18.0.18. Public classes now: MatchDetailPredictBar, MatchDetailHeroScorePanel,
// MatchDetailInfoSection, MatchDetailLoadingScaffold, MatchDetailErrorView.
