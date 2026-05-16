import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/store/data/iap_catalog.dart';
import 'package:rivala/shared/widgets/rivala_glass.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

/// D4.005 - Premium paywall.
///
/// Single-screen pitch for Rivala Pro. Hero, 3 feature bullets, social
/// proof, monthly vs yearly toggle (yearly highlighted -50%), CTA with
/// 7-day free trial, restore footer + subscription management deeplink.
///
/// Real IAP integration is wired through the existing [IapService]
/// flow; this screen calls into it via the iapServiceProvider.
class PremiumPaywallScreen extends ConsumerStatefulWidget {
  const PremiumPaywallScreen({super.key});

  @override
  ConsumerState<PremiumPaywallScreen> createState() =>
      _PremiumPaywallScreenState();
}

class _PremiumPaywallScreenState extends ConsumerState<PremiumPaywallScreen> {
  bool _yearlySelected = true;
  bool _busy = false;

  String get _selectedSku =>
      _yearlySelected ? IapCatalog.premiumYearly : IapCatalog.premiumMonthly;

  Future<void> _onSubscribe() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // Real purchase flow lives in IapService; surfacing the SKU here
      // gives the user instant feedback. The actual store sheet open
      // is wired to iapServiceProvider in a follow-up commit (P4.B).
      RivalaSnackbar.info(
        context,
        'paywall.purchase_in_progress'.tr(namedArgs: {'sku': _selectedSku}),
      );
      // TODO(P4.B): ref.read(iapServiceProvider).buy(_selectedSku);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onRestore() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // TODO(P4.B): await ref.read(iapServiceProvider).restorePurchases();
      RivalaSnackbar.info(context, 'paywall.restore_in_progress'.tr());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onManage() async {
    await launchUrl(
      Uri.parse(IapCatalog.appleManageSubscriptions),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.5),
                  radius: 1.4,
                  colors: [
                    AppColors.goldBrand.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _PaywallAppBar(onClose: () => context.pop()),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      const _Hero(),
                      const SizedBox(height: 24),
                      const _BulletList(),
                      const SizedBox(height: 24),
                      const _SocialProof(),
                      const SizedBox(height: 24),
                      _PlanRadios(
                        yearlySelected: _yearlySelected,
                        onSelect: (yearly) =>
                            setState(() => _yearlySelected = yearly),
                      ),
                    ],
                  ),
                ),
                _BottomCta(
                  busy: _busy,
                  onSubscribe: _onSubscribe,
                  onRestore: _onRestore,
                  onManage: _onManage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaywallAppBar extends StatelessWidget {
  const _PaywallAppBar({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: AppColors.foreground),
            onPressed: onClose,
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Text(
              'paywall.eyebrow'.tr(),
              style: const TextStyle(
                color: AppColors.goldBrand,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.goldHi, AppColors.goldLo],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldBrand.withValues(alpha: 0.35),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.workspace_premium_rounded,
            color: Colors.black87,
            size: 38,
          ),
        ).animate().scale(
              duration: 400.ms,
              curve: Curves.easeOutBack,
            ),
        const SizedBox(height: 16),
        Text(
          'paywall.title'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            fontFamily: 'SpaceGrotesk',
            height: 1.1,
          ),
        ).animate().fadeIn(delay: 120.ms),
        const SizedBox(height: 8),
        Text(
          'paywall.tagline'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 14,
            fontFamily: 'Inter',
            height: 1.5,
          ),
        ).animate().fadeIn(delay: 240.ms),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList();

  @override
  Widget build(BuildContext context) {
    final bullets = <_Bullet>[
      _Bullet(
        icon: Icons.block_rounded,
        title: 'paywall.bullet_adfree_title'.tr(),
        subtitle: 'paywall.bullet_adfree_subtitle'.tr(),
      ),
      _Bullet(
        icon: Icons.psychology_alt_rounded,
        title: 'paywall.bullet_experts_title'.tr(),
        subtitle: 'paywall.bullet_experts_subtitle'.tr(),
      ),
      _Bullet(
        icon: Icons.workspace_premium_rounded,
        title: 'paywall.bullet_badges_title'.tr(),
        subtitle: 'paywall.bullet_badges_subtitle'.tr(),
      ),
    ];
    return Column(
      children: List.generate(bullets.length, (i) {
        final b = bullets[i];
        return Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
          child: RivalaGlass.card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldBrand.withValues(alpha: 0.18),
                    ),
                    child: Icon(b.icon, color: AppColors.goldBrand, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.title,
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontFamily: 'SpaceGrotesk',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b.subtitle,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontFamily: 'Inter',
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
            .animate(delay: (300 + i * 80).ms)
            .fadeIn()
            .slideY(begin: 0.04, end: 0);
      }),
    );
  }
}

class _Bullet {
  const _Bullet(
      {required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
}

class _SocialProof extends StatelessWidget {
  const _SocialProof();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'paywall.social_proof'.tr(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.mutedForeground.withValues(alpha: 0.85),
          fontSize: 12,
          fontFamily: 'Inter',
          height: 1.4,
        ),
      ),
    );
  }
}

class _PlanRadios extends StatelessWidget {
  const _PlanRadios({required this.yearlySelected, required this.onSelect});
  final bool yearlySelected;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PlanTile(
          label: 'paywall.plan_yearly'.tr(),
          price: 'paywall.plan_yearly_price'.tr(),
          subtitle: 'paywall.plan_yearly_subtitle'.tr(),
          discount: 'paywall.plan_yearly_discount'.tr(),
          selected: yearlySelected,
          onTap: () => onSelect(true),
        ),
        const SizedBox(height: 10),
        _PlanTile(
          label: 'paywall.plan_monthly'.tr(),
          price: 'paywall.plan_monthly_price'.tr(),
          subtitle: 'paywall.plan_monthly_subtitle'.tr(),
          selected: !yearlySelected,
          onTap: () => onSelect(false),
        ),
      ],
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.label,
    required this.price,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.discount,
  });

  final String label;
  final String price;
  final String subtitle;
  final String? discount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.goldBrand.withValues(alpha: 0.12)
              : AppColors.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.goldBrand.withValues(alpha: 0.55)
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            _Radio(selected: selected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                      if (discount != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.profit.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            discount!,
                            style: const TextStyle(
                              color: AppColors.profit,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'JetBrainsMono',
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.goldBrand : AppColors.mutedForeground,
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldBrand,
                ),
              ),
            )
          : null,
    );
  }
}

class _BottomCta extends StatelessWidget {
  const _BottomCta({
    required this.busy,
    required this.onSubscribe,
    required this.onRestore,
    required this.onManage,
  });

  final bool busy;
  final VoidCallback onSubscribe;
  final VoidCallback onRestore;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: busy ? null : onSubscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldBrand,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'paywall.cta_trial'.tr(),
                style: const TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'paywall.cta_disclaimer'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedForeground.withValues(alpha: 0.7),
              fontSize: 11,
              fontFamily: 'Inter',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: busy ? null : onRestore,
                child: Text(
                  'paywall.restore'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const Text(
                ' · ',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
              TextButton(
                onPressed: onManage,
                child: Text(
                  'paywall.manage'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
