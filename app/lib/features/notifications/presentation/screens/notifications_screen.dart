import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.foreground,
            size: 20,
          ),
        ),
        title: Text(
          'notifications.title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.notifications_off_outlined,
              title: 'notifications.empty_title'.tr(),
              subtitle: 'notifications.empty_subtitle'.tr(),
            );
          }

          return ListView.separated(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _NotificationTile(notification: notification);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
          child: Text(
            'Error: $error',
            style: const TextStyle(color: AppColors.foreground),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});

  final Map<String, dynamic> notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRead = notification['is_read'] == true;
    final createdAt = _parseCreatedAt(notification['created_at']);
    final locale = context.locale.languageCode;
    final data = _asJsonMap(notification['data']);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        await _markAsRead(ref);
        if (!context.mounted) return;
        _openDeepLink(context, data);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isRead
              ? AppColors.surface2
              : AppColors.primary.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isRead
                ? AppColors.border
                : AppColors.primary.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface3,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.notifications_active_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _localizedField(
                      locale: locale,
                      ar: notification['title_ar'] as String?,
                      fr: notification['title_fr'] as String?,
                      en: notification['title_en'] as String?,
                    ),
                    style: const TextStyle(
                      color: AppColors.foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _localizedField(
                      locale: locale,
                      ar: notification['body_ar'] as String?,
                      fr: notification['body_fr'] as String?,
                      en: notification['body_en'] as String?,
                    ),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    DateFormat('d MMM · HH:mm', locale)
                        .format(createdAt.toLocal()),
                    style: BrandTypography.mono(
                      fontSize: 11,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: 10),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _markAsRead(WidgetRef ref) async {
    if (notification['id'] == null || notification['is_read'] == true) return;

    await ref.read(supabaseClientProvider).from('notifications').update({
      'is_read': true,
    }).eq('id', notification['id'] as String);
  }

  void _openDeepLink(BuildContext context, Map<String, dynamic>? data) {
    if (data == null) return;

    final matchId = data['match_id'] as String?;
    if (matchId != null && matchId.isNotEmpty) {
      context.push('/match/$matchId');
      return;
    }

    final roomId = data['room_id'] as String?;
    if (roomId != null && roomId.isNotEmpty) {
      context.push('/chat/room/$roomId');
      return;
    }

    final tipsterId = (data['tipster_id'] ?? data['user_id']) as String?;
    if (tipsterId != null && tipsterId.isNotEmpty) {
      context.push('/explore/tipster/$tipsterId');
    }
  }

  String _localizedField({
    required String locale,
    required String? ar,
    required String? fr,
    required String? en,
  }) {
    return switch (locale) {
      'ar' => ar ?? fr ?? en ?? '',
      'fr' => fr ?? en ?? ar ?? '',
      _ => en ?? fr ?? ar ?? '',
    };
  }

  Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((key, item) => MapEntry('$key', item));
    return null;
  }

  DateTime _parseCreatedAt(Object? rawValue) {
    if (rawValue is String) {
      return DateTime.tryParse(rawValue) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
