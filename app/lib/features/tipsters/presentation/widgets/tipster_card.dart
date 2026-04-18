import 'package:flutter/material.dart';
import '../../../../core/models/tipster_profile.dart';
import '../../../../core/theme/app_colors.dart';
import '../../profile/presentation/screens/profile_screen.dart';
import 'follow_button.dart';

class TipsterCard extends StatelessWidget {
  const TipsterCard({super.key, required this.tipster, this.onTap});

  final TipsterProfile tipster;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProfileScreen(userId: tipster.userId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: tipster.isVerified
                ? AppColors.roleTipster.withOpacity(0.3)
                : AppColors.surface3,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                _Avatar(tipster: tipster),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              tipster.displayName,
                              style: const TextStyle(
                                color: AppColors.foreground,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(tipster.flag, style: const TextStyle(fontSize: 16)),
                          if (tipster.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified,
                                color: AppColors.roleTipster, size: 16),
                          ],
                        ],
                      ),
                      Text(
                        tipster.roleLabel,
                        style: TextStyle(
                          color: _roleColor(tipster.role),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                FollowButton(tipster: tipster),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(label: 'ROI', value: tipster.roiDisplay, isPositive: (tipster.roiLifetime ?? 0) >= 0),
                _StatItem(label: 'WIN RATE', value: tipster.winRateDisplay),
                _StatItem(label: 'STREAK', value: '${tipster.currentStreak}', isHighlight: tipster.currentStreak > 3),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _roleColor(String? role) {
    switch (role) {
      case 'verified_tipster':
        return AppColors.roleTipster;
      case 'sponsor':
        return AppColors.roleSponsor;
      case 'founder':
        return AppColors.roleFounder;
      case 'premium':
        return AppColors.rolePremium;
      default:
        return AppColors.mutedForeground;
    }
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.tipster});
  final TipsterProfile tipster;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: tipster.isVerified ? AppColors.roleTipster : AppColors.surface3,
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
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    this.isPositive,
    this.isHighlight = false,
  });

  final String label;
  final String value;
  final bool? isPositive;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 10,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isHighlight
                ? AppColors.primary
                : (isPositive == null
                    ? AppColors.foreground
                    : (isPositive! ? AppColors.profit : AppColors.loss)),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
