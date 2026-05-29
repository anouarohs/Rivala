import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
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

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child:
                Container(color: AppColors.background.withValues(alpha: 0.5)),
          ),
        ),
        title: Text(
          'avatar_shop.app_bar_title'.tr().toUpperCase(),
          style: BrandTypography.display(
            color: AppColors.foreground,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          _buildCoinDisplay(balanceAsync.valueOrNull ?? 0),
        ],
      ),
      body: ownedAsync.when(
        data: (owned) => _buildGrid(context, ref, avatars, owned, user.id),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => EmptyStateWidget(
            icon: Icons.error_outline,
            title: 'avatar_shop.error_title'.tr(),
            subtitle: 'avatar_shop.error_subtitle'.tr()),
      ),
    );
  }

  Widget _buildCoinDisplay(int balance) {
    return Container(
      margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Text(
            '$balance',
            style: BrandTypography.mono(
              color: AppColors.foreground,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }

  Widget _buildGrid(BuildContext context, WidgetRef ref,
      List<AvatarMetadata> avatars, List<String> owned, String userId) {
    // Current active avatar (simulated or from profile)
    final profile = ref.watch(profileProvider(userId)).valueOrNull;
    final activeId = profile?.avatarId;

    return GridView.builder(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 150),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: avatars.length,
      itemBuilder: (context, index) {
        final avatar = avatars[index];
        final isOwned = owned.contains(avatar.id);
        final isActive = avatar.id == activeId;

        return _AvatarCardUHD(
          avatar: avatar,
          isOwned: isOwned,
          isActive: isActive,
          onTap: () => _handleTap(context, ref, avatar, isOwned, userId),
        )
            .animate()
            .fadeIn(delay: (index * 40).ms)
            .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
      },
    ).animate().fadeIn(duration: 800.ms);
  }

  Future<void> _handleTap(BuildContext context, WidgetRef ref,
      AvatarMetadata avatar, bool isOwned, String userId) async {
    if (isOwned) {
      await ref
          .read(avatarRepositoryProvider)
          .setActiveAvatar(userId, avatar.id);
      ref.invalidate(profileProvider(userId)); // Force UHD Sync
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'avatar_shop.activated'.tr(namedArgs: {'name': avatar.name}),
            ),
          ),
        );
      }
    } else {
      _showPurchaseDialog(context, ref, avatar, userId);
    }
  }

  void _showPurchaseDialog(BuildContext context, WidgetRef ref,
      AvatarMetadata avatar, String userId) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('avatar_shop.unlock_header'.tr(),
                style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2)),
            const SizedBox(height: 16),
            Text(avatar.name.toUpperCase(),
                style: BrandTypography.display(
                  color: AppColors.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                )),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.toll, color: AppColors.primary, size: 24),
                const SizedBox(width: 12),
                Text('${avatar.price}',
                    style: BrandTypography.mono(
                      color: AppColors.foreground,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    )),
              ],
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () async {
                  await ref.read(avatarRepositoryProvider).unlockAvatar(
                      userId: userId, avatarId: avatar.id, price: avatar.price);
                  if (context.mounted) {
                    ref.invalidate(ownedAvatarsProvider(userId));
                    ref.invalidate(profileProvider(
                        userId)); // Update active avatar if it was changed or just to sync
                    Navigator.pop(context);
                  }
                },
                child: Text('avatar_shop.confirm_purchase'.tr(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _AvatarCardUHD extends StatelessWidget {
  const _AvatarCardUHD(
      {required this.avatar,
      required this.isOwned,
      required this.isActive,
      required this.onTap});
  final AvatarMetadata avatar;
  final bool isOwned;
  final bool isActive;
  final VoidCallback onTap;

  Color _getRarityColor(String rarity) {
    switch (rarity) {
      case 'rare':
        return AppColors.accent;
      case 'epic':
        return AppColors.rarityEpic;
      case 'iconic':
        return AppColors.goldIconic;
      default:
        return AppColors.mutedForeground.withValues(alpha: 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(avatar.rarity);
    final isIconic = avatar.rarity == 'iconic';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface2.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.primary
                : (isOwned
                    ? AppColors.surfaceHover
                    : rarityColor.withValues(alpha: 0.3)),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 20)
                ]
              : (isIconic
                  ? [
                      BoxShadow(
                          color: rarityColor.withValues(alpha: 0.1),
                          blurRadius: 20)
                    ]
                  : null),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: RivalaAvatar(
                        size: 75,
                        avatarId: avatar.id,
                        showFrame: isOwned,
                        isActive: isActive),
                  ),
                  if (!isOwned)
                    Positioned.fill(
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.1),
                            child: Center(
                                child: Icon(Icons.lock_outline,
                                    color: rarityColor.withValues(alpha: 0.6),
                                    size: 24)),
                          ),
                        ),
                      ),
                    ),
                  // Rarity Tag
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: rarityColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: rarityColor.withValues(alpha: 0.4))),
                      child: Text(avatar.rarity.toUpperCase(),
                          style: TextStyle(
                              color: rarityColor,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1)),
                    ),
                  ),
                  // Equipped Badge
                  if (isActive)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 4)
                            ]),
                        child: Text('avatar_shop.badge_equipped'.tr(),
                            style: const TextStyle(
                                color: AppColors.background,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1)),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.3),
                  border: Border(
                      top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.05)))),
              child: Column(
                children: [
                  Text(avatar.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: BrandTypography.display(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      )),
                  const SizedBox(height: 8),
                  if (!isOwned)
                    _PriceDisplay(price: avatar.price)
                  else if (isActive)
                    Text('avatar_shop.label_active'.tr(),
                        style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            letterSpacing: 1.5))
                  else
                    Text('avatar_shop.label_owned'.tr(),
                        style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            color: AppColors.mutedForeground
                                .withValues(alpha: 0.7),
                            letterSpacing: 1)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceDisplay extends StatelessWidget {
  const _PriceDisplay({required this.price});
  final int price;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.toll, color: AppColors.primary, size: 14),
        const SizedBox(width: 6),
        Text('$price',
            style: BrandTypography.mono(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.foreground,
            )),
      ],
    );
  }
}

// Custom MainValue to avoid conflict with Flutter's MainAxisAlignment if needed
class MainValue {
  static const MainAxisAlignment center = MainAxisAlignment.center;
}
