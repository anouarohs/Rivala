import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/predict/presentation/widgets/prediction_sheet.dart';

/// Full-page live match detail with Supabase Realtime score updates.
/// Route: push from MatchCard.onTap with matchId.
class MatchDetailScreen extends ConsumerWidget {
  const MatchDetailScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the realtime stream provider for live updates,
    // falling back to the one-shot future while connecting.
    final streamAsync = ref.watch(watchMatchProvider(matchId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: streamAsync.when(
        loading: () => _MatchDetailSkeleton(matchId: matchId, ref: ref),
        error: (err, _) => _ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(watchMatchProvider(matchId)),
        ),
        data: (match) => _MatchDetailBody(match: match),
      ),
    );
  }
}

// ─── Skeleton while stream connects ──────────────────────────────────────────
// Falls back to the cached FutureProvider so we don't show blank content.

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
      data: (match) {
        if (match == null) return const _LoadingScaffold();
        return _MatchDetailBody(match: match);
      },
    );
  }
}

// ─── Main body ────────────────────────────────────────────────────────────────

class _MatchDetailBody extends ConsumerWidget {
  const _MatchDetailBody({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPredict = !match.isFinished;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            // Header / hero score area
            SliverToBoxAdapter(child: _HeroScorePanel(match: match)),

            // Match info section
            SliverToBoxAdapter(child: _MatchInfoSection(match: match)),

            // Space for the sticky predict bar
            SliverPadding(
              padding: EdgeInsets.only(bottom: canPredict ? 100 : 40),
            ),
          ],
        ),

        // Sticky predict bar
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

// ─── Predict Bar ──────────────────────────────────────────────────────────────

class _PredictBar extends StatelessWidget {
  const _PredictBar({required this.match, required this.ref});
  final RivalaMatch match;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceHover),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.sports_score_outlined, size: 20),
          label: const Text(
            'Prédire',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          onPressed: () async {
            final prediction = await showPredictionSheet(
              context,
              match: match,
            );
            if (prediction != null) {
              // Invalidate picks cache so the UI refreshes
              ref.invalidate(matchByIdProvider(match.id));
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

// ─── Hero Score Panel ─────────────────────────────────────────────────────────

class _HeroScorePanel extends StatelessWidget {
  const _HeroScorePanel({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.surface3, AppColors.surface2],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Back button + league
            _TopBar(match: match),
            const SizedBox(height: 24),
            // Teams + score
            _ScoreRow(match: match),
            const SizedBox(height: 20),
            // Status pill
            _StatusBadge(match: match),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new,
                color: AppColors.foreground, size: 20),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (context.getLocalizedLeagueName(match).isNotEmpty)
                  Text(
                    match.isDerby
                        ? '🔥 ${context.getLocalizedLeagueName(match)} · DERBY'
                        : context.getLocalizedLeagueName(match),
                    style: TextStyle(
                      color: match.isDerby
                          ? AppColors.warning
                          : AppColors.mutedForeground,
                      fontSize: 12,
                      fontWeight: match.isDerby
                          ? FontWeight.w700
                          : FontWeight.w500,
                      letterSpacing: 0.4,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (match.venue != null)
                  Text(
                    match.venue!,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // Placeholder for share / favourite icon
          const SizedBox(width: 40),
        ],
      ),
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
        children: [
          // Home team
          Expanded(child: _TeamBlock(
            name: context.getLocalizedHomeTeamName(match),
            logo: match.homeTeamLogo,
            align: CrossAxisAlignment.start,
            textAlign: TextAlign.left,
            isWinner: match.isFinished &&
                (match.homeScore ?? 0) > (match.awayScore ?? 0),
          )),
          // Score center
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BigScore(
                        value: showScore
                            ? (match.homeScore?.toString() ?? '0')
                            : '-'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        ':',
                        style: TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _BigScore(
                        value: showScore
                            ? (match.awayScore?.toString() ?? '0')
                            : '-'),
                  ],
                ),
                if (match.isLive && match.homeScoreHt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'MT: ${match.homeScoreHt}-${match.awayScoreHt}',
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Away team
          Expanded(child: _TeamBlock(
            name: context.getLocalizedAwayTeamName(match),
            logo: match.awayTeamLogo,
            align: CrossAxisAlignment.end,
            textAlign: TextAlign.right,
            isWinner: match.isFinished &&
                (match.awayScore ?? 0) > (match.homeScore ?? 0),
          )),
        ],
      ),
    );
  }
}

class _BigScore extends StatelessWidget {
  const _BigScore({required this.value});
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: const TextStyle(
        color: AppColors.foreground,
        fontSize: 52,
        fontWeight: FontWeight.w900,
        height: 1,
      ),
    );
  }
}

