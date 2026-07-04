import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/services/responsible_play_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/rivala_dialog.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// D3.020 / D3.021 / D3.022 / D3.050 - Responsible Play settings screen.
///
/// Single screen that surfaces all opt-in guardrails. This is the
/// "ethical declaration page" referenced by D3.050 - we put every
/// monetization-friction lever in one obvious place so users can find
/// them without digging into nested menus.
class ResponsiblePlayScreen extends ConsumerStatefulWidget {
  const ResponsiblePlayScreen({super.key});

  @override
  ConsumerState<ResponsiblePlayScreen> createState() =>
      _ResponsiblePlayScreenState();
}

class _ResponsiblePlayScreenState extends ConsumerState<ResponsiblePlayScreen> {
  @override
  Widget build(BuildContext context) {
    final service = ref.watch(responsiblePlayServiceProvider);
    final spendingEnabled = service.spendingLimitEnabled;
    final spendingCapDh = service.spendingDailyCapCents / 100;
    final spentDh = service.spendingSpentTodayCents / 100;
    final exclusionUntil = service.selfExclusionUntil;
    final sessionCapMin = service.sessionDailyCapMinutes;

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'responsible_play.title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
        children: [
          // Intro card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.30),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined,
                    color: AppColors.primary, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'responsible_play.intro'.tr(),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 13,
                      height: 1.4,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Spending limit
          _SectionHeader('responsible_play.spending_section'.tr()),
          SwitchListTile(
            value: spendingEnabled,
            onChanged: (v) async {
              await service.setSpendingLimit(enabled: v);
              setState(() {});
            },
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'responsible_play.spending_toggle'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              spendingEnabled
                  ? 'responsible_play.spending_active'.tr(namedArgs: {
                      'spent': spentDh.toStringAsFixed(0),
                      'cap': spendingCapDh.toStringAsFixed(0),
                    })
                  : 'responsible_play.spending_subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
              ),
            ),
          ),
          if (spendingEnabled)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'responsible_play.spending_cap_label'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                ),
              ),
              trailing: Text(
                '${spendingCapDh.toStringAsFixed(0)} MAD',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => _pickSpendingCap(service),
            ),

          const SizedBox(height: 24),

          // Self-exclusion
          _SectionHeader('responsible_play.exclusion_section'.tr()),
          if (exclusionUntil != null)
            _ExclusionActiveCard(until: exclusionUntil)
          else ...[
            _OutlineButton(
              label: 'responsible_play.exclude_7d'.tr(),
              onTap: () => _confirmExclusion(service, const Duration(days: 7)),
            ),
            const SizedBox(height: 8),
            _OutlineButton(
              label: 'responsible_play.exclude_30d'.tr(),
              onTap: () => _confirmExclusion(service, const Duration(days: 30)),
            ),
          ],

          const SizedBox(height: 24),

          // Session cap
          _SectionHeader('responsible_play.session_section'.tr()),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'responsible_play.session_cap_label'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              'responsible_play.session_cap_subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
              ),
            ),
            trailing: DropdownButton<int>(
              value: sessionCapMin,
              dropdownColor: AppColors.surface2,
              underline: const SizedBox.shrink(),
              items: const [60, 90, 120, 180, 240]
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(
                        '${m}m',
                        style: const TextStyle(color: AppColors.primary),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) async {
                if (v == null) return;
                await service.setSessionDailyCapMinutes(v);
                setState(() {});
              },
            ),
          ),

          const SizedBox(height: 32),

          // Help link
          Center(
            child: TextButton(
              onPressed: () {
                RivalaSnackbar.info(
                  context,
                  'responsible_play.help_message'.tr(),
                );
              },
              child: Text(
                'responsible_play.help_link'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickSpendingCap(ResponsiblePlayService service) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surface3,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            for (final cap in const [20, 50, 100, 200, 500])
              ListTile(
                title: Text(
                  '$cap MAD',
                  style: const TextStyle(color: AppColors.foreground),
                ),
                trailing: service.spendingDailyCapCents == cap * 100
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(cap * 100),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    if (picked != null) {
      await service.setSpendingLimit(enabled: true, dailyCapCents: picked);
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirmExclusion(
      ResponsiblePlayService service, Duration period) async {
    final days = period.inDays;
    final ok = await RivalaDialog.confirm(
      context,
      title: 'responsible_play.exclusion_confirm_title'.tr(),
      message: 'responsible_play.exclusion_confirm_message'
          .tr(namedArgs: {'days': '$days'}),
      confirmLabel: 'responsible_play.exclusion_confirm_cta'.tr(),
      cancelLabel: 'common.cancel'.tr(),
      destructive: true,
    );
    if (ok != true) return;
    await service.startSelfExclusion(period);
    if (mounted) setState(() {});
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(
            color: AppColors.destructive.withValues(alpha: 0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundColor: AppColors.destructive,
        ),
        child: Text(
          label,
          style: BrandTypography.display(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ExclusionActiveCard extends StatelessWidget {
  const _ExclusionActiveCard({required this.until});
  final DateTime until;

  @override
  Widget build(BuildContext context) {
    final remaining = until.difference(DateTime.now()).inDays;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.destructive.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.destructive.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              color: AppColors.destructive, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'responsible_play.exclusion_active_title'.tr(),
                  style: BrandTypography.display(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'responsible_play.exclusion_active_remaining'
                      .tr(namedArgs: {'days': '$remaining'}),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
