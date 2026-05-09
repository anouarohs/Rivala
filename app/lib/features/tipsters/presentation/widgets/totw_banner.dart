import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/totw_week.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';

/// Home-screen banner that surfaces the active "Tipster of the Week"
/// week. Renders three states:
///
///   1. Voting open  → glowing gold pill with countdown to close, CTA
///                     "Vote now" → /totw.
///   2. Announced     → champagne pill announcing the winner, CTA
///                     "See the winner" → /totw.
///   3. Hidden        → returns `SizedBox.shrink()` if no active week.
///
/// LAW-31 friendly: the countdown rebuilds via a 1-Hz Stream, never
/// blocking the gesture detector. iOS+Android-safe primitives only.
/// LAW-33: emits `tipster.totw_banner_seen` once per mount.
class TotwBanner extends ConsumerStatefulWidget {
  const TotwBanner({super.key});

  @override
  ConsumerState<TotwBanner> createState() => _TotwBannerState();
}

class _TotwBannerState extends ConsumerState<TotwBanner> {
  bool _impressionTracked = false;

  @override
  Widget build(BuildContext context) {
    final weekAsync = ref.watch(currentTotwWeekProvider);

    return weekAsync.when(
      data: (week) {
        if (week == null) {
          return const SizedBox.shrink();
        }
        if (week.status != TotwWeekStatus.voting &&
            week.status != TotwWeekStatus.announced) {
          return const SizedBox.shrink();
        }

        if (!_impressionTracked) {
          _impressionTracked = true;
          // Defer to the next frame so we don't fight the build phase.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.tipsterTotwBannerSeen,
              props: {
                'week_id': week.weekId,
                'status': week.status.wire,
                'week_iso': week.weekIso,
                'year_iso': week.yearIso,
              },
            );
          });
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _TotwBannerCard(week: week),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _TotwBannerCard extends StatelessWidget {
  const _TotwBannerCard({required this.week});

  final TotwWeek week;

  @override
  Widget build(BuildContext context) {
    final isAnnounced = week.status.isAnnounced;
    final accent = isAnnounced ? AppColors.warning : AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          context.push('/totw');
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.18),
                AppColors.surface2.withValues(alpha: 0.78),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.18),
                blurRadius: 18,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.4)),
                ),
                child: Icon(
                  isAnnounced
                      ? Icons.emoji_events_rounded
                      : Icons.how_to_vote_rounded,
                  color: accent,
                  size: 22,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.05, 1.05),
                    duration: 1600.ms,
                    curve: Curves.easeInOut,
                  ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'tipsters.totw.banner.title'.tr(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (isAnnounced)
                      Text(
                        'tipsters.totw.banner.announced'.tr(
                          namedArgs: {'week': '${week.weekIso}'},
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent,
                          fontFamily: 'JetBrainsMono',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      )
                    else
                      _CountdownLabel(
                        closeAt: week.votingCloseAt,
                        accent: accent,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAnnounced
                      ? 'tipsters.totw.banner.see_winner'.tr().toUpperCase()
                      : 'tipsters.totw.banner.vote_cta'.tr().toUpperCase(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(
          begin: 0.05,
          end: 0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _CountdownLabel extends StatefulWidget {
  const _CountdownLabel({required this.closeAt, required this.accent});

  final DateTime closeAt;
  final Color accent;

  @override
  State<_CountdownLabel> createState() => _CountdownLabelState();
}

class _CountdownLabelState extends State<_CountdownLabel> {
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _recompute();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _recompute();
    });
  }

  void _recompute() {
    final now = DateTime.now().toUtc();
    final diff = widget.closeAt.difference(now);
    setState(() {
      _remaining = diff.isNegative ? Duration.zero : diff;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = _remaining.inHours.toString().padLeft(2, '0');
    final m = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    // Force LTR around the timer so RTL locales keep the digits in
    // chronological order ("12:34:56" not "56:34:12").
    final timer = Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Text(
        '$h:$m:$s',
        style: TextStyle(
          color: widget.accent,
          fontFamily: 'JetBrainsMono',
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'tipsters.totw.banner.closes_in'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(width: 6),
        timer,
      ],
    );
  }
}
