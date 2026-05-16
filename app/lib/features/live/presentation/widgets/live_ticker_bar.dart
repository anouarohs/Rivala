import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/live/data/match_events_repository.dart';

/// Horizontal pill row of recent match events, surfacing yellow/red
/// cards, substitutions, VAR checks, penalties, and goals as they
/// land via Supabase Realtime. Mounted at the top of the match-hub
/// scroll so a viewer who opens mid-game gets the same urgency signal
/// a stadium fan does.
///
/// LAW-31 friendly: realtime updates animate non-blocking via
/// `flutter_animate`, the gesture detector accepts taps at every
/// frame. iOS+Android: Material primitives only — no Cupertino
/// branching, no platform-specific haptics.
///
/// LAW-33: emits `match.ticker_event_seen` on every realtime event so
/// downstream warehouse can compute "events-per-game" KPI.
///
/// Hidden when:
///   * `match.isLive` is false (we only ticker live games)
///   * the events list is empty AND no realtime event has landed yet
///     (avoid empty-state noise on a freshly-kicked-off match)
class LiveTickerBar extends ConsumerStatefulWidget {
  const LiveTickerBar({required this.match, super.key});

  final RivalaMatch match;

  @override
  ConsumerState<LiveTickerBar> createState() => _LiveTickerBarState();
}

class _LiveTickerBarState extends ConsumerState<LiveTickerBar> {
  /// Most recent 8 events, newest first. Seeded from the persisted
  /// `matchEventsProvider` and prepended with realtime events as they
  /// land. Capped at 8 so the row stays scrollable in 1 horizontal
  /// flick on a 360 dp Android.
  final List<MatchEvent> _events = <MatchEvent>[];

  /// Tracks ids we've already pushed into `_events` so the merge of
  /// the persisted seed + realtime stream is idempotent on reconnect.
  final Set<String> _seenIds = <String>{};

  StreamSubscription<MatchEvent>? _sub;
  final ScrollController _scrollController = ScrollController();
  bool _seedHydrated = false;

  @override
  void initState() {
    super.initState();
    // Seed from the persisted timeline. The `whenData` runs once for
    // the current snapshot — subsequent realtime events come through
    // the StreamProvider listener below.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hydrateSeed();
      _subscribe();
    });
  }

  @override
  void didUpdateWidget(covariant LiveTickerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.match.id != widget.match.id) {
      _seedHydrated = false;
      _events.clear();
      _seenIds.clear();
      _sub?.cancel();
      _hydrateSeed();
      _subscribe();
    }
  }

  void _hydrateSeed() {
    final seedAsync = ref.read(matchEventsProvider(widget.match.id));
    seedAsync.whenData((seed) {
      if (!mounted || _seedHydrated) return;
      setState(() {
        for (final e in seed.take(8)) {
          if (_seenIds.add(e.id)) _events.add(e);
        }
        _seedHydrated = true;
      });
    });
  }

  void _subscribe() {
    final repo = ref.read(matchEventsRepositoryProvider);
    _sub = repo.watchAllEvents(widget.match).listen(_onEvent);
  }

  void _onEvent(MatchEvent event) {
    if (!mounted) return;
    if (!_seenIds.add(event.id)) return;

    setState(() {
      _events.insert(0, event);
      if (_events.length > 8) {
        final removed = _events.removeLast();
        _seenIds.remove(removed.id);
      }
    });

    unawaited(HapticFeedback.lightImpact());
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.matchTickerEventSeen,
      props: {
        'match_id': widget.match.id,
        'event_id': event.id,
        'type': event.type.name,
        'minute': event.minute,
        'is_home_team': event.isHomeTeam,
      },
    );

    // Auto-scroll to leading edge so the newest pill is visible.
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.match.isLive) return const SizedBox.shrink();
    if (_events.isEmpty) {
      // Empty state — render a low-contrast placeholder so the section
      // doesn't pop in/out as the first event lands.
      return const _EmptyTicker();
    }

    return SizedBox(
      height: 60,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
        itemCount: _events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final event = _events[index];
          // Pulse only the leading (newest) pill.
          return _TickerPill(
            event: event,
            isNewest: index == 0,
          );
        },
      ),
    );
  }
}

class _EmptyTicker extends StatelessWidget {
  const _EmptyTicker();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.loss,
              shape: BoxShape.circle,
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .fade(begin: 0.4, end: 1, duration: 900.ms),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'match.ticker.empty'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TickerPill extends StatelessWidget {
  const _TickerPill({required this.event, required this.isNewest});

  final MatchEvent event;
  final bool isNewest;

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(event.type);
    final icon = _iconFor(event.type);
    final label = event.playerName ?? _labelFor(event.type);

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.42)),
        boxShadow: isNewest
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.28),
                  blurRadius: 14,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            "${event.minute}'",
            style: TextStyle(
              color: color,
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.foreground,
                fontFamily: 'SpaceGrotesk',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );

    if (!isNewest) return pill;

    // Pulse + scale-in on the newest pill so the eye lands on it.
    return pill.animate().fadeIn(duration: 280.ms).scale(
          begin: const Offset(0.92, 0.92),
          end: const Offset(1, 1),
          duration: 360.ms,
          curve: Curves.easeOutBack,
        );
  }

  IconData _iconFor(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return Icons.sports_soccer_rounded;
      case MatchEventType.yellowCard:
      case MatchEventType.redCard:
        return Icons.square_rounded;
      case MatchEventType.substitution:
        return Icons.swap_vert_rounded;
      case MatchEventType.varCheck:
        return Icons.videocam_rounded;
      case MatchEventType.penalty:
        return Icons.adjust_rounded;
    }
  }

  Color _colorFor(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return AppColors.primary;
      case MatchEventType.yellowCard:
        return Colors.amber;
      case MatchEventType.redCard:
        return AppColors.loss;
      case MatchEventType.substitution:
        return AppColors.accent;
      case MatchEventType.varCheck:
        return Colors.purpleAccent;
      case MatchEventType.penalty:
        return AppColors.warning;
    }
  }

  String _labelFor(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return 'match.ticker.event.goal'.tr();
      case MatchEventType.yellowCard:
        return 'match.ticker.event.yellow_card'.tr();
      case MatchEventType.redCard:
        return 'match.ticker.event.red_card'.tr();
      case MatchEventType.substitution:
        return 'match.ticker.event.substitution'.tr();
      case MatchEventType.varCheck:
        return 'match.ticker.event.var'.tr();
      case MatchEventType.penalty:
        return 'match.ticker.event.penalty'.tr();
    }
  }
}
