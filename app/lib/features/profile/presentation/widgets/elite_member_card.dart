import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

class EliteMemberCardWidget extends StatefulWidget {
  const EliteMemberCardWidget({
    required this.profile, super.key,
  });

  final dynamic profile;

  @override
  State<EliteMemberCardWidget> createState() => _EliteMemberCardWidgetState();
}

class _EliteMemberCardWidgetState extends State<EliteMemberCardWidget> with SingleTickerProviderStateMixin {
  Offset _tiltOffset = Offset.zero;
  bool _isTapping = false;

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    setState(() {
      _tiltOffset = Offset(
        (details.localPosition.dy / size.height) - 0.5,
        (details.localPosition.dx / size.width) - 0.5,
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _tiltOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (widget.profile?.displayName as String?) ?? 'RIVAL';
    final division = (widget.profile?.division as String?) ?? 'rookie';
    final color = _getDivisionColor(division);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, 220);
        return GestureDetector(
          onPanUpdate: (d) => _onPanUpdate(d, size),
          onPanEnd: _onPanEnd,
          onTapDown: (_) => setState(() => _isTapping = true),
          onTapUp: (_) => setState(() => _isTapping = false),
          onTapCancel: () => setState(() => _isTapping = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateX(_tiltOffset.dx * 0.4)
              ..rotateY(_tiltOffset.dy * -0.4)
              ..scaleByDouble(
                _isTapping ? 0.98 : 1.0,
                _isTapping ? 0.98 : 1.0,
                _isTapping ? 0.98 : 1.0,
                1,
              ),
            alignment: Alignment.center,
            child: _CardMesh(
              profile: widget.profile,
              displayName: displayName,
              division: division,
              color: color,
            ),
          ),
        );
      },
    );
  }

  Color _getDivisionColor(String division) {
    switch (division.toLowerCase()) {
      case 'legend': return Colors.amber;
      case 'pro': return AppColors.primary;
      case 'elite': return Colors.purpleAccent;
      default: return AppColors.mutedForeground;
    }
  }
}

class _CardMesh extends StatelessWidget {
  const _CardMesh({
    required this.profile,
    required this.displayName,
    required this.division,
    required this.color,
  });

  final dynamic profile;
  final String displayName;
  final String division;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 40,
            spreadRadius: -10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // 1. Heavy Glassmorphic Background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.background.withValues(alpha: 0.8),
                      AppColors.surface.withValues(alpha: 0.95),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),

            // 2. Animated Shine Layer (Holographic)
            Positioned.fill(
              child: _HolographicOverlay(color: color),
            ),

            // 3. Content Detail
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _LogoBadge(color: color),
                      Text(
                        'ARENA PASS v1.0'.toUpperCase(),
                        style: TextStyle(
                          color: color.withValues(alpha: 0.6),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      RivalaAvatar(
                        size: 60,
                        avatarId: profile?.avatarId as String?,
                        division: division,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'SpaceGrotesk',
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              'RANK #${profile?.globalRank ?? '—'}',
                              style: TextStyle(
                                color: color,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _HolographicOverlay extends StatelessWidget {
  const _HolographicOverlay({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            color.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.1),
            color.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds, color: Colors.white12);
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.background,
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: Icon(Icons.star_rounded, color: color, size: 18),
      ),
    );
  }
}
