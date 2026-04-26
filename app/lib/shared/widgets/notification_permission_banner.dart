import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/notification_service.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// Shown above the home content when notification authorization is
/// `denied` or `provisional` (iOS quiet-mode). App Review encourages
/// surfacing this state in-app rather than silently ignoring the user's
/// choice — when notifications are off, surface a low-friction reminder
/// that prediction-settled and match-start alerts are missing.
///
/// Tapping the banner dispatches the [onTap] callback (typically opens
/// the in-app Settings screen, which then deep-links to the OS settings
/// page). Hidden when status is `authorized`, when Firebase isn't
/// configured (the provider returns `notDetermined`), or while the
/// status is still being read.
class NotificationPermissionBanner extends ConsumerWidget {
  const NotificationPermissionBanner({super.key, this.onTap});

  /// Optional tap target. When null, the banner is purely informational.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStatus = ref.watch(notificationAuthorizationStatusProvider);

    return asyncStatus.maybeWhen(
      data: (status) => _buildForStatus(context, status),
      orElse: () => const SizedBox.shrink(),
    );
  }

  Widget _buildForStatus(BuildContext context, AuthorizationStatus status) {
    if (status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.notDetermined) {
      return const SizedBox.shrink();
    }

    final isProvisional = status == AuthorizationStatus.provisional;
    final color =
        isProvisional ? AppColors.warning : AppColors.loss;
    final titleKey = isProvisional
        ? 'notifications.banner.provisional_title'
        : 'notifications.banner.denied_title';
    final bodyKey = isProvisional
        ? 'notifications.banner.provisional_body'
        : 'notifications.banner.denied_body';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Icon(
                isProvisional
                    ? Icons.notifications_paused_outlined
                    : Icons.notifications_off_outlined,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleKey.tr(),
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bodyKey.tr(),
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  color: color.withValues(alpha: 0.7),
                  size: 18,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
