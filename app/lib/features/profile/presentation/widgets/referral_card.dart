import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_leaderboard_card.dart';
import 'package:rivala/features/profile/presentation/widgets/referral_progress_ring.dart';
import 'package:rivala/shared/widgets/rivala_share_action.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

class ReferralCard extends ConsumerStatefulWidget {
  const ReferralCard(
      {required this.referralCode, required this.isOwnProfile, super.key});
  final String? referralCode;
  final bool isOwnProfile;

  @override
  ConsumerState<ReferralCard> createState() => _ReferralCardState();
}

class _ReferralCardState extends ConsumerState<ReferralCard> {
  final TextEditingController _codeController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.isOwnProfile) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface2,
            AppColors.surface3.withValues(alpha: 0.5)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.people_alt_outlined,
                  color: AppColors.primary, size: 24),
              SizedBox(width: 12),
              Text(
                'Parrainage',
                style: TextStyle(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
              Spacer(),
              _Badge(label: 'COINS GRATUITS', color: Colors.amber),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Partage ton code avec tes amis. Tu gagnes 500 Coins, ton ami reçoit 200 Coins dès son premier pick gagné.',
            style: TextStyle(color: AppColors.mutedForeground, fontSize: 13),
          ),
          const SizedBox(height: 20),

          // Own Code Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceHover),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TON CODE',
                        style: TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      widget.referralCode ?? 'PIONNIER-001',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 1),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy,
                      color: AppColors.primary, size: 20),
                  onPressed: () {
                    unawaited(HapticFeedback.lightImpact());
                    Clipboard.setData(
                        ClipboardData(text: widget.referralCode ?? ''));
                    RivalaSnackbar.success(context, 'Code copié ! 📋');
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined,
                      color: AppColors.foreground, size: 20),
                  onPressed: () {
                    unawaited(HapticFeedback.selectionClick());
                    _shareReferral();
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // v18.1.3 — Progress ring showing the current user's confirmed
          // referrals vs the next milestone bonus. Animates on update.
          const ReferralProgressRing(),
          const SizedBox(height: 16),

          // v18.1.3 — Gamified leaderboard tile (top 5 all-time).
          // Per GrowSurf 2026: gamified leaderboards lift referral
          // volume by +45%.
          const ReferralLeaderboardCard(),

          const SizedBox(height: 20),
          const Divider(color: AppColors.surface3),
          const SizedBox(height: 12),

          // Enter Code Section
          const Text(
            'Tu as été parrainé ?',
            style: TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    hintText: 'Code promo / parrainage',
                    filled: true,
                    fillColor: AppColors.surface3,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  style: const TextStyle(
                      color: AppColors.foreground, fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _applyCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.foreground,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.background))
                    : const Text('APPLIQUER'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _shareReferral() async {
    final code = widget.referralCode;
    if (code == null || code.isEmpty) {
      RivalaSnackbar.warning(context, 'Code de parrainage indisponible');
      return;
    }
    await RivalaShareAction.share(
      context,
      ref,
      subject: 'Rejoins-moi sur Rivala',
      text: 'Rejoins-moi sur Rivala — pronos foot live, R-Coins gratuits. '
          'Utilise mon code $code et on gagne tous les deux : '
          'https://rivala.app/r/$code',
      errorFallback: 'Partage impossible',
    );
  }

  Future<void> _applyCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final supabase = ref.read(supabaseClientProvider);
      final response = await supabase.rpc<Map<String, dynamic>>(
        'apply_referral_code',
        params: {'p_code': code},
      );

      if (mounted) {
        unawaited(
          showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: AppColors.surface2,
              title: const Text('Succès ! 🎉',
                  style: TextStyle(color: AppColors.primary)),
              content: Text(
                  'Code appliqué avec succès. Tu as reçu ${response['bonus_received']} Coins !'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('SUPER')),
              ],
            ),
          ),
        );
        _codeController.clear();
      }
    } on Exception catch (e) {
      if (mounted) {
        RivalaSnackbar.error(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900),
      ),
    );
  }
}