class _TeamBlock extends StatelessWidget {
  const _TeamBlock({
    required this.name,
    required this.align,
    required this.textAlign,
    this.logo,
    this.isWinner = false,
  });

  final String name;
  final String? logo;
  final CrossAxisAlignment align;
  final TextAlign textAlign;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        // Logo
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(12),
            border: isWinner
                ? Border.all(color: AppColors.primary.withOpacity(0.5), width: 2)
                : null,
          ),
          child: logo != null && logo!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    logo!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.sports_soccer,
                      color: AppColors.mutedForeground,
                      size: 26,
                    ),
                  ),
                )
              : const Icon(
                  Icons.sports_soccer,
                  color: AppColors.mutedForeground,
                  size: 26,
                ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: TextStyle(
            color: isWinner
                ? AppColors.foreground
                : AppColors.secondaryForeground,
            fontSize: 14,
            fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
          ),
          textAlign: textAlign,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
    if (match.isLive) {
      return _LiveStatusBadge(minute: match.minute);
    }
    if (match.isFinished) {
      return _FinishedBadge();
    }
    // Scheduled
    final time = DateFormat('EEE d MMM · HH:mm')
        .format(match.kickoffAt.toLocal());
    return _ScheduledBadge(label: time);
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
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween(begin: 0.3, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.loss.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.loss.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _opacity,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.loss,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.minute != null ? "${widget.minute}' EN DIRECT" : 'EN DIRECT',
            style: const TextStyle(
              color: AppColors.loss,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Text(
        'TERMINÉ',
        style: TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _ScheduledBadge extends StatelessWidget {
  const _ScheduledBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Match Info Section ───────────────────────────────────────────────────────

class _MatchInfoSection extends StatelessWidget {
  const _MatchInfoSection({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Half-time score card if match is live or finished
          if ((match.isLive || match.isFinished) &&
              match.homeScoreHt != null) ...[
            _InfoCard(
              label: 'Mi-temps',
              value: '${match.homeScoreHt} - ${match.awayScoreHt}',
            ),
            const SizedBox(height: 10),
          ],

          // Kickoff time
          _InfoCard(
            label: 'Coup d\'envoi',
            value: DateFormat('EEEE d MMMM y · HH:mm', 'fr')
                .format(match.kickoffAt.toLocal()),
          ),
          const SizedBox(height: 10),

          // Venue
          if (match.venue != null) ...[
            _InfoCard(label: 'Stade', value: match.venue!),
            const SizedBox(height: 10),
          ],

          // Realtime note for live matches
          if (match.isLive) ...[
            const SizedBox(height: 8),
            _RealtimeIndicator(),
          ],
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceHover),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RealtimeIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'Score mis à jour en temps réel',
          style: TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ─── Utility screens ──────────────────────────────────────────────────────────

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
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
              onPressed: () => context.pop(),
            ),
            const Spacer(),
            const Icon(Icons.wifi_off,
                color: AppColors.mutedForeground, size: 40),
            const SizedBox(height: 16),
            const Text(
              'Erreur de connexion',
              style: TextStyle(color: AppColors.foreground, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
              ),
              child: const Text('Réessayer'),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
