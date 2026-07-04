import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/constants/legal_versions.dart';
import 'package:rivala/core/preferences/user_preferences.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/rivala_dialog.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvents.profileSettingsOpened);
    });
  }

  @override
  Widget build(BuildContext context) {
    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          alignment: AlignmentDirectional.centerStart,
          icon: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.foreground, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'settings.title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _SectionHeader(title: 'settings.section_app'.tr()),
          _SettingTile(
            icon: Icons.language,
            label: 'settings.language'.tr(),
            trailing: Text(
              _getLanguageName(context.locale.languageCode),
              style: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
            onTap: () => _showLanguagePicker(context),
          ),
          _SettingTile(
            icon: Icons.notifications_none,
            label: 'settings.notifications'.tr(),
            subtitle: 'settings.notifications_subtitle'.tr(),
            trailing: Switch(
              value: true,
              onChanged: (_) => _showNextUpdate(context),
              activeThumbColor: AppColors.primary,
            ),
          ),
          _SettingTile(
            icon: Icons.sports_soccer,
            label: 'settings.goal_overlay'.tr(),
            subtitle: 'settings.goal_overlay_subtitle'.tr(),
            trailing: Switch(
              value: ref.watch(goalOverlayEnabledProvider),
              onChanged: (v) => ref
                  .read(goalOverlayEnabledProvider.notifier)
                  .setEnabled(enabled: v),
              activeThumbColor: AppColors.primary,
            ),
          ),
          _SettingTile(
            icon: Icons.volume_up_outlined,
            label: 'settings.sound_effects'.tr(),
            subtitle: 'settings.sound_effects_subtitle'.tr(),
            trailing: Switch(
              value: ref.watch(soundEffectsEnabledProvider),
              onChanged: (v) => ref
                  .read(soundEffectsEnabledProvider.notifier)
                  .setEnabled(enabled: v),
              activeThumbColor: AppColors.primary,
            ),
          ),
          _SettingTile(
            icon: Icons.vibration,
            label: 'settings.haptics'.tr(),
            subtitle: 'settings.haptics_subtitle'.tr(),
            trailing: Switch(
              value: ref.watch(hapticsEnabledProvider),
              onChanged: (v) => ref
                  .read(hapticsEnabledProvider.notifier)
                  .setEnabled(enabled: v),
              activeThumbColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 32),
          _SectionHeader(title: 'settings.section_about'.tr()),
          _SettingTile(
            icon: Icons.shield_outlined,
            label: 'settings.responsible_play'.tr(),
            subtitle: 'settings.responsible_play_subtitle'.tr(),
            onTap: () => context.push('/profile/responsible-play'),
          ),
          _SettingTile(
            icon: Icons.info_outline,
            label: 'settings.about'.tr(),
            onTap: () => _showNextUpdate(context),
          ),
          _SettingTile(
            icon: Icons.privacy_tip_outlined,
            label: 'settings.privacy_policy'.tr(),
            onTap: () => _openUrl(LegalVersions.privacyUrl),
          ),
          _SettingTile(
            icon: Icons.description_outlined,
            label: 'settings.terms'.tr(),
            onTap: () => _openUrl(LegalVersions.termsUrl),
          ),
          _SettingTile(
            icon: Icons.code_rounded,
            label: 'settings.licenses'.tr(),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Rivala',
              applicationVersion: '1.0.0',
            ),
          ),
          const SizedBox(height: 32),
          _SectionHeader(title: 'settings.section_account'.tr()),
          _SettingTile(
            icon: Icons.download_rounded,
            label: 'settings.export_data'.tr(),
            subtitle: 'settings.export_data_subtitle'.tr(),
            onTap: _onExportDataTap,
          ),
          _SettingTile(
            icon: Icons.delete_outline_rounded,
            label: 'settings.delete_account'.tr(),
            subtitle: 'settings.delete_account_subtitle'.tr(),
            trailing: const Icon(
              Icons.chevron_right,
              color: AppColors.destructive,
            ),
            onTap: _onDeleteAccountTap,
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              'Version 1.0.0 (MVP)',
              style: TextStyle(
                  color: AppColors.mutedForeground.withValues(alpha: 0.5),
                  fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'fr':
        return 'Français';
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      default:
        return 'Français';
    }
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.surface3,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            _LanguageOption(
              label: 'Français',
              isSelected: context.locale.languageCode == 'fr',
              onTap: () {
                context.setLocale(const Locale('fr'));
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              label: 'العربية',
              isSelected: context.locale.languageCode == 'ar',
              onTap: () {
                context.setLocale(const Locale('ar'));
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              label: 'English',
              isSelected: context.locale.languageCode == 'en',
              onTap: () {
                context.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showNextUpdate(BuildContext context) {
    RivalaSnackbar.info(context, 'settings.available_next_update'.tr());
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      RivalaSnackbar.error(
        context,
        'common.error_generic'.tr(),
        detail: url,
      );
    }
  }

  /// D8.019 - Trigger a GDPR Article 15 + 20 data export.
  ///
  /// 1. Confirm intent via RivalaDialog.
  /// 2. POST to export-user-data EF.
  /// 3. On 409 PENDING_REQUEST_EXISTS, show info snackbar pointing to status.
  /// 4. On 200, show success snackbar with the signed URL note.
  Future<void> _onExportDataTap() async {
    final ok = await RivalaDialog.confirm(
      context,
      title: 'settings.export_data_confirm_title'.tr(),
      message: 'settings.export_data_confirm_message'.tr(),
      confirmLabel: 'settings.export_data_confirm_cta'.tr(),
      cancelLabel: 'common.cancel'.tr(),
    );
    if (ok != true) return;
    if (!mounted) return;

    final supabase = ref.read(supabaseClientProvider);
    try {
      final response = await supabase.functions.invoke(
        'export-user-data',
        method: HttpMethod.post,
      );
      if (response.status == 409) {
        if (!mounted) return;
        RivalaSnackbar.info(
          context,
          'settings.export_data_pending'.tr(),
        );
        return;
      }
      if (response.status >= 400) {
        throw Exception('EF returned ${response.status}: ${response.data}');
      }
      if (!mounted) return;
      RivalaSnackbar.success(
        context,
        'settings.export_data_success'.tr(),
      );
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(
        context,
        'settings.export_data_error'.tr(),
        detail: e.toString(),
      );
    }
  }

  /// D8.018 - In-app account deletion flow.
  ///
  /// 1. Confirm with destructive RivalaDialog.
  /// 2. Call delete-account EF.
  /// 3. Sign out locally + go to /age-gate so the next user starts fresh.
  /// 4. On error, surface RivalaSnackbar.error with detail.
  Future<void> _onDeleteAccountTap() async {
    final ok = await RivalaDialog.confirm(
      context,
      title: 'settings.delete_account_confirm_title'.tr(),
      message: 'settings.delete_account_warning'.tr(),
      confirmLabel: 'settings.delete_account_confirm_cta'.tr(),
      cancelLabel: 'common.cancel'.tr(),
      destructive: true,
    );
    if (ok != true) return;
    if (!mounted) return;

    final supabase = ref.read(supabaseClientProvider);
    try {
      final response = await supabase.functions.invoke(
        'delete-account',
        method: HttpMethod.post,
      );
      if (response.status >= 400) {
        throw Exception(
          'EF returned ${response.status}: ${response.data}',
        );
      }
      await supabase.auth.signOut();
      if (!mounted) return;
      RivalaSnackbar.success(
        context,
        'settings.delete_account_success'.tr(),
      );
      context.go('/age-gate');
    } on Object catch (e) {
      if (!mounted) return;
      RivalaSnackbar.error(
        context,
        'settings.delete_account_error'.tr(),
        detail: e.toString(),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
            color: AppColors.surface2, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.foreground, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(color: AppColors.foreground, fontSize: 15)),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
              ),
            ),
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: AppColors.surface3),
      onTap: onTap,
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption(
      {required this.label, required this.isSelected, required this.onTap});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label,
          style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.foreground,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing:
          isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: onTap,
    );
  }
}
