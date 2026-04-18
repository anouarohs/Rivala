import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/models/tipster_profile.dart';
import '../../../../core/theme/app_colors.dart';
import 'follow_button.dart';

class TipsterCard extends StatelessWidget {
  const TipsterCard({super.key, required this.tipster, this.onTap});

  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (tipster.isVerified) {
      return _FUTTipsterCard(tipster: tipster, onTap: onTap);
    }

    return _StandardTipsterCard(tipster: tipster, onTap: onTap);
  }
}

/// Premium FUT-style card for verified tipsters.
class _FUTTipsterCard extends StatelessWidget {
  const _FUTTipsterCard({required this.tipster, this.onTap});
  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => context.push('/predict/tipster/${tipster.userId}', extra: tipster),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 220,
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.warning.withOpacity(0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.warning.withOpacity(0.08),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative background gradient (top-right glow)
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Top Row: Badge & Flag
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary.withOpacity(0.5)),
                        ),
                        child: const Text(
                          'TIPSTER',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Text(tipster.flag, style: const TextStyle(fontSize: 20)),
                    ],
                  ),
                  
                  // Center: Avatar & DisplayName
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Avatar(tipster: tipster, size: 56),
                        const SizedBox(height: 8),
                        Text(
                          tipster.displayName.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.foreground,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          tipster.winRateDisplay,
                          style: const TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.profit,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom: Stats Trio
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _FUTStat(label: 'WIN%', value: tipster.winRateDisplay),
                      _FUTStat(label: 'PICKS', value: '${tipster.totalPicks}'),
                      _FUTStat(label: 'STREAK', value: '🔥${tipster.currentStreak}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // W/L/D History Tracker (UHD colors)
                  _WLDRow(history: 'WWLWWWWDWW'),
                  const SizedBox(height: 12),
                  
                  // Follow Button
                  FollowButton(tipster: tipster, isFullWidth: true),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}

class _StandardTipsterCard extends StatelessWidget {
  const _StandardTipsterCard({required this.tipster, this.onTap});
  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => context.push('/predict/tipster/${tipster.userId}', extra: tipster),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.surface3),
        ),
        child: Row(
          children: [
            _Avatar(tipster: tipster, size: 54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tipster.displayName,
                    style: const TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      color: AppColors.foreground,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    tipster.roleLabel,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            FollowButton(tipster: tipster),
          ],
        ),
      ),
    );
  }
}

class _FUTStat extends StatelessWidget {
  const _FUTStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            color: AppColors.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.foreground,
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.tipster, required this.size});
  final TipsterProfile tipster;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: tipster.isVerified ? AppColors.warning : AppColors.surface3,
          width: 2,
        ),
        image: tipster.avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(tipster.avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
        color: AppColors.surface3,
      ),
      alignment: Alignment.center,
      child: tipster.avatarUrl == null
          ? Text(
              tipster.displayName[0].toUpperCase(),
              style: TextStyle(
                color: AppColors.foreground,
                fontSize: size * 0.4,
                fontWeight: FontWeight.bold,
              )
            : null,
      ),
    );
  }
}

class _WLDRow extends StatelessWidget {
  const _WLDRow({required this.history});
  final String history;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: history.split('').map((char) {
        Color color;
        switch (char.toUpperCase()) {
          case 'W': color = AppColors.profit; break;
          case 'L': color = AppColors.loss; break;
          case 'D': color = AppColors.warning; break;
          default: color = AppColors.mutedForeground;
        }
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          alignment: Alignment.center,
          child: Text(
            char.toUpperCase(),
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        );
      }).toList(),
    );
  }
}
