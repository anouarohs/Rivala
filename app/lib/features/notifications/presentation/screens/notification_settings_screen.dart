import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// S75.3 — Granular notification settings screen.
///
/// Per-domain toggles: predictions, match, social, rewards, marketing.
/// Persisted locally via SharedPreferences. The Edge Function checks
/// these preferences before sending (via user_flags table in future).
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  static const _prefPrefix = 'notif_pref_';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ArenaScaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.foreground),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'notifications.settings_title'.tr(),
                    style: BrandTypography.display(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'notifications.settings_subtitle'.tr(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _NotifDomainTile(
                  domain: 'match',
                  icon: Icons.sports_soccer_rounded,
                  title: 'notifications.domain_match'.tr(),
                  subtitle: 'notifications.domain_match_desc'.tr(),
                  color: AppColors.loss,
                ),
                const SizedBox(height: 10),
                _NotifDomainTile(
                  domain: 'predictions',
                  icon: Icons.bolt_rounded,
                  title: 'notifications.domain_predictions'.tr(),
                  subtitle: 'notifications.domain_predictions_desc'.tr(),
                  color: AppColors.primary,
                ),
                const SizedBox(height: 10),
                _NotifDomainTile(
                  domain: 'social',
                  icon: Icons.people_outline_rounded,
                  title: 'notifications.domain_social'.tr(),
                  subtitle: 'notifications.domain_social_desc'.tr(),
                  color: AppColors.neonPurple,
                ),
                const SizedBox(height: 10),
                _NotifDomainTile(
                  domain: 'rewards',
                  icon: Icons.card_giftcard_rounded,
                  title: 'notifications.domain_rewards'.tr(),
                  subtitle: 'notifications.domain_rewards_desc'.tr(),
                  color: AppColors.warning,
                ),
                const SizedBox(height: 10),
                _NotifDomainTile(
                  domain: 'marketing',
                  icon: Icons.campaign_outlined,
                  title: 'notifications.domain_marketing'.tr(),
                  subtitle: 'notifications.domain_marketing_desc'.tr(),
                  color: AppColors.mutedForeground,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifDomainTile extends ConsumerStatefulWidget {
  const _NotifDomainTile({
    required this.domain,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String domain;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  ConsumerState<_NotifDomainTile> createState() => _NotifDomainTileState();
}

class _NotifDomainTileState extends ConsumerState<_NotifDomainTile> {
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _loadPref();
  }

  Future<void> _loadPref() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs
        .getBool('${NotificationSettingsScreen._prefPrefix}${widget.domain}');
    if (mounted && val != null) setState(() => _enabled = val);
  }

  Future<void> _toggle(bool value) async {
    setState(() => _enabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
        '${NotificationSettingsScreen._prefPrefix}${widget.domain}', value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              _enabled ? widget.color.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: _enabled ? 0.12 : 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              widget.icon,
              color: _enabled ? widget.color : AppColors.mutedForeground,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    color: _enabled
                        ? AppColors.foreground
                        : AppColors.mutedForeground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _enabled,
            onChanged: _toggle,
            activeColor: widget.color,
            activeTrackColor: widget.color.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}
