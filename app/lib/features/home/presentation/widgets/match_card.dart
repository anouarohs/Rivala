import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';

/// Main match card used in home feed and live tab.
/// Taps navigate to match detail screen.
class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    this.onTap,
    this.showLeague = true,
  });

  final RivalaMatch match;
  final VoidCallback? onTap;
  final bool showLeague;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: match.isFeatured
              ? AppColors.surface2.withOpacity(0.9)
              : AppColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: match.isLive
                ? AppColors.primary.withOpacity(0.4)
                : match.isFeatured
                    ? AppColors.accent.withOpacity(0.2)
                    : AppColors.surfaceHover,
            width: match.isLive ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLeague) ...[
              if (context.getLocalizedLeagueName(match).isNotEmpty)
                _LeagueBadge(
                  name: context.getLocalizedLeagueName(match),
                  isDerby: match.isDerby,
                ),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Home team
                  Expanded(
                    child: _TeamSide(
                      name: context.getLocalizedHomeTeamName(match),
                      logo: match.homeTeamLogo,
                      align: CrossAxisAlignment.start,
                      isWinner: match.isFinished &&
                          (match.homeScore ?? 0) > (match.awayScore ?? 0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Score / status center
                  _ScoreCenter(match: match),
                  const SizedBox(width: 12),
                  // Away team
                  Expanded(
                    child: _TeamSide(
                      name: context.getLocalizedAwayTeamName(match),
                      logo: match.awayTeamLogo,
                      align: CrossAxisAlignment.end,
                      isWinner: match.isFinished &&
                          (match.awayScore ?? 0) > (match.homeScore ?? 0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── League badge row ────────────────────────────────────────────────────────

class _LeagueBadge extends StatelessWidget {
  const _LeagueBadge({required this.name, this.isDerby = false});

  final String name;
  final bool isDerby;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
        ),
      ),
      child: Row(
        children: [
          if (isDerby) ...[
            const Text('🔥', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              isDerby ? '$name · DERBY' : name,
              style: TextStyle(
                color: isDerby ? AppColors.warning : AppColors.mutedForeground,
                fontSize: 11,
                fontWeight:
                    isDerby ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Team side (name + logo) ─────────────────────────────────────────────────

class _TeamSide extends StatelessWidget {
  const _TeamSide({
    required this.name,
    required this.align,
    this.logo,
    this.isWinner = false,
  });

  final String name;
  final String? logo;
  final CrossAxisAlignment align;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        // Team logo placeholder (replace with CachedNetworkImage when asset available)
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(8),
          ),
          child: logo != null && logo!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    logo!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.sports_soccer,
                      color: AppColors.mutedForeground,
                      size: 20,
                    ),
                  ),
                )
              : const Icon(
                  Icons.sports_soccer,
                  color: AppColors.mutedForeground,
                  size: 20,
                ),
        ),
        const SizedBox(height: 8),
        Text(
          _shortName(name),
          style: TextStyle(
            color: isWinner ? AppColors.foreground : AppColors.secondaryForeground,
            fontSize: 13,
            fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
          ),
          textAlign: align == CrossAxisAlignment.start
              ? TextAlign.left
              : TextAlign.right,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Shorten team name if needed
  String _shortName(String name) {
    if (name.length <= 16) return name;
    // Try first word
    final parts = name.split(' ');
    if (parts.first.length >= 3) return parts.first;
    return name.substring(0, 14) + '…';
  }
}

// ─── Score center ─────────────────────────────────────────────────────────────

class _ScoreCenter extends StatelessWidget {
  const _ScoreCenter({required this.match});

  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (match.isLive) _LivePill(minute: match.minute),
        const SizedBox(height: 6),
        _scoreRow(),
        const SizedBox(height: 4),
        if (!match.isLive && !match.isFinished) _kickoffLabel(),
        if (match.isFinished) _ftLabel(),
        if (match.isLive && match.homeScoreHt != null) _htLabel(),
      ],
    );
  }

  Widget _scoreRow() {
    final home = match.homeScore;
    final away = match.awayScore;
    final showScore = match.isLive || match.isFinished;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          showScore ? (home?.toString() ?? '0') : '-',
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            ':',
            style: TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ),
        Text(
          showScore ? (away?.toString() ?? '0') : '-',
          style: TextStyle(
            color: AppColors.foreground,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ],
    );
  }

  Widget _kickoffLabel() {
    final time = DateFormat('HH:mm').format(match.kickoffAt.toLocal());
    return Text(
      time,
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _ftLabel() {
    return Text(
      'FT',
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontSize: 11,
        letterSpacing: 1,
      ),
    );
  }

  Widget _htLabel() {
    return Text(
      'HT: ${match.homeScoreHt}-${match.awayScoreHt}',
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontSize: 10,
      ),
    );
  }
}

// ─── Live pill ────────────────────────────────────────────────────────────────

class _LivePill extends StatefulWidget {
  const _LivePill({this.minute});
  final int? minute;

  @override
  State<_LivePill> createState() => _LivePillState();
}

class _LivePillState extends State<_LivePill>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.loss.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.loss.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _opacity,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.loss,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            widget.minute != null ? "${widget.minute}'" : 'LIVE',
            style: const TextStyle(
              color: AppColors.loss,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
