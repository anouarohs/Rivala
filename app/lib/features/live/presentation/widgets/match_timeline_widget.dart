import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/match_event.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class MatchTimelineWidget extends StatelessWidget {
  const MatchTimelineWidget({required this.events, super.key});
  final List<MatchEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.history_toggle_off,
                  color: AppColors.mutedForeground, size: 32),
              const SizedBox(height: 12),
              Text(
                'match.timeline.empty'.tr(),
                style: BrandTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // 1. Central Timeline Line
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0),
                    AppColors.primary.withValues(alpha: 0.3),
                    AppColors.primary.withValues(alpha: 0.3),
                    AppColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. Events List
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return _TimelineItem(
                event: event, isLast: index == events.length - 1);
          },
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event, required this.isLast});
  final MatchEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          // HOME SIDE
          Expanded(
              child: event.isHomeTeam
                  ? _EventDetails(event: event, align: CrossAxisAlignment.end)
                  : const SizedBox()),

          // CENTRAL NODE (Minute)
          _TimelineNode(event: event),

          // AWAY SIDE
          Expanded(
              child: !event.isHomeTeam
                  ? _EventDetails(event: event, align: CrossAxisAlignment.start)
                  : const SizedBox()),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 100.ms)
        .slideX(begin: event.isHomeTeam ? -0.1 : 0.1, end: 0);
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({required this.event});
  final MatchEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(
                  color: _getEventColor(event.type).withValues(alpha: 0.5),
                  width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: _getEventColor(event.type).withValues(alpha: 0.2),
                    blurRadius: 10)
              ],
            ),
            child: Icon(_getEventIcon(event.type),
                color: _getEventColor(event.type), size: 14),
          ),
          const SizedBox(height: 6),
          Text(
            "${event.minute}'",
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getEventIcon(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return Icons.sports_soccer;
      case MatchEventType.yellowCard:
        return Icons.square;
      case MatchEventType.redCard:
        return Icons.square;
      case MatchEventType.substitution:
        return Icons.swap_vert;
      case MatchEventType.varCheck:
        return Icons.videocam_outlined;
      case MatchEventType.penalty:
        return Icons.adjust;
    }
  }

  Color _getEventColor(MatchEventType type) {
    switch (type) {
      case MatchEventType.goal:
        return AppColors.primary;
      case MatchEventType.yellowCard:
        return Colors.amber;
      case MatchEventType.redCard:
        return Colors.red;
      case MatchEventType.substitution:
        return AppColors.accent;
      case MatchEventType.varCheck:
        return Colors.purpleAccent;
      case MatchEventType.penalty:
        return AppColors.primary;
    }
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({required this.event, required this.align});
  final MatchEvent event;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: align,
        children: [
          if (event.playerName != null)
            Text(
              event.playerName!.toUpperCase(),
              textAlign: align == CrossAxisAlignment.end
                  ? TextAlign.right
                  : TextAlign.left,
              style: BrandTypography.display(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                letterSpacing: 0.5,
              ),
            ),
          if (event.assistName != null)
            Text(
              'Pass: ${event.assistName}',
              style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w500),
            ),
          if (event.description != null)
            Text(
              event.description!,
              style: TextStyle(
                  color: event.type == MatchEventType.varCheck
                      ? Colors.purpleAccent
                      : AppColors.mutedForeground,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }
}
