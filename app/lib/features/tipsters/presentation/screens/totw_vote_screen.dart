import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/totw_week.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/features/tipsters/presentation/widgets/totw_vote_views.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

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
          loading: () => const TotwVoteLoadingShimmer(),
          error: (_, __) => TotwVoteEmptyState(
            title: 'common.connection_error'.tr(),
            subtitle: 'tipsters.totw.empty_subtitle'.tr(),
            onRetry: () => ref.invalidate(currentTotwWeekProvider),
          ),
          data: (week) {
            if (week == null) {
              return TotwVoteEmptyState(
                title: 'tipsters.totw.empty_title'.tr(),
                subtitle: 'tipsters.totw.empty_subtitle'.tr(),
                onRetry: () => ref.invalidate(currentTotwWeekProvider),
              );
            }
            return TotwVoteLoaded(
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
    // v18.1.15 — Either<Failure, TotwVoteResult>. Left = infra failure
    // (network / Postgrest); Right = business result with success +
    // errorCode. We replaced the prior masked 'NETWORK_ERROR' code
    // with a proper Failure subtype so the snackbar copy is precise.
    final outcome = await repo.voteForTotw(nominee.tipsterId);

    if (!mounted) return;
    setState(() => _pendingTipsterId = null);

    outcome.match(
      (failure) {
        // Infrastructure failure — distinct from a business "vote denied".
        // Reuses the existing "unknown" error key (no new i18n entries).
        RivalaSnackbar.error(context, 'tipsters.totw.errors.unknown'.tr());
      },
      (result) {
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
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          RivalaSnackbar.success(
            context,
            'tipsters.totw.vote_success'.tr(
              namedArgs: {
                'name': nominee.visibleName,
                'weight': '${result.weight ?? 0}',
              },
            ),
          );
        } else {
          final errorKey = _localizeError(result.errorCode);
          RivalaSnackbar.error(context, errorKey.tr());
        }
      },
    );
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


// ─── TotW vote views ────────────────────────────────────────────────────

// 9 widgets (_Loaded, _Header, _Countdown(+State), _NomineeCard, _LevelChip,
// _AggregatesRow, _VoteCta, _LoadingShimmer, _EmptyState) previously inlined
// here extracted to features/tipsters/presentation/widgets/totw_vote_views.dart
// in v18.0.19. Public classes now: TotwVoteLoaded, TotwVoteLoadingShimmer,
// TotwVoteEmptyState.
