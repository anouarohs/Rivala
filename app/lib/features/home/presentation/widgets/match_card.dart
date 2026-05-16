import 'dart:math' as math;
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';

/// Main match card used in home feed and live tab (UHD Edition V2).
class MatchCard extends StatelessWidget {
  const MatchCard({
    required this.match,
    this.onTap,
    this.showLeague = true,
    super.key,
  });

  final RivalaMatch match;
  final VoidCallback? onTap;
  final bool showLeague;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: RepaintBoundary(
          child: _AnimatedGradientBorder(
            isActive: match.isLive,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  decoration: BoxDecoration(
                    color: match.isLive
                        ? AppColors.surface.withValues(alpha: 0.8)
                        : AppColors.surface.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: match.isLive
                        ? null
                        : Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1.5,
                          ),
                    boxShadow: match.isLive
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showLeague) ...[
                        if (context.getLocalizedLeagueName(match).isNotEmpty)
                          _LeagueHeader(
                            name: context.getLocalizedLeagueName(match),
                            isLive: match.isLive,
                            isDerby: match.isDerby,
                          ),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TeamSide(
                                name: context.getLocalizedHomeTeamName(match),
                                logo: match.homeTeamLogo,
                                align: CrossAxisAlignment.start,
                              ),
                            ),
                            _ScoreCenterUHD(match: match),
                            Expanded(
                              child: _TeamSide(
                                name: context.getLocalizedAwayTeamName(match),
                                logo: match.awayTeamLogo,
                                align: CrossAxisAlignment.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05),
    );
  }
}

class _AnimatedGradientBorder extends StatefulWidget {
  const _AnimatedGradientBorder({required this.child, required this.isActive});
  final Widget child;
  final bool isActive;

  @override
  State<_AnimatedGradientBorder> createState() =>
      _AnimatedGradientBorderState();
}

class _AnimatedGradientBorderState extends State<_AnimatedGradientBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 3.seconds);
    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(_AnimatedGradientBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) _controller.repeat();
    if (!widget.isActive && _controller.isAnimating) _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return widget.child;

    return CustomPaint(
      painter: _GradientBorderPainter(animation: _controller),
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: widget.child,
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  _GradientBorderPainter({required this.animation}) : super(repaint: animation);
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final rotation = animation.value * 2 * math.pi;

    paint.shader = SweepGradient(
      colors: const [
        AppColors.primary,
        AppColors.accent,
        AppColors.neonPurple,
        AppColors.primary,
      ],
      stops: const [0.0, 0.33, 0.66, 1.0],
      transform: GradientRotation(rotation),
    ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) => true;
}

class _LeagueHeader extends StatelessWidget {
  const _LeagueHeader(
      {required this.name, required this.isLive, required this.isDerby});
  final String name;
  final bool isLive;
  final bool isDerby;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isLive
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.white.withValues(alpha: 0.02),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        children: [
          if (isLive) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.loss,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'LIVE',
                style: TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(
                  duration: 1500.ms,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
            const SizedBox(width: 8),
          ],
          Text(
            name.toUpperCase(),
            style: TextStyle(
              color: isLive ? AppColors.primary : Colors.white24,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          if (isDerby) ...[
            const Spacer(),
            const Text('DERBY',
                style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
          ],
        ],
      ),
    );
  }
}

class _TeamSide extends StatelessWidget {
  const _TeamSide({required this.name, required this.align, this.logo});
  final String name;
  final String? logo;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black26,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white10),
          ),
          child: ClipOval(
            child: logo != null
                ? CachedNetworkImage(
                    imageUrl: logo!,
                    fit: BoxFit.contain,
                    memCacheWidth: 96,
                    memCacheHeight: 96,
                    fadeInDuration: const Duration(milliseconds: 220),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.sports_soccer,
                      color: Colors.white24,
                    ),
                    placeholder: (_, __) => const SizedBox.shrink(),
                  )
                : const Icon(Icons.sports_soccer, color: Colors.white24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            fontFamily: 'SpaceGrotesk',
          ),
          textAlign: align == CrossAxisAlignment.start
              ? TextAlign.left
              : TextAlign.right,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ScoreCenterUHD extends StatelessWidget {
  const _ScoreCenterUHD({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    final showScore = match.isLive || match.isFinished;
    final homeScore = showScore ? '${match.homeScore ?? 0}' : '-';
    final awayScore = showScore ? '${match.awayScore ?? 0}' : '-';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ScoreFlip(value: homeScore),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(':',
                    style: TextStyle(
                        color: Colors.white24,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ),
              _ScoreFlip(value: awayScore),
            ],
          ),
          if (match.isLive)
            Text(
              "${match.minute}'",
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          if (!match.isLive && !match.isFinished)
            Text(DateFormat('HH:mm').format(match.kickoffAt.toLocal()),
                style: const TextStyle(
                    color: Colors.white38,
                    fontWeight: FontWeight.bold,
                    fontSize: 11)),
          if (match.isFinished)
            const Text('FINISHED',
                style: TextStyle(
                    color: Colors.white24,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _ScoreFlip extends StatelessWidget {
  const _ScoreFlip({required this.value});
  final String value;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: 400.ms,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.elasticOut),
        ),
        child: child,
      ),
      child: Text(
        value,
        key: ValueKey(value),
        style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono'),
      ),
    );
  }
}
