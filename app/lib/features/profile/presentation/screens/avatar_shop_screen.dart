import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';

class AvatarShopScreen extends ConsumerWidget {
  const AvatarShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseClientProvider).auth.currentUser;
    if (user == null) return const Scaffold();

    final avatars = ref.watch(avatarRepositoryProvider).getAvailableAvatars();
    final ownedAsync = ref.watch(ownedAvatarsProvider(user.id));
    final balanceAsync = ref.watch(watchCoinBalanceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'BOUTIQUE D''AVATARS',
          style: TextStyle(fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          _buildCoinDisplay(balanceAsync.valueOrNull ?? 0),
        ],
      ),
      body: ownedAsync.when(
        data: (owned) => _buildGrid(context, ref, avatars, owned, user.id),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildCoinDisplay(int balance) {
    return Container(
      margin: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll_outlined, color: AppColors.primary, size: 18),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: 300.ms,
            child: Text(
              '$balance',
              key: ValueKey(balance),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),
        ],
      ),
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

  Widget _buildGrid(
    BuildContext context,
    WidgetRef ref,
    List<AvatarMetadata> avatars,
    List<String> owned,
    String userId,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: avatars.length,
      itemBuilder: (context, index) {
        final avatar = avatars[index];
        final isOwned = owned.contains(avatar.id);

        return _AvatarCard(
          avatar: avatar,
          isOwned: isOwned,
          onTap: () => _handleTap(context, ref, avatar, isOwned, userId),
        )
            .animate()
            .fadeIn(delay: (index * 50).ms, duration: 400.ms)
            .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuad);
      },
    );
  }

  void _handleTap(
    BuildContext context,
    WidgetRef ref,
    AvatarMetadata avatar,
    bool isOwned,
    String userId,
  ) async {
    if (isOwned) {
      // Set as active
      await ref.read(avatarRepositoryProvider).setActiveAvatar(userId, avatar.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${avatar.name} activé !')),
        );
      }
    } else {
      // Show purchase confirmation
      _showPurchaseDialog(context, ref, avatar, userId);
    }
  }

  void _showPurchaseDialog(
    BuildContext context,
    WidgetRef ref,
    AvatarMetadata avatar,
    String userId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface2,
        title: Text('Débloquer ${avatar.name} ?'),
        content: Text('Prix : ${avatar.price} coins'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () async {
              try {
                await ref.read(avatarRepositoryProvider).unlockAvatar(
                      userId: userId,
                      avatarId: avatar.id,
                      price: avatar.price,
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ref.invalidate(ownedAvatarsProvider(userId));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            child: const Text('Acheter', style: TextStyle(color: AppColors.background)),
          ),
        ],
      ),
    );
  }
}

class _AvatarCard extends StatelessWidget {
  const _AvatarCard({
    required this.avatar,
    required this.isOwned,
    required this.onTap,
  });

  final AvatarMetadata avatar;
  final bool isOwned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOwned ? AppColors.primary.withOpacity(0.5) : Colors.white10,
            width: isOwned ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: RivalaAvatar(
                      size: 60,
                      avatarId: avatar.id,
                      showFrame: isOwned,
                      division: 'ultra', // Placeholder for concept
                    ),
                  ),
                  if (!isOwned)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black45,
                        child: const Icon(Icons.lock_outline, color: Colors.white, size: 24),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              color: Colors.black26,
              child: Column(
                children: [
                  Text(
                    avatar.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  if (!isOwned)
                    Row(
                      mainAxisAlignment: MainValue.center,
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${avatar.price}',
                          style: const TextStyle(fontSize: 12, color: Colors.amber),
                        ),
                      ],
                    )
                  else
                    const Text(
                      'DÉBLOQUÉ',
                      style: TextStyle(fontSize: 10, color: AppColors.primary),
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

// Custom MainValue to avoid conflict with Flutter's MainAxisAlignment if needed
class MainValue {
  static const MainAxisAlignment center = MainAxisAlignment.center;
}
