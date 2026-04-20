import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'follow_button.dart';

class TipsterCard extends StatelessWidget {
  const TipsterCard({super.key, required this.tipster, this.onTap});
  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isVerified = tipster.isVerified;
    final winRate = tipster.winRateLifetime ?? 0;
    final isElite = isVerified || winRate >= 0.75;

    final borderColor = isElite
        ? AppColors.divElite.withOpacity(0.6)
        : Colors.white.withOpacity(0.07);
    final glowColor = isElite ? AppColors.divElite.withOpacity(0.12) : null;

    return GestureDetector(
      onTap: onTap ??
          () => context.push(
                '/predict/tipster/${tipster.userId}',
                extra: tipster,
              ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (glowColor != null)
              BoxShadow(
                color: glowColor,
                blurRadius: 24,
                spreadRadius: -4,
              ),
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface2.withOpacity(0.75),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 1.0),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(isElite ? 0.06 : 0.03),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                children: [
                  _buildHeader(isElite),
                  const SizedBox(height: 16),
                  _buildStats(),
                  const SizedBox(height: 14),
                  _buildWLDRow(),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 350.ms)
        .slideY(begin: 0.04, end: 0, duration: 350.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildHeader(bool isElite) {
    return Row(
      children: [
        _Avatar(tipster: tipster, isElite: isElite),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tipster.displayName.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        fontFamily: 'SpaceGrotesk',
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (tipster.isVerified)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.divElite.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: AppColors.divElite.withOpacity(0.4)),
                      ),
                      child: const Text(
                        'VERIFIED',
                        style: TextStyle(
                          color: AppColors.divElite,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(tipster.flag, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Text(
                    tipster.roleLabel.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'JetBrainsMono',
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        FollowButton(tipster: tipster),
      ],
    );
  }

  Widget _buildStats() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Stat(
            label: 'WIN RATE',
            value: tipster.winRateDisplay,
            color: AppColors.profit,
          ),
          _Divider(),
          _Stat(
            label: 'PICKS',
            value: '${tipster.totalPicks}',
            color: AppColors.foreground,
          ),
          _Divider(),
          _Stat(
            label: 'STREAK',
            value: '🔥 ${tipster.currentStreak}',
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildWLDRow() {
    // Use real history from tipster if available, fallback to placeholder
    final history = tipster.recentForm ?? 'WWLWWWDWWL';
    return Row(
      children: [
        const Text(
          'FORM',
          style: TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            fontFamily: 'JetBrainsMono',
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 10),
        ...history.split('').take(10).map((char) {
          final color = switch (char) {
            'W' => AppColors.profit,
            'L' => AppColors.loss,
            _ => AppColors.warning,
          };
          return Padding(
            padding: const EdgeInsets.only(right: 3),
            child: Text(
              char,
              style: TextStyle(
                color: color,
                fontFamily: 'JetBrainsMono',
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─── Avatar ───────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  const _Avatar({required this.tipster, required this.isElite});
  final TipsterProfile tipster;
  final bool isElite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isElite ? AppColors.divElite : Colors.white.withOpacity(0.12),
          width: isElite ? 2 : 1.5,
        ),
        boxShadow: isElite
            ? [
                BoxShadow(
                  color: AppColors.divElite.withOpacity(0.25),
                  blurRadius: 12,
                )
              ]
            : null,
      ),
      child: ClipOval(
        child: tipster.avatarUrl != null
            ? Image.network(tipster.avatarUrl!, fit: BoxFit.cover)
            : Container(
                color: AppColors.surface3,
                child: Center(
                  child: Text(
                    tipster.displayName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

// ─── Stat column ──────────────────────────────────────────────────────────────

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 8,
            fontWeight: FontWeight.w700,
            fontFamily: 'JetBrainsMono',
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withOpacity(0.06),
    );
  }
}

// ─── Standalone W/L/D builder (reusable) ─────────────────────────────────────

/// Use this anywhere a W/L/D record needs to be displayed.
Widget buildWLDRecord(String record) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: record.split('').map((char) {
      final color = switch (char) {
        'W' => AppColors.profit,
        'L' => AppColors.loss,
        _ => AppColors.warning,
      };
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5),
        child: Text(
          char,
          style: TextStyle(
            color: color,
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );
    }).toList(),
  );
}
