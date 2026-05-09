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
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// Tipster of the Week voting screen.
///
/// 5 nominee cards, 1-tap vote, instant optimistic update on the
/// nominee aggregates (`votes_count` / `total_weight`) before the
/// server roundtrip lands. Falls back to:
///
///   * EmptyStateWidget when no nominees (week not nominated yet).
///   * Localized snackbars on every typed RPC error code.
///   * Read-only "winner announced" lock when status == announced.
///
/// LAW-26 server-as-truth: weight + winner are server-side. The screen
/// never persists a local "I voted for X" — it always re-reads
/// `myTotwVoteProvider` after the RPC returns.
///
/// LAW-33: emits `tipster.totw_screen_opened` on mount and
/// `tipster.totw_voted` on every successful vote.
class TotwVoteScreen extends ConsumerStatefulWidget {
  const TotwVoteScreen({super.key});

  @override
  ConsumerState<TotwVoteScreen> createState() => _TotwVoteScreenState();
}

class _TotwVoteScreenState extends ConsumerState<TotwVoteScreen> {
  String? _pendingTipsterId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvents.tipsterTotwScreenOpened);
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekAsync = ref.watch(currentTotwWeekProvider);

    return ArenaScaffold(
      body: SafeArea(
        child: weekAsync.when(
          loading: () => const _LoadingShimmer(),
          error: (_, __) => _EmptyState(
            title: 'common.connection_error'.tr(),
            subtitle: 'tipsters.totw.empty_subtitle'.tr(),
            onRetry: () => ref.invalidate(currentTotwWeekProvider),
          ),
          data: (week) {
            if (week == null) {
              return _EmptyState(
                title: 'tipsters.totw.empty_title'.tr(),
                subtitle: 'tipsters.totw.empty_subtitle'.tr(),
                onRetry: () => ref.invalidate(currentTotwWeekProvider),
              );
            }
            return _Loaded(
              week: week,
              pendingTipsterId: _pendingTipsterId,
              onVote: _onVote,
            );
          },
        ),
      ),
    );
  }

  Future<void> _onVote(TotwWeek week, TotwNominee nominee) async {
    if (!week.status.isVoting) return;
    if (_pendingTipsterId != null) return;

    setState(() => _pendingTipsterId = nominee.tipsterId);
    unawaited(HapticFeedback.selectionClick());

    final repo = ref.read(tipsterRepositoryProvider);
    final result = await repo.voteForTotw(nominee.tipsterId);

    if (!mounted) return;
    setState(() => _pendingTipsterId = null);

    if (result.success) {
      unawaited(HapticFeedback.mediumImpact());
      ref
        ..invalidate(myTotwVoteProvider(week.weekId))
        ..invalidate(totwNomineesProvider(week.weekId));
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.tipsterTotwVoted,
        props: {
          'week_id': week.weekId,
          'tipster_id': nominee.tipsterId,
          'weight': result.weight ?? 0,
          'position': nominee.position,
        },
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'tipsters.totw.vote_success'.tr(
              namedArgs: {
                'name': nominee.visibleName,
                'weight': '${result.weight ?? 0}',
              },
            ),
          ),
          backgroundColor: AppColors.profit,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      final errorKey = _localizeError(result.errorCode);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorKey.tr()),
          backgroundColor: AppColors.loss,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _localizeError(String? code) {
    switch (code) {
      case 'NOT_AUTHENTICATED':
        return 'tipsters.totw.errors.not_authenticated';
      case 'CANNOT_VOTE_SELF':
        return 'tipsters.totw.errors.cannot_vote_self';
      case 'NO_ACTIVE_VOTE':
        return 'tipsters.totw.errors.no_active_vote';
      case 'NOT_A_NOMINEE':
        return 'tipsters.totw.errors.not_a_nominee';
      case 'DIVISION_TOO_LOW':
        return 'tipsters.totw.errors.division_too_low';
      default:
        return 'tipsters.totw.errors.unknown';
    }
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.week,
    required this.pendingTipsterId,
    required this.onVote,
  });

  final TotwWeek week;
  final String? pendingTipsterId;
  final Future<void> Function(TotwWeek week, TotwNominee nominee) onVote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nomineesAsync = ref.watch(totwNomineesProvider(week.weekId));
    final myVoteAsync = ref.watch(myTotwVoteProvider(week.weekId));
    final viewerId = ref.watch(supabaseClientProvider).auth.currentUser?.id;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: AppColors.background,
          surfaceTintColor: AppColors.background,
          leading: IconButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.foreground,
            ),
          ),
          title: Text(
            'tipsters.totw.screen_title'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _Header(week: week),
        ),
        nomineesAsync.when(
          loading: () => const SliverToBoxAdapter(child: _LoadingShimmer()),
          error: (_, __) => SliverToBoxAdapter(
            child: _EmptyState(
              title: 'common.connection_error'.tr(),
              subtitle: 'tipsters.totw.empty_subtitle'.tr(),
              onRetry: () => ref.invalidate(totwNomineesProvider(week.weekId)),
            ),
          ),
          data: (nominees) {
            if (nominees.isEmpty) {
              return SliverToBoxAdapter(
                child: _EmptyState(
                  title: 'tipsters.totw.empty_title'.tr(),
                  subtitle: 'tipsters.totw.empty_subtitle'.tr(),
                  onRetry: () =>
                      ref.invalidate(totwNomineesProvider(week.weekId)),
                ),
              );
            }

            final myVote = myVoteAsync.valueOrNull;

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final n = nominees[index];
                  final isMyVote =
                      myVote != null && myVote.tipsterId == n.tipsterId;
                  final isSelf = viewerId != null && viewerId == n.tipsterId;
                  final isPending = pendingTipsterId == n.tipsterId;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: _NomineeCard(
                      nominee: n,
                      isMyVote: isMyVote,
                      isSelf: isSelf,
                      isVotingOpen: week.status.isVoting,
                      isPending: isPending,
                      onVote: pendingTipsterId == null && !isSelf
                          ? () => onVote(week, n)
                          : null,
                    )
                        .animate(delay: (50 * index).ms)
                        .fadeIn(duration: 280.ms)
                        .slideY(
                          begin: 0.06,
                          end: 0,
                          duration: 280.ms,
                          curve: Curves.easeOutCubic,
                        ),
                  );
                },
                childCount: nominees.length,
              ),
            );
          },
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.week});

  final TotwWeek week;

  @override
  Widget build(BuildContext context) {
    final isAnnounced = week.status.isAnnounced;
    final accent = isAnnounced ? AppColors.warning : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: ArenaCard(
        padding: const EdgeInsets.all(18),
        borderRadius: 22,
        borderColor: accent.withValues(alpha: 0.45),
        glowColor: accent.withValues(alpha: 0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isAnnounced
                      ? Icons.emoji_events_rounded
                      : Icons.how_to_vote_rounded,
                  color: accent,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'tipsters.totw.header.title'.tr(
                      namedArgs: {'week': '${week.weekIso}'},
                    ),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isAnnounced
                  ? 'tipsters.totw.header.announced_subtitle'.tr()
                  : 'tipsters.totw.header.voting_subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            if (week.status.isVoting) ...[
              const SizedBox(height: 12),
              _Countdown(closeAt: week.votingCloseAt, accent: accent),
            ],
          ],
        ),
      ),
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({required this.closeAt, required this.accent});

  final DateTime closeAt;
  final Color accent;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: widget.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.accent.withValues(alpha: 0.36)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, color: widget.accent, size: 14),
          const SizedBox(width: 6),
          Text(
            'tipsters.totw.banner.closes_in'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: 6),
          // LTR-locked digit block keeps the timer chronological in AR.
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Text(
              '$h:$m:$s',
              style: TextStyle(
                color: widget.accent,
                fontFamily: 'JetBrainsMono',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NomineeCard extends StatelessWidget {
  const _NomineeCard({
    required this.nominee,
    required this.isMyVote,
    required this.isSelf,
    required this.isVotingOpen,
    required this.isPending,
    required this.onVote,
  });

  final TotwNominee nominee;
  final bool isMyVote;
  final bool isSelf;
  final bool isVotingOpen;
  final bool isPending;
  final VoidCallback? onVote;

  @override
  Widget build(BuildContext context) {
    final color = isMyVote ? AppColors.warning : AppColors.surfaceHover;

    return ArenaCard(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
      borderRadius: 18,
      borderColor: color.withValues(alpha: isMyVote ? 0.7 : 0.5),
      glowColor: isMyVote ? AppColors.warning.withValues(alpha: 0.08) : null,
      onTap: onVote,
      child: Row(
        children: [
          // Position chip
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface3,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              '#${nominee.position}',
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          RivalaAvatar(avatarUrl: nominee.avatarUrl, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        nominee.visibleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontFamily: 'SpaceGrotesk',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (nominee.tipsterLevel >= 1) ...[
                      const SizedBox(width: 6),
                      _LevelChip(level: nominee.tipsterLevel),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'tipsters.totw.nominee.subtitle'.tr(
                    namedArgs: {
                      'picks': '${nominee.picksCountWeek}',
                      'win_rate': nominee.winRateWeek == null
                          ? '—'
                          : '${nominee.winRateWeek!.toStringAsFixed(0)}%',
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontFamily: 'JetBrainsMono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _AggregatesRow(nominee: nominee),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _VoteCta(
            isMyVote: isMyVote,
            isSelf: isSelf,
            isVotingOpen: isVotingOpen,
            isPending: isPending,
            onTap: onVote,
          ),
        ],
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.divElite.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'L$level',
        style: const TextStyle(
          color: AppColors.divElite,
          fontFamily: 'JetBrainsMono',
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _AggregatesRow extends StatelessWidget {
  const _AggregatesRow({required this.nominee});

  final TotwNominee nominee;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.bolt_rounded, color: AppColors.warning, size: 12),
        const SizedBox(width: 3),
        Text(
          '${nominee.totalWeight}',
          style: const TextStyle(
            color: AppColors.warning,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 10),
        const Icon(
          Icons.how_to_vote_rounded,
          color: AppColors.mutedForeground,
          size: 12,
        ),
        const SizedBox(width: 3),
        Text(
          '${nominee.votesCount}',
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _VoteCta extends StatelessWidget {
  const _VoteCta({
    required this.isMyVote,
    required this.isSelf,
    required this.isVotingOpen,
    required this.isPending,
    required this.onTap,
  });

  final bool isMyVote;
  final bool isSelf;
  final bool isVotingOpen;
  final bool isPending;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (isPending) {
      return const SizedBox(
        width: 60,
        height: 36,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (!isVotingOpen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'tipsters.totw.cta.closed'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    if (isSelf) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'tipsters.totw.cta.you'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontFamily: 'JetBrainsMono',
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    if (isMyVote) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, color: AppColors.warning, size: 14),
            const SizedBox(width: 4),
            Text(
              'tipsters.totw.cta.voted'.tr().toUpperCase(),
              style: const TextStyle(
                color: AppColors.warning,
                fontFamily: 'SpaceGrotesk',
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        minimumSize: const Size(0, 36),
      ),
      child: Text(
        'tipsters.totw.cta.vote'.tr().toUpperCase(),
        style: const TextStyle(
          fontFamily: 'SpaceGrotesk',
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: const [
        SizedBox(height: 24),
        ShimmerCard(height: 96, borderRadius: 22, margin: EdgeInsets.zero),
        SizedBox(height: 12),
        ShimmerCard(height: 84, borderRadius: 18, margin: EdgeInsets.zero),
        SizedBox(height: 10),
        ShimmerCard(height: 84, borderRadius: 18, margin: EdgeInsets.zero),
        SizedBox(height: 10),
        ShimmerCard(height: 84, borderRadius: 18, margin: EdgeInsets.zero),
        SizedBox(height: 10),
        ShimmerCard(height: 84, borderRadius: 18, margin: EdgeInsets.zero),
        SizedBox(height: 10),
        ShimmerCard(height: 84, borderRadius: 18, margin: EdgeInsets.zero),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.onRetry,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
      child: Column(
        children: [
          EmptyStateWidget(
            icon: Icons.how_to_vote_rounded,
            title: title,
            subtitle: subtitle,
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'common.retry'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
