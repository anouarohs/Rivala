import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/core/utils/performance_utils.dart';
import 'follow_button.dart';

class TipsterCard extends StatelessWidget {
  const TipsterCard({super.key, required this.tipster, this.onTap});
  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isElite = tipster.isVerified || (tipster.winRateLifetime ?? 0) >= 0.75;

    return ArenaCard(
      margin: const EdgeInsets.only(bottom: 16),
      onTap: onTap ?? () => context.push('/predict/tipster/${tipster.userId}', extra: tipster),
      borderColor: isElite ? AppColors.primary.withOpacity(0.5) : AppColors.surfaceHover,
      glowColor: isElite ? AppColors.primary.withOpacity(0.1) : null,
      child: Column(
        children: [
          _buildHeader(context, isElite),
          const SizedBox(height: 16),
          _buildBody(),
          const SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    ).animate(onPlay: (c) => isElite ? c.repeat() : null).shimmer(duration: 3.seconds, delay: 2.seconds, color: AppColors.primary.withOpacity(0.15));
  }

  Widget _buildHeader(BuildContext context, bool isElite) {
    return Row(
      children: [
        _AvatarUHD(tipster: tipster, size: 50, isElite: isElite),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tipster.displayName.toUpperCase(),
                style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.w900, fontSize: 16, fontFamily: 'SpaceGrotesk', letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(tipster.flag, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 6),
                  Text(
                    tipster.roleLabel.toUpperCase(),
                    style: const TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono', letterSpacing: 1),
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

  Widget _buildBody() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _FUTStatUHD(label: 'WIN RATE', value: tipster.winRateDisplay, color: AppColors.profit),
        _buildDivider(),
        _FUTStatUHD(label: 'PICKS', value: '${tipster.totalPicks}', color: AppColors.foreground),
        _buildDivider(),
        _FUTStatUHD(label: 'STREAK', value: '🔥 ${tipster.currentStreak}', color: AppColors.warning),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('RECENTS', style: TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontFamily: 'JetBrainsMono')),
          _WLDRowUHD(history: 'WWLWWW'),
        ],
      ),
    );
  }

  Widget _buildDivider() => Container(width: 1, height: 24, color: Colors.white.withOpacity(0.05));
}

class _AvatarUHD extends StatelessWidget {
  const _AvatarUHD({required this.tipster, required this.size, required this.isElite});
  final TipsterProfile tipster;
  final double size;
  final bool isElite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isElite ? AppColors.primary : AppColors.surfaceHover, width: 2),
        boxShadow: isElite ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 10)] : null,
      ),
      child: ClipOval(
        child: tipster.avatarUrl != null ? Image.network(tipster.avatarUrl!, fit: BoxFit.cover) : Container(color: AppColors.surface3, child: Center(child: Text(tipster.displayName[0], style: const TextStyle(color: AppColors.foreground, fontWeight: FontWeight.bold)))),
      ),
    );
  }
}

class _FUTStatUHD extends StatelessWidget {
  const _FUTStatUHD({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedForeground, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'JetBrainsMono')),
      ],
    );
  }
}

class _WLDRowUHD extends StatelessWidget {
  const _WLDRowUHD({required this.history});
  final String history;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: history.split('').map((char) {
        final color = char == 'W' ? AppColors.profit : (char == 'L' ? AppColors.loss : AppColors.warning);
        return Container(
          margin: const EdgeInsets.only(left: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds, delay: 1.seconds);
      }).toList(),
    );
  }
}
