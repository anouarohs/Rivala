import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';
import 'package:rivala/features/profile/data/cosmetics_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/premium_chip.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// v18.3.14 — Cosmetic Ladder (the S91 fair-economy coin sink UI).
///
/// Renders the server-authoritative `cosmetics` catalog (0135) with Buy /
/// Owned states. Price + auth enforced server-side by `unlock_cosmetic`.
/// "Expression, never rank" — cosmetics never touch the leaderboard.
class CosmeticLadderScreen extends ConsumerStatefulWidget {
  const CosmeticLadderScreen({super.key});

  @override
  ConsumerState<CosmeticLadderScreen> createState() =>
      _CosmeticLadderScreenState();
}

class _CosmeticLadderScreenState extends ConsumerState<CosmeticLadderScreen> {
  String? _buyingId;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(cosmeticsCatalogProvider);

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'cosmetics.title'.tr(),
          style: BrandTypography.display(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.foreground,
          ),
        ),
      ),
      body: catalog.when(
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: List.generate(
            5,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerCard(height: 84),
            ),
          ),
        ),
        error: (_, __) => _Empty(text: 'cosmetics.error'.tr()),
        data: (items) {
          if (items.isEmpty) return _Empty(text: 'cosmetics.empty'.tr());
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: items.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return const _FairnessBanner();
              final c = items[i - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CosmeticRow(
                  cosmetic: c,
                  busy: _buyingId == c.id,
                  onBuy: () => _buy(c),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _buy(Cosmetic c) async {
    if (_buyingId != null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface2,
        title: Text(
          'cosmetics.buy_confirm_title'.tr(),
          style: const TextStyle(color: AppColors.primary),
        ),
        content: Text(
          'cosmetics.buy_confirm_body'.tr(
            namedArgs: {'name': c.localizedName(ctx), 'price': '${c.price}'},
          ),
        ),
        actions: [
          RivalaButton(
            label: 'cosmetics.cancel'.tr(),
            variant: RivalaButtonVariant.ghost,
            tone: AppColors.mutedForeground,
            size: RivalaButtonSize.small,
            expand: false,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          RivalaButton(
            label: 'cosmetics.buy'.tr(),
            size: RivalaButtonSize.small,
            expand: false,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _buyingId = c.id);
    unawaited(HapticFeedback.selectionClick());
    final result = await ref.read(cosmeticsRepositoryProvider).unlock(c.id);
    if (!mounted) return;
    result.match(
      (failure) {
        unawaited(HapticFeedback.lightImpact());
        final insufficient = failure.message.contains('INSUFFICIENT');
        RivalaSnackbar.error(
          context,
          insufficient
              ? 'cosmetics.insufficient'.tr()
              : 'cosmetics.error'.tr(),
        );
      },
      (_) {
        unawaited(HapticFeedback.mediumImpact());
        ref.invalidate(cosmeticsCatalogProvider);
        RivalaSnackbar.success(
          context,
          'cosmetics.bought'.tr(namedArgs: {'name': c.localizedName(context)}),
        );
      },
    );
    if (mounted) setState(() => _buyingId = null);
  }
}

/// "Expression · never rank" reassurance banner.
class _FairnessBanner extends StatelessWidget {
  const _FairnessBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.balance_rounded,
              color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'cosmetics.fairness'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CosmeticRow extends StatelessWidget {
  const _CosmeticRow({
    required this.cosmetic,
    required this.busy,
    required this.onBuy,
  });

  final Cosmetic cosmetic;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final accent = _rarityColor(cosmetic.rarity);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 12,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        children: [
          // Preview: rarity-ringed circle + kind glyph (premium frame proxy
          // until the designer raster/Lottie frames land).
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                      accent.withValues(alpha: 0.28), AppColors.surface3),
                  AppColors.surface3,
                ],
              ),
              border: Border.all(color: accent, width: 2),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: -3,
                ),
              ],
            ),
            child: Icon(_kindGlyph(cosmetic.kind), color: accent, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PremiumChip(
                  label: 'cosmetics.rarity.${cosmetic.rarity}'.tr(),
                  accent: accent,
                  compact: true,
                ),
                const SizedBox(height: 6),
                Text(
                  cosmetic.localizedName(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BrandTypography.display(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.goldBrand, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      '${cosmetic.price}',
                      style: BrandTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldBrand,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _StateButton(cosmetic: cosmetic, busy: busy, onBuy: onBuy),
        ],
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  const _StateButton({
    required this.cosmetic,
    required this.busy,
    required this.onBuy,
  });

  final Cosmetic cosmetic;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    if (cosmetic.owned) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.profit.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.profit.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, size: 14, color: AppColors.profit),
            const SizedBox(width: 4),
            Text(
              'cosmetics.owned'.tr(),
              style: BrandTypography.mono(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: AppColors.profit,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      );
    }
    return GestureDetector(
      onTap: busy ? null : onBuy,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: busy
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : Text(
                'cosmetics.buy'.tr(),
                style: BrandTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: AppColors.background,
                  letterSpacing: 0.6,
                ),
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
        ),
      ),
    );
  }
}

Color _rarityColor(String rarity) {
  switch (rarity) {
    case 'legendary':
      return AppColors.goldBrand;
    case 'epic':
      return AppColors.warning;
    case 'rare':
      return AppColors.primary;
    default: // common
      return AppColors.mutedForeground;
  }
}

IconData _kindGlyph(String kind) {
  switch (kind) {
    case 'mascot':
      return Icons.pets_rounded;
    case 'banner':
      return Icons.flag_rounded;
    case 'avatar':
      return Icons.face_rounded;
    case 'badge':
      return Icons.military_tech_rounded;
    default: // frame
      return Icons.filter_frames_rounded;
  }
}
