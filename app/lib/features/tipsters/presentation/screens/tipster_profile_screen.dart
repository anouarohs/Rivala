import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';

class TipsterProfileScreen extends ConsumerStatefulWidget {
  const TipsterProfileScreen({required this.userId, super.key});
  final String userId;

  @override
  ConsumerState<TipsterProfileScreen> createState() => _TipsterProfileScreenState();
}

class _TipsterProfileScreenState extends ConsumerState<TipsterProfileScreen> {
  bool _isFollowingLoading = false;

  Future<void> _toggleFollow(TipsterProfile tipster) async {
    setState(() => _isFollowingLoading = true);
    try {
      final repo = ref.read(tipsterRepositoryProvider);
      if (tipster.isFollowedByMe) {
        await repo.unfollowTipster(tipster.userId);
      } else {
        await repo.followTipster(tipster.userId);
      }
      // Refresh the profile data
      ref.invalidate(tipsterProfileProvider(widget.userId));
    } finally {
      setState(() => _isFollowingLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipsterAsync = ref.watch(tipsterProfileProvider(widget.userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.foreground),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Profil Tipster',
          style: TextStyle(
            color: AppColors.foreground,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: tipsterAsync.when(
        data: (tipster) => tipster == null
            ? const Center(child: Text('Tipster non trouvé', style: TextStyle(color: Colors.white)))
            : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHero(tipster),
                    const SizedBox(height: 24),
                    _buildStats(tipster),
                    const SizedBox(height: 24),
                    _buildActions(tipster),
                    const SizedBox(height: 32),
                    _buildRecentPicksHeader(),
                    _buildRecentPicksList(tipster),
                  ],
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, __) => Center(child: Text('Erreur: $e', style: const TextStyle(color: AppColors.loss))),
      ),
    );
  }

  Widget _buildHero(TipsterProfile tipster) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.surface,
            backgroundImage: tipster.avatarUrl != null ? NetworkImage(tipster.avatarUrl!) : null,
            child: tipster.avatarUrl == null
                ? const Icon(Icons.person, size: 50, color: AppColors.mutedForeground)
                : null,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                tipster.displayName,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Text(tipster.flag, style: const TextStyle(fontSize: 18)),
              if (tipster.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified, color: AppColors.primary, size: 20),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '@${tipster.username}',
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getDivisionColor(tipster.division ?? 'rookie').withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _getDivisionColor(tipster.division ?? 'rookie').withOpacity(0.5)),
            ),
            child: Text(
              tipster.divisionLabel.toUpperCase(),
              style: TextStyle(
                color: _getDivisionColor(tipster.division ?? 'rookie'),
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          if (tipster.pitch != null) ...[
            const SizedBox(height: 16),
            Text(
              tipster.pitch!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryForeground,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(TipsterProfile tipster) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _StatItem(label: 'WIN RATE', value: tipster.winRateDisplay),
          const SizedBox(width: 12),
          _StatItem(label: 'ROI', value: tipster.roiDisplay, color: _getROIColor(tipster.roiLifetime ?? 0)),
          const SizedBox(width: 12),
          _StatItem(label: 'PICKS', value: '${tipster.totalPicks}'),
        ],
      ),
    );
  }

  Widget _buildActions(TipsterProfile tipster) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isFollowingLoading ? null : () => _toggleFollow(tipster),
              style: ElevatedButton.styleFrom(
                backgroundColor: tipster.isFollowedByMe ? AppColors.surface : AppColors.primary,
                foregroundColor: tipster.isFollowedByMe ? AppColors.foreground : AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isFollowingLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      tipster.isFollowedByMe ? 'SUIVI' : 'SUIVRE',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),
          if (tipster.telegramUrl != null || tipster.whatsappUrl != null) ...[
            const SizedBox(width: 12),
            _buildSocialChip(Icons.send, AppColors.primary),
          ],
        ],
      ),
    );
  }

  Widget _buildSocialChip(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildRecentPicksHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'DERNIÈRES PRÉDICTIONS',
          style: TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentPicksList(TipsterProfile tipster) {
    // [TODO] Implementation of pick list widget
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Text('Aucune prédiction récente visible', style: TextStyle(color: AppColors.mutedForeground)),
    );
  }

  Color _getDivisionColor(String division) {
    switch (division) {
      case 'rookie': return const Color(0xFF78848F);
      case 'starter': return const Color(0xFF3B82F6);
      case 'captain': return const Color(0xFF10B981);
      case 'ultra': return const Color(0xFF7C3AED);
      case 'elite': return const Color(0xFFD4AF37);
      case 'legend': return const Color(0xFFBE123C);
      case 'icon': return const Color(0xFFD4AF37);
      default: return AppColors.mutedForeground;
    }
  }

  Color _getROIColor(double roi) {
    if (roi > 0) return AppColors.profit;
    if (roi < 0) return AppColors.loss;
    return AppColors.foreground;
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.mutedForeground, fontSize: 10, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color ?? AppColors.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                fontFamily: 'SpaceGrotesk',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data Provider ────────────────────────────────────────────────────────────

final tipsterProfileProvider = FutureProvider.family<TipsterProfile?, String>((ref, userId) {
  return ref.watch(tipsterRepositoryProvider).getTipsterProfile(userId);
});
